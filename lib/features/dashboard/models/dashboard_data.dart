class HariPenjualan {
  final DateTime tanggal;
  final int porsi;
  HariPenjualan({required this.tanggal, required this.porsi});
}

class MenuTerlaris {
  final String nama;
  final int porsi;
  final int omzet;
  MenuTerlaris({required this.nama, required this.porsi, required this.omzet});
}

class DashboardData {
  final int omzetHariIni;
  final int omzetKemarin;
  final int modalHariIni; // modal bahan dari porsi yang terjual hari ini
  final int pengeluaranHariIni;
  final int porsiHariIni;
  final List<HariPenjualan> tujuhHari; // urut dari 6 hari lalu sampai hari ini
  final List<MenuTerlaris> terlaris;

  DashboardData({
    required this.omzetHariIni,
    required this.omzetKemarin,
    required this.modalHariIni,
    required this.pengeluaranHariIni,
    required this.porsiHariIni,
    required this.tujuhHari,
    required this.terlaris,
  });

  factory DashboardData.kosong() => DashboardData(
        omzetHariIni: 0,
        omzetKemarin: 0,
        modalHariIni: 0,
        pengeluaranHariIni: 0,
        porsiHariIni: 0,
        tujuhHari: [],
        terlaris: [],
      );

  // Penjualan dikurangi modal bahan
  int get perkiraanUntungHariIni => omzetHariIni - modalHariIni;

  // Penjualan dikurangi pengeluaran yang dicatat
  int get sisaUangHariIni => omzetHariIni - pengeluaranHariIni;

  int? get persenUntungHariIni => omzetHariIni == 0
      ? null
      : (perkiraanUntungHariIni * 100 / omzetHariIni).round();

  bool get modalBelumDiisi => omzetHariIni > 0 && modalHariIni == 0;

  int get totalPorsi7Hari => tujuhHari.fold(0, (s, h) => s + h.porsi);
  int get rataRata =>
      tujuhHari.isEmpty ? 0 : (totalPorsi7Hari / tujuhHari.length).round();
  int get porsiTertinggi =>
      tujuhHari.fold(0, (m, h) => h.porsi > m ? h.porsi : m);

  // Persen perubahan omzet dibanding kemarin (null jika kemarin 0)
  int? get persenDariKemarin => omzetKemarin == 0
      ? null
      : ((omzetHariIni - omzetKemarin) * 100 / omzetKemarin).round();
}