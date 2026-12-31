class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.purchaseDate,
    required this.warrantyMonths,
    required this.warrantyEndDate,
    required this.serialNumber,
    required this.seller,
    required this.imagePath,
    this.notes = "",
    this.warrantySource = "user",
    this.createdAt,
  });

  final String id;
  final String name;
  final String category;
  final DateTime purchaseDate;
  final int warrantyMonths;
  final DateTime warrantyEndDate;
  final String serialNumber;
  final String seller;
  final String imagePath;
  final String notes;
  final String warrantySource;
  final DateTime? createdAt;

  WarrantyStatus statusOn(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(
      warrantyEndDate.year,
      warrantyEndDate.month,
      warrantyEndDate.day,
    );
    if (end.isBefore(today)) return WarrantyStatus.expired;
    if (end.difference(today).inDays <= 30) return WarrantyStatus.expiring;
    return WarrantyStatus.active;
  }

  int daysLeft(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(
      warrantyEndDate.year,
      warrantyEndDate.month,
      warrantyEndDate.day,
    );
    return end.difference(today).inDays;
  }

  Product copyWith({
    String? name,
    String? category,
    DateTime? purchaseDate,
    int? warrantyMonths,
    DateTime? warrantyEndDate,
    String? serialNumber,
    String? seller,
    String? imagePath,
    String? notes,
    String? warrantySource,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      warrantyMonths: warrantyMonths ?? this.warrantyMonths,
      warrantyEndDate: warrantyEndDate ?? this.warrantyEndDate,
      serialNumber: serialNumber ?? this.serialNumber,
      seller: seller ?? this.seller,
      imagePath: imagePath ?? this.imagePath,
      notes: notes ?? this.notes,
      warrantySource: warrantySource ?? this.warrantySource,
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toMap() => {
    "id": id,
    "name": name,
    "category": category,
    "purchaseDate": purchaseDate.toIso8601String(),
    "warrantyMonths": warrantyMonths,
    "warrantyEndDate": warrantyEndDate.toIso8601String(),
    "serialNumber": serialNumber,
    "seller": seller,
    "imagePath": imagePath,
    "notes": notes,
    "warrantySource": warrantySource,
    "createdAt": (createdAt ?? DateTime.now()).toIso8601String(),
  };

  factory Product.fromMap(Map<String, Object?> map) {
    return Product(
      id: map["id"]! as String,
      name: map["name"]! as String,
      category: (map["category"] as String?) ?? "Khác",
      purchaseDate: DateTime.parse(map["purchaseDate"]! as String),
      warrantyMonths: (map["warrantyMonths"] as num).toInt(),
      warrantyEndDate: DateTime.parse(map["warrantyEndDate"]! as String),
      serialNumber: (map["serialNumber"] as String?) ?? "",
      seller: (map["seller"] as String?) ?? "",
      imagePath: (map["imagePath"] as String?) ?? "",
      notes: (map["notes"] as String?) ?? "",
      warrantySource: (map["warrantySource"] as String?) ?? "user",
      createdAt: map["createdAt"] == null
          ? null
          : DateTime.parse(map["createdAt"]! as String),
    );
  }
}

enum WarrantyStatus { active, expiring, expired }

class DocumentFile {
  const DocumentFile({
    required this.id,
    required this.productId,
    required this.type,
    required this.filePath,
  });

  final String id;
  final String productId;
  final String type;
  final String filePath;

  Map<String, Object?> toMap() => {
    "id": id,
    "productId": productId,
    "type": type,
    "filePath": filePath,
  };

  factory DocumentFile.fromMap(Map<String, Object?> map) {
    return DocumentFile(
      id: map["id"]! as String,
      productId: map["productId"]! as String,
      type: map["type"]! as String,
      filePath: map["filePath"]! as String,
    );
  }
}

class Claim {
  const Claim({
    required this.id,
    required this.productId,
    required this.issue,
    required this.status,
    required this.createdAt,
    this.photoPaths = const [],
  });

  final String id;
  final String productId;
  final String issue;
  final String status;
  final DateTime createdAt;
  final List<String> photoPaths;

  Map<String, Object?> toMap() => {
    "id": id,
    "productId": productId,
    "issue": issue,
    "status": status,
    "createdAt": createdAt.toIso8601String(),
    "photoPaths": photoPaths.join("|"),
  };

  factory Claim.fromMap(Map<String, Object?> map) {
    final raw = (map["photoPaths"] as String?) ?? "";
    return Claim(
      id: map["id"]! as String,
      productId: map["productId"]! as String,
      issue: map["issue"]! as String,
      status: map["status"]! as String,
      createdAt: DateTime.parse(map["createdAt"]! as String),
      photoPaths: raw.isEmpty ? const [] : raw.split("|"),
    );
  }
}

class FieldGuess {
  const FieldGuess({
    required this.value,
    required this.confidence,
    this.source = "",
    this.inferred = false,
  });

  final String value;
  final double confidence;
  final String source;
  final bool inferred;

  bool get isLow => confidence < 0.7 || inferred || value.trim().isEmpty;
}

class OcrDraft {
  const OcrDraft({
    required this.rawText,
    required this.name,
    required this.purchaseDate,
    required this.warrantyMonths,
    required this.serialNumber,
    required this.seller,
    required this.category,
    required this.imagePaths,
    required this.documentType,
  });

  final String rawText;
  final FieldGuess name;
  final FieldGuess purchaseDate;
  final FieldGuess warrantyMonths;
  final FieldGuess serialNumber;
  final FieldGuess seller;
  final FieldGuess category;
  final List<String> imagePaths;
  final String documentType;
}

class CapturedPage {
  const CapturedPage({
    required this.path,
    required this.bytes,
    this.blurScore,
  });

  final String path;
  final List<int> bytes;
  final double? blurScore;
}
