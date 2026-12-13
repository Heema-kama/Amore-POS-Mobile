import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../menu/providers/menu_provider.dart';
import '../services/export_stok_pdf.dart';

class KartuCetakStok extends StatefulWidget {
  const KartuCetakStok({super.key});

  @override
  State<KartuCetakStok> createState() => _KartuCetakStokState();
}

class _KartuCetakStokState extends State<KartuCetakStok> {
  bool _sibuk = false;

  Future<void> _cetak(JenisCetakStok jenis) async {
    setState(() => _sibuk = true);

    try {
      final menu = context.read<MenuProvider>();
      await menu.muat(); // ambil stok terbaru dari server
      await cetakStokPdf(menu: menu.semua, jenis: jenis);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mencetak: $e')),
        );
      }
    }

    if (mounted) setState(() => _sibuk = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Cetak Laporan Stok',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 2),
          const Text('Stok porsi saat ini, tidak tergantung rentang tanggal.',
              style: TextStyle(fontSize: 12, color: AppColors.textAbu)),
          const SizedBox(height: 12),
          _tombol(
            label: 'Cetak Stok Tersedia',
            ikon: Icons.inventory_2_outlined,
            warna: AppColors.primary,
            jenis: JenisCetakStok.tersedia,
          ),
          const SizedBox(height: 8),
          _tombol(
            label: 'Cetak Stok Habis',
            ikon: Icons.production_quantity_limits,
            warna: AppColors.error,
            jenis: JenisCetakStok.habis,
          ),
          const SizedBox(height: 8),
          _tombol(
            label: 'Cetak Semua Stok',
            ikon: Icons.list_alt,
            warna: AppColors.primaryDark,
            jenis: JenisCetakStok.semua,
          ),
        ],
      ),
    );
  }

  Widget _tombol({
    required String label,
    required IconData ikon,
    required Color warna,
    required JenisCetakStok jenis,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: _sibuk ? null : () => _cetak(jenis),
        style: ElevatedButton.styleFrom(
          backgroundColor: warna,
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
        icon: _sibuk
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
            : Icon(ikon),
        label: Text(label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      ),
    );
  }
}