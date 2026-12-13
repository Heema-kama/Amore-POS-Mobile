import '../../transaksi/models/transaction_model.dart';

class RingkasanLaporan {
  final int jumlahTransaksi;
  final int totalPorsi;
  final int pendapatanKotor; // total penjualan
  final int totalModal; // modal bahan (HPP x porsi terjual)
  final int pengeluaran; // belanja yang dicatat

  RingkasanLaporan({
    required this.jumlahTransaksi,
    required this.totalPorsi,
    required this.pendapatanKotor,
    required this.totalModal,
    required this.pengeluaran,
  });

  // Penjualan dikurangi modal bahan
  int get perkiraanUntung => pendapatanKotor - totalModal;

  // Penjualan dikurangi pengeluaran yang dicatat
  int get sisaUang => pendapatanKotor - pengeluaran;

  // Untung dalam persen dari penjualan (null jika belum ada penjualan)
  int? get persenUntung => pendapatanKotor == 0
      ? null
      : (perkiraanUntung * 100 / pendapatanKotor).round();

  // Ada penjualan tetapi modal menu belum diisi
  bool get modalBelumDiisi => pendapatanKotor > 0 && totalModal == 0;

  factory RingkasanLaporan.dari(List<TransactionModel> data,
      {int pengeluaran = 0}) {
    var porsi = 0;
    var kotor = 0;
    var modal = 0;

    for (final t in data) {
      kotor += t.total;
      for (final i in t.items) {
        porsi += i.qty;
        modal += i.hargaModal * i.qty;
      }
    }

    return RingkasanLaporan(
      jumlahTransaksi: data.length,
      totalPorsi: porsi,
      pendapatanKotor: kotor,
      totalModal: modal,
      pengeluaran: pengeluaran,
    );
  }
}