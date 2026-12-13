import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../transaksi/pages/struk_page.dart';
import '../models/pesanan_model.dart';
import '../providers/pesanan_provider.dart';

class PembayaranPesananPage extends StatefulWidget {
  final PesananModel pesanan;
  const PembayaranPesananPage({super.key, required this.pesanan});

  @override
  State<PembayaranPesananPage> createState() => _PembayaranPesananPageState();
}

class _PembayaranPesananPageState extends State<PembayaranPesananPage> {
  final _uangCtrl = TextEditingController();
  bool _memproses = false;

  int get _uang => int.tryParse(_uangCtrl.text) ?? 0;
  int get _total => widget.pesanan.total;

  @override
  void dispose() {
    _uangCtrl.dispose();
    super.dispose();
  }

  void _isiUang(int nominal) {
    setState(() => _uangCtrl.text = '$nominal');
  }

  Future<void> _konfirmasi() async {
    setState(() => _memproses = true);

    try {
      final transaksi = await context
          .read<PesananProvider>()
          .bayar(pesanan: widget.pesanan, uangDiterima: _uang);

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => StrukPage(transaksi: transaksi)),
        (route) => route.settings.name == '/dashboard',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _memproses = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$e'),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 6),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pesanan;
    final cukup = _uang >= _total && _total > 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran Pesanan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Ringkasan pesanan
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (p.nomorAntrian != null)
                      Text('No. ${p.nomorAntrian.toString().padLeft(3, '0')}  ',
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryDark)),
                    Expanded(
                      child: Text(p.namaPembeli,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final i in p.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text('${i.qty} x ${i.nama}',
                              style: const TextStyle(fontSize: 16)),
                        ),
                        Text(formatRupiah(i.subtotal),
                            style: const TextStyle(fontSize: 16)),
                      ],
                    ),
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
                const Text('Total Tagihan',
                    style: TextStyle(fontSize: 15, color: AppColors.textAbu)),
                const SizedBox(height: 4),
                Text(formatRupiah(_total),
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
                      onPressed: () => _isiUang(_total),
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
                          ? formatRupiah(_uang - _total)
                          : 'Kurang ${formatRupiah(_total - _uang)}',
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
            onPressed: (cukup && !_memproses) ? _konfirmasi : null,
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