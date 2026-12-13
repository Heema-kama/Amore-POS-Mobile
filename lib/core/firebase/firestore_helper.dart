import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Fs {
  Fs._();

  static final FirebaseFirestore db = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get kategori =>
      db.collection('categories');
  static CollectionReference<Map<String, dynamic>> get menus =>
      db.collection('menus');
  static CollectionReference<Map<String, dynamic>> get transaksi =>
      db.collection('transactions');
  static CollectionReference<Map<String, dynamic>> get pengeluaran =>
      db.collection('expenses');
  static CollectionReference<Map<String, dynamic>> get stokLog =>
      db.collection('stock_logs');

  // Dokumen penghitung: counters/<nama> berisi {last: angka}
  static DocumentReference<Map<String, dynamic>> counter(String nama) =>
      db.collection('counters').doc(nama);

  // uid akun kasir yang sedang login (dicatat di setiap data)
  static String? get uidKasir => FirebaseAuth.instance.currentUser?.uid;

  // Mengambil nomor id berikutnya (1, 2, 3, ...) secara aman
  static Future<int> idBerikut(String nama) {
    final ref = counter(nama);
    return db.runTransaction<int>((tx) async {
      final snap = await tx.get(ref);
      final terakhir = (snap.data()?['last'] as int?) ?? 0;
      final baru = terakhir + 1;
      tx.set(ref, {'last': baru});
      return baru;
    });
  }
}