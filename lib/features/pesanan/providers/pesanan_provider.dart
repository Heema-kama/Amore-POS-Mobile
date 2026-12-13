import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../transaksi/models/transaction_model.dart';
import '../models/pesanan_model.dart';
import '../repositories/pesanan_repository.dart';

class PesananProvider extends ChangeNotifier {
  final _repo = PesananRepository();

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _langganan;
  List<PesananModel> _semua = [];
  bool _sudahDasar = false;

  bool memuat = true;
  String? error;

  void Function(PesananModel pesanan)? onPesananBaru;

  List<PesananModel> get masuk => _ambil(StatusPesanan.menunggu);
  List<PesananModel> get diproses => _ambil(StatusPesanan.diproses);
  List<PesananModel> get diterima => _ambil(StatusPesanan.diterima);

  List<PesananModel> _ambil(String status) {
    final hasil = _semua.where((p) => p.status == status).toList();
    hasil.sort((a, b) {
      final wa = a.waktu;
      final wb = b.waktu;
      if (wa == null || wb == null) return 0;
      return wa.compareTo(wb);
    });
    return hasil;
  }

  void mulai() {
    if (_langganan != null) return;
    memuat = true;
    error = null;
    _sudahDasar = false;

    _langganan = _repo.dengarkanAktif().listen(
      (snap) {
        _semua = snap.docs.map(PesananModel.fromDoc).toList();

        if (!snap.metadata.isFromCache) {
          if (_sudahDasar) {
            for (final c in snap.docChanges) {
              if (c.type == DocumentChangeType.added) {
                final p = PesananModel.fromDoc(c.doc);
                if (p.status == StatusPesanan.menunggu) onPesananBaru?.call(p);
              }
            }
          }
          _sudahDasar = true;
        }

        memuat = false;
        error = null;
        notifyListeners();
      },
      onError: (e) {
        error = 'Tidak dapat memuat pesanan. Periksa internet Anda.\n$e';
        memuat = false;
        notifyListeners();
      },
    );
  }

  void berhenti() {
    _langganan?.cancel();
    _langganan = null;
    _semua = [];
    _sudahDasar = false;
  }

  @override
  void dispose() {
    _langganan?.cancel();
    super.dispose();
  }

  // Mengembalikan pesan error, atau null jika berhasil
  Future<String?> _jalankan(Future<void> Function() aksi) async {
    try {
      await aksi();
      return null;
    } on PesananException catch (e) {
      return e.pesan;
    } catch (e) {
      return 'Gagal: $e';
    }
  }

  Future<String?> terima(PesananModel p) => _jalankan(() => _repo.terima(p.id));
  Future<String?> tolak(PesananModel p) => _jalankan(() => _repo.tolak(p.id));
  Future<String?> tandaiDiterima(PesananModel p) =>
      _jalankan(() => _repo.tandaiDiterima(p.id));
  Future<String?> batalkan(PesananModel p) =>
      _jalankan(() => _repo.batalkan(p.id));

  // Error dilempar ke halaman pembayaran agar bisa ditampilkan di sana
  Future<TransactionModel> bayar({
    required PesananModel pesanan,
    required int uangDiterima,
  }) {
    return _repo.bayar(pesananId: pesanan.id, uangDiterima: uangDiterima);
  }
}