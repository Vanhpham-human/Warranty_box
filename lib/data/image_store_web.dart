import "dart:convert";
import "dart:typed_data";

class ImageStore {
  static Future<String> saveBytes(Uint8List bytes, {String ext = "png"}) async {
    return "data:image/$ext;base64,${base64Encode(bytes)}";
  }

  static Future<Uint8List> readBytes(String path) async {
    if (path.startsWith("data:")) {
      return Uint8List.fromList(base64Decode(path.split(",").last));
    }
    throw UnsupportedError("Unsupported web image path: $path");
  }
}
