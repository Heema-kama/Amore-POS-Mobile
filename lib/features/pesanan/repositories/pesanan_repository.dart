import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firestore_helper.dart';
import '../../../core/utils/format_tanggal.dart';
import '../../transaksi/models/transaction_item_model.dart';
import '../../transaksi/models/transaction_model.dart';
import '../models/pesanan_model.dart';

class PesananException implements Exception {
  final String pesan;
  PesananException(this.pesan);

  @override
  String toString() => pesan;
}

class PesananRepository {
  CollectionReference<Map<String, dynamic>> get _koleksi =>
      Fs.db.collection('pesanan');

  // Modal bahan disimpan terpisah dan hanya boleh dibaca staf
  CollectionReference<Map<String, dynamic>> get _modal =>
      Fs.db.collection('modal_menu');

  // Hanya pesanan yang masih aktif. Pesanan selesai tidak ikut dibaca.
  Stream<QuerySnapshot<Map<String, dynamic>>> dengarkanAktif() {
    return _koleksi.where('status', whereIn: StatusPesanan.aktif).snapshots();
  }

  // Menjumlahkan qty per menu. Mode ketat menolak data yang tidak masuk akal.
  Map<String, int> _kumpulkan(dynamic items, {required bool ketat}) {
    final hasil = <String, int>{};
    for (final raw in (items as List?) ?? const []) {
      final m = Map<String, dynamic>.from(raw as Map);
      final id = '${m['menu_id']}';
      final qty = (m['qty'] as num?)?.toInt() ?? 0;
      if (ketat && (id.isEmpty || id == 'null' || qty < 1 || qty > 99)) {
        throw PesananException(
            'Isi pesanan tidak valid. Sebaiknya pesanan ini ditolak.');
      }
      if (qty > 0) hasil[id] = (hasil[id] ?? 0) + qty;
    }
    return hasil;
  }

  // TERIMA: cek stok, hitung ulang harga dari database, kurangi stok,
  // beri nomor antrian, ubah status menjadi Diproses.
  Future<void> terima(String pesananId) {
    final ref = _koleksi.doc(pesananId);
    final hari = tanggalHariSql(DateTime.now()).replaceAll('-', '');
    final refAntrian = Fs.counter('antrian-$hari');

    return Fs.db.runTransaction<void>((tx) async {
      // ===== 1. BACA =====
      final snap = await tx.get(ref);
      final data = snap.data();
      if (data == null) throw PesananException('Pesanan tidak ditemukan.');
      if (data['status'] != StatusPesanan.menunggu) {
        throw PesananException(
            'Pesanan ini sudah diproses di perangkat lain.');
      }

      final qtyPerMenu = _kumpulkan(data['items'], ketat: true);
      if (qtyPerMenu.isEmpty) {
        throw PesananException('Pesanan kosong. Sebaiknya ditolak.');
      }

      final snapMenu = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      for (final id in qtyPerMenu.keys) {
        snapMenu[id] = await tx.get(Fs.menus.doc(id));
      }
      final snapAntrian = await tx.get(refAntrian);

      // ===== 2. CEK dan HITUNG ULANG dari harga di database =====
      var subtotal = 0;
      final itemBaru = <Map<String, dynamic>>[];
      final stokBaru = <String, int>{};

      for (final e in qtyPerMenu.entries) {
        final m = snapMenu[e.key]!.data();
        if (m == null || m['is_active'] != 1) {
          throw PesananException(
              'Ada menu yang sudah tidak tersedia. Sebaiknya pesanan ditolak.');
        }
        final stok = (m['stok_porsi'] as num?)?.toInt() ?? 0;
        if (stok < e.value) {
          throw PesananException(
              'Stok ${m['nama']} tidak cukup (sisa $stok porsi, dipesan ${e.value}).');
        }

        final harga = (m['harga_jual'] as num?)?.toInt() ?? 0;
        final sub = harga * e.value;
        subtotal += sub;
        stokBaru[e.key] = stok - e.value;

        itemBaru.add({
          'menu_id': e.key,
          'nama': m['nama'],
          'harga': harga,
          'qty': e.value,
          'subtotal': sub,
        });
      }

      final pajak = (data['pajak'] as num?)?.toDouble() ?? 0;
      final layanan = (data['biaya_layanan'] as num?)?.toInt() ?? 0;
      final total = (subtotal + subtotal * pajak / 100 + layanan).truncate();
      final nomor = ((snapAntrian.data()?['last'] as num?)?.toInt() ?? 0) + 1;

      // ===== 3. TULIS =====
      tx.set(refAntrian, {'last': nomor});
      for (final e in stokBaru.entries) {
        tx.update(Fs.menus.doc(e.key), {'stok_porsi': e.value});
      }
      tx.update(ref, {
        'status': StatusPesanan.diproses,
        'nomor_antrian': nomor,
        'items': itemBaru,
        'subtotal': subtotal,
        'total_web': (data['total'] as num?)?.toInt() ?? 0,
        'total': total,
        'diproses_oleh': Fs.uidKasir,
        'waktu_diproses': FieldValue.serverTimestamp(),
      });
    });
  }

