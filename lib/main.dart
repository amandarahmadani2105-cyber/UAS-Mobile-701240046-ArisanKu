import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/arisan_provider.dart';
import 'screens/main_screen.dart';
import 'services/notifikasi_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotifikasiService.init();
  // Buat ngetes cepat tanpa nunggu: buka komentar baris di bawah, notifnya
  // muncul 1 menit kemudian, plus satu notif berisi jumlah jadwal dan zona waktu.
  // NotifikasiService.tesJadwal();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ArisanProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'ArisanKu',
        theme: ThemeData(
          primarySwatch: Colors.pink,
          useMaterial3: false,
          scaffoldBackgroundColor: const Color(0xFFFFE4EC),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFF76C8A),
            foregroundColor: Colors.white,
            centerTitle: true,
          ),
        ),
        home: const MainScreen(),
      ),
    );
  }
}