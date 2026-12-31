import "package:material_ui/material_ui.dart";

Widget fileImage(String path, BoxFit fit) {
  return Image.network(path, fit: fit);
}
