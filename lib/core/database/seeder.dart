import 'package:flutter/foundation.dart';
import '../firebase/firestore_helper.dart';

class Seeder {
  static const _folder = 'assets/images/menu/';

  static Future<void> run() async {
    try {
      // Jika sudah ada data, jangan isi lagi
      final cek = await Fs.kategori.limit(1).get();
      if (cek.docs.isNotEmpty) return;

      final batch = Fs.db.batch();

      // 1. Kategori (id 1 sampai 4)
      final kategori = ['Mie Ayam', 'Bakso', 'Minuman', 'Topping & Tambahan'];
      for (var i = 0; i < kategori.length; i++) {
        final id = i + 1;
        batch.set(Fs.kategori.doc('$id'), {'id': id, 'nama': kategori[i]});
      }

      // 2. Menu: kategori, nama, harga jual, stok awal, stok maks, nama file foto
      // PENTING: harga di bawah hanya PERKIRAAN, ganti dengan harga asli.
      final menu = <List<Object?>>[
        [1, 'Mie Ayam Biasa', 8000, 30, 50, 'mie_ayam_biasa.jpg'],
        [1, 'Mie Ayam Bakso', 11000, 30, 50, 'mie_ayam_bakso.jpg'],
        [1, 'Mie Ayam Bakso Jumbo', 15000, 30, 50, 'mie_ayam_bakso_jumbo.jpg'],
        [1, 'Mie Ayam Bakso Ceker', 15000, 30, 50, 'mie_ayam_bakso_ceker.jpg'],
        [2, 'Bakso Biasa', 10000, 30, 50, 'bakso_biasa.jpg'],
        [2, 'Bakso Spesial', 15000, 30, 50, 'bakso_spesial.jpg'],
        [3, 'Es Teh', 3000, 50, 80, 'es_teh.jpg'],
        [3, 'Teh Hangat', 3000, 50, 80, 'teh_hangat.jpg'],
        [3, 'Es Jeruk', 5000, 50, 80, 'es_jeruk.jpg'],
        [3, 'Jeruk Hangat', 5000, 50, 80, 'jeruk_hangat.jpg'],
        [3, 'Kopi', 4000, 50, 80, 'kopi.jpg'],
        [4, 'Kacang', 2000, 50, 80, 'kacang.jpg'],
        [4, 'Kerupuk', 1000, 50, 80, 'kerupuk.jpg'],
        [4, 'Lontong', 3000, 50, 80, 'lontong.jpg'],
      ];

      for (var i = 0; i < menu.length; i++) {
        final m = menu[i];
        final id = i + 1;
        final namaFoto = m[5] as String?;
        batch.set(Fs.menus.doc('$id'), {
          'id': id,
          'category_id': m[0],
          'nama': m[1],
          'harga_jual': m[2],
          'harga_modal': 0,
          'stok_porsi': m[3],
          'stok_maks': m[4],
          'batas_minimum': 15,
          'is_active': 1,
          'foto': namaFoto == null ? null : '$_folder$namaFoto',
        });
      }

      // 3. Penghitung id menu supaya menu baru lanjut dari nomor 15
      batch.set(Fs.counter('menus'), {'last': menu.length});

      await batch.commit();
    } catch (e) {
      debugPrint('Seeder dilewati: $e');
    }
  }
}