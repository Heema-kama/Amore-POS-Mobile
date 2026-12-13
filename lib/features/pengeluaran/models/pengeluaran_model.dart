import 'package:flutter/material.dart';

// Pilihan kategori beserta ikonnya
const kategoriPengeluaran = <String, IconData>{
  'Bahan Dapur': Icons.restaurant_outlined,
  'Gas': Icons.local_fire_department_outlined,
  'Kemasan': Icons.inventory_2_outlined,
  'Listrik & Air': Icons.bolt_outlined,
  'Upah': Icons.groups_outlined,
  'Lainnya': Icons.more_horiz,
};

class PengeluaranModel {
  final int id;
  final DateTime tanggal;
  final String kategori;
  final String keterangan;
  final int jumlah;

  PengeluaranModel({
    required this.id,
    required this.tanggal,
    required this.kategori,
    required this.keterangan,
    required this.jumlah,
  });

  factory PengeluaranModel.fromMap(Map<String, dynamic> m) {
    return PengeluaranModel(
      id: m['id'] as int,
      tanggal: DateTime.parse(m['tanggal'] as String),
      kategori: m['kategori'] as String,
      keterangan: (m['keterangan'] as String?) ?? '',
      jumlah: m['jumlah'] as int,
    );
  }
}