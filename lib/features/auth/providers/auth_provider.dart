import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';
import '../../../core/database/seeder.dart';

class AuthProvider extends ChangeNotifier {
  final _repo = AuthRepository();

  UserModel? user;
  bool isLoading = false;
  String? error;

  bool get sudahLogin => user != null;

  Future<bool> login(String email, String password) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      user = await _repo.login(email, password);
      user = await _repo.login(email, password);
      if (user != null) await Seeder.run();
    } on FirebaseAuthException catch (e) {
      user = null;
      error = _pesanError(e.code);
    } catch (e) {
      user = null;
      error = 'Terjadi kesalahan: $e';
    }

    isLoading = false;
    notifyListeners();
    return user != null;
  }

    Future<bool> pulihkanSesi() async {
    user = _repo.pulihkanSesi();
    if (user != null) await Seeder.run();
    notifyListeners();
    return user != null;
  }

  Future<String?> gantiPassword({
    required String lama,
    required String baru,
  }) {
    return _repo.gantiPassword(lama: lama, baru: baru);
  }

  Future<String?> kirimResetPassword(String email) {
    return _repo.kirimResetPassword(email);
  }

  Future<void> logout() async {
    user = null;
    error = null;
    await _repo.logout();
    notifyListeners();
  }

  void hapusError() {
    error = null;
    notifyListeners();
  }

  String _pesanError(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Email atau password salah. Silakan coba lagi.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun ini dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa menit lagi.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      default:
        return 'Login gagal ($code).';
    }
  }
}