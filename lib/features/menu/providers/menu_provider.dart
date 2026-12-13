import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../models/menu_model.dart';
import '../repositories/menu_repository.dart';

class MenuProvider extends ChangeNotifier {
  final _repo = MenuRepository();

  List<MenuModel> _semua = [];
  List<CategoryModel> kategori = [];
  int? kategoriDipilih; // null = Semua
  List<MenuModel> get semua => _semua;
  String kataKunci = '';
  bool isLoading = false;

  int get totalMenu => _semua.length;

  // Daftar yang tampil setelah dicari dan difilter
  List<MenuModel> get menuTampil {
    return _semua.where((m) {
      final cocokKategori =
          kategoriDipilih == null || m.categoryId == kategoriDipilih;
      final cocokNama =
          m.nama.toLowerCase().contains(kataKunci.toLowerCase());
      return cocokKategori && cocokNama;
    }).toList();
  }

  Future<void> muat() async {
    if (_semua.isEmpty) {
      isLoading = true;
      notifyListeners();
    }

    kategori = await _repo.getKategori();
    _semua = await _repo.getMenu();

    isLoading = false;
    notifyListeners();
  }
  void pilihKategori(int? id) {
    kategoriDipilih = id;
    notifyListeners();
  }

  void cari(String teks) {
    kataKunci = teks;
    notifyListeners();
  }

  Future<void> simpan(MenuModel m) async {
    if (m.id == null) {
      await _repo.tambah(m);
    } else {
      await _repo.ubah(m);
    }
    await muat();
  }

  Future<void> hapus(int id) async {
    await _repo.hapus(id);
    await muat();
  }
}
