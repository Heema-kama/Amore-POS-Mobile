import 'package:flutter/material.dart';
import '../models/dashboard_data.dart';
import '../repositories/dashboard_repository.dart';

class DashboardProvider extends ChangeNotifier {
  final _repo = DashboardRepository();

  DashboardData data = DashboardData.kosong();
  bool isLoading = false;

  Future<void> muat() async {
    if (data.tujuhHari.isEmpty) {
      isLoading = true;
      notifyListeners();
    }

    data = await _repo.ambil();

    isLoading = false;
    notifyListeners();
  }
}