import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../features/dashboard/pages/dashboard_page.dart';
import '../../features/dashboard/providers/dashboard_provider.dart';
import '../../features/laporan/pages/laporan_page.dart';
import '../../features/laporan/providers/laporan_provider.dart';
import '../../features/menu/pages/menu_page.dart';
import '../../features/menu/providers/menu_provider.dart';
import '../../features/pesanan/models/pesanan_model.dart';
import '../../features/pesanan/pages/pesanan_page.dart';
import '../../features/pesanan/providers/pesanan_provider.dart';
import '../../features/stok/pages/stok_page.dart';
import '../../features/stok/providers/stok_provider.dart';
import '../../features/transaksi/pages/pilih_menu_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  late final PesananProvider _pesanan;

  @override
  void initState() {
    super.initState();
    // Mulai mendengarkan pesanan masuk setelah kasir login
    _pesanan = context.read<PesananProvider>();
    _pesanan.onPesananBaru = _kabarPesananBaru;
    _pesanan.mulai();
  }

  @override
  void dispose() {
    _pesanan.onPesananBaru = null;
    _pesanan.berhenti();
    super.dispose();
  }

  // Tanda saat pesanan baru masuk: getar singkat dan banner di layar
  void _kabarPesananBaru(PesananModel p) {
    if (!mounted) return;
    HapticFeedback.vibrate();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Pesanan baru dari ${p.namaPembeli}',
              style: const TextStyle(fontSize: 17)),
          duration: const Duration(seconds: 10),
          action: SnackBarAction(
            label: 'LIHAT',
            onPressed: () => _pindahTab(1),
          ),
        ),
      );
  }

  void _pindahTab(int i) {
    setState(() => _index = i);
    // Muat ulang data supaya selalu terbaru
    if (i == 0) context.read<DashboardProvider>().muat();
    if (i == 2 || i == 3) context.read<MenuProvider>().muat();
    if (i == 4) context.read<StokProvider>().muat();
    if (i == 5) context.read<LaporanProvider>().tampilkan();
  }

  @override
  Widget build(BuildContext context) {
    final jumlahMasuk = context.watch<PesananProvider>().masuk.length;

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          DashboardPage(onTransaksiBaru: () => _pindahTab(2)),
          const PesananPage(),
          const PilihMenuPage(),
          const MenuPage(),
          const StokPage(),
          const LaporanPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _pindahTab,
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.home_outlined), label: 'Beranda'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: jumlahMasuk > 0,
              label: Text('$jumlahMasuk'),
              child: const Icon(Icons.notifications_none),
            ),
            label: 'Pesanan',
          ),
          const NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined), label: 'Transaksi'),
          const NavigationDestination(
              icon: Icon(Icons.ramen_dining_outlined), label: 'Menu'),
          const NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined), label: 'Stok'),
          const NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined), label: 'Laporan'),
        ],
      ),
    );
  }
}