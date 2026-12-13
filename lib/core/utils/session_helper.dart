import 'dart:io';
import 'package:path_provider/path_provider.dart';

// Menyimpan "siapa yang sedang login" di sebuah file kecil
class SessionHelper {
  static Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/session.txt');
  }

  static Future<void> simpan(int userId) async {
    final f = await _file();
    await f.writeAsString('$userId');
  }

  // Mengembalikan nomor akun yang tersimpan, atau null jika belum ada
  static Future<int?> baca() async {
    try {
      final f = await _file();
      if (!await f.exists()) return null;
      return int.tryParse((await f.readAsString()).trim());
    } catch (_) {
      return null;
    }
  }

  static Future<void> hapus() async {
    try {
      final f = await _file();
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}