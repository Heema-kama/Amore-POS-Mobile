class MenuModel {
  final int? id; // null = menu baru, belum punya id
  final int categoryId;
  final String? kategoriNama;
  final String nama;
  final int hargaJual;
  final int hargaModal;
  final String? foto;
  final int stokPorsi;
  final int stokMaks;
  final int batasMinimum;
  final bool isActive;

  MenuModel({
    this.id,
    required this.categoryId,
    this.kategoriNama,
    required this.nama,
    required this.hargaJual,
    this.hargaModal = 0,
    this.foto,
    this.stokPorsi = 0,
    this.stokMaks = 50,
    this.batasMinimum = 15,
    this.isActive = true,
  });

  factory MenuModel.fromMap(Map<String, dynamic> m) {
    return MenuModel(
      id: m['id'] as int,
      categoryId: m['category_id'] as int,
      kategoriNama: m['kategori_nama'] as String?,
      nama: m['nama'] as String,
      hargaJual: m['harga_jual'] as int,
      hargaModal: (m['harga_modal'] as int?) ?? 0,
      foto: m['foto'] as String?,
      stokPorsi: m['stok_porsi'] as int,
      stokMaks: m['stok_maks'] as int,
      batasMinimum: m['batas_minimum'] as int,
      isActive: (m['is_active'] as int) == 1,
    );
  }
}