import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../menu/models/menu_model.dart';

enum StatusStok { aman, menipis, habis }

StatusStok hitungStatus(int stok, int batasMinimum) {
  if (stok <= 0) return StatusStok.habis;
  if (stok <= batasMinimum) return StatusStok.menipis;
  return StatusStok.aman;
}

extension StatusStokInfo on StatusStok {
  String get label => switch (this) {
        StatusStok.aman => 'Aman',
        StatusStok.menipis => 'Menipis',
        StatusStok.habis => 'Habis',
      };

  Color get warna => switch (this) {
        StatusStok.aman => AppColors.primaryDark,
        StatusStok.menipis => const Color(0xFFD97706),
        StatusStok.habis => AppColors.error,
      };
}

// Supaya bisa menulis: menu.status
extension MenuStok on MenuModel {
  StatusStok get status => hitungStatus(stokPorsi, batasMinimum);
}