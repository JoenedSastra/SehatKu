import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'app/app_theme.dart';
import 'app/routes.dart';
import 'bindings/settings_binding.dart';
import 'controllers/auth_controller.dart';
import 'controllers/settings_controller.dart';
import 'services/local_database_service.dart';
import 'services/notification_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init(); // wajib sebelum GetStorage dipakai
  await LocalDatabaseService.instance.database;
  await NotificationService.instance.initialize();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    // Firebase dapat dikonfigurasi setelah menjalankan `flutterfire configure`.
    debugPrint('Firebase belum dikonfigurasi: $e');
  }
  Get.put(AuthController(), permanent: true);
  final startRoute = await _startRoute();
  runApp(SehatKuApp(initialRoute: startRoute));
}

/// Auto-login: kalau Firebase masih menyimpan sesi pengguna,
/// langsung ke Beranda. Kalau tidak, mulai dari halaman Login.
Future<String> _startRoute() async {
  if (Firebase.apps.isEmpty) return Routes.login;
  try {
    // authStateChanges().first menunggu sesi dipulihkan (penting di web).
    final user = await FirebaseAuth.instance
        .authStateChanges()
        .first
        .timeout(const Duration(seconds: 5));
    return user != null ? Routes.home : Routes.login;
  } catch (e) {
    debugPrint('Gagal membaca sesi login: $e');
    return Routes.login;
  }
}

class SehatKuApp extends StatelessWidget {
  final String initialRoute;
  const SehatKuApp({super.key, this.initialRoute = Routes.login});

  @override
  Widget build(BuildContext context) {
    // Baca preferensi tersimpan supaya tema langsung sesuai saat app dibuka.
    final isDark = GetStorage().read<bool>(SettingsController.darkModeKey) ?? false;

    return GetMaterialApp(
      title: 'SehatKu',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      initialBinding: SettingsBinding(),
      initialRoute: initialRoute,
      getPages: AppPages.pages,
    );
  }
}
