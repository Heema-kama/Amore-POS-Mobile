import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class AuthRepository {
  final _auth = FirebaseAuth.instance;

  Future<UserModel?> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _dariFirebase(cred.user);
  }

  UserModel? pulihkanSesi() => _dariFirebase(_auth.currentUser);

  Future<void> logout() => _auth.signOut();

  UserModel? _dariFirebase(User? u) {
    if (u == null || u.isAnonymous) return null;
    return UserModel(
      id: 1, // SEMENTARA, sampai tabel lokal dipindah ke Firestore
      uid: u.uid,
      username: u.email ?? '',
      nama: u.displayName ?? 'Kasir',
    );
  }

  // Mengembalikan null jika berhasil, atau pesan error jika gagal
  Future<String?> gantiPassword({
    required String lama,
    required String baru,
  }) async {
    final u = _auth.currentUser;
    if (u == null || u.email == null) {
      return 'Sesi login tidak ditemukan. Silakan login ulang.';
    }
    try {
      // Firebase meminta konfirmasi password lama sebelum mengganti
      final cred = EmailAuthProvider.credential(
        email: u.email!,
        password: lama,
      );
      await u.reauthenticateWithCredential(cred);
      await u.updatePassword(baru);
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'wrong-password':
        case 'invalid-credential':
          return 'Password lama salah.';
        case 'weak-password':
          return 'Password baru terlalu lemah. Gunakan minimal 6 karakter.';
        case 'requires-recent-login':
          return 'Silakan login ulang, lalu coba lagi.';
        case 'network-request-failed':
          return 'Tidak ada koneksi internet.';
        default:
          return 'Gagal mengganti password (${e.code}).';
      }
    }
  }

  // Untuk "Lupa password?" di layar login
  Future<String?> kirimResetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-email':
          return 'Format email tidak valid.';
        case 'network-request-failed':
          return 'Tidak ada koneksi internet.';
        default:
          return 'Gagal mengirim email (${e.code}).';
      }
    }
  }
}