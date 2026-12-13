import '../../laporan/services/export_pdf.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../../core/utils/format_tanggal.dart';
import '../models/transaction_model.dart';

class StrukPage extends StatelessWidget {
  final TransactionModel transaksi;
  const StrukPage({super.key, required this.transaksi});

  @override
  Widget build(BuildContext context) {
    final t = transaksi;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Struk Pembayaran'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(Icons.check_circle, color: AppColors.primary, size: 64),
          const SizedBox(height: 8),
          const Text('Pembayaran Berhasil!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text('Transaksi #${t.kode} telah selesai dicatat.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textAbu)),
                        if (t.nomorAntrian > 0) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0x1F2DCB3F),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text('Nomor Antrian',
                      style: TextStyle(color: AppColors.textAbu)),
                  Text('${t.nomorAntrian}',
                      style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryDark)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text('AMORE - MIE AYAM & BAKSO',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(tanggalIndo(t.tanggal),
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textAbu)),
                ),
                const Divider(height: 28),

                // Daftar item
                ...t.items.map((i) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(i.namaMenu,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                Text(
                                    '${i.qty} x ${formatRupiah(i.hargaSatuan)}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textAbu)),
                              ],
                            ),
                          ),
                          Text(formatRupiah(i.subtotal),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    )),
                const Divider(height: 28),

                _baris('Total Transaksi', formatRupiah(t.total), tebal: true),
                _baris('Metode Bayar', t.metodeBayar),
                  if (t.metodeBayar == 'Tunai') ...[
                  _baris('Uang Diterima', formatRupiah(t.uangDiterima)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Kembalian',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(formatRupiah(t.kembalian),
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark)),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                const Center(
                  child: Text('Terima kasih atas kunjungannya!',
                      style: TextStyle(
                          fontStyle: FontStyle.italic,
                          color: AppColors.textAbu)),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
                            ElevatedButton.icon(
                onPressed: () => cetakNotaPdf(transaksi),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                ),
                icon: const Icon(Icons.print_outlined),
                label: const Text('Cetak Nota'),
              ),
              TextButton(
                // Kembali ke halaman utama (kasir siap menerima pesanan baru)
                onPressed: () => Navigator.popUntil(
                    context, (r) => r.settings.name == '/dashboard'),
                child: const Text('Transaksi Baru'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _baris(String label, String nilai, {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: tebal ? FontWeight.bold : FontWeight.normal)),
          Text(nilai,
              style: TextStyle(
                  fontWeight: tebal ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}