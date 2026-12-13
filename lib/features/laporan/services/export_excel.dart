import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/utils/format_tanggal.dart';
import '../../transaksi/models/transaction_model.dart';
import '../models/ringkasan_laporan.dart';

// Membuat file .xlsx lalu membuka menu bagikan (simpan ke Drive, WhatsApp, dll.)
Future<void> exportLaporanExcel({
  required List<TransactionModel> data,
  required RingkasanLaporan ringkasan,
  required DateTime dari,
  required DateTime sampai,
}) async {
  final excel = Excel.createExcel();
  final sheet = excel['Sheet1'];

  sheet.appendRow([TextCellValue('LAPORAN PENJUALAN - MIE AYAM & BAKSO AMORE')]);
  sheet.appendRow([
    TextCellValue('Periode: ${tanggalPendek(dari)} - ${tanggalPendek(sampai)}')
  ]);
  sheet.appendRow([TextCellValue('')]);

  sheet.appendRow([
    TextCellValue('No'),
    TextCellValue('Kode'),
    TextCellValue('Tanggal'),
    TextCellValue('Menu'),
    TextCellValue('Total (Rp)'),
  ]);

  for (var i = 0; i < data.length; i++) {
    final t = data[i];
    sheet.appendRow([
      IntCellValue(i + 1),
      TextCellValue(t.kode),
      TextCellValue(tanggalIndo(t.tanggal)),
      TextCellValue(t.items.map((x) => '${x.namaMenu} x${x.qty}').join(', ')),
      IntCellValue(t.total),
    ]);
  }

  sheet.appendRow([TextCellValue('')]);
  sheet.appendRow([
    TextCellValue('Jumlah Transaksi'),
    IntCellValue(ringkasan.jumlahTransaksi)
  ]);
  sheet.appendRow([
    TextCellValue('Total Porsi Terjual'),
    IntCellValue(ringkasan.totalPorsi)
  ]);
  sheet.appendRow([
    TextCellValue('Total Penjualan (Rp)'),
    IntCellValue(ringkasan.pendapatanKotor)
  ]);
  sheet.appendRow([
    TextCellValue('Modal Bahan / HPP (Rp)'),
    IntCellValue(ringkasan.totalModal)
  ]);
  sheet.appendRow([
    TextCellValue('Perkiraan Untung (Rp)'),
    IntCellValue(ringkasan.perkiraanUntung)
  ]);
  sheet.appendRow([
    TextCellValue('Pengeluaran (Rp)'),
    IntCellValue(ringkasan.pengeluaran)
  ]);
  sheet.appendRow([
    TextCellValue('Sisa Uang Setelah Pengeluaran (Rp)'),
    IntCellValue(ringkasan.sisaUang)
  ]);

  final bytes = excel.save();
  if (bytes == null) throw Exception('Gagal membuat file Excel');

  final dir = await getTemporaryDirectory();
  final path =
      '${dir.path}/laporan_${tanggalHariSql(dari)}_${tanggalHariSql(sampai)}.xlsx';
  await File(path).writeAsBytes(bytes);

  await SharePlus.instance.share(
    ShareParams(files: [XFile(path)], text: 'Laporan penjualan Amore'),
  );
}