import 'dart:io';

import 'package:flutter/material.dart';

Widget buildLocalFileImage({
  required String path,
  required double width,
  required double height,
  required BoxFit fit,
  required Widget fallback,
}) {
  final file = File(path);
  if (!file.existsSync()) return fallback;
  return Image.file(file, width: width, height: height, fit: fit);
}
