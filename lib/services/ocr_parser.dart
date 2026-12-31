import "../models/models.dart";
import "../utils/formatters.dart";

class OcrParser {
  static const _sellers = [
    "FPT Shop",
    "CellphoneS",
    "Nguyễn Kim",
    "Nguyen Kim",
    "Điện Máy Xanh",
    "Dien May Xanh",
    "Phong Vũ",
    "Phong Vu",
    "Thế Giới Di Động",
    "The Gioi Di Dong",
  ];

  OcrDraft parse({
    required String rawText,
    required List<String> imagePaths,
    required String documentType,
  }) {
    final lines = rawText
        .split(RegExp(r"[\r\n]+"))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final folded = foldVi(rawText);

    final name = _extractName(lines, folded);
    final date = _extractDate(rawText, folded);
    final warranty = _extractWarranty(folded, name.value);
    final serial = _extractSerial(rawText, folded);
    final seller = _extractSeller(rawText, folded, lines);
    final category = _guessCategory(name.value);

    return OcrDraft(
      rawText: rawText,
      name: name,
      purchaseDate: date,
      warrantyMonths: warranty,
      serialNumber: serial,
      seller: seller,
      category: category,
      imagePaths: imagePaths,
      documentType: documentType,
    );
  }

  FieldGuess _extractName(List<String> lines, String folded) {
    final labeled = _valueAfterLabel(lines, [
      "san pham",
      "sản phẩm",
      "product",
      "model",
      "thiet bi",
    ]);
    if (labeled != null && !_looksLikeNoise(labeled)) {
      return FieldGuess(value: labeled, confidence: 0.92, source: "nhãn sản phẩm");
    }

    for (final line in lines) {
      final foldedLine = foldVi(line);
      if (_looksLikeNoise(line)) continue;
      if (foldedLine.contains("hoa don") || foldedLine.contains("phieu bao hanh")) {
        continue;
      }
      if (line.length >= 8 && line.length <= 48 && !_isMostlyNumeric(line)) {
        return FieldGuess(value: line, confidence: 0.58, source: "dòng nổi bật");
      }
    }
    return const FieldGuess(value: "", confidence: 0.1, source: "không thấy");
  }

  FieldGuess _extractDate(String raw, String folded) {
    final labeled = RegExp(
      r"(ngay mua|ngày mua|purchase date|date)[:\s]*([0-9]{1,2}[\/\-.][0-9]{1,2}[\/\-.][0-9]{2,4})",
      caseSensitive: false,
    ).firstMatch(folded);
    if (labeled != null) {
      final parsed = parseFlexibleDate(labeled.group(2)!);
      if (parsed != null) {
        return FieldGuess(
          value: formatDate(parsed),
          confidence: 0.93,
          source: "nhãn ngày mua",
        );
      }
      return FieldGuess(
        value: labeled.group(2)!,
        confidence: 0.3,
        source: "ngày không hợp lệ",
      );
    }

    final any = RegExp(
      r"([0-9]{1,2}[\/\-.][0-9]{1,2}[\/\-.][0-9]{2,4})",
    ).firstMatch(raw);
    if (any != null) {
      final parsed = parseFlexibleDate(any.group(1)!);
      if (parsed != null) {
        return FieldGuess(
          value: formatDate(parsed),
          confidence: 0.62,
          source: "ngày trên chứng từ",
        );
      }
      return FieldGuess(
        value: any.group(1)!,
        confidence: 0.25,
        source: "ngày không hợp lệ",
      );
    }
    return const FieldGuess(value: "", confidence: 0.1, source: "không thấy");
  }

  FieldGuess _extractWarranty(String folded, String productName) {
    final labeled = RegExp(
      r"(bao hanh|thoi han bao hanh|warranty)[^\d]{0,24}(\d{1,2})\s*(thang|tháng|month)",
    ).firstMatch(folded);
    if (labeled != null) {
      return FieldGuess(
        value: labeled.group(2)!,
        confidence: 0.94,
        source: "chứng từ",
      );
    }

    final months = RegExp(r"(\d{1,2})\s*(thang|tháng|month)").firstMatch(folded);
    if (months != null) {
      return FieldGuess(
        value: months.group(1)!,
        confidence: 0.72,
        source: "chứng từ",
      );
    }

    final guess = _defaultMonths(productName);
    return FieldGuess(
      value: "$guess",
      confidence: 0.32,
      source: "suy đoán theo loại máy",
      inferred: true,
    );
  }

