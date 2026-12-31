import "dart:async";
import "dart:convert";
import "dart:js_interop";
import "dart:js_interop_unsafe";
import "dart:typed_data";

class OcrEngineResult {
  const OcrEngineResult({
    required this.text,
    this.networkError = false,
    this.failed = false,
    this.message = "",
  });

  final String text;
  final bool networkError;
  final bool failed;
  final String message;
}

@JS("Tesseract")
external JSObject? get _tesseract;

Future<OcrEngineResult> recognizeText({
  required Uint8List bytes,
  String? filePath,
}) async {
  try {
    await _waitForTesseract();
  } catch (_) {
    return const OcrEngineResult(
      text: "",
      networkError: true,
      failed: true,
      message: "Không tải được bộ OCR. Kiểm tra kết nối mạng rồi thử lại.",
    );
  }

  try {
    final dataUrl = "data:image/png;base64,${base64Encode(bytes)}";
    final tesseract = _tesseract;
    if (tesseract == null) {
      return const OcrEngineResult(
        text: "",
        networkError: true,
        failed: true,
        message: "Không tải được bộ OCR. Kiểm tra kết nối mạng rồi thử lại.",
      );
    }
    final promise = tesseract.callMethod(
      "recognize".toJS,
      dataUrl.toJS,
      "vie+eng".toJS,
    ) as JSPromise;
    final result = await promise.toDart as JSObject;
    final data = result.getProperty("data".toJS) as JSObject;
    final text = (data.getProperty("text".toJS) as JSString).toDart.trim();
    if (text.isEmpty) {
      return const OcrEngineResult(
        text: "",
        failed: true,
        message: "Không nhận diện được chữ trên ảnh.",
      );
    }
    return OcrEngineResult(text: text);
  } catch (error) {
    return OcrEngineResult(
      text: "",
      failed: true,
      message: "OCR thất bại: $error",
    );
  }
}

Future<void> _waitForTesseract() async {
  final started = DateTime.now();
  while (_tesseract == null) {
    if (DateTime.now().difference(started) > const Duration(seconds: 12)) {
      throw TimeoutException("Tesseract missing");
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
}
