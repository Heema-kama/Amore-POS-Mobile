import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../menu/providers/menu_provider.dart';
import '../../stok/providers/stok_provider.dart';
import '../models/pesanan_model.dart';
import '../providers/pesanan_provider.dart';
import 'pembayaran_pesanan_page.dart';

class PesananPage extends StatelessWidget {
  const PesananPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PesananProvider>();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pesanan Masuk'),
          bottom: TabBar(
            labelStyle:
                const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            tabs: [
              Tab(text: 'Masuk (${p.masuk.length})'),
              Tab(text: 'Diproses (${p.diproses.length})'),
              Tab(text: 'Diterima (${p.diterima.length})'),
            ],
          ),
        ),
        body: p.error != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(p.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 16, color: AppColors.error)),
                ),
              )
            : p.memuat
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    children: [
                      _Daftar(
                          data: p.masuk, kosong: 'Belum ada pesanan masuk'),
                      _Daftar(
                          data: p.diproses,
                          kosong: 'Tidak ada pesanan yang sedang diproses'),
                      _Daftar(
                          data: p.diterima,
                          kosong: 'Tidak ada pesanan yang menunggu pembayaran'),
                    ],
                  ),
      ),
    );
  }
}

class _Daftar extends StatelessWidget {
  final List<PesananModel> data;
  final String kosong;
  const _Daftar({required this.data, required this.kosong});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Center(
        child: Text(kosong,
            style: const TextStyle(fontSize: 17, color: AppColors.textAbu)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: data.length,
      itemBuilder: (_, i) => _KartuPesanan(pesanan: data[i]),
    );
  }
}

class _KartuPesanan extends StatelessWidget {
  final PesananModel pesanan;
  const _KartuPesanan({required this.pesanan});

  String _jam(DateTime? w) => w == null
      ? '-'
      : '${w.hour.toString().padLeft(2, '0')}:${w.minute.toString().padLeft(2, '0')}';

  Future<bool> _tanya(
      BuildContext context, String judul, String isi, String ya) async {
    final hasil = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(judul,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        content: Text(isi, style: const TextStyle(fontSize: 18)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tidak', style: TextStyle(fontSize: 18)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ya,
                style: const TextStyle(fontSize: 18, color: AppColors.error)),
          ),
        ],
      ),
    );
    return hasil == true;
  }

  Future<void> _aksi(
    BuildContext context,
    Future<String?> Function() fungsi,
    String sukses, {
    bool segarkanStok = false,
  }) async {
    final menu = context.read<MenuProvider>();
    final stok = context.read<StokProvider>();

    final err = await fungsi();

    if (err == null && segarkanStok) {
      menu.muat();
      stok.muat();
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(err ?? sukses),
        backgroundColor: err != null ? AppColors.error : null,
        duration: Duration(seconds: err != null ? 6 : 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = pesanan;
    final prov = context.read<PesananProvider>();

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Kepala: nomor antrian, nama, jam
            Row(
              children: [
                if (p.nomorAntrian != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'No. ${p.nomorAntrian.toString().padLeft(3, '0')}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                Expanded(
                  child: Text(p.namaPembeli,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                Text(_jam(p.waktu),
                    style: const TextStyle(
                        fontSize: 15, color: AppColors.textAbu)),
              ],
            ),
            const Divider(height: 22),

            // Daftar menu
            for (final i in p.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Text('${i.qty} x ',
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold)),
                    Expanded(
                      child: Text(i.nama,
                          style: const TextStyle(fontSize: 17)),
                    ),
                    Text(formatRupiah(i.subtotal),
                        style: const TextStyle(
                            fontSize: 15, color: AppColors.textAbu)),
                  ],
                ),
              ),
            const Divider(height: 22),

            Row(
              children: [
                Text('${p.jumlahPorsi} porsi',
                    style: const TextStyle(
                        fontSize: 15, color: AppColors.textAbu)),
                const Spacer(),
                Text(formatRupiah(p.total),
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark)),
              ],
            ),

            if (p.totalBerbeda)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Total dari website (${formatRupiah(p.totalWeb!)}) berbeda, '
                  'sudah dihitung ulang sesuai harga menu.',
                  style: const TextStyle(
                      fontSize: 14, color: Color(0xFFB45309)),
                ),
              ),
            const SizedBox(height: 14),

            // Tombol sesuai status
            if (p.status == StatusPesanan.menunggu)
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: () async {
                          final ya = await _tanya(
                            context,
                            'Tolak pesanan ini?',
                            'Pesanan dari ${p.namaPembeli} akan ditolak.',
                            'Ya, Tolak',
                          );
                          if (ya && context.mounted) {
                            await _aksi(context, () => prov.tolak(p),
                                'Pesanan ditolak');
                          }
                        },
                        style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error),
                        child: const Text('Tolak',
                            style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () => _aksi(
                          context,
                          () => prov.terima(p),
                          'Pesanan diterima dan diproses',
                          segarkanStok: true,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Terima & Proses',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              ),

            if (p.status == StatusPesanan.diproses)
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: () async {
                          final ya = await _tanya(
                            context,
                            'Batalkan pesanan ini?',
                            'Stok porsi akan dikembalikan.',
                            'Ya, Batalkan',
                          );
                          if (ya && context.mounted) {
                            await _aksi(
                              context,
                              () => prov.batalkan(p),
                              'Pesanan dibatalkan, stok dikembalikan',
                              segarkanStok: true,
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error),
                        child: const Text('Batalkan',
                            style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () => _aksi(
                          context,
                          () => prov.tandaiDiterima(p),
                          'Pesanan sudah diterima pelanggan',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Sudah Diterima Pelanggan',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              ),

            if (p.status == StatusPesanan.diterima)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => PembayaranPesananPage(pesanan: p)),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.payments_outlined),
                  label: Text('Bayar ${formatRupiah(p.total)}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}