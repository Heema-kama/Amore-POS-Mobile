class UserModel {
  final int id;       // SEMENTARA: id akun di SQLite lokal (dipakai tabel transaksi, dll.)
  final String? uid;  // id akun di Firebase
  final String username; // diisi email
  final String? nama;

  UserModel({required this.id, this.uid, required this.username, this.nama});

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int,
      username: map['username'] as String,
      nama: map['nama'] as String?,
    );
  }
}