import 'package:flutter/widgets.dart';

bool localImageExistsImpl(String path) => false;

Widget buildLocalImageImpl(
  String path, {
  required BoxFit fit,
  Widget Function(BuildContext, Object, StackTrace?)? errorBuilder,
}) {
  return const SizedBox.shrink();
}