  FieldGuess _extractSerial(String raw, String folded) {
    if (folded.contains("khong co") && folded.contains("serial")) {
      return const FieldGuess(value: "", confidence: 0.2, source: "thiếu serial");
    }
    final labeled = RegExp(
      r"(serial|so serial|s\/n|sn)[:\s]*([A-Z0-9\-]{6,})",
      caseSensitive: false,
    ).firstMatch(raw);
    if (labeled != null) {
      final value = labeled.group(2)!;
      if (foldVi(value) == "khong co") {
        return const FieldGuess(value: "", confidence: 0.2, source: "thiếu serial");
      }
      return FieldGuess(value: value, confidence: 0.9, source: "nhãn serial");
    }
    final loose = RegExp(r"\b([A-Z0-9]{4,}[\-]?[A-Z0-9]{3,})\b").firstMatch(raw);
    if (loose != null && !_isMostlyNumeric(loose.group(1)!)) {
      return FieldGuess(
        value: loose.group(1)!,
        confidence: 0.55,
        source: "mẫu serial",
      );
    }
    return const FieldGuess(value: "", confidence: 0.15, source: "không thấy");
  }

  FieldGuess _extractSeller(String raw, String folded, List<String> lines) {
    for (final seller in _sellers) {
      if (folded.contains(foldVi(seller))) {
        return FieldGuess(value: seller, confidence: 0.9, source: "tên cửa hàng");
      }
    }
    final labeled = _valueAfterLabel(lines, ["cua hang", "cửa hàng", "seller", "shop"]);
    if (labeled != null) {
      return FieldGuess(value: labeled, confidence: 0.7, source: "nhãn cửa hàng");
    }
    return const FieldGuess(value: "", confidence: 0.2, source: "không thấy");
  }

  FieldGuess _guessCategory(String name) {
    final folded = foldVi(name);
    if (folded.contains("iphone") || folded.contains("phone")) {
      return const FieldGuess(value: "Điện thoại", confidence: 0.8);
    }
    if (folded.contains("macbook") || folded.contains("dell") || folded.contains("laptop")) {
      return const FieldGuess(value: "Laptop", confidence: 0.8);
    }
    if (folded.contains("ipad")) {
      return const FieldGuess(value: "Máy tính bảng", confidence: 0.8);
    }
    if (folded.contains("sony") || folded.contains("tai nghe") || folded.contains("jbl") || folded.contains("loa")) {
      return const FieldGuess(value: "Âm thanh", confidence: 0.78);
    }
    if (folded.contains("tivi") || folded.contains("qled") || folded.contains("tv")) {
      return const FieldGuess(value: "Tivi", confidence: 0.78);
    }
    if (folded.contains("robot") || folded.contains("xiaomi")) {
      return const FieldGuess(value: "Gia dụng", confidence: 0.7);
    }
    return const FieldGuess(value: "Khác", confidence: 0.4, inferred: true);
  }

  String? _valueAfterLabel(List<String> lines, List<String> labels) {
    for (var i = 0; i < lines.length; i++) {
      final folded = foldVi(lines[i]);
      for (final label in labels) {
        if (folded == foldVi(label) || folded.startsWith("${foldVi(label)}:")) {
          final sameLine = lines[i].split(":").skip(1).join(":").trim();
          if (sameLine.isNotEmpty) return sameLine;
          if (i + 1 < lines.length) return lines[i + 1];
        }
      }
    }
    return null;
  }

  bool _looksLikeNoise(String line) {
    final folded = foldVi(line);
    return folded.contains("hoa don") ||
        folded.contains("cam on") ||
        folded.contains("warrantybox") ||
        folded.contains("thanh tien") ||
        folded.contains("vnd") ||
        folded.startsWith("so hd");
  }

  bool _isMostlyNumeric(String value) {
    final digits = value.replaceAll(RegExp(r"[^0-9]"), "");
    return digits.length >= value.replaceAll(" ", "").length - 1;
  }

  int _defaultMonths(String name) {
    final folded = foldVi(name);
    if (folded.contains("tivi") || folded.contains("tv") || folded.contains("qled")) {
      return 24;
    }
    return 12;
  }
}
