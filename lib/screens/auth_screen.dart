import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../app/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override State<AuthScreen> createState() => _AuthScreenState();
}
class _AuthScreenState extends State<AuthScreen> {
  final controller = Get.isRegistered<AuthController>()
      ? Get.find<AuthController>()
      : Get.put(AuthController(), permanent: true);
  final name = TextEditingController(); final email = TextEditingController(); final password = TextEditingController();
  @override void dispose() { name.dispose(); email.dispose(); password.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Obx(() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Container(height: 76, width: 76, decoration: BoxDecoration(color: AppTheme.green.withValues(alpha: .12), borderRadius: BorderRadius.circular(24)), child: const Icon(Icons.favorite, color: AppTheme.green, size: 42)),
    const SizedBox(height: 22), Text(controller.isRegister.value ? 'Buat akun SehatKu' : 'Selamat datang di SehatKu', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
    const SizedBox(height: 8), Text('Mulai bangun kebiasaan sehat setiap hari.', style: TextStyle(color: Colors.grey.shade600)), const SizedBox(height: 28),
    if (controller.isRegister.value) ...[TextField(controller: name, decoration: const InputDecoration(labelText: 'Nama lengkap', prefixIcon: Icon(Icons.person_outline))), const SizedBox(height: 12)],
    TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined))), const SizedBox(height: 12),
    TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'Password (minimal 6 karakter)', prefixIcon: Icon(Icons.lock_outline))), const SizedBox(height: 22),
    FilledButton(onPressed: controller.loading.value ? null : () => controller.submit(name: name.text, email: email.text, password: password.text), child: controller.loading.value ? const CircularProgressIndicator() : Text(controller.isRegister.value ? 'Daftar' : 'Masuk')),
    TextButton(onPressed: () => controller.isRegister.toggle(), child: Text(controller.isRegister.value ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar')),
    const SizedBox(height: 12), const Text('Catatan: Firebase Authentication harus diaktifkan pada Firebase Console.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
  ]))))));
}
