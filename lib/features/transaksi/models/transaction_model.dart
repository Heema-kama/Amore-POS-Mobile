import 'transaction_item_model.dart';

class TransactionModel {
  final int id;
  final String kode;
  final DateTime tanggal;
  final String tipePesanan;
  final String metodeBayar;
  final int total;
  final int uangDiterima;
  final int kembalian;
  final List<TransactionItemModel> items;

  // Nomor antrian harian (reset ke 1 tiap ganti hari). 0 = tidak ada (data lama).
  final int nomorAntrian;

  TransactionModel({
    required this.id,
    required this.kode,
    required this.tanggal,
    required this.tipePesanan,
    required this.metodeBayar,
    required this.total,
    required this.uangDiterima,
    required this.kembalian,
    required this.items,
    this.nomorAntrian = 0,
  });
}