import "dart:io";
import "dart:typed_data";

import "package:path/path.dart" as p;
import "package:path_provider/path_provider.dart";
import "package:uuid/uuid.dart";

class ImageStore {
  static Future<String> saveBytes(Uint8List bytes, {String ext = "png"}) async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(dir.path, "warranty_box_images"));
    if (!folder.existsSync()) {
      folder.createSync(recursive: true);
    }
    final file = File(p.join(folder.path, "${const Uuid().v4()}.$ext"));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  static Future<Uint8List> readBytes(String path) async {
    if (path.startsWith("asset:")) {
      throw UnsupportedError("Asset paths are loaded via rootBundle in UI.");
    }
    return File(path).readAsBytes();
  }
}
