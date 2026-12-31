# WarrantyBox

Ví bảo hành điện tử theo hướng **camera-first**. Người dùng chụp hóa đơn, phiếu bảo hành hoặc tem serial; OCR điền sẵn hồ sơ; người dùng xác nhận rồi lưu, theo dõi hạn và xuất yêu cầu bảo hành.

Đây là bài tập Flutter cá nhân. Ứng dụng chạy cục bộ, không cần backend.

## Yêu cầu

- Flutter 3.50+ / Dart 3.14+
- Android Studio + emulator, hoặc Xcode + iOS Simulator, hoặc Chrome để chạy bản web demo
- Với máy thật: cấp quyền Camera, Ảnh và Thông báo

## Chạy ứng dụng

```bash
cd Warranty_box
flutter pub get
flutter devices
flutter run
```

Chạy trên Chrome (demo nhanh):

```bash
flutter run -d chrome
```

Chạy trên Android emulator:

```bash
flutter run -d android
```

Chạy trên iOS Simulator (cần Xcode đầy đủ):

```bash
cd ios && pod install && cd ..
flutter run -d ios
```

## Luồng demo chính

1. Mở app, xem Dashboard với dữ liệu mẫu.
2. Bấm nút **Quét** màu cam ở giữa thanh điều hướng.
3. Chọn **Hóa đơn rõ** (hoặc chụp/chọn ảnh).
4. Bấm **Nhận diện**.
5. Duyệt các trường OCR, xác nhận thời hạn nếu bị suy đoán.
6. **Xác nhận và lưu hồ sơ**.
7. Mở chi tiết để xem ngày hết hạn, chứng từ gốc, cửa hàng, ghi chú.

Các mẫu khác trên màn hình quét:

- **Ảnh mờ**: kiểm tra xử lý ảnh không đọc được.
- **Thiếu serial**: chỉ yêu cầu bổ sung trường cần thiết.
- **Phiếu BH** / **Tem serial**: loại chứng từ khác.

## Chức năng đã làm

- 6 màn hình: Dashboard, Camera quét, Xác nhận OCR, Danh sách thiết bị, Chi tiết bảo hành, Yêu cầu bảo hành.
- Riverpod quản lý trạng thái.
- SQLite (`sqflite`) trên Android/iOS. Bản web dùng local storage cùng schema để demo khi chưa có emulator.
- OCR: Google ML Kit trên Android/iOS; Tesseract.js trên web.
- Lưu ảnh chứng từ gốc và mở lại để đối chiếu.
- Tìm theo tên, lọc phân loại và trạng thái bảo hành.
- Nhắc hạn: banner trên Dashboard, nút chuông gửi nhắc thử, lịch thông báo local 7 ngày trước hạn.
- Không tự gửi yêu cầu bảo hành đến cửa hàng; người dùng phải xác nhận rồi xuất hồ sơ.
- Xử lý ảnh mờ, thiếu thông tin, ngày không hợp lệ, quyền Camera bị từ chối, OCR thất bại, không có dữ liệu, lỗi mạng khi tải OCR.

## Cấu trúc dữ liệu

- `Product(id, name, category, purchaseDate, warrantyMonths, warrantyEndDate, serialNumber, seller, imagePath)`
- `Document(id, productId, type, filePath)`
- `Claim(id, productId, issue, status, createdAt)`

## Kiểm thử

```bash
flutter test
flutter analyze
```

## Ảnh màn hình và video

- `docs/screenshots/01-dashboard.png` — Dashboard + nhắc hạn
- `docs/screenshots/02-scan.png` — Camera quét
- `docs/screenshots/03-ocr-confirm.png` — Xác nhận OCR
- `docs/screenshots/04-devices.png` — Danh sách, tìm kiếm, lọc
- `docs/screenshots/05-detail.png` — Chi tiết bảo hành
- `docs/screenshots/06-claim.png` — Yêu cầu bảo hành
- Video demo ngắn: `docs/demo.mp4`

Máy hiện tại chưa có Android SDK / Xcode đầy đủ, nên bản demo được chạy bằng Chrome. Khi có emulator hoặc máy thật:

```bash
flutter run
```

## Ghi chú kỹ thuật

- Thời hạn AI/OCR suy đoán không được coi là chính thức; người dùng phải xác nhận.
- Ngày hết hạn = ngày mua + số tháng bảo hành.
- Dữ liệu mẫu dùng mốc năm 2026 để trạng thái Đang bảo hành / Sắp hết hạn / Hết hạn hiển thị nhất quán.
