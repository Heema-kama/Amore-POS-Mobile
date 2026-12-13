import '../../menu/models/menu_model.dart';

// Satu baris di keranjang (belum disimpan ke database)
class CartItem {
  final MenuModel menu;
  int qty;

  CartItem({required this.menu, this.qty = 1});

  int get subtotal => menu.hargaJual * qty;
}