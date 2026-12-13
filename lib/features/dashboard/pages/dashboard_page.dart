import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../../core/utils/format_tanggal.dart';
import '../../../core/widgets/logo_amore.dart';
import '../../auth/providers/auth_provider.dart';
import '../../pengeluaran/pages/pengeluaran_page.dart';
import '../models/dashboard_data.dart';
import '../providers/dashboard_provider.dart';
import '../../auth/pages/ganti_password_page.dart';

class DashboardPage extends StatelessWidget {
  final VoidCallback onTransaksiBaru;
  const DashboardPage({super.key, required this.onTransaksiBaru});

  Future<void> _logout(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari aplikasi?',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        content: const Text('Anda harus login lagi setelah keluar.',
            style: TextStyle(fontSize: 18)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(fontSize: 18)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Keluar',
                style: TextStyle(fontSize: 18, color: AppColors.error)),
          ),
        ],
      ),
    );

    if (yakin != true || !context.mounted) return;

    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  Future<void> _bukaPengeluaran(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PengeluaranPage()),
    );
    if (context.mounted) context.read<DashboardProvider>().muat();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final p = context.watch<DashboardProvider>();
    final d = p.data;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const LogoAmore(ukuran: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Amore POS',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(user?.nama ?? user?.username ?? 'Kasir',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textAbu)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primaryDark,
              child: Icon(Icons.person, size: 18, color: Colors.white),
            ),
            onSelected: (v) {
              if (v == 'password') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const GantiPasswordPage()),
                );
              }
              if (v == 'logout') _logout(context);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'password',
                child: Row(
                  children: [
                    Icon(Icons.lock_reset, size: 18),
                    SizedBox(width: 8),
                    Text('Ganti Password'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 18),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: p.muat,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 14, color: AppColors.textAbu),
                const SizedBox(width: 6),
                Text(tanggalLengkap(DateTime.now()),
                    style: const TextStyle(color: AppColors.textAbu)),
              ],
            ),
            const SizedBox(height: 12),

            // Tombol transaksi baru
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: onTransaksiBaru,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Transaksi Baru (Kasir)',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 10),

            // Tombol catat pengeluaran
            SizedBox(
              height: 54,
              child: OutlinedButton.icon(
                onPressed: () => _bukaPengeluaran(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.shopping_basket_outlined),
                label: const Text('Catat Pengeluaran',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 16),

            // Dua kartu ringkasan
            Row(
              children: [
                Expanded(child: _kartuOmzet(d)),
                const SizedBox(width: 12),
                Expanded(child: _kartuPorsi(d)),
              ],
            ),
            const SizedBox(height: 16),

            _kartuBersih(d),
            const SizedBox(height: 16),

            _grafik(d),
            const SizedBox(height: 16),

            _terlaris(d),
          ],
        ),
      ),
    );
  }

    Widget _kartuBersih(DashboardData d) {
    const target = 30; // target untung (persen dari penjualan)
    final persen = d.persenUntungHariIni;
    final capaiTarget = (persen ?? 0) >= target;

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _kartuAngka(
                  judul: 'Perkiraan Untung',
                  nilai: d.perkiraanUntungHariIni,
                  keterangan: persen == null
                      ? 'Belum ada penjualan'
                      : '$persen% dari penjualan (target $target%)',
                  warna: capaiTarget || persen == null
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFFEF3C7),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _kartuAngka(
                  judul: 'Sisa Uang',
                  nilai: d.sisaUangHariIni,
                  keterangan:
                      'Penjualan dikurangi pengeluaran ${formatRupiah(d.pengeluaranHariIni)}',
                  warna: const Color(0xFFE0F2FE),
                ),
              ),
            ],
          ),
        ),
        if (d.modalBelumDiisi)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.errorBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Modal bahan menu belum diisi, jadi Perkiraan Untung belum akurat. '
              'Isi lewat menu Menu > Ubah.',
              style: TextStyle(fontSize: 13, color: AppColors.error),
            ),
          ),
      ],
    );
  }

  Widget _kartuAngka({
    required String judul,
    required int nilai,
    required String keterangan,
    required Color warna,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(judul,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(formatRupiah(nilai),
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color:
                        nilai < 0 ? AppColors.error : AppColors.primaryDark)),
          ),
          const SizedBox(height: 4),
          Text(keterangan,
              style: const TextStyle(fontSize: 11, color: AppColors.textAbu)),
        ],
      ),
    );
  }

  Widget _kartuOmzet(DashboardData d) {
    final persen = d.persenDariKemarin;
    final naik = (persen ?? 0) >= 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Omzet Hari Ini',
              style: TextStyle(fontSize: 12, color: AppColors.textAbu)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(formatRupiah(d.omzetHariIni),
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark)),
          ),
          const SizedBox(height: 6),
          Text(
            persen == null
                ? 'Belum ada data kemarin'
                : '${naik ? '↑' : '↓'} ${persen.abs()}% dari kemarin',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: persen == null
                  ? AppColors.textAbu
                  : (naik ? AppColors.primaryDark : AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuPorsi(DashboardData d) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total Porsi',
              style: TextStyle(fontSize: 12, color: AppColors.textAbu)),
          const SizedBox(height: 4),
          Text('${d.porsiHariIni}',
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark)),
          const SizedBox(height: 6),
          const Text('Terjual hari ini',
              style: TextStyle(fontSize: 11, color: AppColors.textAbu)),
        ],
      ),
    );
  }

  Widget _grafik(DashboardData d) {
    const tinggiMaks = 110.0;
    final tertinggi = d.porsiTertinggi;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Penjualan 7 Hari',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Text('Rata-rata ${d.rataRata} porsi/hari',
              style: const TextStyle(fontSize: 12, color: AppColors.textAbu)),
          const SizedBox(height: 16),
          if (d.tujuhHari.isEmpty)
            const SizedBox(
              height: 140,
              child: Center(child: Text('Belum ada data')),
            )
          else
            SizedBox(
              height: tinggiMaks + 44,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < d.tujuhHari.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text('${d.tujuhHari[i].porsi}',
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Container(
                              height: tertinggi == 0
                                  ? 4
                                  : (d.tujuhHari[i].porsi /
                                          tertinggi *
                                          tinggiMaks)
                                      .clamp(4.0, tinggiMaks),
                              decoration: BoxDecoration(
                                // Hari ini (paling kanan) berwarna tegas
                                color: i == d.tujuhHari.length - 1
                                    ? AppColors.primary
                                    : const Color(0xFFD1D5DB),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(hariSingkat(d.tujuhHari[i].tanggal),
                                style: const TextStyle(
                                    fontSize: 11, color: AppColors.textAbu)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _terlaris(DashboardData d) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events_outlined,
                  color: Color(0xFFF59E0B)),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Menu Terlaris Hari Ini',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              Text('${d.terlaris.length} Menu',
                  style: const TextStyle(color: AppColors.textAbu)),
            ],
          ),
          const SizedBox(height: 12),
          if (d.terlaris.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: Text('Belum ada penjualan hari ini')),
            )
          else
            for (var i = 0; i < d.terlaris.length; i++)
              _barisTerlaris(i + 1, d.terlaris[i]),
        ],
      ),
    );
  }

  Widget _barisTerlaris(int urutan, MenuTerlaris m) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor:
                urutan == 1 ? const Color(0xFFF59E0B) : Colors.white,
            child: Text('$urutan',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: urutan == 1 ? Colors.white : AppColors.textGelap)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.nama,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('${m.porsi} porsi terjual',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textAbu)),
              ],
            ),
          ),
          Text(formatRupiah(m.omzet),
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}