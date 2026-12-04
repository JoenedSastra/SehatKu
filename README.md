# SehatKu – Flutter Final Project

Aplikasi pelacak kebiasaan sehat untuk Proyek Akhir Mobile Programming. Proyek menggunakan Flutter/Dart, GetX, Firebase Authentication, Cloud Firestore, SQLite, REST API wger, kamera perangkat, grafik, dan notifikasi lokal.

## 10 fitur utama

1. **Login & Register** – autentikasi email/password melalui Firebase Authentication.
2. **Dashboard** – ringkasan konsumsi air, olahraga, target, tips, dan aktivitas terbaru.
3. **Tracker air minum** – pencatatan konsumsi air (ml) dengan tombol cepat.
4. **Tracker olahraga** – pencatatan jenis aktivitas dan durasi (menit).
5. **Target kesehatan harian** – pengaturan target air dan durasi olahraga.
6. **Riwayat & progress** – daftar catatan dan visualisasi grafik.
7. **Booking konsultasi** – membuat jadwal konsultasi sederhana.
8. **Tips kesehatan** – tips kebiasaan sehat dan referensi latihan dari REST API.
9. **Notifikasi & pengingat** – notifikasi lokal untuk pengingat dan konfirmasi pencatatan.
10. **Profil & pengaturan** – informasi akun, foto profil dari kamera, pengingat, dan tentang aplikasi.

## Arsitektur singkat

- `lib/app`: tema dan routing.
- `lib/models`: model data.
- `lib/services`: Firebase Auth, Firestore, SQLite, REST API, kamera/notifikasi (akses kamera dilakukan dari layar profil).
- `lib/controllers`: state dan logika aplikasi menggunakan GetX.
- `lib/screens`: halaman autentikasi dan fitur aplikasi.
- `lib/widgets`: komponen UI yang digunakan ulang.
- `test`: smoke test dasar.

Data tracker, target, dan booking disimpan ke SQLite agar tetap tersedia secara lokal. Saat pengguna sudah login dan internet tersedia, catatan baru dan booking dikirim ke Cloud Firestore. REST API menggunakan endpoint publik wger (`https://wger.de/api/v2/exerciseinfo/`).

## Persiapan

1. Install Flutter SDK dan Android Studio.
2. Ekstrak ZIP.
3. Buka terminal pada folder `SehatKu_Flutter` (folder yang berisi `pubspec.yaml`).
4. Jalankan:

```bash
flutter doctor
flutter create .
flutter pub get
```

> `flutter create .` membuat folder platform Android/iOS dan file wrapper sesuai instalasi Flutter lokal. Jalankan sekali setelah mengekstrak proyek.

## Konfigurasi Firebase (wajib untuk login/register dan cloud)

1. Buat project di [Firebase Console](https://console.firebase.google.com/).
2. Tambahkan aplikasi Android. Gunakan application ID `com.example.sehatku` (atau sesuaikan `applicationId` pada Gradle).
3. Aktifkan **Authentication → Sign-in method → Email/Password**.
4. Buat **Cloud Firestore Database**.
5. Install Firebase CLI dan FlutterFire CLI:

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
```

6. Dari root proyek jalankan:

```bash
flutterfire configure
```

Pilih project Firebase dan platform Android. Perintah ini akan menghasilkan `lib/firebase_options.dart` yang sesuai project Anda. Timpa file placeholder yang disediakan.
7. Pastikan `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` tetap ada di `lib/main.dart`.
8. Untuk pengembangan kelas, Firestore Rules dapat dimulai dengan aturan berbasis autentikasi berikut (lebih aman daripada membuka database untuk semua orang):

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

Jangan gunakan `allow read, write: if true` untuk aplikasi yang berisi akun pengguna di luar uji coba lokal.

## Izin Android

Setelah `flutter create .`, buka `android/app/src/main/AndroidManifest.xml` dan tambahkan izin berikut tepat di bawah tag `<manifest>`:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

Plugin `image_picker` akan membuka kamera sistem. Pada Android 13+, izinkan notifikasi ketika diminta oleh sistem/aplikasi. Jika Gradle memakai `minSdk` di bawah 23, naikkan menjadi 23 untuk kompatibilitas Firebase.

## Menjalankan aplikasi

Hubungkan HP Android dengan USB debugging aktif atau jalankan emulator, kemudian:

```bash
flutter devices
flutter analyze
flutter test
flutter run
```

Untuk membuat APK release:

```bash
flutter build apk --release
```

Hasil APK berada di `build/app/outputs/flutter-apk/app-release.apk`.

## REST API

Service `lib/services/exercise_api_service.dart` menggunakan wger API publik. Jika API tidak tersedia atau perangkat offline, aplikasi menampilkan pesan error; fitur pencatatan lokal tetap dapat digunakan.

## Struktur data Firestore

```text
users/{uid}
  name, email, createdAt
  health_entries/{entryId}
    type, title, amount, unit, createdAt
  bookings/{bookingId}
    consultant, date, note, status, createdAt
```

## Pengujian manual yang disarankan

- Register dengan email baru, logout, lalu login kembali.
- Coba email/password tidak valid dan pastikan pesan error muncul.
- Tambah air 250 ml dan 500 ml; pastikan total dashboard berubah.
- Tambah aktivitas olahraga dan ubah target harian.
- Tutup dan buka aplikasi; pastikan riwayat lokal tetap ada.
- Buat booking konsultasi; pastikan muncul pada daftar jadwal.
- Buka tab Profil → Tips olahraga untuk menguji REST API.
- Ketuk foto profil dan ambil foto melalui kamera.
- Uji notifikasi melalui tombol lonceng dashboard atau menu Pengingat.
- Login dengan internet aktif, tambah data, lalu periksa subkoleksi pengguna pada Firestore.

## Catatan implementasi / batasan demo

- File `firebase_options.dart` di ZIP adalah placeholder. Login/register dan cloud tidak akan terhubung ke project Firebase sampai Anda menjalankan `flutterfire configure`.
- Foto kamera ditampilkan sebagai foto profil sementara selama aplikasi berjalan; implementasi upload permanen memerlukan Firebase Storage atau penyimpanan file tambahan.
- Sinkronisasi cloud saat ini mengirim catatan baru dan booking. SQLite tetap menjadi sumber data lokal untuk tampilan riwayat.
- Notifikasi saat ini berupa notifikasi lokal langsung/pengingat manual, belum berupa jadwal berulang berbasis jam.
- Booking adalah simulasi penjadwalan sederhana, bukan sistem konsultasi medis atau pembayaran.

## Pembagian tugas kelompok (contoh 4 anggota)

| Anggota | Tanggung jawab |
|---|---|
| Anggota 1 | UI/UX, dashboard, navigasi, profil dan kamera |
| Anggota 2 | Login/register Firebase Authentication dan Firestore |
| Anggota 3 | SQLite, tracker air/olahraga, target, riwayat dan grafik |
| Anggota 4 | REST API, booking, notifikasi, testing dan dokumentasi |

Sesuaikan nama anggota dan pembagian tugas dengan kontribusi sebenarnya.
