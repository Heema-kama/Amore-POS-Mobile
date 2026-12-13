import 'package:flutter/material.dart';
import '../../menu/models/category_model.dart';
import '../../menu/models/menu_model.dart';
import '../../menu/repositories/menu_repository.dart';
import '../models/status_stok.dart';
import '../repositories/stok_repository.dart';

class StokProvider extends ChangeNotifier {
  final _menuRepo = MenuRepository();
  final _repo = StokRepository();

  List<MenuModel> _semua = [];
  List<CategoryModel> kategori = [];

  int? kategoriDipilih;      // null = semua kategori
  StatusStok? statusDipilih; // null = semua status
  String kataKunci = '';
  bool isLoading = false;

  int get totalMenu => _semua.length;
  int hitung(StatusStok s) => _semua.where((m) => m.status == s).length;

  List<MenuModel> get daftarTampil {
    return _semua.where((m) {
      final cocokKategori =
          kategoriDipilih == null || m.categoryId == kategoriDipilih;
      final cocokStatus = statusDipilih == null || m.status == statusDipilih;
      final cocokNama =
          m.nama.toLowerCase().contains(kataKunci.toLowerCase());
      return cocokKategori && cocokStatus && cocokNama;
    }).toList();
  }

  Future<void> muat() async {
    if (_semua.isEmpty) {
      isLoading = true;
      notifyListeners();
    }

    kategori = await _menuRepo.getKategori();
    _semua = await _menuRepo.getMenu();

    isLoading = false;
    notifyListeners();
  }

  void pilihKategori(int? id) {
    kategoriDipilih = id;
    notifyListeners();
  }

  void pilihStatus(StatusStok? s) {
    statusDipilih = s;
    notifyListeners();
  }

  void cari(String teks) {
    kataKunci = teks;
    notifyListeners();
  }

  // selisih positif = tambah stok, negatif = kurangi stok
  Future<void> ubahStok({
    required MenuModel menu,
    required int selisih,
    required int userId,
  }) async {
    await _repo.ubahStok(menuId: menu.id!, userId: userId, selisih: selisih);
    await muat();
  }
}