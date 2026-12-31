import "package:material_ui/material_ui.dart";
import "package:flutter/services.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:image_picker/image_picker.dart";
import "package:share_plus/share_plus.dart";

import "../data/image_store.dart";
import "../models/models.dart";
import "../providers/app_providers.dart";
import "../theme/app_theme.dart";
import "../utils/formatters.dart";
import "../widgets/empty_state.dart";
import "../widgets/stored_image.dart";

class ClaimScreen extends ConsumerStatefulWidget {
  const ClaimScreen({super.key, this.productId});

  final String? productId;

  @override
  ConsumerState<ClaimScreen> createState() => _ClaimScreenState();
}

class _ClaimScreenState extends ConsumerState<ClaimScreen> {
  String? _productId;
  final _issue = TextEditingController();
  final _photos = <String>[];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _productId = widget.productId;
  }

  @override
  void dispose() {
    _issue.dispose();
    super.dispose();
  }

  Future<void> _attach() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final path = await ImageStore.saveBytes(Uint8List.fromList(bytes));
    setState(() => _photos.add(path));
  }

  Future<void> _export(Product product, {required bool markExported}) async {
    if (_issue.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Hãy mô tả lỗi ngắn trước khi xuất hồ sơ.")),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xuất hồ sơ bảo hành?"),
        content: const Text(
          "WarrantyBox không tự gửi yêu cầu đến cửa hàng. Bạn xác nhận để xuất hồ sơ và tự gửi khi sẵn sàng.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Hủy"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Xác nhận xuất"),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    final dossier = _buildDossier(product);
    await ref.read(warrantyProvider.notifier).saveClaim(
      productId: product.id,
      issue: _issue.text.trim(),
      photoPaths: _photos,
      status: markExported ? "exported" : "ready",
    );

    try {
      await SharePlus.instance.share(ShareParams(text: dossier));
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: dossier));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Đã sao chép hồ sơ vào clipboard.")),
        );
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  String _buildDossier(Product product) {
    return """
HỒ SƠ YÊU CẦU BẢO HÀNH — WarrantyBox
Thiết bị: ${product.name}
Phân loại: ${product.category}
Serial: ${product.serialNumber.isEmpty ? "Chưa có" : product.serialNumber}
Ngày mua: ${formatDate(product.purchaseDate)}
Hết hạn BH: ${formatDate(product.warrantyEndDate)}
Cửa hàng: ${product.seller}
Mô tả lỗi: ${_issue.text.trim()}
Số ảnh đính kèm: ${_photos.length}
Ghi chú: Hồ sơ do người dùng xác nhận. Ứng dụng không tự gửi đến cửa hàng.
""";
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(warrantyProvider).requireValue;
    final products = snapshot.products;
    _productId ??= products.isEmpty ? null : products.first.id;
    final selected = _productId == null
        ? null
        : snapshot.productById(_productId!);

    final body = products.isEmpty
        ? const EmptyState(
            icon: Icons.assignment_outlined,
            title: "Chưa có thiết bị để bảo hành",
            message: "Hãy quét hóa đơn trước khi tạo yêu cầu.",
          )
        : ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
            children: [
              if (widget.productId == null)
                const Text(
                  "Yêu cầu bảo hành",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                ),
              if (widget.productId == null) const SizedBox(height: 8),
              const Text(
                "Chọn thiết bị, mô tả lỗi, đính kèm ảnh rồi xuất hồ sơ. Không tự gửi cửa hàng.",
                style: TextStyle(color: WbColors.muted, height: 1.4),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: ValueKey(_productId),
                initialValue: _productId,
                items: [
                  for (final product in products)
                    DropdownMenuItem(
                      value: product.id,
                      child: Text(product.name),
                    ),
                ],
                onChanged: (value) => setState(() => _productId = value),
                decoration: const InputDecoration(labelText: "Thiết bị"),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _issue,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Mô tả lỗi ngắn",
                  hintText: "Ví dụ: máy không lên nguồn sau khi sạc",
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _attach,
                icon: const Icon(Icons.add_a_photo_outlined),
                label: const Text("Đính kèm ảnh lỗi"),
              ),
              if (_photos.isNotEmpty) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 84,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _photos.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) => StoredImage(
                      path: _photos[index],
                      borderRadius: BorderRadius.circular(12),
                    ).boxed(84),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: selected == null || _busy
                    ? null
                    : () => _export(selected, markExported: true),
                child: Text(_busy ? "Đang xuất..." : "Xác nhận và xuất hồ sơ"),
              ),
              const SizedBox(height: 24),
              const Text(
                "Hồ sơ đã tạo",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              if (snapshot.claims.isEmpty)
                const Text(
                  "Chưa có yêu cầu nào.",
                  style: TextStyle(color: WbColors.muted),
                )
              else
                ...snapshot.claims.map((claim) {
                  final product = snapshot.productById(claim.productId);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: WbColors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: WbColors.line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product?.name ?? "Thiết bị",
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(claim.issue),
                        const SizedBox(height: 6),
                        Text(
                          "${claimStatusLabel(claim.status)} · ${formatDate(claim.createdAt)}",
                          style: const TextStyle(
                            color: WbColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          );

    if (widget.productId != null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Yêu cầu bảo hành")),
        body: body,
      );
    }
    return SafeArea(child: body);
  }
}

extension on Widget {
  Widget boxed(double size) => SizedBox(width: size, height: size, child: this);
}
