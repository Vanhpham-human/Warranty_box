import "../models/models.dart";
import "../utils/formatters.dart";
import "warranty_store.dart";

Future<void> seedIfEmpty(WarrantyStore store) async {
  final existing = await store.products();
  if (existing.isNotEmpty) return;

  final products = <Product>[
    _product(
      id: "p-iphone",
      name: "iPhone 15 Pro 256GB",
      category: "Điện thoại",
      purchase: DateTime(2026, 3, 12),
      months: 12,
      serial: "F2LXK9QWER15",
      seller: "FPT Shop",
      image: "asset:assets/demo/iphone15.png",
      notes: "Mua kèm ốp MagSafe. Hóa đơn giấy đã quét.",
    ),
    _product(
      id: "p-macbook",
      name: "MacBook Air M3 13 inch",
      category: "Laptop",
      purchase: DateTime(2026, 1, 20),
      months: 12,
      serial: "C02MACM3AIR9",
      seller: "CellphoneS",
      image: "asset:assets/demo/macbook.png",
      notes: "Bảo hành 12 tháng theo phiếu CellphoneS.",
    ),
    _product(
      id: "p-sony",
      name: "Sony WH-1000XM5",
      category: "Âm thanh",
      purchase: DateTime(2025, 6, 1),
      months: 12,
      serial: "SN-XM5-220194",
      seller: "Nguyễn Kim",
      image: "asset:assets/demo/sony.png",
      notes: "Đã hết hạn. Giữ hồ sơ để đối chiếu.",
    ),
    _product(
      id: "p-tv",
      name: "Samsung QLED 55 inch",
      category: "Tivi",
      purchase: DateTime(2025, 11, 15),
      months: 24,
      serial: "QA55QLED8891",
      seller: "Điện Máy Xanh",
      image: "asset:assets/demo/samsung_tv.png",
      notes: "Bảo hành chính hãng 24 tháng.",
    ),
    _product(
      id: "p-ipad",
      name: "iPad Air M2",
      category: "Máy tính bảng",
      purchase: DateTime(2026, 8, 2),
      months: 12,
      serial: "DLXIPADAIRM2",
      seller: "FPT Shop",
      image: "asset:assets/demo/ipadair.png",
      notes: "Hóa đơn điện tử lưu trong hồ sơ.",
    ),
    _product(
      id: "p-dell",
      name: "Dell XPS 14",
      category: "Laptop",
      purchase: DateTime(2026, 2, 10),
      months: 12,
      serial: "DXPS14-55201",
      seller: "Phong Vũ",
      image: "asset:assets/demo/dellxps.png",
      notes: "Còn khoảng hơn một tháng bảo hành.",
    ),
  ];

  for (final product in products) {
    await store.upsertProduct(product);
  }

  final docs = <DocumentFile>[
    const DocumentFile(
      id: "d-iphone",
      productId: "p-iphone",
      type: "invoice",
      filePath: "asset:assets/docs/invoice_iphone.png",
    ),
    const DocumentFile(
      id: "d-macbook",
      productId: "p-macbook",
      type: "invoice",
      filePath: "asset:assets/docs/invoice_macbook.png",
    ),
    const DocumentFile(
      id: "d-sony",
      productId: "p-sony",
      type: "warranty",
      filePath: "asset:assets/docs/warranty_card_demo.png",
    ),
  ];
  for (final doc in docs) {
    await store.upsertDocument(doc);
  }

  await store.upsertClaim(
    Claim(
      id: "c-sony",
      productId: "p-sony",
      issue: "Tai nghe không kết nối Bluetooth sau khi cập nhật firmware.",
      status: "exported",
      createdAt: DateTime(2026, 5, 20),
    ),
  );
}

Product _product({
  required String id,
  required String name,
  required String category,
  required DateTime purchase,
  required int months,
  required String serial,
  required String seller,
  required String image,
  required String notes,
}) {
  return Product(
    id: id,
    name: name,
    category: category,
    purchaseDate: purchase,
    warrantyMonths: months,
    warrantyEndDate: addMonths(purchase, months),
    serialNumber: serial,
    seller: seller,
    imagePath: image,
    notes: notes,
    warrantySource: "document",
    createdAt: purchase,
  );
}
