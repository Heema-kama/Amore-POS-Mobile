import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firestore_helper.dart';
import '../../../core/utils/format_tanggal.dart';
import '../models/cart_item.dart';
import '../models/transaction_item_model.dart';
import '../models/transaction_model.dart';

class StokTidakCukup implements Exception {
  final String pesan;
  StokTidakCukup(this.pesan);

  @override
  String toString() => pesan;
}

class TransaksiRepository {
  /// [nomorAntrianPesanan]: isi dengan `nomor_antrian` dari pesanan web jika yang
  /// dibayar adalah pesanan dari pembeli, supaya nomornya tidak dobel.
  /// Jika null (pesanan langsung di kasir), nomor baru diambil otomatis.
  Future<TransactionModel> simpan({
    required int userId, // tidak dipakai lagi, diganti uid Firebase
    required List<CartItem> items,
    required int uangDiterima,
    int? nomorAntrianPesanan,
  }) async {
    final sekarang = DateTime.now(); // memakai jam HP, pastikan zona WIB
    final total = items.fold<int>(0, (s, i) => s + i.subtotal);
    final kembalian = uangDiterima - total;

    final hari = tanggalHariSql(sekarang); // 2026-11-23
    final tanggalRingkas = hari.replaceAll('-', ''); // 20261123

    final refCounterId = Fs.counter('transactions');
    final refCounterHari = Fs.counter('trx-$tanggalRingkas');
    // Satu dokumen per hari. Hari baru = dokumen baru = nomor mulai dari 1.
    final refAntrian = Fs.counter('antrian-$tanggalRingkas');

    return Fs.db.runTransaction<TransactionModel>((tx) async {
      // ===== 1. BACA semua yang dibutuhkan =====
      final snapMenu = <int, DocumentSnapshot<Map<String, dynamic>>>{};
      for (final item in items) {
        final id = item.menu.id!;
        snapMenu[id] = await tx.get(Fs.menus.doc('$id'));
      }
      final snapId = await tx.get(refCounterId);
      final snapHari = await tx.get(refCounterHari);
      final snapAntrian = await tx.get(refAntrian);

      // ===== 2. CEK stok terbaru dari server =====
      final stokSekarang = <int, int>{};
      for (final item in items) {
        final id = item.menu.id!;
        final stok = (snapMenu[id]!.data()?['stok_porsi'] as int?) ?? 0;
        if (stok < item.qty) {
          throw StokTidakCukup(
              'Stok ${item.menu.nama} tidak cukup (sisa $stok porsi)');
        }
        stokSekarang[id] = stok;
      }

      // ===== 3. Tentukan id, kode, dan nomor antrian =====
      final id = ((snapId.data()?['last'] as int?) ?? 0) + 1;
      final urut = ((snapHari.data()?['last'] as int?) ?? 0) + 1;
      final kode = 'TRX-$tanggalRingkas-${urut.toString().padLeft(3, '0')}';

      final ambilNomorBaru = nomorAntrianPesanan == null;
      final antrian = ambilNomorBaru
          ? ((snapAntrian.data()?['last'] as int?) ?? 0) + 1
          : nomorAntrianPesanan;

      // ===== 4. TULIS =====
      tx.set(refCounterId, {'last': id});
      tx.set(refCounterHari, {'last': urut});
      if (ambilNomorBaru) {
        tx.set(refAntrian, {'last': antrian, 'tanggal': hari});
      }

      final dataItem = <Map<String, dynamic>>[];
      final hasilItem = <TransactionItemModel>[];

      for (final item in items) {
        final menuId = item.menu.id!;

        dataItem.add({
          'menu_id': menuId,
          'nama_menu': item.menu.nama,
          'harga_satuan': item.menu.hargaJual,
          'harga_modal': item.menu.hargaModal,
          'qty': item.qty,
          'subtotal': item.subtotal,
        });

        tx.update(Fs.menus.doc('$menuId'), {
          'stok_porsi': stokSekarang[menuId]! - item.qty,
        });

        hasilItem.add(TransactionItemModel(
          namaMenu: item.menu.nama,
          hargaSatuan: item.menu.hargaJual,
          hargaModal: item.menu.hargaModal,
          qty: item.qty,
          subtotal: item.subtotal,
        ));
      }

      tx.set(Fs.transaksi.doc('$id'), {
        'id': id,
        'kode': kode,
        'kasir_uid': Fs.uidKasir,
        'tanggal': Timestamp.fromDate(sekarang),
        'tipe_pesanan': 'Makan di Tempat',
        'metode_bayar': 'Tunai',
        'total': total,
        'uang_diterima': uangDiterima,
        'kembalian': kembalian,
        'nomor_antrian': antrian,
        'tanggal_antrian': hari,
        'items': dataItem,
      });

      return TransactionModel(
        id: id,
        kode: kode,
        tanggal: sekarang,
        tipePesanan: 'Makan di Tempat',
        metodeBayar: 'Tunai',
        total: total,
        uangDiterima: uangDiterima,
        kembalian: kembalian,
        items: hasilItem,
        nomorAntrian: antrian,
      );
    });
  }
}