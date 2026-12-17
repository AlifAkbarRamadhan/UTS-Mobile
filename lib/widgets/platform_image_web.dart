import 'package:flutter/material.dart';

/// Mengecek apakah [path] poster tidak kosong pada platform Web (blob/URL).
bool posterPathExists(String? path) {
  return path != null && path.isNotEmpty;
}

/// Menampilkan gambar dari URL/blob path pada platform Web.
Widget buildPlatformImage(
  String path, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
}) {
  return Image.network(
    path,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (context, error, stackTrace) {
      return SizedBox(
        width: width,
        height: height,
        child: const Center(
          child: Icon(Icons.broken_image_outlined, color: Colors.grey),
        ),
      );
    },
  );
}
