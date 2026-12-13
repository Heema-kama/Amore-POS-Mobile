import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/dashboard/providers/dashboard_provider.dart';
import 'features/laporan/providers/laporan_provider.dart';
import 'features/menu/providers/menu_provider.dart';
import 'features/pengeluaran/providers/pengeluaran_provider.dart';
import 'features/stok/providers/stok_provider.dart';
import 'features/transaksi/providers/cart_provider.dart';
import 'firebase_options.dart';
import 'features/pesanan/providers/pesanan_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MenuProvider()..muat()),
        ChangeNotifierProvider(create: (_) => StokProvider()..muat()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => LaporanProvider()..tampilkan()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()..muat()),
        ChangeNotifierProvider(create: (_) => PengeluaranProvider()..muat()),
        ChangeNotifierProvider(create: (_) => PesananProvider()),
      ],
      child: const App(),
    ),
  );
}