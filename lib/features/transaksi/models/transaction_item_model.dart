class TransactionItemModel {
  final String namaMenu;
  final int hargaSatuan;
  final int hargaModal;
  final int qty;
  final int subtotal;

  TransactionItemModel({
    required this.namaMenu,
    required this.hargaSatuan,
    required this.hargaModal,
    required this.qty,
    required this.subtotal,
  });
}