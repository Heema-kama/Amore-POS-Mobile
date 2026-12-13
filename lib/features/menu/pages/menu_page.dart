import '../widgets/foto_menu.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format_rupiah.dart';
import '../models/menu_model.dart';
import '../providers/menu_provider.dart';
import '../widgets/hapus_menu_sheet.dart';
import 'menu_form_page.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  Future<void> _bukaForm(BuildContext context, {MenuModel? menu}) async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => MenuFormPage(menu: menu)),
    );
    if (berhasil == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Menu berhasil disimpan!')),
      );
    }
  }

  Future<void> _hapus(BuildContext context, MenuModel menu) async {
    final yakin = await tampilkanHapusMenu(context, menu);
    if (yakin != true || !context.mounted) return;

    await context.read<MenuProvider>().hapus(menu.id!);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Menu berhasil dihapus')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MenuProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Menu'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Chip(
                label: Text('${p.totalMenu} Item Aktif'),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Menu'),
      ),
      body: Column(
        children: [
          // Kolom cari
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: p.cari,
              decoration: InputDecoration(
                hintText: 'Cari nama menu...',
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
                _chip('Semua', p.kategoriDipilih == null,
                    () => p.pilihKategori(null)),
                ...p.kategori.map((k) => _chip(k.nama,
                    p.kategoriDipilih == k.id, () => p.pilihKategori(k.id))),
              ],
            ),
          ),

          // Daftar menu
          Expanded(
            child: p.isLoading
                ? const Center(child: CircularProgressIndicator())
                : p.menuTampil.isEmpty
                    ? const Center(child: Text('Menu tidak ditemukan'))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: p.menuTampil.length,
                        itemBuilder: (_, i) =>
                            _kartu(context, p.menuTampil[i]),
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
                FotoMenu(path: m.foto, ukuran: 72),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text((m.kategoriNama ?? '').toUpperCase(),
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryDark)),
                      const SizedBox(height: 2),
                      Text(m.nama,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(formatRupiah(m.hargaJual),
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                          const Spacer(),
                          Text(
                            m.stokPorsi == 0 ? 'Habis' : '${m.stokPorsi} porsi',
                            style: TextStyle(
                              color: m.stokPorsi == 0
                                  ? AppColors.error
                                  : AppColors.primaryDark,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _bukaForm(context, menu: m),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Ubah'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _hapus(context, m),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                    ),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Hapus'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}