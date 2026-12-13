import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../menu/widgets/foto_menu.dart';
import '../providers/cart_provider.dart';
import 'pembayaran_page.dart';

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout Order')),
      body: cart.kosong
          ? const Center(child: Text('Pesanan kosong'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Rincian Menu (${cart.items.length} Macam)',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                ...cart.items.map((item) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                FotoMenu(path: item.menu.foto, ukuran: 56),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.menu.nama,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold)),
                                      Text(
                                          '${formatRupiah(item.menu.hargaJual)} / porsi',
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textAbu)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                IconButton.filledTonal(
                                  onPressed: () => context
                                      .read<CartProvider>()
                                      .kurang(item.menu),
                                  icon: const Icon(Icons.remove, size: 18),
                                ),
                                SizedBox(
                                  width: 36,
                                  child: Text('${item.qty}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold)),
                                ),
                                IconButton.filled(
                                  onPressed: () {
                                    final ok = context
                                        .read<CartProvider>()
                                        .tambah(item.menu);
                                    if (!ok) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(SnackBar(
                                        content: Text(
                                            'Stok ${item.menu.nama} hanya ${item.menu.stokPorsi} porsi'),
                                      ));
                                    }
                                  },
                                  style: IconButton.styleFrom(
                                      backgroundColor: AppColors.primary),
                                  icon: const Icon(Icons.add, size: 18),
                                ),
                                const Spacer(),
                                Text(formatRupiah(item.subtotal),
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )),
                const SizedBox(height: 8),

                // Ringkasan
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Subtotal (${cart.totalItem} porsi)'),
                          Text(formatRupiah(cart.total)),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Akhir',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(formatRupiah(cart.total),
                              style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryDark)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // "Apakah ingin mengubah pesanan? Ya" -> kembali memilih menu
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 50)),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Ubah Menu'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: cart.kosong
                      ? null
                      : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const PembayaranPage()),
                          ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25)),
                  ),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Lanjut Bayar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}