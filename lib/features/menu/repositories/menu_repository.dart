import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firestore_helper.dart';
import '../models/category_model.dart';
import '../models/menu_model.dart';

class MenuRepository {
  // Modal bahan disimpan terpisah dan hanya boleh dibaca staf
  static CollectionReference<Map<String, dynamic>> get _modal =>
      Fs.db.collection('modal_menu');

  Future<List<CategoryModel>> getKategori() async {
    final snap = await Fs.kategori.get();
    final hasil = snap.docs.map((d) => CategoryModel.fromMap(d.data())).toList();
    hasil.sort((a, b) => a.id.compareTo(b.id));
    return hasil;
  }

  // Hanya menu yang belum dihapus
  Future<List<MenuModel>> getMenu() async {
    final kategori = await getKategori();
    final namaKategori = {for (final k in kategori) k.id: k.nama};

    // Modal diambil dari koleksi terpisah, lalu digabung ke data menu
    final snapModal = await _modal.get();
    final modal = {
      for (final d in snapModal.docs)
        d.id: (d.data()['harga_modal'] as num?)?.toInt() ?? 0,
    };

    final snap = await Fs.menus.where('is_active', isEqualTo: 1).get();
    final hasil = snap.docs.map((d) {
      final data = Map<String, dynamic>.from(d.data());
      data['kategori_nama'] = namaKategori[data['category_id']];
      data['harga_modal'] = modal[d.id] ?? 0;
      return MenuModel.fromMap(data);
    }).toList();

    hasil.sort((a, b) => a.nama.compareTo(b.nama));
    return hasil;
  }

  Future<void> tambah(MenuModel m) async {
    final id = await Fs.idBerikut('menus');
    final batch = Fs.db.batch();

    batch.set(Fs.menus.doc('$id'), {
      'id': id,
      'category_id': m.categoryId,
      'nama': m.nama,
      'harga_jual': m.hargaJual,
      'foto': m.foto,
      'stok_porsi': 0,
      'stok_maks': 50,
      'batas_minimum': 15,
      'is_active': 1,
    });
    batch.set(_modal.doc('$id'), {'harga_modal': m.hargaModal});

    await batch.commit();
  }

  Future<void> ubah(MenuModel m) async {
    final batch = Fs.db.batch();

    batch.update(Fs.menus.doc('${m.id}'), {
      'category_id': m.categoryId,
      'nama': m.nama,
      'harga_jual': m.hargaJual,
      'foto': m.foto,
      // Menghapus field modal lama dari dokumen menu (jika masih ada)
      'harga_modal': FieldValue.delete(),
    });
    batch.set(_modal.doc('${m.id}'), {'harga_modal': m.hargaModal});

    await batch.commit();
  }

  // "Hapus" = disembunyikan, supaya laporan lama tetap utuh
  Future<void> hapus(int id) async {
    await Fs.menus.doc('$id').update({'is_active': 0});
  }
}