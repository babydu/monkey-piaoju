import 'dart:io';

import 'package:flutter/widgets.dart';

bool localImageExistsImpl(String path) => File(path).existsSync();

Widget buildLocalImageImpl(
  String path, {
  required BoxFit fit,
  Widget Function(BuildContext, Object, StackTrace?)? errorBuilder,
}) {
  return Image.file(
    File(path),
    fit: fit,
    errorBuilder: errorBuilder,
  );
}
