import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firestore_helper.dart';
import '../models/pengeluaran_model.dart';

class PengeluaranRepository {
  Query<Map<String, dynamic>> _rentang(DateTime dari, DateTime sampai) {
    final awal = DateTime(dari.year, dari.month, dari.day);
    final akhir = DateTime(sampai.year, sampai.month, sampai.day, 23, 59, 59);
    return Fs.pengeluaran
        .where('tanggal', isGreaterThanOrEqualTo: Timestamp.fromDate(awal))
        .where('tanggal', isLessThanOrEqualTo: Timestamp.fromDate(akhir));
  }

  Future<void> tambah({
    required DateTime tanggal,
    required String kategori,
    required String keterangan,
    required int jumlah,
    required int userId, // tidak dipakai lagi, diganti uid Firebase
  }) async {
    final id = await Fs.idBerikut('expenses');
    await Fs.pengeluaran.doc('$id').set({
      'id': id,
      'tanggal': Timestamp.fromDate(tanggal),
      'kategori': kategori,
      'keterangan': keterangan,
      'jumlah': jumlah,
      'kasir_uid': Fs.uidKasir,
    });
  }

  Future<void> hapus(int id) async {
    await Fs.pengeluaran.doc('$id').delete();
  }

  Future<List<PengeluaranModel>> ambil(DateTime dari, DateTime sampai) async {
    final snap = await _rentang(dari, sampai).get();

    final hasil = snap.docs.map((d) {
      final data = Map<String, dynamic>.from(d.data());
      // PengeluaranModel.fromMap membaca tanggal berupa teks
      data['tanggal'] =
          (data['tanggal'] as Timestamp).toDate().toIso8601String();
      return PengeluaranModel.fromMap(data);
    }).toList();

    hasil.sort((a, b) {
      final c = b.tanggal.compareTo(a.tanggal);
      return c != 0 ? c : b.id.compareTo(a.id);
    });
    return hasil;
  }

  Future<int> total(DateTime dari, DateTime sampai) async {
    final snap = await _rentang(dari, sampai).get();
    return snap.docs.fold<int>(
      0,
      (s, d) => s + ((d.data()['jumlah'] as num?)?.toInt() ?? 0),
    );
  }
}