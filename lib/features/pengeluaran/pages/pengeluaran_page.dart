import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../../core/utils/format_tanggal.dart';
import '../models/pengeluaran_model.dart';
import '../providers/pengeluaran_provider.dart';
import 'pengeluaran_form_page.dart';

class PengeluaranPage extends StatefulWidget {
  const PengeluaranPage({super.key});

  @override
  State<PengeluaranPage> createState() => _PengeluaranPageState();
}

class _PengeluaranPageState extends State<PengeluaranPage> {
  @override
  void initState() {
    super.initState();
    // Selalu tampilkan data terbaru saat halaman dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PengeluaranProvider>().muat();
    });
  }

  Future<void> _catat() async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const PengeluaranFormPage()),
    );
    if (berhasil == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengeluaran berhasil dicatat')),
      );
    }
  }

  Future<void> _hapus(PengeluaranModel p) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus catatan ini?',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        content: Text('${p.kategori} - ${formatRupiah(p.jumlah)}',
            style: const TextStyle(fontSize: 18)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(fontSize: 18)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Hapus',
                style: TextStyle(fontSize: 18, color: AppColors.error)),
          ),
        ],
      ),
    );

    if (yakin != true || !mounted) return;
    await context.read<PengeluaranProvider>().hapus(p.id);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PengeluaranProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pengeluaran')),
      body: Column(
        children: [
          // Total pengeluaran
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.errorBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Pengeluaran (${p.rentang.label})',
                    style: const TextStyle(
                        fontSize: 15, color: AppColors.textAbu)),
                const SizedBox(height: 4),
                Text(formatRupiah(p.total),
                    style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: AppColors.error)),
              ],
            ),
          ),

          // Pilihan rentang waktu
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Wrap(
              spacing: 8,
              children: RentangPengeluaran.values
                  .map((r) => ChoiceChip(
                        label:
                            Text(r.label, style: const TextStyle(fontSize: 15)),
                        selected: p.rentang == r,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                            color: p.rentang == r ? Colors.white : null),
                        showCheckmark: false,
                        onSelected: (_) => p.pilih(r),
                      ))
                  .toList(),
            ),
          ),

          // Daftar
          Expanded(
            child: p.data.isEmpty
                ? const Center(
                    child: Text('Belum ada pengeluaran',
                        style: TextStyle(
                            fontSize: 18, color: AppColors.textAbu)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: p.data.length,
                    itemBuilder: (_, i) => _baris(p.data[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _catat,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, size: 28),
        label: const Text('Catat Pengeluaran',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _baris(PengeluaranModel p) {
    final ikon = kategoriPengeluaran[p.kategori] ?? Icons.more_horiz;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFFF3F4F6),
              child: Icon(ikon, color: AppColors.textGelap),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.kategori,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                  if (p.keterangan.isNotEmpty)
                    Text(p.keterangan, style: const TextStyle(fontSize: 15)),
                  Text(tanggalPendek(p.tanggal),
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textAbu)),
                ],
              ),
            ),
            Text(formatRupiah(p.jumlah),
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.error)),
            IconButton(
              onPressed: () => _hapus(p),
              icon: const Icon(Icons.delete_outline, color: AppColors.textAbu),
            ),
          ],
        ),
      ),
    );
  }
}