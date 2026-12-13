import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../../core/utils/format_tanggal.dart';
import '../../transaksi/models/transaction_model.dart';
import '../providers/laporan_provider.dart';
import '../services/export_excel.dart';
import '../services/export_pdf.dart';
import '../widgets/kartu_cetak_stok.dart';

class LaporanPage extends StatelessWidget {
  const LaporanPage({super.key});

  Future<void> _pilihTanggal(BuildContext context, {required bool awal}) async {
    final p = context.read<LaporanProvider>();
    final terpilih = await showDatePicker(
      context: context,
      initialDate: awal ? p.dari : p.sampai,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (terpilih == null) return;

    p.aturManual(
      dari: awal ? terpilih : p.dari,
      sampai: awal ? p.sampai : terpilih,
    );
  }

  Future<void> _jalankan(BuildContext context, Future<void> Function() aksi) async {
    try {
      await aksi();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<LaporanProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Penjualan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _kartuFilter(context, p),
          const SizedBox(height: 12),
          const KartuCetakStok(),
          const SizedBox(height: 12),

          // Pesan error validasi tanggal
          if (p.error != null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.errorBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(p.error!,
                  style: const TextStyle(color: AppColors.error)),
            ),

          if (p.isLoading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (p.sudahDitampilkan && p.data.isEmpty && p.error == null)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 48, color: AppColors.textAbu),
                  SizedBox(height: 8),
                  Text('Tidak ada transaksi pada rentang tanggal ini',
                      textAlign: TextAlign.center),
                ],
              ),
            )
          else if (p.sudahDitampilkan && p.data.isNotEmpty) ...[
            _tombolCetak(context, p),
            const SizedBox(height: 12),
            _daftarTransaksi(p),
            const SizedBox(height: 12),
            _ringkasan(p),
          ],
        ],
      ),
    );
  }

  Widget _kartuFilter(BuildContext context, LaporanProvider p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Pilih Rentang Waktu',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              PresetLaporan.hariIni,
              PresetLaporan.minggu,
              PresetLaporan.bulanIni,
              PresetLaporan.tahunIni,
            ]
                .map((x) => ChoiceChip(
                      label: Text(x.label),
                      selected: p.preset == x,
                      selectedColor: AppColors.primary,
                      labelStyle:
                          TextStyle(color: p.preset == x ? Colors.white : null),
                      showCheckmark: false,
                      onSelected: (_) => p.pilihPreset(x),
                    ))
                .toList(),
          ),
          const SizedBox(height: 14),
          const Text('Atau pilih tanggal sendiri',
              style: TextStyle(color: AppColors.textAbu, fontSize: 12)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _kolomTanggal(
                  'Dari',
                  tanggalPendek(p.dari),
                  () => _pilihTanggal(context, awal: true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _kolomTanggal(
                  'Sampai',
                  tanggalPendek(p.sampai),
                  () => _pilihTanggal(context, awal: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: p.isLoading ? null : p.tampilkan,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24)),
              ),
              icon: const Icon(Icons.bar_chart),
              label: const Text('Lihat Laporan'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kolomTanggal(String label, String nilai, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 11, color: AppColors.textAbu)),
            Row(
              children: [
                Expanded(
                  child: Text(nilai,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                const Icon(Icons.calendar_today_outlined, size: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _tombolCetak(BuildContext context, LaporanProvider p) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _jalankan(
              context,
              () => cetakLaporanPdf(
                data: p.data,
                ringkasan: p.ringkasan,
                dari: p.dari,
                sampai: p.sampai,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 46),
            ),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('Cetak PDF'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _jalankan(
              context,
              () => exportLaporanExcel(
                data: p.data,
                ringkasan: p.ringkasan,
                dari: p.dari,
                sampai: p.sampai,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 46),
            ),
            icon: const Icon(Icons.table_chart_outlined),
            label: const Text('Cetak Excel'),
          ),
        ),
      ],
    );
  }

  Widget _daftarTransaksi(LaporanProvider p) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Rincian Transaksi',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              Text('${p.data.length} Pesanan',
                  style: const TextStyle(color: AppColors.textAbu)),
            ],
          ),
          const Divider(height: 20),
          for (var i = 0; i < p.data.length; i++)
            _barisTransaksi(i + 1, p.data[i]),
        ],
      ),
    );
  }

  Widget _barisTransaksi(int no, TransactionModel t) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Text('#$no',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: AppColors.textAbu)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.kode,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600)),
                Text(tanggalIndo(t.tanggal),
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textAbu)),
                const SizedBox(height: 2),
                Text(t.items.map((i) => '${i.namaMenu} x${i.qty}').join(', ')),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(formatRupiah(t.total),
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _ringkasan(LaporanProvider p) {
    final r = p.ringkasan;
    final persen = r.persenUntung;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Ringkasan Omzet Warung',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          _barisRingkasan('Jumlah Transaksi', '${r.jumlahTransaksi}'),
          _barisRingkasan('Total Porsi Terjual', '${r.totalPorsi}'),
          _barisRingkasan('Total Penjualan', formatRupiah(r.pendapatanKotor)),
          const SizedBox(height: 12),
          _kotakHasil(
            judul: 'Perkiraan Untung',
            keterangan:
                'Penjualan dikurangi modal bahan (${formatRupiah(r.totalModal)})'
                '${persen == null ? '' : ' • $persen% dari penjualan'}',
            nilai: r.perkiraanUntung,
            warna: const Color(0xFFDCFCE7),
          ),
          const SizedBox(height: 10),
          _kotakHasil(
            judul: 'Sisa Uang Setelah Pengeluaran',
            keterangan:
                'Penjualan dikurangi pengeluaran (${formatRupiah(r.pengeluaran)})',
            nilai: r.sisaUang,
            warna: const Color(0xFFFEF3C7),
          ),
          if (r.modalBelumDiisi)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.errorBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Modal bahan menu belum diisi, jadi Perkiraan Untung belum '
                'akurat. Isi modal lewat menu Menu > Ubah.',
                style: TextStyle(color: AppColors.error),
              ),
            ),
        ],
      ),
    );
  }

  Widget _kotakHasil({
    required String judul,
    required String keterangan,
    required int nilai,
    required Color warna,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(judul, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(formatRupiah(nilai),
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: nilai < 0 ? AppColors.error : AppColors.primaryDark)),
          const SizedBox(height: 2),
          Text(keterangan,
              style: const TextStyle(fontSize: 12, color: AppColors.textAbu)),
        ],
      ),
    );
  }

  Widget _barisRingkasan(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(nilai, style: const TextStyle(fontWeight: FontWeight.w600))],
      ),
    );
  }
}