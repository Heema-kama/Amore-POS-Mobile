import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class FotoHelper {
  static final _picker = ImagePicker();

  // Mengembalikan lokasi file hasil salinan, atau null jika dibatalkan
  static Future<String?> ambilFoto(ImageSource sumber) async {
    final hasil = await _picker.pickImage(
      source: sumber,
      maxWidth: 800,      // perkecil agar hemat memori
      imageQuality: 80,   // kompres
    );
    if (hasil == null) return null;

    // Salin ke folder khusus aplikasi supaya tidak hilang
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(dir.path, 'menu_photos'));
    if (!await folder.exists()) await folder.create(recursive: true);

    final nama =
        'menu_${DateTime.now().millisecondsSinceEpoch}${p.extension(hasil.path)}';
    final tujuan = p.join(folder.path, nama);
    await File(hasil.path).copy(tujuan);

    return tujuan;
  }
}