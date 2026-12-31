import "package:flutter_test/flutter_test.dart";
import "package:warranty_box/services/ocr_parser.dart";
import "package:warranty_box/utils/formatters.dart";

void main() {
  test("parses a labeled invoice", () {
    const raw = """
FPT SHOP
HOA DON BAN HANG
San pham
Tai nghe Sony WH-1000XM6
So serial
SN-XM6-908812
Ngay mua
18/12/2026
Thoi han bao hanh
12 thang
Cua hang
FPT Shop
""";
    final draft = OcrParser().parse(
      rawText: raw,
      imagePaths: const ["demo"],
      documentType: "invoice",
    );
    expect(draft.name.value, contains("Sony"));
    expect(draft.serialNumber.value, "SN-XM6-908812");
    expect(draft.purchaseDate.value, "18/12/2026");
    expect(draft.warrantyMonths.value, "12");
    expect(draft.warrantyMonths.inferred, isFalse);
    expect(draft.seller.value, "FPT Shop");
  });

  test("marks inferred warranty when document has no duration", () {
    const raw = """
San pham
Loa Bluetooth JBL Charge 5
Ngay mua
02/11/2026
""";
    final draft = OcrParser().parse(
      rawText: raw,
      imagePaths: const ["demo"],
      documentType: "invoice",
    );
    expect(draft.warrantyMonths.inferred, isTrue);
    expect(draft.serialNumber.value, isEmpty);
  });

  test("rejects impossible dates", () {
    expect(parseFlexibleDate("32/13/2026"), isNull);
    expect(parseFlexibleDate("18/12/2026"), DateTime(2026, 12, 18));
  });
}
