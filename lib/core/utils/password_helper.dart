import 'dart:convert';
import 'package:crypto/crypto.dart';

class PasswordHelper {
  // Kode pemulihan awal. GANTI sebelum aplikasi diserahkan ke pemilik,
  // lalu beri tahu pemilik dan minta ia menyimpannya baik-baik.
  static const kodePemulihanAwal = 'AMORE2026';

  // Mengubah password jadi kode acak yang tidak bisa dibalik
  static String hash(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  // Kode pemulihan tidak membedakan huruf besar/kecil dan spasi di ujung
  static String hashKode(String kode) {
    return hash(kode.trim().toUpperCase());
  }
}