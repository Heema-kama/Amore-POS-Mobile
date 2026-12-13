import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../menu/models/menu_model.dart';
import '../../menu/widgets/foto_menu.dart';
import '../models/status_stok.dart';

// Mengembalikan selisih stok (positif = bertambah, negatif = berkurang).
// null = dibatalkan.
Future<int?> tampilkanAturStok(BuildContext context, MenuModel menu) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _AturStokSheet(menu: menu),
  );
}

class _AturStokSheet extends StatefulWidget {
  final MenuModel menu;
  const _AturStokSheet({required this.menu});

  @override
  State<_AturStokSheet> createState() => _AturStokSheetState();
}

class _AturStokSheetState extends State<_AturStokSheet> {
  late int _baru; // stok yang akan disimpan
  late final TextEditingController _ctrl;

  int get _stok => widget.menu.stokPorsi;
  int get _selisih => _baru - _stok;

  @override
  void initState() {
    super.initState();
    _baru = _stok;
    _ctrl = TextEditingController(text: '$_baru');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // Mengatur stok baru. Tidak pernah di bawah 0.
  void _set(int nilai) {
    final aman = nilai < 0 ? 0 : nilai;
    setState(() {
      _baru = aman;
      _ctrl.text = '$aman';
      _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.menu;
    final statusBaru = hitungStatus(_baru, m.batasMinimum);

    String keteranganPerubahan;
    if (_selisih > 0) {
      keteranganPerubahan = 'Bertambah $_selisih porsi';
    } else if (_selisih < 0) {
      keteranganPerubahan = 'Berkurang ${-_selisih} porsi';
    } else {
      keteranganPerubahan = 'Belum ada perubahan';
    }

    return Padding(
      // Supaya popup naik saat keyboard muncul
      padding: EdgeInsets.fromLTRB(
          24, 24, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Atur Stok Porsi',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Text('Perbarui ketersediaan porsi untuk transaksi kasir.',
                style: TextStyle(color: AppColors.textAbu)),
            const SizedBox(height: 16),

            // Info menu
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  FotoMenu(path: m.foto, ukuran: 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.nama,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18)),
                        Text('Stok saat ini: $_stok porsi',
                            style: const TextStyle(fontSize: 16)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Pengatur stok baru
            const Center(
              child: Text('Jumlah Stok Porsi',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filledTonal(
                  iconSize: 28,
                  // Mati di 0, jadi stok tidak bisa minus
                  onPressed: _baru > 0 ? () => _set(_baru - 1) : null,
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 130,
                  child: TextField(
                    controller: _ctrl,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    onChanged: (v) =>
                        setState(() => _baru = int.tryParse(v) ?? 0),
                    style: const TextStyle(
                        fontSize: 40, fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                IconButton.filled(
                  iconSize: 28,
                  onPressed: () => _set(_baru + 1),
                  style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Pilihan cepat
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final n in [5, 10, 20, 50])
                  ActionChip(
                    label: Text('+$n', style: const TextStyle(fontSize: 16)),
                    onPressed: () => _set(_baru + n),
                  ),
                if (_baru > 0)
                  ActionChip(
                    label: const Text('Kosongkan (0)',
                        style: TextStyle(fontSize: 16)),
                    onPressed: () => _set(0),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Kalkulasi
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$_stok (sekarang)  →  $_baru (baru) porsi',
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(keteranganPerubahan,
                      style: const TextStyle(
                          fontSize: 15, color: AppColors.textAbu)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Text('Status baru: ',
                          style: TextStyle(fontSize: 16)),
                      Text(statusBaru.label,
                          style: TextStyle(
                              fontSize: 16,
                              color: statusBaru.warna,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tombol
            Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal', style: TextStyle(fontSize: 17)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 54,
                    child: ElevatedButton.icon(
                      // Aktif hanya jika stoknya memang berubah
                      onPressed: _selisih == 0
                          ? null
                          : () => Navigator.pop(context, _selisih),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(27)),
                      ),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Konfirmasi Simpan Stok',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}