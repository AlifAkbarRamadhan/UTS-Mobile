import 'dart:io';

import 'package:flutter/widgets.dart';

/// Mengecek apakah [path] poster valid dan file-nya ada di perangkat.
bool posterPathExists(String? path) {
  return path != null && path.isNotEmpty && File(path).existsSync();
}

/// Menampilkan gambar dari file lokal pada platform mobile/desktop.
Widget buildPlatformImage(
  String path, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
}) {
  return Image.file(
    File(path),
    width: width,
    height: height,
    fit: fit,
  );
}
