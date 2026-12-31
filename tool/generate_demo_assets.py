#!/usr/bin/env python3
"""Generate consistent demo invoices, warranty cards, and product thumbnails."""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
DEMO = ROOT / "assets" / "demo"
DOCS = ROOT / "assets" / "docs"
FONT_REG = ROOT / "assets" / "fonts" / "BeVietnamPro-Regular.ttf"
FONT_MED = ROOT / "assets" / "fonts" / "BeVietnamPro-Medium.ttf"
FONT_BOLD = ROOT / "assets" / "fonts" / "BeVietnamPro-Bold.ttf"
FONT_XB = ROOT / "assets" / "fonts" / "BeVietnamPro-ExtraBold.ttf"


def font(path: Path, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(path), size)


def rounded_rect(draw, box, radius, fill, outline=None, width=1):
    draw.rounded_rectangle(box, radius=radius, fill=fill, outline=outline, width=width)


def product_card(path: Path, title: str, subtitle: str, color: tuple[int, int, int]):
    img = Image.new("RGB", (800, 800), color)
    draw = ImageDraw.Draw(img)
    overlay = tuple(max(0, c - 28) for c in color)
    draw.ellipse((420, -80, 920, 420), fill=overlay)
    draw.ellipse((-160, 480, 280, 920), fill=overlay)
    draw.text((56, 520), title, font=font(FONT_XB, 54), fill=(255, 255, 255))
    draw.text((56, 600), subtitle, font=font(FONT_MED, 28), fill=(235, 245, 240))
    img.save(path, "PNG")


def invoice(
    path: Path,
    store: str,
    store_addr: str,
    invoice_no: str,
    product: str,
    serial: str,
    purchase: str,
    warranty: str,
    price: str,
    extra_lines: list[str] | None = None,
):
    w, h = 900, 1280
    img = Image.new("RGB", (w, h), (248, 246, 240))
    draw = ImageDraw.Draw(img)
    draw.rectangle((0, 0, w, 168), fill=(15, 110, 86))
    draw.text((48, 36), store.upper(), font=font(FONT_XB, 40), fill=(255, 255, 255))
    draw.text((48, 96), store_addr, font=font(FONT_REG, 22), fill=(214, 236, 228))
    draw.text((48, 200), "HOA DON BAN HANG", font=font(FONT_XB, 36), fill=(26, 31, 22))
    draw.text((48, 252), f"So HD: {invoice_no}", font=font(FONT_MED, 24), fill=(55, 65, 55))
    draw.text((48, 292), f"Ngay mua: {purchase}", font=font(FONT_MED, 24), fill=(55, 65, 55))

    y = 360
    draw.line((48, y, w - 48, y), fill=(15, 110, 86), width=3)
    rows = [
        ("San pham", product),
        ("So serial", serial),
        ("Ngay mua", purchase),
        ("Thoi han bao hanh", warranty),
        ("Cua hang", store),
        ("Thanh tien", price),
    ]
    y = 392
    for label, value in rows:
        draw.text((48, y), label.upper(), font=font(FONT_MED, 18), fill=(107, 114, 128))
        draw.text((48, y + 28), value, font=font(FONT_BOLD, 30), fill=(26, 31, 22))
        y += 92

    if extra_lines:
        for line in extra_lines:
            draw.text((48, y), line, font=font(FONT_REG, 22), fill=(55, 65, 55))
            y += 34

    draw.rectangle((48, h - 160, w - 48, h - 48), outline=(15, 110, 86), width=2)
    draw.text((68, h - 140), "Cam on quy khach. Vui long giu hoa don de bao hanh.", font=font(FONT_REG, 20), fill=(15, 110, 86))
    draw.text((68, h - 100), "WarrantyBox demo document — OCR readable", font=font(FONT_REG, 18), fill=(107, 114, 128))
    img.save(path, "PNG")


def warranty_card(path: Path, product: str, serial: str, months: str, seller: str, start: str):
    w, h = 900, 620
    img = Image.new("RGB", (w, h), (255, 255, 255))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle((24, 24, w - 24, h - 24), radius=28, outline=(15, 110, 86), width=6)
    draw.rectangle((24, 24, w - 24, 140), fill=(15, 110, 86))
    draw.text((56, 52), "PHIEU BAO HANH DIEN TU", font=font(FONT_XB, 34), fill=(255, 255, 255))
    lines = [
        f"San pham: {product}",
        f"So serial: {serial}",
        f"Thoi han bao hanh: {months}",
        f"Ngay mua: {start}",
        f"Cua hang: {seller}",
        "Nguon: Phieu bao hanh chinh hang",
    ]
    y = 180
    for line in lines:
        draw.text((64, y), line, font=font(FONT_BOLD, 28), fill=(26, 31, 22))
        y += 58
    img.save(path, "PNG")


