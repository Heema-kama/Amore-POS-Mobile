import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../auth/providers/auth_provider.dart';
import '../../menu/providers/menu_provider.dart';
import '../../stok/providers/stok_provider.dart';
import '../providers/cart_provider.dart';
import 'struk_page.dart';

class PembayaranPage extends StatefulWidget {
  const PembayaranPage({super.key});

  @override
  State<PembayaranPage> createState() => _PembayaranPageState();
}

class _PembayaranPageState extends State<PembayaranPage> {
  final _uangCtrl = TextEditingController();
  bool _memproses = false;

  int get _uang => int.tryParse(_uangCtrl.text) ?? 0;

  @override
  void dispose() {
    _uangCtrl.dispose();
    super.dispose();
  }

  void _isiUang(int nominal) {
    setState(() => _uangCtrl.text = '$nominal');
  }

  Future<void> _konfirmasi(int total) async {
    setState(() => _memproses = true);

    try {
      final userId = context.read<AuthProvider>().user!.id;
      final transaksi = await context
          .read<CartProvider>()
          .bayar(userId: userId, uangDiterima: _uang);

      if (!mounted) return;

      // Stok sudah berkurang, segarkan tampilan menu & stok
      context.read<MenuProvider>().muat();
      context.read<StokProvider>().muat();

      // Ke struk, dan buang halaman checkout/pembayaran dari tumpukan
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => StrukPage(transaksi: transaksi)),
        (route) => route.settings.name == '/dashboard',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _memproses = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan transaksi: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final total = cart.total;
    final cukup = _uang >= total && total > 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Tipe & metode
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.storefront_outlined, color: AppColors.primaryDark),
                SizedBox(width: 10),
                Text('Makan di Tempat',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                Spacer(),
                Chip(
                  avatar: Icon(Icons.payments_outlined, size: 18),
                  label: Text('Tunai'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Total tagihan
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total Tagihan Pesanan',
                    style: TextStyle(fontSize: 15, color: AppColors.textAbu)),
                const SizedBox(height: 4),
                Text(formatRupiah(total),
                    style: const TextStyle(
                        fontSize: 34, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Uang diterima
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Uang Diterima (Tunai)',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: _uangCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    prefixText: 'Rp ',
                    hintText: '0',
                    filled: true,
                    fillColor: const Color(0xFFF3F4F6),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    ActionChip(
                      label: const Text('Uang Pas'),
                      onPressed: () => _isiUang(total),
                    ),
                    for (final n in [20000, 50000, 100000])
                      ActionChip(
                        label: Text(formatRupiah(n)),
                        onPressed: () => _isiUang(n),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Kembalian
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cukup ? const Color(0xFFDCFCE7) : Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(cukup ? 'Kembalian' : 'Status',
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w600)),
                Text(
                  _uangCtrl.text.isEmpty
                      ? 'Menunggu input'
                      : cukup
                          ? formatRupiah(_uang - total)
                          : 'Kurang ${formatRupiah(total - _uang)}',
                  style: TextStyle(
                    fontSize: cukup ? 26 : 16,
                    fontWeight: FontWeight.bold,
                    color: (!cukup && _uangCtrl.text.isNotEmpty)
                        ? AppColors.error
                        : AppColors.textGelap,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: (cukup && !_memproses) ? () => _konfirmasi(total) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28)),
            ),
            icon: _memproses
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.check_circle_outline),
            label: const Text('Konfirmasi Pembayaran',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
}