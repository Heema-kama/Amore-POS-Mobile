import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firestore_helper.dart';

class StokRepository {
  // selisih positif = tambah, negatif = kurangi.
  // Perubahan stok dan riwayatnya ditulis dalam satu transaction.
  Future<void> ubahStok({
    required int menuId,
    required int userId, // tidak dipakai lagi, diganti uid Firebase
    required int selisih,
  }) async {
    if (selisih == 0) return;

    final refMenu = Fs.menus.doc('$menuId');
    final refLog = Fs.stokLog.doc(); // id otomatis

    await Fs.db.runTransaction((tx) async {
      final snap = await tx.get(refMenu);
      final data = snap.data();
      if (data == null) throw Exception('Menu tidak ditemukan');

      final sebelum = data['stok_porsi'] as int;
      final maks = data['stok_maks'] as int;
      final sesudah = sebelum + selisih;

      if (sesudah < 0) {
        throw Exception('Stok tidak boleh kurang dari 0 (sisa $sebelum porsi)');
      }

      tx.update(refMenu, {
        'stok_porsi': sesudah,
        'stok_maks': sesudah > maks ? sesudah : maks,
      });

      tx.set(refLog, {
        'menu_id': menuId,
        'kasir_uid': Fs.uidKasir,
        'jumlah_tambah': selisih,
        'stok_sebelum': sebelum,
        'stok_sesudah': sesudah,
        'created_at': FieldValue.serverTimestamp(),
      });
    });
  }
}