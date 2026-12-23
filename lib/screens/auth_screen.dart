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
    Align(alignment: Alignment.centerLeft, child: Container(height: 92, width: 92, decoration: BoxDecoration(color: AppTheme.ink, borderRadius: BorderRadius.circular(30)), child: const Icon(Icons.favorite_rounded, color: AppTheme.lime, size: 48))),
    const SizedBox(height: 22), Text(controller.isRegister.value ? 'Buat akun SehatKu' : 'Hidup sehat,\nmulai hari ini.', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
    const SizedBox(height: 8), Text('Mulai bangun kebiasaan sehat setiap hari.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)), const SizedBox(height: 28),
    if (controller.isRegister.value) ...[TextField(controller: name, decoration: const InputDecoration(labelText: 'Nama lengkap', prefixIcon: Icon(Icons.person_outline))), const SizedBox(height: 12)],
    TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined))), const SizedBox(height: 12),
    TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'Password (minimal 6 karakter)', prefixIcon: Icon(Icons.lock_outline))), const SizedBox(height: 22),
    FilledButton(onPressed: controller.loading.value ? null : () => controller.submit(name: name.text, email: email.text, password: password.text), child: controller.loading.value ? const CircularProgressIndicator() : Text(controller.isRegister.value ? 'Daftar' : 'Masuk')),
    TextButton(onPressed: () => controller.isRegister.toggle(), child: Text(controller.isRegister.value ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar')),
    const SizedBox(height: 12), const Text('Catatan: Firebase Authentication harus diaktifkan pada Firebase Console.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
  ]))))));
}