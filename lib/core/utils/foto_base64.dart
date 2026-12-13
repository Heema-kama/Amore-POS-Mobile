// lib/core/utils/foto_base64.dart
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

/// Batas ukuran foto setelah dikecilkan (100 KB).
const int batasFotoBytes = 100 * 1024;

/// Ambil foto dari galeri/kamera, kecilkan, lalu kembalikan sebagai teks
/// base64 berbentuk "data:image/jpeg;base64,....".
/// - Mengembalikan null kalau pengguna batal memilih.
/// - Melempar Exception kalau foto masih lebih besar dari batas.
Future<String?> ambilFotoBase64(ImageSource sumber) async {
  final x = await ImagePicker().pickImage(
    source: sumber,
    maxWidth: 400,
    maxHeight: 400,
    imageQuality: 60,
  );
  if (x == null) return null;

  final bytes = await File(x.path).readAsBytes();
  if (bytes.length > batasFotoBytes) {
    final kb = (bytes.length / 1024).round();
    throw Exception(
        'Ukuran foto $kb KB, maksimal ${batasFotoBytes ~/ 1024} KB. Pilih foto lain.');
  }

  // Tentukan jenis gambar dari 4 byte pertama (PNG diawali 89 50 4E 47)
  final png = bytes.length > 4 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47;
  final mime = png ? 'image/png' : 'image/jpeg';

  return 'data:$mime;base64,${base64Encode(bytes)}';
}