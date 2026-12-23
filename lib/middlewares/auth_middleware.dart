import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/routes.dart';
import '../services/secure_storage_service.dart';

/// Route Middleware: melindungi halaman yang butuh login.
/// Kalau belum ada token, pengguna dialihkan ke halaman Login.
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    if (SecureStorageService.instance.hasToken) return null; // boleh lewat
    return const RouteSettings(name: Routes.login);
  }
}
