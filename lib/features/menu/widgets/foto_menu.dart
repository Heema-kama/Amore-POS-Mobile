// lib/features/menu/widgets/foto_menu.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Menampilkan foto menu. Mendukung:
/// - base64 / data URI ("data:image/...") dari Firestore
/// - URL ("http...")
/// - aset aplikasi ("assets/...")
/// - file lokal di HP (data lama)
class FotoMenu extends StatefulWidget {
  final String? path;
  final double ukuran;

  const FotoMenu({super.key, this.path, this.ukuran = 72});

  @override
  State<FotoMenu> createState() => _FotoMenuState();
}

class _FotoMenuState extends State<FotoMenu> {
  // Hasil decode base64 disimpan di sini supaya tidak di-decode ulang
  // setiap layar digambar ulang.
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _bytes = _decode(widget.path);
  }

  @override
  void didUpdateWidget(covariant FotoMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      _bytes = _decode(widget.path);
    }
  }

  static Uint8List? _decode(String? p) {
    if (p == null || !p.startsWith('data:image')) return null;
    final i = p.indexOf(',');
    if (i < 0) return null;
    try {
      return base64Decode(p.substring(i + 1));
    } catch (_) {
      return null;
    }
  }

  Widget _kosong() {
    final u = widget.ukuran;
    return Container(
      width: u,
      height: u,
      color: const Color(0xFFE5E7EB),
      child: Icon(Icons.ramen_dining, size: u * 0.45, color: Colors.grey),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.path;
    final u = widget.ukuran;
    Widget isi;

    if (_bytes != null) {
      // Foto base64 dari Firestore
      isi = Image.memory(
        _bytes!,
        width: u,
        height: u,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        cacheWidth: (u * 3).round(),
        errorBuilder: (_, __, ___) => _kosong(),
      );
    } else if (p != null && p.startsWith('data:')) {
      // Base64 rusak, jangan dicoba sebagai path file
      isi = _kosong();
    } else if (p != null && p.startsWith('http')) {
      isi = Image.network(
        p,
        width: u,
        height: u,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _kosong(),
      );
    } else if (p != null && p.startsWith('assets/')) {
      isi = Image.asset(
        p,
        width: u,
        height: u,
        fit: BoxFit.cover,
        errorBuilder: (_, error, __) {
          debugPrint('FOTO GAGAL: $p -> $error');
          return _kosong();
        },
      );
    } else if (p != null && File(p).existsSync()) {
      isi = Image.file(File(p), width: u, height: u, fit: BoxFit.cover);
    } else {
      debugPrint('FOTO KOSONG: path di database = $p');
      isi = _kosong();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: isi,
    );
  }
}