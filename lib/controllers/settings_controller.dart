import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class SettingsController extends GetxController {
  static const darkModeKey = 'isDarkMode';

  final _box = GetStorage();
  final isDarkMode = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Ambil nilai yang tersimpan sebelumnya (kalau ada).
    isDarkMode.value = _box.read<bool>(darkModeKey) ?? false;
  }

  void toggleDarkMode(bool value) {
    isDarkMode.value = value;
    _box.write(darkModeKey, value); // tersimpan permanen di perangkat
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
  }
}
