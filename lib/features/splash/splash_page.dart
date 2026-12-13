import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/logo_amore.dart';
import 'package:provider/provider.dart';
import '../auth/providers/auth_provider.dart';


class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _muncul;
  late final Animation<double> _skala;
  late final Future<bool> _sesi;

  @override
  void initState() {
    super.initState();
        _sesi = context.read<AuthProvider>().pulihkanSesi();

    // Satu animasi 2,8 detik: logo muncul di awal, bar loading terus berjalan
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..forward();

    _muncul = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0, 0.35, curve: Curves.easeOut),
    );
    _skala = Tween<double>(begin: 0.8, end: 1).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0, 0.4, curve: Curves.easeOutBack),
      ),
    );

       // Selesai -> masuk otomatis jika sudah pernah login, kalau belum ke Login
    _ctrl.addStatusListener((status) async {
      if (status == AnimationStatus.completed) {
        final sudahLogin = await _sesi;
        if (!mounted) return;
        Navigator.pushReplacementNamed(
            context, sudahLogin ? '/dashboard' : '/login');
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4ADE5A), AppColors.primary],
          ),
        ),
        child: Stack(
          children: [
            // Lingkaran dekorasi samar
            Positioned(
              top: -60,
              right: -50,
              child: _lingkaran(180),
            ),
            Positioned(
              bottom: 120,
              left: -70,
              child: _lingkaran(200),
            ),

            // Logo dan judul
            Center(
              child: FadeTransition(
                opacity: _muncul,
                child: ScaleTransition(
                  scale: _skala,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(32),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 24,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                          child: const Padding(
                          padding: EdgeInsets.all(14),
                          child: LogoAmore(ukuran: 92),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Mie Ayam & Bakso Amore',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Sistem Kasir',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bar loading di bagian bawah
            Positioned(
              left: 48,
              right: 48,
              bottom: 56,
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (_, __) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _ctrl.value,
                        minHeight: 5,
                        color: Colors.white,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Memuat Sistem Kasir...',
                          style: TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lingkaran(double ukuran) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.08),
      ),
    );
  }
}