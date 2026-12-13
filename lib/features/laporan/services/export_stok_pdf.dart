import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../core/utils/format_tanggal.dart';
import '../../menu/models/menu_model.dart';
import '../../stok/models/status_stok.dart';

enum JenisCetakStok { tersedia, habis, semua }

extension JenisCetakStokInfo on JenisCetakStok {
  String get judul => switch (this) {
        JenisCetakStok.tersedia => 'Stok Tersedia',
        JenisCetakStok.habis => 'Stok Habis',
        JenisCetakStok.semua => 'Semua Stok',
      };
}

// Membuka pratinjau PDF stok (bisa dicetak, disimpan, atau dibagikan)
Future<void> cetakStokPdf({
  required List<MenuModel> menu,
  required JenisCetakStok jenis,
}) async {
  final daftar = menu.where((m) {
    switch (jenis) {
      case JenisCetakStok.tersedia:
        return m.stokPorsi > 0;
      case JenisCetakStok.habis:
        return m.stokPorsi <= 0;
      case JenisCetakStok.semua:
        return true;
    }
  }).toList();

  // Urut menurut kategori, lalu nama menu
  daftar.sort((a, b) {
    final k = (a.kategoriNama ?? '').compareTo(b.kategoriNama ?? '');
    return k != 0 ? k : a.nama.compareTo(b.nama);
  });

  // Ringkasan dihitung dari seluruh menu, bukan hanya yang tercetak
  final totalPorsi = menu.fold<int>(0, (s, m) => s + m.stokPorsi);
  final jumlahMenipis =
      menu.where((m) => m.status == StatusStok.menipis).length;
  final jumlahHabis = menu.where((m) => m.status == StatusStok.habis).length;

  final doc = pw.Document();

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (ctx) => [
        pw.Text('LAPORAN STOK PORSI',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.Text('Mie Ayam & Bakso Amore'),
        pw.Text(jenis.judul,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.Text('Dicetak: ${tanggalIndo(DateTime.now())}'),
        pw.SizedBox(height: 14),
        if (daftar.isEmpty)
          pw.Text(
            jenis == JenisCetakStok.habis
                ? 'Tidak ada menu yang stoknya habis.'
                : 'Tidak ada data stok.',
          )
        else
          pw.TableHelper.fromTextArray(
            headers: ['No', 'Menu', 'Kategori', 'Stok (porsi)', 'Status'],
            data: [
              for (var i = 0; i < daftar.length; i++)
                [
                  '${i + 1}',
                  daftar[i].nama,
                  daftar[i].kategoriNama ?? '-',
                  '${daftar[i].stokPorsi}',
                  daftar[i].status.label,
                ],
            ],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            cellStyle: const pw.TextStyle(fontSize: 10),
            columnWidths: {
              0: const pw.FixedColumnWidth(28),
              1: const pw.FlexColumnWidth(3),
              2: const pw.FlexColumnWidth(2),
              3: const pw.FixedColumnWidth(70),
              4: const pw.FixedColumnWidth(60),
            },
            cellAlignments: {
              0: pw.Alignment.center,
              3: pw.Alignment.centerRight,
              4: pw.Alignment.center,
            },
          ),
        pw.SizedBox(height: 16),
        pw.Divider(),
        _baris('Jumlah menu tercatat', '${menu.length}'),
        _baris('Total porsi tersedia', '$totalPorsi'),
        _baris('Menu stok menipis', '$jumlahMenipis'),
        _baris('Menu stok habis', '$jumlahHabis'),
      ],
    ),
  );

  await Printing.layoutPdf(
    name: 'laporan_stok_${jenis.name}',
    onLayout: (_) async => doc.save(),
  );
}

pw.Widget _baris(String label, String nilai) {
  const gaya = pw.TextStyle(fontSize: 10);
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [pw.Text(label, style: gaya), pw.Text(nilai, style: gaya)],
    ),
  );
}