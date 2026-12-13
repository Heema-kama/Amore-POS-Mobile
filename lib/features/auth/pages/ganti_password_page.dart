import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/auth_provider.dart';

class GantiPasswordPage extends StatefulWidget {
  const GantiPasswordPage({super.key});

  @override
  State<GantiPasswordPage> createState() => _GantiPasswordPageState();
}

class _GantiPasswordPageState extends State<GantiPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _lamaCtrl = TextEditingController();
  final _baruCtrl = TextEditingController();
  final _konfirmCtrl = TextEditingController();

  bool _sembunyiLama = true;
  bool _sembunyiBaru = true;
  bool _sembunyiKonfirm = true;
  bool _memproses = false;
  bool _berhasil = false;
  String? _error;

  @override
  void dispose() {
    _lamaCtrl.dispose();
    _baruCtrl.dispose();
    _konfirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _memproses = true;
      _error = null;
    });

    final pesan = await context
        .read<AuthProvider>()
        .gantiPassword(lama: _lamaCtrl.text, baru: _baruCtrl.text);

    if (!mounted) return;
    setState(() {
      _memproses = false;
      if (pesan == null) {
        _berhasil = true;
      } else {
        _error = pesan;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ganti Password')),
      body: _berhasil ? _tampilanBerhasil() : _formulir(),
    );
  }

  Widget _formulir() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Buat Password Baru',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('Password baru minimal 6 karakter.',
              style: TextStyle(fontSize: 16, color: AppColors.textAbu)),
          const SizedBox(height: 24),

          _label('Password Lama'),
          _kolom(
            controller: _lamaCtrl,
            sembunyi: _sembunyiLama,
            hint: 'Password yang dipakai sekarang',
            onToggle: () => setState(() => _sembunyiLama = !_sembunyiLama),
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Isi password lama dulu' : null,
          ),
          const SizedBox(height: 18),

          _label('Password Baru'),
          _kolom(
            controller: _baruCtrl,
            sembunyi: _sembunyiBaru,
            hint: 'Minimal 6 karakter',
            onToggle: () => setState(() => _sembunyiBaru = !_sembunyiBaru),
            validator: (v) => (v == null || v.length < 6)
                ? 'Password minimal 6 karakter'
                : null,
          ),
          const SizedBox(height: 18),

          _label('Ulangi Password Baru'),
          _kolom(
            controller: _konfirmCtrl,
            sembunyi: _sembunyiKonfirm,
            hint: 'Ketik sekali lagi',
            onToggle: () =>
                setState(() => _sembunyiKonfirm = !_sembunyiKonfirm),
            validator: (v) =>
                v != _baruCtrl.text ? 'Password tidak sama' : null,
          ),
          const SizedBox(height: 20),

          if (_error != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.errorBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(_error!,
                  style:
                      const TextStyle(color: AppColors.error, fontSize: 16)),
            ),

          SizedBox(
            height: 58,
            child: ElevatedButton(
              onPressed: _memproses ? null : _simpan,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(29)),
              ),
              child: _memproses
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white))
                  : const Text('Simpan',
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
    );
  }

  Widget _tampilanBerhasil() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 48,
              backgroundColor: AppColors.primary,
              child: Icon(Icons.check, size: 56, color: Colors.white),
            ),
            const SizedBox(height: 20),
            const Text('Password Berhasil Diganti',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark)),
            const SizedBox(height: 10),
            const Text('Gunakan password yang baru saat login berikutnya.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, color: AppColors.textAbu)),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(29)),
                ),
                child: const Text('Kembali',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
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

  Widget _kolom({
    required TextEditingController controller,
    required bool sembunyi,
    required String hint,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: sembunyi,
      style: const TextStyle(fontSize: 18),
      decoration: InputDecoration(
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
        suffixIcon: IconButton(
          iconSize: 28,
          icon: Icon(sembunyi ? Icons.visibility_off : Icons.visibility),
          onPressed: onToggle,
        ),
      ),
      validator: validator,
    );
  }
}