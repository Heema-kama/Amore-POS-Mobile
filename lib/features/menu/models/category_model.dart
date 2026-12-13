class CategoryModel {
  final int id;
  final String nama;

  CategoryModel({required this.id, required this.nama});

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(id: map['id'] as int, nama: map['nama'] as String);
  }
}