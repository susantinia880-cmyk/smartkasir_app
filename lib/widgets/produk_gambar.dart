import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ProdukGambar extends StatelessWidget {
  final String path;
  final double? height;
  final double? width;

  const ProdukGambar({
    super.key,
    required this.path,
    this.height,
    this.width,
  });

  // Tampilan cadangan jika gambar kosong / gagal dimuat
  Widget _placeholder() {
    return Container(
      height: height,
      width: width,
      color: Colors.grey.shade200,
      child: Icon(Icons.fastfood_outlined,
          size: 40, color: Colors.grey.shade500),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) return _placeholder();

    if (path.startsWith('http')) {
      // URL internet (jalan di web & mobile)
      return Image.network(path,
          height: height,
          width: width,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _placeholder());
    } else if (path.startsWith('assets/')) {
      // Gambar bawaan aplikasi (folder assets)
      return Image.asset(path,
          height: height,
          width: width,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _placeholder());
    } else if (!kIsWeb) {
      // File lokal dari galeri/kamera (hanya Android/iOS)
      return Image.file(File(path),
          height: height,
          width: width,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _placeholder());
    }
    // File lokal tidak bisa dibaca di Chrome
    return _placeholder();
  }
}