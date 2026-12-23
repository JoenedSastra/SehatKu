import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import '../services/auth_service.dart';
import '../services/secure_storage_service.dart';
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
      // Simpan token login di penyimpanan aman (flutter_secure_storage).
      final token = await service.currentUser?.getIdToken();
      if (token == null) throw Exception('Token login tidak tersedia.');
      await SecureStorageService.instance.saveToken(token);
      Get.offAllNamed(Routes.home);
    } on FirebaseException catch (e) {
      Get.snackbar('Autentikasi gagal', _friendlyError(e));
    } catch (e) {
      Get.snackbar('Autentikasi gagal', e.toString());
    } finally { loading.value = false; }
  }

  String _friendlyError(FirebaseException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk atau gunakan email lain.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah. Coba lagi.';
      case 'configuration-not-found':
      case 'operation-not-allowed':
        return 'Autentikasi Email/Password belum aktif di Firebase Console.';
      case 'permission-denied':
        return 'Izin Cloud Firestore ditolak (periksa Firestore Rules).';
      default:
        final msg = e.message?.trim();
        if (msg != null && msg.isNotEmpty && msg != 'Error') return msg;
        return e.code;
    }
  }
  Future<void> logout() async {
    try { await service.logout(); } catch (_) {}
    await SecureStorageService.instance.clear(); // hapus token saat keluar
    Get.offAllNamed(Routes.login);
  }
}
