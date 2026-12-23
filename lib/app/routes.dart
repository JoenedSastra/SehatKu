import 'package:get/get.dart';
import '../middlewares/auth_middleware.dart';
import '../screens/auth_screen.dart';
import '../screens/main_shell.dart';

class Routes {
  static const login = '/login';
  static const home = '/home';
}

class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(name: Routes.login, page: () => const AuthScreen()),
    GetPage(
      name: Routes.home,
      page: () => const MainShell(),
      middlewares: [AuthMiddleware()], // halaman utama dilindungi login
    ),
  ];
}
