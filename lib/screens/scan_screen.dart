import "package:flutter/foundation.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter/services.dart";
import "package:image_picker/image_picker.dart";
import "package:permission_handler/permission_handler.dart";

import "../data/image_store.dart";
import "../models/models.dart";
import "../services/image_quality.dart";
import "../services/ocr_parser.dart";
import "../services/ocr_platform.dart";
import "../theme/app_theme.dart";
import "../widgets/empty_state.dart";
import "../widgets/stored_image.dart";
import "ocr_confirm_screen.dart";

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _picker = ImagePicker();
  final _pages = <CapturedPage>[];
  String _docType = "invoice";
  bool _busy = false;
  String? _errorTitle;
  String? _errorMessage;
  bool _permissionDenied = false;
  bool _networkError = false;

  Future<void> _pick(ImageSource source) async {
    setState(() {
      _errorTitle = null;
      _errorMessage = null;
      _permissionDenied = false;
      _networkError = false;
    });

    if (!kIsWeb && source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        setState(() {
          _permissionDenied = true;
          _errorTitle = "Chưa có quyền Camera";
          _errorMessage =
              "WarrantyBox cần camera để chụp hóa đơn. Bạn có thể mở Cài đặt hoặc chọn ảnh từ thư viện.";
        });
        return;
      }
    }

    try {
      final file = await _picker.pickImage(source: source, imageQuality: 92);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      await _addBytes(bytes);
    } on PlatformException catch (error) {
      final denied = (error.code.toLowerCase().contains("denied") ||
          error.code.toLowerCase().contains("permission") ||
          (error.message ?? "").toLowerCase().contains("permission"));
      setState(() {
        _permissionDenied = denied;
        _errorTitle = denied ? "Chưa có quyền Camera" : "Không mở được camera";
        _errorMessage = denied
            ? "Quyền truy cập Camera bị từ chối. Mở Cài đặt hoặc chọn ảnh có sẵn."
            : (error.message ?? error.code);
      });
    } catch (error) {
      setState(() {
        _errorTitle = "Không lấy được ảnh";
        _errorMessage = error.toString();
      });
    }
  }

  Future<void> _addAsset(String assetPath) async {
    final data = await rootBundle.load(assetPath);
    await _addBytes(data.buffer.asUint8List());
  }

  Future<void> _addBytes(Uint8List bytes) async {
    final cropped = ImageQuality.autoCropDocument(bytes);
    final score = ImageQuality.blurScore(cropped);
    if (ImageQuality.isBlurry(cropped)) {
      setState(() {
        _errorTitle = "Ảnh bị mờ";
        _errorMessage =
            "Chữ trên chứng từ khó đọc. Hãy chụp lại nơi đủ sáng, giữ máy chắc tay.";
      });
      return;
    }
    final path = await ImageStore.saveBytes(cropped);
    setState(() {
      _pages.add(CapturedPage(path: path, bytes: cropped, blurScore: score));
      _errorTitle = null;
      _errorMessage = null;
    });
  }

  Future<void> _runOcr() async {
    if (_pages.isEmpty) return;
    setState(() {
      _busy = true;
      _errorTitle = null;
      _errorMessage = null;
      _networkError = false;
    });

    final texts = <String>[];
    for (final page in _pages) {
      final result = await recognizeText(
        bytes: Uint8List.fromList(page.bytes),
        filePath: page.path.startsWith("data:") ? null : page.path,
      );
      if (result.networkError) {
        setState(() {
          _busy = false;
          _networkError = true;
          _errorTitle = "Lỗi mạng";
          _errorMessage = result.message;
        });
        return;
      }
      if (result.failed) {
        setState(() {
          _busy = false;
          _errorTitle = "OCR thất bại";
          _errorMessage = result.message;
        });
        return;
      }
      texts.add(result.text);
    }

    final draft = OcrParser().parse(
      rawText: texts.join("\n"),
      imagePaths: _pages.map((page) => page.path).toList(),
      documentType: _docType,
    );

    if (!mounted) return;
    setState(() => _busy = false);
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => OcrConfirmScreen(draft: draft)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Quét chứng từ")),
      body: _busy
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text("Đang nhận diện hóa đơn..."),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                const Text(
                  "Camera là điểm vào chính. Một lần quét sẽ tạo bản nháp đã điền sẵn.",
                  style: TextStyle(color: WbColors.muted, height: 1.4),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text("Hóa đơn"),
                      selected: _docType == "invoice",
                      onSelected: (_) => setState(() => _docType = "invoice"),
                    ),
                    ChoiceChip(
                      label: const Text("Phiếu bảo hành"),
                      selected: _docType == "warranty",
                      onSelected: (_) => setState(() => _docType = "warranty"),
                    ),
                    ChoiceChip(
                      label: const Text("Tem serial"),
                      selected: _docType == "serial",
                      onSelected: (_) => setState(() => _docType = "serial"),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    color: WbColors.ink,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: _pages.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.document_scanner_outlined,
                                color: Colors.white,
                                size: 42,
                              ),
                              SizedBox(height: 10),
                              Text(
                                "Căn giấy tờ vào khung rồi chụp",
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(12),
                          scrollDirection: Axis.horizontal,
                          itemCount: _pages.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            return Stack(
                              children: [
                                StoredImage(
                                  path: _pages[index].path,
                                  borderRadius: BorderRadius.circular(18),
                                ).boxed(160, 196),
                                Positioned(
                                  right: 6,
                                  top: 6,
                                  child: IconButton.filled(
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.black54,
                                    ),
                                    onPressed: () {
                                      setState(() => _pages.removeAt(index));
                                    },
                                    icon: const Icon(Icons.close, size: 16),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: WbColors.scan,
                        ),
                        onPressed: () => _pick(ImageSource.camera),
                        icon: const Icon(Icons.photo_camera_rounded),
                        label: Text(_pages.isEmpty ? "Chụp" : "Thêm trang"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pick(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text("Thư viện"),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text(
                  "Mẫu để demo nhanh",
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      label: const Text("Hóa đơn rõ"),
                      onPressed: () =>
                          _addAsset("assets/docs/invoice_scan_demo.png"),
                    ),
                    ActionChip(
                      label: const Text("Ảnh mờ"),
                      onPressed: () => _addAsset("assets/docs/invoice_blurry.png"),
                    ),
                    ActionChip(
                      label: const Text("Thiếu serial"),
                      onPressed: () =>
                          _addAsset("assets/docs/invoice_missing_serial.png"),
                    ),
                    ActionChip(
                      label: const Text("Phiếu BH"),
                      onPressed: () =>
                          _addAsset("assets/docs/warranty_card_demo.png"),
                    ),
                    ActionChip(
                      label: const Text("Tem serial"),
                      onPressed: () =>
                          _addAsset("assets/docs/serial_sticker_demo.png"),
                    ),
                  ],
                ),
                if (_errorTitle != null) ...[
                  const SizedBox(height: 16),
                  if (_permissionDenied)
                    EmptyState(
                      icon: Icons.no_photography_outlined,
                      title: _errorTitle!,
                      message: _errorMessage ?? "",
                      actionLabel: kIsWeb ? "Chọn từ thư viện" : "Mở cài đặt",
                      onAction: () {
                        if (kIsWeb) {
                          _pick(ImageSource.gallery);
                        } else {
                          openAppSettings();
                        }
                      },
                    )
                  else if (_networkError)
                    ErrorState(
                      title: _errorTitle!,
                      message: _errorMessage ?? "",
                      onRetry: _runOcr,
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1E6),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _errorTitle!,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          Text(_errorMessage ?? ""),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _pages.isEmpty ? null : _runOcr,
                  child: Text(
                    _pages.isEmpty
                        ? "Chụp hoặc chọn chứng từ trước"
                        : "Nhận diện ${_pages.length} trang",
                  ),
                ),
              ],
            ),
    );
  }
}

extension on Widget {
  Widget boxed(double w, double h) => SizedBox(width: w, height: h, child: this);
}
