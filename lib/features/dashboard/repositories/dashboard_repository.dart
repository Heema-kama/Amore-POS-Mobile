import '../../laporan/repositories/laporan_repository.dart';
import '../../pengeluaran/repositories/pengeluaran_repository.dart';
import '../../transaksi/models/transaction_model.dart';
import '../models/dashboard_data.dart';

class DashboardRepository {
  bool _samaHari(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<DashboardData> ambil() async {
    final n = DateTime.now();
    final hariIni = DateTime(n.year, n.month, n.day);
    final kemarin = hariIni.subtract(const Duration(days: 1));
    final enamHariLalu = hariIni.subtract(const Duration(days: 6));

    // Satu kali ambil untuk 7 hari terakhir
    final semua = await LaporanRepository().ambil(enamHariLalu, hariIni);

    List<TransactionModel> pada(DateTime d) =>
        semua.where((trx) => _samaHari(trx.tanggal, d)).toList();

    int jumlahTotal(List<TransactionModel> daftar) =>
        daftar.fold(0, (s, trx) => s + trx.total);

    // Porsi per hari untuk 7 hari terakhir
    final tujuhHari = <HariPenjualan>[];
    for (var i = 6; i >= 0; i--) {
      final d = hariIni.subtract(Duration(days: i));
      var porsi = 0;
      for (final trx in pada(d)) {
        for (final it in trx.items) {
          porsi += it.qty;
        }
      }
      tujuhHari.add(HariPenjualan(tanggal: d, porsi: porsi));
    }

    // Modal dan menu terlaris hari ini
    final trxHariIni = pada(hariIni);
    var modal = 0;
    final porsiPerMenu = <String, int>{};
    final omzetPerMenu = <String, int>{};
    for (final trx in trxHariIni) {
      for (final it in trx.items) {
        modal += it.hargaModal * it.qty;
        porsiPerMenu[it.namaMenu] = (porsiPerMenu[it.namaMenu] ?? 0) + it.qty;
        omzetPerMenu[it.namaMenu] =
            (omzetPerMenu[it.namaMenu] ?? 0) + it.subtotal;
      }
    }

    final terlaris = porsiPerMenu.entries
        .map((e) => MenuTerlaris(
              nama: e.key,
              porsi: e.value,
              omzet: omzetPerMenu[e.key] ?? 0,
            ))
        .toList();
    terlaris.sort((a, b) => b.porsi.compareTo(a.porsi));

    return DashboardData(
      omzetHariIni: jumlahTotal(trxHariIni),
      omzetKemarin: jumlahTotal(pada(kemarin)),
      modalHariIni: modal,
      pengeluaranHariIni: await PengeluaranRepository().total(hariIni, hariIni),
      porsiHariIni: tujuhHari.last.porsi,
      tujuhHari: tujuhHari,
      terlaris: terlaris.take(5).toList(),
    );
  }
}