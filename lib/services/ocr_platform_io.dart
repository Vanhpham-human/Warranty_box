import "dart:io";
import "dart:typed_data";

import "package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart";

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

Future<OcrEngineResult> recognizeText({
  required Uint8List bytes,
  String? filePath,
}) async {
  if (!(Platform.isAndroid || Platform.isIOS)) {
    return const OcrEngineResult(
      text: "",
      failed: true,
      message: "OCR trên thiết bị dùng Google ML Kit (Android/iOS).",
    );
  }

  final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    final input = filePath != null && File(filePath).existsSync()
        ? InputImage.fromFilePath(filePath)
        : InputImage.fromFilePath(await _writeTemp(bytes));
    final result = await recognizer.processImage(input);
    final text = result.text.trim();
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
  } finally {
    await recognizer.close();
  }
}

Future<String> _writeTemp(Uint8List bytes) async {
  final file = File(
    "${Directory.systemTemp.path}/wb_ocr_${DateTime.now().millisecondsSinceEpoch}.png",
  );
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}
