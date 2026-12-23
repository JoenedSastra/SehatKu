import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Menyimpan token login di penyimpanan terenkripsi (bukan GetStorage biasa).
/// Token juga disalin ke memori supaya Route Middleware (yang sinkron)
/// bisa langsung mengecek tanpa menunggu proses baca yang asinkron.
class SecureStorageService {
  SecureStorageService._();
  static final SecureStorageService instance = SecureStorageService._();

  static const _tokenKey = 'auth_token';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  String? _token; // salinan di memori

  String? get token => _token;
  bool get hasToken => _token != null && _token!.isNotEmpty;

  /// Dipanggil sekali di main() sebelum runApp.
  Future<void> load() async {
    try {
      _token = await _storage.read(key: _tokenKey);
    } catch (e) {
      debugPrint('Gagal membaca token: $e');
      _token = null;
    }
  }

  Future<void> saveToken(String token) async {
    _token = token;
    try {
      await _storage.write(key: _tokenKey, value: token);
    } catch (e) {
      debugPrint('Gagal menyimpan token: $e');
    }
  }

  Future<void> clear() async {
    _token = null;
    try {
      await _storage.delete(key: _tokenKey);
    } catch (e) {
      debugPrint('Gagal menghapus token: $e');
    }
  }
}
