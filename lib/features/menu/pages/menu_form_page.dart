import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/foto_base64.dart';
import '../../../core/utils/format_rupiah.dart';
import '../models/menu_model.dart';
import '../providers/menu_provider.dart';
import '../widgets/foto_menu.dart';

// Target untung (persen dari harga jual). Ubah angka ini jika targetnya berbeda.
const _targetMargin = 30;

// Saran harga dibulatkan ke atas ke kelipatan ini (rupiah)
const _pembulatan = 500;

class MenuFormPage extends StatefulWidget {
  final MenuModel? menu; // null = tambah baru, ada isi = ubah
  const MenuFormPage({super.key, this.menu});

  @override
  State<MenuFormPage> createState() => _MenuFormPageState();
}

class _MenuFormPageState extends State<MenuFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaCtrl;
  late final TextEditingController _hargaCtrl;
  late final TextEditingController _modalCtrl;
  int? _kategoriId;
  String? _foto;
  bool _menyimpan = false;

  bool get _modeUbah => widget.menu != null;
  int get _harga => int.tryParse(_hargaCtrl.text) ?? 0;
  int get _modal => int.tryParse(_modalCtrl.text) ?? 0;

  // Harga jual yang disarankan agar untung sesuai target
  int get _hargaSaran =>
      ((_modal * 100 / (100 - _targetMargin)) / _pembulatan).ceil() *
      _pembulatan;

  @override
  void initState() {
    super.initState();
    final m = widget.menu;
    _namaCtrl = TextEditingController(text: m?.nama ?? '');
    _hargaCtrl = TextEditingController(text: m != null ? '${m.hargaJual}' : '');
    _modalCtrl = TextEditingController(
        text: (m != null && m.hargaModal > 0) ? '${m.hargaModal}' : '');
    _kategoriId = m?.categoryId;
    _foto = m?.foto;
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _hargaCtrl.dispose();
    _modalCtrl.dispose();
    super.dispose();
  }

  void _isiHargaOtomatis() {
    setState(() => _hargaCtrl.text = '$_hargaSaran');
  }

  Future<void> _pilihFoto() async {
    final pilihan = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari Galeri'),
              onTap: () => Navigator.pop(ctx, 'galeri'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Ambil dengan Kamera'),
              onTap: () => Navigator.pop(ctx, 'kamera'),
            ),
            if (_foto != null)
              ListTile(
                leading:
                    const Icon(Icons.delete_outline, color: AppColors.error),
                title: const Text('Hapus Foto',
                    style: TextStyle(color: AppColors.error)),
                onTap: () => Navigator.pop(ctx, 'hapus'),
              ),
          ],
        ),
      ),
    );

    if (pilihan == null) return;

    if (pilihan == 'hapus') {
      setState(() => _foto = null);
      return;
    }

   try {
  final sumber =
      pilihan == 'kamera' ? ImageSource.camera : ImageSource.gallery;
  final fotoBase64 = await ambilFotoBase64(sumber);
  if (fotoBase64 != null && mounted) setState(() => _foto = fotoBase64);
} catch (e) {
  if (!mounted) return;
  final pesan = e.toString().replaceFirst('Exception: ', '');
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Gagal mengambil foto: $pesan')),
  );
}
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    if (_kategoriId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kategori menu dulu')),
      );
      return;
    }

    setState(() => _menyimpan = true);

    final menu = MenuModel(
      id: widget.menu?.id,
      categoryId: _kategoriId!,
      nama: _namaCtrl.text.trim(),
      hargaJual: _harga,
      hargaModal: _modal,
      foto: _foto,
    );

    try {
      await context.read<MenuProvider>().simpan(menu);
    } catch (e) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
      return;
    }

    if (!mounted) return;
    Navigator.pop(context, true); // true = berhasil disimpan
  }

  @override
  Widget build(BuildContext context) {
    final kategori = context.watch<MenuProvider>().kategori;

    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Menu' : 'Tambah Menu Baru'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Foto menu
            const Text('Foto Menu',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Center(
              child: GestureDetector(
                onTap: _pilihFoto,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    FotoMenu(path: _foto, ukuran: 140),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.edit,
                          size: 16, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            const Center(
              child: Text('Ketuk untuk menambah / mengganti foto',
                  style: TextStyle(fontSize: 12, color: AppColors.textAbu)),
            ),
            const SizedBox(height: 20),

            // Nama
            const Text('Nama Menu *',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _namaCtrl,
              maxLength: 40,
              decoration: _dekorasi('Contoh: Mie Ayam Komplit'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nama menu wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),

            // Kategori
            const Text('Kategori Menu *',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: kategori
                  .map((k) => ChoiceChip(
                        label: Text(k.nama),
                        selected: _kategoriId == k.id,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                            color: _kategoriId == k.id ? Colors.white : null),
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _kategoriId = k.id),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 24),

            // LANGKAH 1: modal bahan (HPP)
            _judulLangkah('1', 'Modal Bahan untuk 1 Porsi (HPP) *'),
            const SizedBox(height: 4),
            const Text('Biaya bahan untuk membuat satu porsi menu ini.',
                style: TextStyle(fontSize: 13, color: AppColors.textAbu)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _modalCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              decoration: _dekorasi('Contoh: 7000').copyWith(prefixText: 'Rp '),
              validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0
                  ? 'Isi modal bahan dulu'
                  : null,
            ),
            const SizedBox(height: 24),

            // LANGKAH 2: harga jual (aktif setelah modal diisi)
            _judulLangkah('2', 'Harga Jual (Rp) *'),
            const SizedBox(height: 4),
            Text(
              _modal > 0
                  ? 'Tentukan harga jual, atau gunakan saran di bawah.'
                  : 'Isi modal bahan dulu, baru harga jual bisa diisi.',
              style: const TextStyle(fontSize: 13, color: AppColors.textAbu),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _hargaCtrl,
              enabled: _modal > 0,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              decoration: _dekorasi(
                      _modal > 0 ? 'Contoh: 10000' : 'Isi modal bahan dulu')
                  .copyWith(prefixText: 'Rp '),
              validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0
                  ? 'Harga jual wajib diisi'
                  : null,
            ),

            // Tombol saran harga
            if (_modal > 0) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: _isiHargaOtomatis,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryDark,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.auto_fix_high),
                  label: Text(
                    'Isi harga otomatis (${formatRupiah(_hargaSaran)})',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            _kotakUntung(),
            const SizedBox(height: 28),

            // Tombol
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _menyimpan ? null : _simpan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                ),
                icon: const Icon(Icons.save_outlined),
                label: const Text('Simpan Menu'),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _judulLangkah(String nomor, String teks) {
    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: AppColors.primary,
          child: Text(nomor,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(teks,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  // Kotak penjelasan untung: hijau = sesuai target, oranye = kurang, merah = rugi
  Widget _kotakUntung() {
    // Modal belum diisi: tidak ada yang ditampilkan
    if (_modal <= 0) return const SizedBox.shrink();

    // Modal sudah ada, harga belum: beri saran
    if (_harga <= 0) {
      return _kotak(
        warna: const Color(0xFFF3F4F6),
        warnaTeks: AppColors.textGelap,
        ikon: Icons.lightbulb_outline,
        judul: 'Saran harga jual: ${formatRupiah(_hargaSaran)}',
        isi: 'Dengan harga itu, untungnya sekitar $_targetMargin% dari harga jual.',
      );
    }

    final untung = _harga - _modal;
    final persen = untung * 100 / _harga;

    if (untung < 0) {
      return _kotak(
        warna: AppColors.errorBg,
        warnaTeks: AppColors.error,
        ikon: Icons.error_outline,
        judul: 'Rugi!',
        isi: 'Harga jual lebih kecil dari modal. Naikkan harga jual menjadi '
            'minimal ${formatRupiah(_hargaSaran)}.',
      );
    }

    // Dibandingkan memakai bilangan bulat supaya tidak terkena pembulatan
    final sesuai = untung * 100 >= _harga * _targetMargin;

    if (sesuai) {
      return _kotak(
        warna: const Color(0xFFDCFCE7),
        warnaTeks: AppColors.primaryDark,
        ikon: Icons.check_circle_outline,
        judul: 'Untung ${formatRupiah(untung)} (${persen.toStringAsFixed(0)}%)',
        isi: 'Sudah sesuai target untung $_targetMargin%.',
      );
    }

    return _kotak(
      warna: const Color(0xFFFEF3C7),
      warnaTeks: const Color(0xFFB45309),
      ikon: Icons.warning_amber_rounded,
      judul: 'Untung ${formatRupiah(untung)} (${persen.toStringAsFixed(0)}%)',
      isi: 'Masih di bawah target $_targetMargin%. Naikkan harga jual menjadi '
          '${formatRupiah(_hargaSaran)} atau turunkan modalnya.',
    );
  }

  Widget _kotak({
    required Color warna,
    required Color warnaTeks,
    required IconData ikon,
    required String judul,
    required String isi,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, color: warnaTeks, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul,
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: warnaTeks)),
                const SizedBox(height: 2),
                Text(isi, style: TextStyle(fontSize: 15, color: warnaTeks)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _dekorasi(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }
}