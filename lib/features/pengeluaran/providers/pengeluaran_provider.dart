import 'package:flutter/material.dart';
import '../models/pengeluaran_model.dart';
import '../repositories/pengeluaran_repository.dart';

enum RentangPengeluaran { hariIni, minggu, bulanIni }

extension RentangLabel on RentangPengeluaran {
  String get label => switch (this) {
        RentangPengeluaran.hariIni => 'Hari Ini',
        RentangPengeluaran.minggu => '7 Hari',
        RentangPengeluaran.bulanIni => 'Bulan Ini',
      };
}

class PengeluaranProvider extends ChangeNotifier {
  final _repo = PengeluaranRepository();

  RentangPengeluaran rentang = RentangPengeluaran.hariIni;
  List<PengeluaranModel> data = [];
  int total = 0;

  (DateTime, DateTime) _hitungRentang() {
    final n = DateTime.now();
    final hariIni = DateTime(n.year, n.month, n.day);
    final dari = switch (rentang) {
      RentangPengeluaran.hariIni => hariIni,
      RentangPengeluaran.minggu => hariIni.subtract(const Duration(days: 6)),
      RentangPengeluaran.bulanIni => DateTime(n.year, n.month, 1),
    };
    return (dari, hariIni);
  }

  Future<void> muat() async {
    final (dari, sampai) = _hitungRentang();
    data = await _repo.ambil(dari, sampai);
    total = await _repo.total(dari, sampai);
    notifyListeners();
  }

  Future<void> pilih(RentangPengeluaran r) {
    rentang = r;
    return muat();
  }

  Future<void> tambah({
    required DateTime tanggal,
    required String kategori,
    required String keterangan,
    required int jumlah,
    required int userId,
  }) async {
    await _repo.tambah(
      tanggal: tanggal,
      kategori: kategori,
      keterangan: keterangan,
      jumlah: jumlah,
      userId: userId,
    );
    await muat();
  }

  Future<void> hapus(int id) async {
    await _repo.hapus(id);
    await muat();
  }
}