import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (kIsWeb) return;
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const settings = InitializationSettings(android: android);
      await _plugin.initialize(settings);
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
      _initialized = true;
    } catch (e) {
      debugPrint('Notifikasi lokal tidak tersedia pada platform ini: $e');
    }
  }
  Future<void> showReminder({required int id, required String title, required String body}) async {
    if (kIsWeb || !_initialized) return;
    try {
      const details = NotificationDetails(android: AndroidNotificationDetails(
        'sehatku_reminders', 'Pengingat SehatKu', channelDescription: 'Pengingat kebiasaan sehat',
        importance: Importance.high, priority: Priority.high,
      ));
      await _plugin.show(id, title, body, details);
    } catch (e) {
      debugPrint('Gagal menampilkan notifikasi: $e');
    }
  }
}