  // Ubah status biasa (tanpa mengubah stok)
  Future<void> _ubahStatus(
    String id, {
    required String dari,
    required String ke,
    required String kolomWaktu,
  }) {
    final ref = _koleksi.doc(id);
    return Fs.db.runTransaction<void>((tx) async {
      final snap = await tx.get(ref);
      if (snap.data()?['status'] != dari) {
        throw PesananException(
            'Status pesanan sudah berubah di perangkat lain. Muat ulang daftar.');
      }
      tx.update(ref, {
        'status': ke,
        kolomWaktu: FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> tolak(String id) => _ubahStatus(id,
      dari: StatusPesanan.menunggu,
      ke: StatusPesanan.ditolak,
      kolomWaktu: 'waktu_selesai');

  Future<void> tandaiDiterima(String id) => _ubahStatus(id,
      dari: StatusPesanan.diproses,
      ke: StatusPesanan.diterima,
      kolomWaktu: 'waktu_diterima');

  // BATALKAN: pesanan yang sudah diproses dibatalkan, stok dikembalikan.
  Future<void> batalkan(String id) {
    final ref = _koleksi.doc(id);

    return Fs.db.runTransaction<void>((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data();
      if (data == null || data['status'] != StatusPesanan.diproses) {
        throw PesananException(
            'Status pesanan sudah berubah di perangkat lain. Muat ulang daftar.');
      }

      final qtyPerMenu = _kumpulkan(data['items'], ketat: false);
      final snapMenu = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      for (final menuId in qtyPerMenu.keys) {
        snapMenu[menuId] = await tx.get(Fs.menus.doc(menuId));
      }

      for (final e in qtyPerMenu.entries) {
        final m = snapMenu[e.key]!.data();
        if (m == null) continue;
        final stok = (m['stok_porsi'] as num?)?.toInt() ?? 0;
        tx.update(Fs.menus.doc(e.key), {'stok_porsi': stok + e.value});
      }

      tx.update(ref, {
        'status': StatusPesanan.dibatalkan,
        'waktu_selesai': FieldValue.serverTimestamp(),
      });
    });
  }

  // BAYAR: pesanan yang sudah Diterima dibayar tunai, lalu dicatat sebagai
  // transaksi. Stok TIDAK dikurangi lagi karena sudah dikurangi saat diterima.
  Future<TransactionModel> bayar({
    required String pesananId,
    required int uangDiterima,
  }) {
    final ref = _koleksi.doc(pesananId);
    final sekarang = DateTime.now();
    final tanggalRingkas = tanggalHariSql(sekarang).replaceAll('-', '');
    final refCounterId = Fs.counter('transactions');
    final refCounterHari = Fs.counter('trx-$tanggalRingkas');

    return Fs.db.runTransaction<TransactionModel>((tx) async {
      // ===== 1. BACA =====
      final snap = await tx.get(ref);
      final data = snap.data();
      if (data == null || data['status'] != StatusPesanan.diterima) {
        throw PesananException(
            'Pesanan ini belum berstatus Diterima atau sudah dibayar.');
      }

      final total = (data['total'] as num?)?.toInt() ?? 0;
      if (total <= 0) throw PesananException('Total pesanan tidak valid.');
      if (uangDiterima < total) {
        throw PesananException('Uang yang diterima kurang dari total.');
      }

      final itemPesanan = ((data['items'] as List?) ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      final modal = <String, int>{};
      for (final m in itemPesanan) {
        final id = '${m['menu_id']}';
        if (modal.containsKey(id)) continue;
        final s = await tx.get(_modal.doc(id));
        modal[id] = (s.data()?['harga_modal'] as num?)?.toInt() ?? 0;
      }

      final snapId = await tx.get(refCounterId);
      final snapHari = await tx.get(refCounterHari);

      // ===== 2. Tentukan id dan kode transaksi =====
      final id = ((snapId.data()?['last'] as num?)?.toInt() ?? 0) + 1;
      final urut = ((snapHari.data()?['last'] as num?)?.toInt() ?? 0) + 1;
      final kode = 'TRX-$tanggalRingkas-${urut.toString().padLeft(3, '0')}';
      final kembalian = uangDiterima - total;

      // ===== 3. TULIS =====
      tx.set(refCounterId, {'last': id});
      tx.set(refCounterHari, {'last': urut});

      final dataItem = <Map<String, dynamic>>[];
      final hasilItem = <TransactionItemModel>[];

      for (final m in itemPesanan) {
        final menuId = '${m['menu_id']}';
        final harga = (m['harga'] as num?)?.toInt() ?? 0;
        final qty = (m['qty'] as num?)?.toInt() ?? 0;
        final sub = (m['subtotal'] as num?)?.toInt() ?? harga * qty;
        final hpp = modal[menuId] ?? 0;
        final nama = (m['nama'] as String?) ?? '-';

        dataItem.add({
          'menu_id': int.tryParse(menuId) ?? menuId,
          'nama_menu': nama,
          'harga_satuan': harga,
          'harga_modal': hpp,
          'qty': qty,
          'subtotal': sub,
        });

        hasilItem.add(TransactionItemModel(
          namaMenu: nama,
          hargaSatuan: harga,
          hargaModal: hpp,
          qty: qty,
          subtotal: sub,
        ));
      }

      tx.set(Fs.transaksi.doc('$id'), {
        'id': id,
        'kode': kode,
        'kasir_uid': Fs.uidKasir,
        'tanggal': Timestamp.fromDate(sekarang),
        'tipe_pesanan': 'Pesanan Web',
        'metode_bayar': 'Tunai',
        'total': total,
        'uang_diterima': uangDiterima,
        'kembalian': kembalian,
        'items': dataItem,
        'pesanan_id': pesananId,
        'nama_pembeli': data['nama_pembeli'],
        'nomor_antrian': data['nomor_antrian'],
      });

      tx.update(ref, {
        'status': StatusPesanan.dibayar,
        'transaksi_id': id,
        'transaksi_kode': kode,
        'waktu_dibayar': FieldValue.serverTimestamp(),
      });

      return TransactionModel(
        id: id,
        kode: kode,
        tanggal: sekarang,
        tipePesanan: 'Pesanan Web',
        metodeBayar: 'Tunai',
        total: total,
        uangDiterima: uangDiterima,
        kembalian: kembalian,
        items: hasilItem,
      );
    });
  }
}