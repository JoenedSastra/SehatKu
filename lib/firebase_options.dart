// File placeholder agar proyek dapat dianalisis sebelum Firebase dikonfigurasi.
// Jalankan `flutterfire configure` untuk menghasilkan konfigurasi asli.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android: return android;
      case TargetPlatform.iOS: return ios;
      default: throw UnsupportedError('Platform ini belum dikonfigurasi untuk Firebase.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBV1cooyHXus1BJaa7jwRpH9FGBbUTrwKs',
    appId: '1:1068009622135:android:9b723faf1c99ec94c09472',
    messagingSenderId: '1068009622135',
    projectId: 'sehatku-5e17d',
    storageBucket: 'sehatku-5e17d.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCobu-lqGNVZMxQ5PvIt347jmouREmg85E',
    appId: '1:1068009622135:ios:253c9a57deddab0cc09472',
    messagingSenderId: '1068009622135',
    projectId: 'sehatku-5e17d',
    storageBucket: 'sehatku-5e17d.firebasestorage.app',
    iosBundleId: 'com.example.sehatku',
  );
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDpbdyehmyD8DtVYBZN2zVpsYJLqZB7Fbw',
    appId: '1:1068009622135:web:e060aea5cd0b5ca0c09472',
    messagingSenderId: '1068009622135',
    projectId: 'sehatku-5e17d',
    authDomain: 'sehatku-5e17d.firebaseapp.com',
    storageBucket: 'sehatku-5e17d.firebasestorage.app',
    measurementId: 'G-NQLZ9SYWVM',
  );
}
