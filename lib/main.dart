import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/app_theme.dart';
import 'app/routes.dart';
import 'controllers/auth_controller.dart';
import 'services/local_database_service.dart';
import 'services/notification_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalDatabaseService.instance.database;
  await NotificationService.instance.initialize();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    // Firebase dapat dikonfigurasi setelah menjalankan `flutterfire configure`.
    debugPrint('Firebase belum dikonfigurasi: $e');
  }
  Get.put(AuthController(), permanent: true);
  runApp(const SehatKuApp());
}

class SehatKuApp extends StatelessWidget {
  const SehatKuApp({super.key});

  @override
  Widget build(BuildContext context) => GetMaterialApp(
        title: 'SehatKu',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: Routes.login,
        getPages: AppPages.pages,
      );
}
