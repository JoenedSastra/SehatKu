import 'dart:convert';
import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/auth_controller.dart';
import '../controllers/health_controller.dart';
import '../controllers/settings_controller.dart';
import '../services/cloud_sync_service.dart';
import '../services/local_database_service.dart';
import '../services/notification_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Uint8List? photoBytes;
  bool _savingPhoto = false;
  final _picker = ImagePicker();
  final _cloud = CloudSyncService();

  @override
  void initState() {
    super.initState();
    _loadSavedPhoto();
  }

  Future<void> _loadSavedPhoto() async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'local';
    final localB64 = await LocalDatabaseService.instance.getProfilePhoto(uid);
    if (localB64 != null && mounted) {
      setState(() => photoBytes = base64Decode(localB64));
    }
    try {
      final cloudB64 = await _cloud.fetchProfilePhoto();
      if (cloudB64 != null && mounted) {
        final decoded = base64Decode(cloudB64);
        await LocalDatabaseService.instance.saveProfilePhoto(uid, cloudB64);
        if (mounted) setState(() => photoBytes = decoded);
      }
    } catch (_) {}
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 400,
        maxHeight: 400,
        imageQuality: 75,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        photoBytes = bytes;
        _savingPhoto = true;
      });
      final uid = FirebaseAuth.instance.currentUser?.uid ?? 'local';
      final b64 = base64Encode(bytes);
      await LocalDatabaseService.instance.saveProfilePhoto(uid, b64);
      if (b64.length <= 650000) {
        try {
          await _cloud.saveProfilePhoto(b64);
        } catch (e) {
          debugPrint('Sinkronisasi foto profil ke cloud dilewati: $e');
        }
      }
      if (mounted) {
        Get.snackbar('Foto profil', 'Foto profil berhasil dipasang.');
      }
    } catch (e) {
      final msg = source == ImageSource.camera
          ? 'Kamera tidak tersedia di perangkat/browser ini. Coba pilih dari Galeri / File.'
          : 'Gagal memilih foto: $e';
      Get.snackbar('Foto profil', msg);
    } finally {
      if (mounted) setState(() => _savingPhoto = false);
    }
  }

  Future<void> _removePhoto() async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'local';
    setState(() => photoBytes = null);
    await LocalDatabaseService.instance.saveProfilePhoto(uid, null);
    try {
      await _cloud.saveProfilePhoto(null);
    } catch (_) {}
    if (mounted) {
      Get.snackbar('Foto profil', 'Foto profil dihapus.');
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari Galeri / File'),
              onTap: () {
                Navigator.pop(ctx);
                _pickPhoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Ambil dari Kamera'),
              onTap: () {
                Navigator.pop(ctx);
                _pickPhoto(ImageSource.camera);
              },
            ),
            if (photoBytes != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Hapus Foto Profil', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(ctx);
                  _removePhoto();
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final auth = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController(), permanent: true);
    final health = Get.find<HealthController>();
    final settings = Get.find<SettingsController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _savingPhoto ? null : _showPhotoOptions,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                          child: photoBytes == null
                              ? const Icon(Icons.person, size: 40)
                              : ClipOval(
                                  child: Image.memory(
                                    photoBytes!,
                                    width: 88,
                                    height: 88,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                        ),
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: _savingPhoto
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.camera_alt, size: 15, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(user?.displayName ?? 'Pengguna SehatKu', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  Text(user?.email ?? 'Akun lokal / belum login', style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _savingPhoto ? null : _showPhotoOptions,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(photoBytes == null ? 'Pasang foto profil' : 'Ubah foto profil'),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Column(
              children: [
                Obx(() => SwitchListTile(
                      secondary: const Icon(Icons.dark_mode_outlined),
                      title: const Text('Mode Gelap'),
                      subtitle: const Text('Tersimpan otomatis di perangkat'),
                      value: settings.isDarkMode.value,
                      onChanged: settings.toggleDarkMode,
                    )),
                ListTile(leading: const Icon(Icons.flag_outlined), title: const Text('Target kesehatan'), subtitle: const Text('Atur target air dan olahraga'), onTap: () => Get.snackbar('Target', 'Pengaturan target tersedia pada tab Tracker.')),
                ListTile(
                  leading: const Icon(Icons.tips_and_updates_outlined),
                  title: const Text('Tips olahraga (REST API)'),
                  subtitle: const Text('Ambil referensi latihan dari wger API'),
                  onTap: () async {
                    await health.loadExercises();
                    if (health.apiError.isNotEmpty) {
                      Get.snackbar('REST API', health.apiError.value);
                    } else {
                      Get.dialog(AlertDialog(title: const Text('Referensi latihan'), content: SizedBox(width: 300, child: Obx(() => health.apiLoading.value ? const CircularProgressIndicator() : ListView(shrinkWrap: true, children: health.exercises.take(8).map((e) => ListTile(title: Text((e['name'] ?? 'Latihan').toString()))).toList()))), actions: [TextButton(onPressed: Get.back, child: const Text('Tutup'))]));
                    }
                  },
                ),
                ListTile(leading: const Icon(Icons.notifications_active_outlined), title: const Text('Pengingat'), subtitle: const Text('Kirim notifikasi uji coba'), onTap: () => NotificationService.instance.showReminder(id: 99, title: 'Pengingat SehatKu', body: 'Waktunya minum air dan bergerak sejenak!')),
                const ListTile(leading: Icon(Icons.info_outline), title: Text('Tentang SehatKu'), subtitle: Text('Proyek Akhir Mobile Programming')),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(onPressed: auth.logout, icon: const Icon(Icons.logout), label: const Text('Keluar')),
        ],
      ),
    );
  }
}
