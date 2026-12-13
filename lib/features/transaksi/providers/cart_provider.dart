import 'package:flutter/material.dart';
import '../../menu/models/menu_model.dart';
import '../models/cart_item.dart';
import '../models/transaction_model.dart';
import '../repositories/transaksi_repository.dart';

class CartProvider extends ChangeNotifier {
  final _repo = TransaksiRepository();
  final Map<int, CartItem> _items = {}; // kunci: id menu

  List<CartItem> get items => _items.values.toList();
  bool get kosong => _items.isEmpty;
  int get totalItem => _items.values.fold(0, (s, i) => s + i.qty);
  int get total => _items.values.fold(0, (s, i) => s + i.subtotal);

  int qtyDari(MenuModel m) => _items[m.id]?.qty ?? 0;

  // Mengembalikan false jika stok tidak cukup
  bool tambah(MenuModel m) {
    final id = m.id!;
    if (qtyDari(m) >= m.stokPorsi) return false;

    if (_items.containsKey(id)) {
      _items[id]!.qty++;
    } else {
      _items[id] = CartItem(menu: m);
    }
    notifyListeners();
    return true;
  }

  // Jika qty tinggal 1 lalu dikurangi, item dihapus dari keranjang
  void kurang(MenuModel m) {
    final id = m.id!;
    final item = _items[id];
    if (item == null) return;

    if (item.qty > 1) {
      item.qty--;
    } else {
      _items.remove(id);
    }
    notifyListeners();
  }

  void kosongkan() {
    _items.clear();
    notifyListeners();
  }

    Future<TransactionModel> bayar({
    required int userId,
    required int uangDiterima,
  }) async {
    final hasil = await _repo.simpan(
      userId: userId,
      items: items,
      uangDiterima: uangDiterima,
    );
    kosongkan();
    return hasil;
  }
}