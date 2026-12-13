import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../../core/utils/format_tanggal.dart';
import '../../transaksi/models/transaction_model.dart';
import '../models/ringkasan_laporan.dart';

// Membuka pratinjau PDF (bisa dicetak, disimpan, atau dibagikan)
Future<void> cetakLaporanPdf({
  required List<TransactionModel> data,
  required RingkasanLaporan ringkasan,
  required DateTime dari,
  required DateTime sampai,
}) async {
  final doc = pw.Document();

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (ctx) => [
        pw.Text('LAPORAN PENJUALAN',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.Text('Mie Ayam & Bakso Amore'),
        pw.Text('Periode: ${tanggalPendek(dari)} - ${tanggalPendek(sampai)}'),
        pw.SizedBox(height: 14),
        pw.TableHelper.fromTextArray(
          headers: ['No', 'Kode', 'Tanggal', 'Menu', 'Total'],
          data: [
            for (var i = 0; i < data.length; i++)
              [
                '${i + 1}',
                data[i].kode,
                tanggalIndo(data[i].tanggal),
                data[i].items.map((x) => '${x.namaMenu} x${x.qty}').join(', '),
                formatRupiah(data[i].total),
              ],
          ],
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
          cellStyle: const pw.TextStyle(fontSize: 9),
          columnWidths: {
            0: const pw.FixedColumnWidth(24),
            1: const pw.FixedColumnWidth(90),
            2: const pw.FixedColumnWidth(95),
            3: const pw.FlexColumnWidth(),
            4: const pw.FixedColumnWidth(70),
          },
          cellAlignments: {
            0: pw.Alignment.center,
            4: pw.Alignment.centerRight,
          },
        ),
        pw.SizedBox(height: 16),
        _barisRingkasan('Jumlah Transaksi', '${ringkasan.jumlahTransaksi}'),
        _barisRingkasan('Total Porsi Terjual', '${ringkasan.totalPorsi}'),
        _barisRingkasan(
            'Total Penjualan', formatRupiah(ringkasan.pendapatanKotor)),
        pw.Divider(),
        _barisRingkasan(
            'Modal Bahan (HPP)', '- ${formatRupiah(ringkasan.totalModal)}'),
        _barisRingkasan(
            'Perkiraan Untung', formatRupiah(ringkasan.perkiraanUntung),
            tebal: true),
        pw.SizedBox(height: 8),
        _barisRingkasan(
            'Pengeluaran', '- ${formatRupiah(ringkasan.pengeluaran)}'),
        _barisRingkasan(
            'Sisa Uang Setelah Pengeluaran', formatRupiah(ringkasan.sisaUang),
            tebal: true),
      ],
    ),
  );

  await Printing.layoutPdf(
    name: 'laporan_${tanggalHariSql(dari)}_${tanggalHariSql(sampai)}',
    onLayout: (_) async => doc.save(),
  );
}

pw.Widget _barisRingkasan(String label, String nilai, {bool tebal = false}) {
  final gaya = pw.TextStyle(
    fontWeight: tebal ? pw.FontWeight.bold : pw.FontWeight.normal,
    fontSize: tebal ? 12 : 10,
  );
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [pw.Text(label, style: gaya), pw.Text(nilai, style: gaya)],
    ),
  );
}

// Nota untuk satu transaksi (ukuran kertas struk 80 mm)
Future<void> cetakNotaPdf(TransactionModel t) async {
  final doc = pw.Document();

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.roll80,
      margin: const pw.EdgeInsets.all(12),
      build: (ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Center(
            child: pw.Text('AMORE - MIE AYAM & BAKSO',
                style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold, fontSize: 11)),
          ),
          pw.Center(
              child: pw.Text(tanggalIndo(t.tanggal),
                  style: const pw.TextStyle(fontSize: 8))),
          pw.Center(
              child: pw.Text(t.kode, style: const pw.TextStyle(fontSize: 8))),
          pw.Divider(),
          for (final i in t.items)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(
                    child: pw.Text(
                        '${i.namaMenu}\n${i.qty} x ${formatRupiah(i.hargaSatuan)}',
                        style: const pw.TextStyle(fontSize: 9)),
                  ),
                  pw.Text(formatRupiah(i.subtotal),
                      style: const pw.TextStyle(fontSize: 9)),
                ],
              ),
            ),
          pw.Divider(),
          _barisNota('Total', formatRupiah(t.total), tebal: true),
          _barisNota('Metode Bayar', t.metodeBayar),
          if (t.metodeBayar == 'Tunai') ...[
            _barisNota('Uang Diterima', formatRupiah(t.uangDiterima)),
            _barisNota('Kembalian', formatRupiah(t.kembalian), tebal: true),
          ],
          pw.SizedBox(height: 8),
          pw.Center(
            child: pw.Text('Terima kasih atas kunjungannya!',
                style: const pw.TextStyle(fontSize: 8)),
          ),
        ],
      ),
    ),
  );

  await Printing.layoutPdf(
    name: t.kode,
    format: PdfPageFormat.roll80,
    onLayout: (_) async => doc.save(),
  );
}

pw.Widget _barisNota(String label, String nilai, {bool tebal = false}) {
  final gaya = pw.TextStyle(
    fontSize: 9,
    fontWeight: tebal ? pw.FontWeight.bold : pw.FontWeight.normal,
  );
  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [pw.Text(label, style: gaya), pw.Text(nilai, style: gaya)],
  );
}