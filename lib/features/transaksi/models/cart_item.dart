import '../../menu/models/menu_model.dart';

class CartItem {
  final MenuModel menu;
  int qty;

  CartItem({required this.menu, this.qty = 1});

  int get subtotal => menu.hargaJual * qty;
}