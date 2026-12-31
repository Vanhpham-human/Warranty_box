import "dart:convert";

import "package:flutter/foundation.dart";
import "package:material_ui/material_ui.dart";

import "file_image_stub.dart" if (dart.library.io) "file_image_io.dart";

class StoredImage extends StatelessWidget {
  const StoredImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String path;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final image = _buildImage();
    if (borderRadius == null) return image;
    return ClipRRect(borderRadius: borderRadius!, child: image);
  }

  Widget _buildImage() {
    if (path.isEmpty) {
      return const ColoredBox(
        color: Color(0xFFE4DDD0),
        child: Center(child: Icon(Icons.image_not_supported_outlined)),
      );
    }
    if (path.startsWith("asset:")) {
      return Image.asset(path.substring(6), fit: fit);
    }
    if (path.startsWith("data:")) {
      final bytes = base64Decode(path.split(",").last);
      return Image.memory(Uint8List.fromList(bytes), fit: fit);
    }
    if (kIsWeb) {
      return Image.network(path, fit: fit);
    }
    return fileImage(path, fit);
  }
}
