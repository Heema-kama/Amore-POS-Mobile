import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../../menu/models/menu_model.dart';
import '../../menu/widgets/foto_menu.dart';
import '../models/status_stok.dart';
import '../providers/stok_provider.dart';
import '../widgets/tambah_stok_sheet.dart';

class StokPage extends StatelessWidget {
  const StokPage({super.key});

  Future<void> _atur(BuildContext context, MenuModel menu) async {
    final selisih = await tampilkanAturStok(context, menu);
    if (selisih == null || selisih == 0 || !context.mounted) return;

    final userId = context.read<AuthProvider>().user!.id;

    try {
      await context
          .read<StokProvider>()
          .ubahStok(menu: menu, selisih: selisih, userId: userId);

      if (!context.mounted) return;
      final total = menu.stokPorsi + selisih;
      final pesan = selisih > 0
          ? 'Stok ${menu.nama} ditambah $selisih porsi (jadi $total porsi)'
          : 'Stok ${menu.nama} dikurangi ${-selisih} porsi (sisa $total porsi)';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah stok: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<StokProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Stok')),
      body: Column(
        children: [
          // Filter status (sekaligus ringkasan jumlah)
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _chip('Semua (${p.totalMenu})', p.statusDipilih == null,
                    () => p.pilihStatus(null)),
                ...StatusStok.values.map((s) => _chip(
                      '${s.label} (${p.hitung(s)})',
                      p.statusDipilih == s,
                      () => p.pilihStatus(s),
                    )),
              ],
            ),
          ),

          // Cari
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: p.cari,
              decoration: InputDecoration(
                hintText: 'Cari nama porsi menu...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Filter kategori
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _chip('Semua Kategori', p.kategoriDipilih == null,
                    () => p.pilihKategori(null)),
                ...p.kategori.map((k) => _chip(k.nama,
                    p.kategoriDipilih == k.id, () => p.pilihKategori(k.id))),
              ],
            ),
          ),

          // Daftar stok
          Expanded(
            child: p.isLoading
                ? const Center(child: CircularProgressIndicator())
                : p.daftarTampil.isEmpty
                    ? const Center(child: Text('Menu tidak ditemukan'))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: p.daftarTampil.length,
                        itemBuilder: (_, i) =>
                            _kartu(context, p.daftarTampil[i]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool terpilih, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: terpilih,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(color: terpilih ? Colors.white : null),
        showCheckmark: false,
      ),
    );
  }

  Widget _kartu(BuildContext context, MenuModel m) {
    final status = m.status;
    final persen =
        m.stokMaks > 0 ? (m.stokPorsi / m.stokMaks).clamp(0.0, 1.0) : 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FotoMenu(path: m.foto, ukuran: 64),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(m.nama,
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: status.warna.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(status.label,
                                style: TextStyle(
                                    color: status.warna,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      Text(m.kategoriNama ?? '',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textAbu)),
                      const SizedBox(height: 6),
                      Text.rich(
                        TextSpan(children: [
                          TextSpan(
                            text: '${m.stokPorsi}',
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: status.warna),
                          ),
                          TextSpan(
                            text: ' / ${m.stokMaks} porsi',
                            style: const TextStyle(color: AppColors.textAbu),
                          ),
                        ]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: persen,
                minHeight: 8,
                color: status.warna,
                backgroundColor: const Color(0xFFE5E7EB),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Kapasitas harian: ${(persen * 100).round()}%  •  Batas minimum: ${m.batasMinimum} porsi',
              style: const TextStyle(fontSize: 11, color: AppColors.textAbu),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: status == StatusStok.aman
                  ? OutlinedButton.icon(
                      onPressed: () => _atur(context, m),
                      icon: const Icon(Icons.swap_vert, size: 20),
                      label: const Text('Atur Stok',
                          style: TextStyle(fontSize: 16)),
                    )
                  : ElevatedButton.icon(
                      onPressed: () => _atur(context, m),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: status.warna,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.swap_vert, size: 20),
                      label: Text(
                          status == StatusStok.habis
                              ? 'Isi Stok Sekarang'
                              : 'Atur Stok',
                          style: const TextStyle(fontSize: 16)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}