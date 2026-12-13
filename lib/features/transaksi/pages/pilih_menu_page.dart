import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../menu/models/menu_model.dart';
import '../../menu/providers/menu_provider.dart';
import '../../menu/widgets/foto_menu.dart';
import '../providers/cart_provider.dart';
import 'checkout_page.dart';

class PilihMenuPage extends StatefulWidget {
  const PilihMenuPage({super.key});

  @override
  State<PilihMenuPage> createState() => _PilihMenuPageState();
}

class _PilihMenuPageState extends State<PilihMenuPage> {
  int? _kategoriId; // null = semua
  String _kata = '';

  void _tambah(MenuModel m) {
    final berhasil = context.read<CartProvider>().tambah(m);
    if (!berhasil) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Stok ${m.nama} hanya ${m.stokPorsi} porsi')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    final cart = context.watch<CartProvider>();

    final daftar = menu.semua.where((m) {
      final cocokKategori = _kategoriId == null || m.categoryId == _kategoriId;
      final cocokNama = m.nama.toLowerCase().contains(_kata.toLowerCase());
      return cocokKategori && cocokNama;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Transaksi Baru')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _kata = v),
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
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _chip('Semua', _kategoriId == null,
                    () => setState(() => _kategoriId = null)),
                ...menu.kategori.map((k) => _chip(k.nama, _kategoriId == k.id,
                    () => setState(() => _kategoriId = k.id))),
              ],
            ),
          ),
          Expanded(
            child: daftar.isEmpty
                ? const Center(child: Text('Menu tidak ditemukan'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: daftar.length,
                    itemBuilder: (_, i) => _baris(daftar[i], cart),
                  ),
          ),
        ],
      ),

      // Bar bawah: ringkasan keranjang
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${cart.totalItem} item dipilih',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textAbu)),
                    Text(formatRupiah(cart.total),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: cart.kosong
                    ? null
                    : () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CheckoutPage()),
                        ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24)),
                ),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Lihat Pesanan'),
              ),
            ],
          ),
        ),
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

  Widget _baris(MenuModel m, CartProvider cart) {
    final qty = cart.qtyDari(m);
    final habis = m.stokPorsi <= 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: qty > 0 ? AppColors.primary : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Opacity(opacity: habis ? 0.4 : 1, child: FotoMenu(path: m.foto, ukuran: 64)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.nama,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold)),
                  Text(formatRupiah(m.hargaJual),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(habis ? 'Stok habis' : 'Sisa ${m.stokPorsi} porsi',
                      style: TextStyle(
                          fontSize: 12,
                          color: habis ? AppColors.error : AppColors.textAbu)),
                ],
              ),
            ),
            if (habis)
              const Text('Habis',
                  style: TextStyle(
                      color: AppColors.error, fontWeight: FontWeight.bold))
            else if (qty == 0)
              ElevatedButton(
                onPressed: () => _tambah(m),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Tambah'),
              )
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton.filledTonal(
                    onPressed: () => context.read<CartProvider>().kurang(m),
                    icon: const Icon(Icons.remove, size: 18),
                  ),
                  SizedBox(
                    width: 28,
                    child: Text('$qty',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  IconButton.filled(
                    onPressed: () => _tambah(m),
                    style: IconButton.styleFrom(
                        backgroundColor: AppColors.primary),
                    icon: const Icon(Icons.add, size: 18),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}