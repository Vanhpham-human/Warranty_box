import "dart:typed_data";

import "package:image/image.dart" as img;

class ImageQuality {
  /// Laplacian-like variance. Low values usually mean a blurry photo.
  static double blurScore(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return 0;
    final gray = img.grayscale(img.copyResize(decoded, width: 240));
    var sum = 0.0;
    var sumSq = 0.0;
    var count = 0;
    for (var y = 1; y < gray.height - 1; y++) {
      for (var x = 1; x < gray.width - 1; x++) {
        final c = gray.getPixel(x, y).luminance.toDouble();
        final lap = (gray.getPixel(x, y - 1).luminance +
                gray.getPixel(x, y + 1).luminance +
                gray.getPixel(x - 1, y).luminance +
                gray.getPixel(x + 1, y).luminance -
                4 * c)
            .toDouble();
        sum += lap;
        sumSq += lap * lap;
        count++;
      }
    }
    if (count == 0) return 0;
    final mean = sum / count;
    return (sumSq / count) - (mean * mean);
  }

  static bool isBlurry(Uint8List bytes) => blurScore(bytes) < 18;

  static Uint8List autoCropDocument(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return bytes;
    var minX = decoded.width;
    var minY = decoded.height;
    var maxX = 0;
    var maxY = 0;
    for (var y = 0; y < decoded.height; y++) {
      for (var x = 0; x < decoded.width; x++) {
        final p = decoded.getPixel(x, y);
        final luma = p.luminance;
        if (luma < 245) {
          if (x < minX) minX = x;
          if (y < minY) minY = y;
          if (x > maxX) maxX = x;
          if (y > maxY) maxY = y;
        }
      }
    }
    if (maxX <= minX || maxY <= minY) return bytes;
    final pad = 12;
    minX = (minX - pad).clamp(0, decoded.width - 1);
    minY = (minY - pad).clamp(0, decoded.height - 1);
    maxX = (maxX + pad).clamp(0, decoded.width - 1);
    maxY = (maxY + pad).clamp(0, decoded.height - 1);
    final cropped = img.copyCrop(
      decoded,
      x: minX,
      y: minY,
      width: maxX - minX + 1,
      height: maxY - minY + 1,
    );
    return Uint8List.fromList(img.encodePng(cropped));
  }
}
