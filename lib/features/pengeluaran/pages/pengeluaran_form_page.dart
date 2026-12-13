import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../../core/utils/format_tanggal.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/pengeluaran_model.dart';
import '../providers/pengeluaran_provider.dart';

class PengeluaranFormPage extends StatefulWidget {
  const PengeluaranFormPage({super.key});

  @override
  State<PengeluaranFormPage> createState() => _PengeluaranFormPageState();
}

class _PengeluaranFormPageState extends State<PengeluaranFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _jumlahCtrl = TextEditingController();
  final _ketCtrl = TextEditingController();

  String? _kategori;
  DateTime _tanggal = DateTime.now();
  bool _menyimpan = false;

  int get _jumlah => int.tryParse(_jumlahCtrl.text) ?? 0;

  @override
  void dispose() {
    _jumlahCtrl.dispose();
    _ketCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (hasil != null) setState(() => _tanggal = hasil);
  }

  Future<void> _simpan() async {
    if (_kategori == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih jenis pengeluaran dulu')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _menyimpan = true);

    // Tanggal pilihan + jam saat ini, supaya urutan di daftar tetap benar
    final n = DateTime.now();
    final waktu = DateTime(
        _tanggal.year, _tanggal.month, _tanggal.day, n.hour, n.minute, n.second);

    await context.read<PengeluaranProvider>().tambah(
          tanggal: waktu,
          kategori: _kategori!,
          keterangan: _ketCtrl.text.trim(),
          jumlah: _jumlah,
          userId: context.read<AuthProvider>().user!.id,
        );

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catat Pengeluaran')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _label('Untuk apa?'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: kategoriPengeluaran.entries
                  .map((e) => ChoiceChip(
                        avatar: Icon(e.value,
                            size: 22,
                            color: _kategori == e.key
                                ? Colors.white
                                : AppColors.textGelap),
                        label: Text(e.key,
                            style: const TextStyle(fontSize: 17)),
                        selected: _kategori == e.key,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                            color: _kategori == e.key ? Colors.white : null),
                        showCheckmark: false,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 10),
                        onSelected: (_) => setState(() => _kategori = e.key),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 22),

            _label('Berapa Rupiah?'),
            TextFormField(
              controller: _jumlahCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              style:
                  const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              decoration: _dekorasi('Contoh: 150000').copyWith(prefixText: 'Rp '),
              validator: (v) =>
                  (int.tryParse(v ?? '') ?? 0) <= 0 ? 'Isi jumlah uangnya' : null,
            ),
            if (_jumlah > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(formatRupiah(_jumlah),
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.error)),
              ),
            const SizedBox(height: 22),

            _label('Catatan (boleh dikosongkan)'),
            TextFormField(
              controller: _ketCtrl,
              maxLength: 60,
              style: const TextStyle(fontSize: 18),
              decoration: _dekorasi('Contoh: beli ayam 5 kg'),
            ),
            const SizedBox(height: 10),

            _label('Tanggal'),
            InkWell(
              onTap: _pilihTanggal,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(tanggalLengkap(_tanggal),
                          style: const TextStyle(fontSize: 18)),
                    ),
                    const Text('Ubah',
                        style: TextStyle(
                            fontSize: 16, color: AppColors.primaryDark)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            SizedBox(
              height: 58,
              child: ElevatedButton(
                onPressed: _menyimpan ? null : _simpan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(29)),
                ),
                child: const Text('Simpan',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(teks,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
    );
  }

  InputDecoration _dekorasi(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      errorStyle: const TextStyle(fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }
}