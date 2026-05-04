import 'package:flutter/widgets.dart';

import 'local_image_stub.dart' if (dart.library.io) 'local_image_io.dart';

bool localImageExists(String path) => localImageExistsImpl(path);

Widget buildLocalImage(
  String path, {
  required BoxFit fit,
  Widget Function(BuildContext, Object, StackTrace?)? errorBuilder,
}) {
  return buildLocalImageImpl(
    path,
    fit: fit,
    errorBuilder: errorBuilder,
  );
}