def serial_sticker(path: Path, product: str, serial: str):
    w, h = 900, 420
    img = Image.new("RGB", (w, h), (255, 255, 255))
    draw = ImageDraw.Draw(img)
    draw.rectangle((20, 20, w - 20, h - 20), outline=(26, 31, 22), width=4)
    draw.text((48, 48), "TEM SERIAL THIET BI", font=font(FONT_XB, 32), fill=(26, 31, 22))
    draw.text((48, 120), product, font=font(FONT_BOLD, 30), fill=(15, 110, 86))
    draw.text((48, 190), f"SERIAL: {serial}", font=font(FONT_XB, 40), fill=(26, 31, 22))
    # faux barcode
    x = 48
    for i, bit in enumerate(serial.replace(" ", "") * 3):
        bar_w = 4 if ord(bit) % 2 == 0 else 8
        draw.rectangle((x, 280, x + bar_w, 370), fill=(26, 31, 22))
        x += bar_w + 4
        if x > w - 60:
            break
    img.save(path, "PNG")


def main():
    DEMO.mkdir(parents=True, exist_ok=True)
    DOCS.mkdir(parents=True, exist_ok=True)

    product_card(DEMO / "iphone15.png", "iPhone 15 Pro", "Điện thoại · FPT Shop", (15, 110, 86))
    product_card(DEMO / "macbook.png", "MacBook Air M3", "Laptop · CellphoneS", (30, 64, 92))
    product_card(DEMO / "sony.png", "Sony WH-1000XM5", "Âm thanh · Nguyễn Kim", (92, 48, 36))
    product_card(DEMO / "samsung_tv.png", "Samsung QLED 55\"", "Tivi · Điện Máy Xanh", (28, 78, 128))
    product_card(DEMO / "ipadair.png", "iPad Air M2", "Máy tính bảng · FPT Shop", (72, 86, 54))
    product_card(DEMO / "dellxps.png", "Dell XPS 14", "Laptop · Phong Vũ", (54, 48, 84))

    invoice(
        DOCS / "invoice_scan_demo.png",
        "FPT Shop",
        "128 Nguyen Hue, Quan 1, TP.HCM",
        "HD-2026-88421",
        "Tai nghe Sony WH-1000XM6",
        "SN-XM6-908812",
        "18/12/2026",
        "12 thang",
        "8.490.000 VND",
        extra_lines=["Bao hanh chinh hang 12 thang ke tu ngay mua."],
    )
    invoice(
        DOCS / "invoice_missing_serial.png",
        "CellphoneS",
        "45 Le Loi, Quan 1, TP.HCM",
        "HD-2026-11002",
        "Loa Bluetooth JBL Charge 5",
        "KHONG CO",
        "02/11/2026",
        "12 thang",
        "2.790.000 VND",
    )
    warranty_card(
        DOCS / "warranty_card_demo.png",
        "Robot hut bui Xiaomi X20+",
        "XM-X20-441902",
        "24 thang",
        "Dien May Xanh",
        "09/09/2026",
    )
    serial_sticker(DOCS / "serial_sticker_demo.png", "Sony WH-1000XM6", "SN-XM6-908812")

    sharp = Image.open(DOCS / "invoice_scan_demo.png")
    blurry = sharp.filter(ImageFilter.GaussianBlur(radius=8))
    blurry.save(DOCS / "invoice_blurry.png", "PNG")

    invoice(
        DOCS / "invoice_iphone.png",
        "FPT Shop",
        "128 Nguyen Hue, Quan 1, TP.HCM",
        "HD-2026-03112",
        "iPhone 15 Pro 256GB",
        "F2LXK9QWER15",
        "12/03/2026",
        "12 thang",
        "28.990.000 VND",
    )
    invoice(
        DOCS / "invoice_macbook.png",
        "CellphoneS",
        "45 Le Loi, Quan 1, TP.HCM",
        "HD-2026-01208",
        "MacBook Air M3 13 inch",
        "C02MACM3AIR9",
        "20/01/2026",
        "12 thang",
        "27.490.000 VND",
    )
    print("Generated demo assets")


if __name__ == "__main__":
    main()
