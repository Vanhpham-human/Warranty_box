import "package:material_ui/material_ui.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../models/models.dart";
import "../providers/app_providers.dart";
import "../theme/app_theme.dart";
import "../utils/formatters.dart";
import "../widgets/stored_image.dart";
import "warranty_detail_screen.dart";

class OcrConfirmScreen extends ConsumerStatefulWidget {
  const OcrConfirmScreen({super.key, required this.draft});

  final OcrDraft draft;

  @override
  ConsumerState<OcrConfirmScreen> createState() => _OcrConfirmScreenState();
}

class _OcrConfirmScreenState extends ConsumerState<OcrConfirmScreen> {
  late final TextEditingController _name;
  late final TextEditingController _date;
  late final TextEditingController _months;
  late final TextEditingController _serial;
  late final TextEditingController _seller;
  late final TextEditingController _category;
  late final TextEditingController _notes;
  bool _confirmedGuess = false;
  bool _saving = false;
  String? _dateError;

  @override
  void initState() {
    super.initState();
    final draft = widget.draft;
    _name = TextEditingController(text: draft.name.value);
    _date = TextEditingController(text: draft.purchaseDate.value);
    _months = TextEditingController(text: draft.warrantyMonths.value);
    _serial = TextEditingController(text: draft.serialNumber.value);
    _seller = TextEditingController(text: draft.seller.value);
    _category = TextEditingController(text: draft.category.value);
    _notes = TextEditingController();
  }

  @override
  void dispose() {
    _name.dispose();
    _date.dispose();
    _months.dispose();
    _serial.dispose();
    _seller.dispose();
    _category.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final parsedDate = parseFlexibleDate(_date.text);
    final months = int.tryParse(_months.text.trim());

    if (parsedDate == null) {
      setState(() => _dateError = "Ngày mua không hợp lệ. Dùng dạng dd/MM/yyyy.");
      return;
    }
    if (parsedDate.isAfter(DateTime.now().add(const Duration(days: 1)))) {
      setState(() => _dateError = "Ngày mua không được ở tương lai.");
      return;
    }
    if (name.isEmpty || months == null || months <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Cần tên sản phẩm, ngày mua và thời hạn bảo hành."),
        ),
      );
      return;
    }
    if (widget.draft.warrantyMonths.inferred && !_confirmedGuess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Thời hạn đang là suy đoán. Hãy xác nhận trước khi lưu chính thức.",
          ),
        ),
      );
      return;
    }

    setState(() {
      _saving = true;
      _dateError = null;
    });

    final product = await ref.read(warrantyProvider.notifier).saveDraft(
      name: name,
      category: _category.text.trim().isEmpty ? "Khác" : _category.text.trim(),
      purchaseDate: parsedDate,
      warrantyMonths: months,
      warrantyEndDate: addMonths(parsedDate, months),
      serialNumber: _serial.text.trim(),
      seller: _seller.text.trim(),
      imagePath: widget.draft.imagePaths.first,
      notes: _notes.text.trim(),
      warrantySource: widget.draft.warrantyMonths.inferred
          ? "user-confirmed-inference"
          : "document",
      documentPaths: widget.draft.imagePaths,
      documentType: widget.draft.documentType,
    );

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => WarrantyDetailScreen(productId: product.id),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final missingRequired = draft.name.isLow ||
        draft.purchaseDate.isLow ||
        draft.warrantyMonths.isLow;

    return Scaffold(
      appBar: AppBar(title: const Text("Xác nhận OCR")),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE7F4EF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              missingRequired
                  ? "Nhận diện xong. Một số trường độ tin cậy thấp cần bạn duyệt nhanh."
                  : "Nhận diện thành công. Kiểm tra lại rồi lưu hồ sơ.",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: draft.imagePaths.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                return StoredImage(
                  path: draft.imagePaths[index],
                  borderRadius: BorderRadius.circular(16),
                ).boxed(120, 120);
              },
            ),
          ),
          const SizedBox(height: 16),
          _Field(
            label: "Tên sản phẩm",
            controller: _name,
            guess: draft.name,
          ),
          _Field(
            label: "Ngày mua",
            controller: _date,
            guess: draft.purchaseDate,
            errorText: _dateError,
            hint: "dd/MM/yyyy",
          ),
          _Field(
            label: "Thời hạn bảo hành (tháng)",
            controller: _months,
            guess: draft.warrantyMonths,
            keyboard: TextInputType.number,
          ),
          if (draft.warrantyMonths.inferred)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _confirmedGuess,
              onChanged: (value) =>
                  setState(() => _confirmedGuess = value ?? false),
              title: const Text(
                "Tôi xác nhận thời hạn này. Đây không phải số liệu chính thức từ chứng từ.",
              ),
            ),
          if (draft.serialNumber.value.isEmpty)
            _Field(
              label: "Số serial (bổ sung nếu có)",
              controller: _serial,
              guess: draft.serialNumber,
            )
          else
            _Field(
              label: "Số serial",
              controller: _serial,
              guess: draft.serialNumber,
            ),
          _Field(label: "Cửa hàng", controller: _seller, guess: draft.seller),
          _Field(
            label: "Phân loại",
            controller: _category,
            guess: draft.category,
          ),
          TextField(
            controller: _notes,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: "Ghi chú",
              hintText: "Không bắt buộc",
            ),
          ),
          const SizedBox(height: 12),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text("Nguồn bằng chứng OCR"),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  draft.rawText.isEmpty ? "Không có văn bản." : draft.rawText,
                  style: const TextStyle(color: WbColors.muted, height: 1.4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? "Đang lưu..." : "Xác nhận và lưu hồ sơ"),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    required this.guess,
    this.errorText,
    this.hint,
    this.keyboard,
  });

  final String label;
  final TextEditingController controller;
  final FieldGuess guess;
  final String? errorText;
  final String? hint;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            keyboardType: keyboard,
            decoration: InputDecoration(
              labelText: label,
              hintText: hint,
              errorText: errorText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            guess.isLow
                ? "Độ tin cậy thấp · ${guess.source}"
                : "Đã điền từ ${guess.source}",
            style: TextStyle(
              color: guess.isLow ? WbColors.expiring : WbColors.muted,
              fontSize: 12,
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
