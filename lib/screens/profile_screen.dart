import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/auth_controller.dart';
import '../controllers/health_controller.dart';
import '../services/notification_service.dart';

class ProfileScreen extends StatefulWidget { const ProfileScreen({super.key}); @override State<ProfileScreen> createState() => _ProfileScreenState(); }
class _ProfileScreenState extends State<ProfileScreen> {
  Uint8List? photoBytes;
  Future<void> _camera() async { final file = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 75); if (file != null) { final bytes = await file.readAsBytes(); if (mounted) setState(() => photoBytes = bytes); } }
  @override Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser; final auth = Get.find<AuthController>(); final health = Get.find<HealthController>();
    return Scaffold(appBar: AppBar(title: const Text('Profil & Pengaturan')), body: ListView(padding: const EdgeInsets.all(18), children: [
      Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(children: [GestureDetector(onTap: _camera, child: CircleAvatar(radius: 42, backgroundImage: photoBytes == null ? null : MemoryImage(photoBytes!), child: photoBytes == null ? const Icon(Icons.camera_alt, size: 32) : null)), const SizedBox(height: 12), Text(user?.displayName ?? 'Pengguna SehatKu', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), Text(user?.email ?? 'Akun lokal / belum login', style: const TextStyle(color: Colors.grey)), const SizedBox(height: 8), const Text('Ketuk foto untuk mengambil foto profil', style: TextStyle(fontSize: 12))]))),
      Card(child: Column(children: [ListTile(leading: const Icon(Icons.flag_outlined), title: const Text('Target kesehatan'), subtitle: const Text('Atur target air dan olahraga'), onTap: () => Get.snackbar('Target', 'Pengaturan target tersedia pada tab Tracker.')), ListTile(leading: const Icon(Icons.tips_and_updates_outlined), title: const Text('Tips olahraga (REST API)'), subtitle: const Text('Ambil referensi latihan dari wger API'), onTap: () async { await health.loadExercises(); if (health.apiError.isNotEmpty) { Get.snackbar('REST API', health.apiError.value); } else { Get.dialog(AlertDialog(title: const Text('Referensi latihan'), content: SizedBox(width: 300, child: Obx(() => health.apiLoading.value ? const CircularProgressIndicator() : ListView(shrinkWrap: true, children: health.exercises.take(8).map((e) => ListTile(title: Text((e['name'] ?? 'Latihan').toString()))).toList()))), actions: [TextButton(onPressed: Get.back, child: const Text('Tutup'))])); } }), ListTile(leading: const Icon(Icons.notifications_active_outlined), title: const Text('Pengingat'), subtitle: const Text('Kirim notifikasi uji coba'), onTap: () => NotificationService.instance.showReminder(id: 99, title: 'Pengingat SehatKu', body: 'Waktunya minum air dan bergerak sejenak!')), const ListTile(leading: Icon(Icons.info_outline), title: Text('Tentang SehatKu'), subtitle: Text('Proyek Akhir Mobile Programming'))])),
      const SizedBox(height: 12), OutlinedButton.icon(onPressed: auth.logout, icon: const Icon(Icons.logout), label: const Text('Keluar')),
    ]));
  }
}
