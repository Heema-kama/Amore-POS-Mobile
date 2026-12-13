import 'package:cloud_firestore/cloud_firestore.dart';

// Semua tulisan status ada di sini. Kalau website memakai tulisan lain,
// cukup ubah di satu tempat ini.
class StatusPesanan {
  static const menunggu = 'Menunggu Konfirmasi';
  static const diproses = 'Diproses';
  static const diterima = 'Diterima';
  static const dibayar = 'Dibayar';
  static const ditolak = 'Ditolak';
  static const dibatalkan = 'Dibatalkan';

  // Status yang masih perlu ditangani kasir
  static const aktif = [menunggu, diproses, diterima];
}

class PesananItem {
  final String menuId;
  final String nama;
  final int harga;
  final int qty;
  final int subtotal;

  PesananItem({
    required this.menuId,
    required this.nama,
    required this.harga,
    required this.qty,
    required this.subtotal,
  });

  factory PesananItem.fromMap(Map<String, dynamic> m) => PesananItem(
        menuId: '${m['menu_id']}',
        nama: (m['nama'] as String?) ?? '-',
        harga: (m['harga'] as num?)?.toInt() ?? 0,
        qty: (m['qty'] as num?)?.toInt() ?? 0,
        subtotal: (m['subtotal'] as num?)?.toInt() ?? 0,
      );
}

class PesananModel {
  final String id;
  final String namaPembeli;
  final String status;
  final DateTime? waktu;
  final int? nomorAntrian;
  final List<PesananItem> items;
  final int subtotal;
  final double pajak; // persen
  final int biayaLayanan;
  final int total;
  final int? totalWeb; // total kiriman website, diisi saat pesanan diterima

  PesananModel({
    required this.id,
    required this.namaPembeli,
    required this.status,
    required this.waktu,
    required this.nomorAntrian,
    required this.items,
    required this.subtotal,
    required this.pajak,
    required this.biayaLayanan,
    required this.total,
    required this.totalWeb,
  });

  int get jumlahPorsi => items.fold(0, (s, i) => s + i.qty);

  // True jika total berbeda dengan yang dikirim website
  bool get totalBerbeda => totalWeb != null && totalWeb != total;

  factory PesananModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    final daftar = (m['items'] as List?) ?? const [];

    return PesananModel(
      id: d.id,
      namaPembeli: (m['nama_pembeli'] as String?) ?? '-',
      status: (m['status'] as String?) ?? '',
      waktu: (m['waktu'] as Timestamp?)?.toDate(),
      nomorAntrian: (m['nomor_antrian'] as num?)?.toInt(),
      items: daftar
          .map((e) => PesananItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      subtotal: (m['subtotal'] as num?)?.toInt() ?? 0,
      pajak: (m['pajak'] as num?)?.toDouble() ?? 0,
      biayaLayanan: (m['biaya_layanan'] as num?)?.toInt() ?? 0,
      total: (m['total'] as num?)?.toInt() ?? 0,
      totalWeb: (m['total_web'] as num?)?.toInt(),
    );
  }
}