import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class LogoAmore extends StatelessWidget {
  final double ukuran;
  const LogoAmore({super.key, this.ukuran = 80});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo_baru.png',
      width: ukuran,
      height: ukuran,
      fit: BoxFit.contain,
      // Jika file logo tidak ditemukan, tampil ikon cadangan (aplikasi tidak error)
      errorBuilder: (_, __, ___) => Icon(
        Icons.ramen_dining,
        size: ukuran * 0.7,
        color: AppColors.primary,
      ),
    );
  }
}