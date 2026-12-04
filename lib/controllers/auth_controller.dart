import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import '../services/auth_service.dart';
import '../app/routes.dart';

class AuthController extends GetxController {
  final service = AuthService();
  final loading = false.obs;
  final isRegister = false.obs;

  Future<void> submit({required String name, required String email, required String password}) async {
    if (email.trim().isEmpty || password.length < 6 || (isRegister.value && name.trim().isEmpty)) {
      Get.snackbar('Periksa formulir', 'Nama wajib diisi dan password minimal 6 karakter.'); return;
    }
    loading.value = true;
    try {
      if (isRegister.value) {
        await service.register(name, email, password);
      } else {
        await service.login(email, password);
      }
      Get.offAllNamed(Routes.home);
    } on FirebaseException catch (e) {
      Get.snackbar('Autentikasi gagal', e.message ?? e.code);
    } catch (e) {
      Get.snackbar('Autentikasi gagal', e.toString());
    } finally { loading.value = false; }
  }
  Future<void> logout() async {
    try { await service.logout(); } catch (_) {}
    Get.offAllNamed(Routes.login);
  }
}
