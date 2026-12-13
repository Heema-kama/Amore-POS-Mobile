import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firestore_helper.dart';
import '../../transaksi/models/transaction_item_model.dart';
import '../../transaksi/models/transaction_model.dart';

class LaporanRepository {
  // Mengambil transaksi beserta item-nya pada rentang tanggal (inklusif)
  Future<List<TransactionModel>> ambil(DateTime dari, DateTime sampai) async {
    final awal = DateTime(dari.year, dari.month, dari.day);
    final akhir = DateTime(sampai.year, sampai.month, sampai.day, 23, 59, 59);

    final snap = await Fs.transaksi
        .where('tanggal', isGreaterThanOrEqualTo: Timestamp.fromDate(awal))
        .where('tanggal', isLessThanOrEqualTo: Timestamp.fromDate(akhir))
        .get();

    final hasil = snap.docs.map((d) => _dariMap(d.data())).toList();
    hasil.sort((a, b) => a.tanggal.compareTo(b.tanggal));
    return hasil;
  }

  TransactionModel _dariMap(Map<String, dynamic> h) {
    final daftar = (h['items'] as List<dynamic>?) ?? [];
    final items = daftar.map((e) {
      final r = Map<String, dynamic>.from(e as Map);
      return TransactionItemModel(
        namaMenu: r['nama_menu'] as String,
        hargaSatuan: r['harga_satuan'] as int,
        hargaModal: (r['harga_modal'] as int?) ?? 0,
        qty: r['qty'] as int,
        subtotal: r['subtotal'] as int,
      );
    }).toList();

    return TransactionModel(
      id: h['id'] as int,
      kode: h['kode'] as String,
      tanggal: (h['tanggal'] as Timestamp).toDate(),
      tipePesanan: (h['tipe_pesanan'] as String?) ?? '',
      metodeBayar: (h['metode_bayar'] as String?) ?? '',
      total: h['total'] as int,
      uangDiterima: h['uang_diterima'] as int,
      kembalian: h['kembalian'] as int,
      nomorAntrian: (h['nomor_antrian'] as int?) ?? 0,
      items: items,
    );
  }
}