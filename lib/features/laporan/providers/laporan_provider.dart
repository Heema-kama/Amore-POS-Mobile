import 'package:flutter/material.dart';
import '../../transaksi/models/transaction_model.dart';
import '../models/ringkasan_laporan.dart';
import '../repositories/laporan_repository.dart';
import '../../pengeluaran/repositories/pengeluaran_repository.dart';

enum PresetLaporan { hariIni, minggu, bulanIni, tahunIni, manual }

extension PresetLabel on PresetLaporan {
  String get label => switch (this) {
        PresetLaporan.hariIni => 'Hari Ini',
        PresetLaporan.minggu => '7 Hari',
        PresetLaporan.bulanIni => 'Bulan Ini',
        PresetLaporan.tahunIni => 'Tahun Ini',
        PresetLaporan.manual => 'Manual',
      };
}

class LaporanProvider extends ChangeNotifier {
  final _repo = LaporanRepository();
  final _repoPengeluaran = PengeluaranRepository();
  PresetLaporan preset = PresetLaporan.minggu;
  DateTime dari = DateTime.now();
  DateTime sampai = DateTime.now();

  List<TransactionModel> data = [];
  RingkasanLaporan ringkasan = RingkasanLaporan.dari([]);

  bool isLoading = false;
  bool sudahDitampilkan = false;
  String? error;

  LaporanProvider() {
    _hitungRentang(PresetLaporan.minggu);
  }

  void _hitungRentang(PresetLaporan p) {
    final n = DateTime.now();
    final hariIni = DateTime(n.year, n.month, n.day);
    sampai = hariIni;
    dari = switch (p) {
      PresetLaporan.hariIni => hariIni,
      PresetLaporan.minggu => hariIni.subtract(const Duration(days: 6)),
      PresetLaporan.bulanIni => DateTime(n.year, n.month, 1),
      PresetLaporan.tahunIni => DateTime(n.year, 1, 1),
      PresetLaporan.manual => dari,
    };
  }

  // Tombol cepat: langsung menampilkan laporan
  Future<void> pilihPreset(PresetLaporan p) {
    preset = p;
    _hitungRentang(p);
    return tampilkan();
  }

  // Tanggal manual: menunggu tombol "Lihat Laporan"
  void aturManual({required DateTime dari, required DateTime sampai}) {
    preset = PresetLaporan.manual;
    this.dari = DateTime(dari.year, dari.month, dari.day);
    this.sampai = DateTime(sampai.year, sampai.month, sampai.day);
    error = null;
    notifyListeners();
  }

  Future<void> tampilkan() async {
    // Validasi tanggal
    if (dari.isAfter(sampai)) {
      error = 'Tanggal mulai tidak boleh setelah tanggal akhir.';
      notifyListeners();
      return;
    }

    error = null;
    isLoading = true;
    notifyListeners();

    data = await _repo.ambil(dari, sampai);
    final pengeluaran = await _repoPengeluaran.total(dari, sampai);
    ringkasan = RingkasanLaporan.dari(data, pengeluaran: pengeluaran);
    sudahDitampilkan = true;

    isLoading = false;
    notifyListeners();
  }
}