# SehatKu – Flutter Final Project

Aplikasi pelacak kebiasaan sehat untuk Proyek Akhir mata kuliah **Mobile Programming**.

SehatKu dikembangkan menggunakan Flutter dan Dart. Aplikasi ini membantu pengguna mencatat konsumsi air minum dan aktivitas olahraga, mengatur target harian, melihat riwayat aktivitas, serta membuat jadwal konsultasi sederhana.

## Teknologi yang Digunakan

- **Flutter & Dart** – pengembangan aplikasi.
- **GetX** – state management dan navigasi.
- **Firebase Authentication** – autentikasi email dan password.
- **Cloud Firestore** – penyimpanan data pengguna, catatan kesehatan, dan booking di cloud.
- **SQLite (sqflite)** – penyimpanan data lokal.
- **REST API wger** – mengambil referensi latihan olahraga.
- **image_picker** – mengambil foto profil menggunakan kamera.
- **fl_chart** – visualisasi grafik.
- **flutter_local_notifications** – menampilkan notifikasi lokal.
- **http** – komunikasi dengan REST API.
- **intl** – pemformatan tanggal.

## Fitur Aplikasi

### 1. Login & Register
Pengguna dapat membuat akun dan masuk menggunakan email dan password melalui Firebase Authentication. Saat registrasi, nama pengguna juga disimpan pada profil Firebase/Firestore.

### 2. Dashboard
Menampilkan sapaan, ringkasan konsumsi air hari ini, durasi olahraga, target kesehatan, tips kebiasaan sehat, dan beberapa aktivitas terbaru.

### 3. Tracker Air Minum
Pengguna dapat mencatat konsumsi air melalui tombol cepat **250 ml, 500 ml, dan 750 ml**. Jumlah konsumsi harian dibandingkan dengan target air.

### 4. Tracker Olahraga
Pengguna dapat memilih jenis aktivitas yang tersedia, yaitu jalan kaki, bersepeda, lari, yoga, atau workout, kemudian memasukkan durasi olahraga dalam menit.

### 5. Target Kesehatan Harian
Pengguna dapat mengubah target konsumsi air (ml) dan target durasi olahraga (menit). Target disimpan secara lokal menggunakan SQLite.

### 6. Riwayat & Progress
Menampilkan daftar catatan air minum dan olahraga beserta tanggal pencatatannya. Halaman progress juga menampilkan grafik ringkasan dari catatan air yang tersedia.

### 7. Booking Konsultasi
Pengguna dapat membuat jadwal konsultasi dengan pilihan konsultan:
- Konsultan Gizi
- Konsultan Kebugaran
- Konsultan Kesehatan

Pengguna dapat memilih tanggal dan menambahkan catatan atau keluhan opsional. Booking disimpan secara lokal dan dicoba untuk disinkronkan ke Firestore.

### 8. Tips Kesehatan
Dashboard menampilkan tips kebiasaan sehat sederhana yang tersedia secara lokal. Pada halaman Profil terdapat menu **Tips olahraga (REST API)** untuk mengambil referensi latihan dari wger API.

### 9. Notifikasi & Pengingat
Aplikasi dapat menampilkan notifikasi lokal melalui tombol notifikasi pada Dashboard, menu Pengingat di Profil, dan setelah pencatatan aktivitas berhasil disimpan.

### 10. Profil & Pengaturan
Menampilkan informasi akun, foto profil yang diambil menggunakan kamera, menu target kesehatan, tips olahraga, pengingat, informasi aplikasi, dan tombol keluar.

## Struktur Direktori

```text
lib/
├── app/
│   ├── app_theme.dart
│   └── routes.dart
├── controllers/
│   ├── auth_controller.dart
│   └── health_controller.dart
├── models/
│   └── health_entry.dart
├── screens/
│   ├── auth_screen.dart
│   ├── booking_screen.dart
│   ├── home_screen.dart
│   ├── main_shell.dart
│   ├── profile_screen.dart
│   ├── progress_screen.dart
│   └── tracking_screen.dart
├── services/
│   ├── auth_service.dart
│   ├── cloud_sync_service.dart
│   ├── exercise_api_service.dart
│   ├── local_database_service.dart
│   └── notification_service.dart
├── widgets/
│   └── section_card.dart
├── firebase_options.dart
└── main.dart

test/
└── widget_test.dart
```

### Tanggung Jawab Folder

- `app/`: tema aplikasi dan konfigurasi route.
- `controllers/`: logika aplikasi dan state management menggunakan GetX.
- `models/`: representasi model data.
- `screens/`: halaman autentikasi dan halaman fitur aplikasi.
- `services/`: layanan autentikasi, sinkronisasi cloud, database lokal, REST API, dan notifikasi.
- `widgets/`: komponen UI yang digunakan kembali.
- `test/`: pengujian otomatis.

## Penyimpanan Data

SehatKu menggunakan penyimpanan lokal dan cloud.

### SQLite

Database lokal menggunakan file `sehatku.db` dengan tabel:

- `health_entries`: catatan konsumsi air dan aktivitas olahraga.
- `bookings`: jadwal konsultasi.
- `goals`: target air dan olahraga.

SQLite menjadi sumber data untuk menampilkan tracker, riwayat, target, dan booking pada perangkat.

Jika SQLite tidak tersedia pada platform tertentu, service menyediakan penyimpanan sementara berbasis memori. Penyimpanan sementara tersebut tidak menjamin data tetap ada setelah aplikasi ditutup.

### Cloud Firestore

Struktur data cloud yang digunakan:

```text
users/{uid}
  ├── name
  ├── email
  ├── createdAt
  │
  ├── health_entries/{entryId}
  │     ├── type
  │     ├── title
  │     ├── amount
  │     ├── unit
  │     └── createdAt
  │
  └── bookings/{bookingId}
        ├── consultant
        ├── date
        ├── note
        ├── status
        └── createdAt
```

Data profil dibuat ketika pengguna melakukan registrasi. Catatan kesehatan dan booking baru dicoba dikirim ke Firestore apabila pengguna sudah login.

**Catatan:** Implementasi saat ini belum menyediakan sinkronisasi dua arah atau mekanisme retry otomatis untuk data yang gagal dikirim. Target kesehatan disimpan di SQLite dan tidak disinkronkan ke Firestore.

## Persiapan Instalasi

### Persyaratan

1. Flutter SDK sesuai batas versi pada `pubspec.yaml` (Dart `>=3.4.0 <4.0.0`).
2. Android Studio atau perangkat Android.
3. Git (opsional, untuk mengambil repository).
4. Node.js dan Firebase CLI jika perlu mengonfigurasi Firebase kembali.

### Langkah Menjalankan Proyek

1. Ekstrak repository atau ZIP.
2. Buka terminal pada direktori proyek yang berisi `pubspec.yaml`.
3. Periksa instalasi Flutter:

```bash
flutter doctor
```

4. Ambil dependensi:

```bash
flutter pub get
```

5. Periksa perangkat yang tersedia:

```bash
flutter devices
```

6. Jalankan aplikasi:

```bash
flutter run
```

Perintah `flutter create .` **tidak perlu dijalankan secara rutin** karena folder platform Android dan iOS sudah tersedia di repository. Jalankan hanya jika konfigurasi platform memang perlu dibuat ulang.

## Konfigurasi Firebase

Repository ini sudah menyertakan:
- `lib/firebase_options.dart`
- `android/app/google-services.json`
- Plugin Google Services pada konfigurasi Gradle Android.

Konfigurasi tersebut mengarah ke project Firebase yang tercantum di dalam file konfigurasi repository. Jika kelompok menggunakan project Firebase yang berbeda, lakukan konfigurasi ulang.

### Langkah konfigurasi

1. Buka [Firebase Console](https://console.firebase.google.com/).
2. Pastikan project Firebase yang digunakan masih tersedia dan dapat diakses.
3. Aktifkan **Authentication → Sign-in method → Email/Password**.
4. Buat atau aktifkan **Cloud Firestore**.
5. Jika menggunakan project Firebase lain, install Firebase CLI dan FlutterFire CLI:

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
```

6. Dari direktori utama proyek, jalankan:

```bash
flutterfire configure
```

7. Pilih project dan platform yang digunakan. Periksa kembali `lib/firebase_options.dart` dan `android/app/google-services.json` agar keduanya merujuk ke project dan aplikasi Android yang sama.

Application ID Android pada proyek ini adalah:

```text
com.example.sehatku
```

### Inisialisasi Firebase

Inisialisasi Firebase dilakukan di `lib/main.dart` menggunakan:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

Pada implementasi proyek, proses inisialisasi dibungkus `try-catch`. Jika Firebase belum berhasil dikonfigurasi, aplikasi tetap melanjutkan proses startup, tetapi fitur yang membutuhkan Firebase tidak dapat digunakan dengan normal.

## Firestore Security Rules

Aturan berikut membatasi akses dokumen pengguna berdasarkan UID akun yang sedang login:

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null
        && request.auth.uid == userId;
    }
  }
}
```

Terapkan dan uji aturan sesuai struktur koleksi yang digunakan. Jangan membuka akses database pengguna dengan aturan `allow read, write: if true` pada penggunaan sebenarnya.

## Izin dan Konfigurasi Android

File manifest utama:

```text
android/app/src/main/AndroidManifest.xml
```

Proyek menggunakan `image_picker` untuk membuka kamera sistem dan `flutter_local_notifications` untuk notifikasi lokal. Plugin notifikasi meminta izin notifikasi Android melalui implementasi service.

Jika pengembangan atau versi Android yang digunakan membutuhkan deklarasi izin tambahan, sesuaikan Android Manifest dan konfigurasi plugin berdasarkan dokumentasi versi dependensi yang terpasang.

Konfigurasi `minSdk` saat ini mengikuti `flutter.minSdkVersion` dari Flutter Gradle Plugin, bukan angka yang ditulis langsung di `build.gradle.kts`.

## REST API wger

Service REST API berada pada:

```text
lib/services/exercise_api_service.dart
```

Endpoint yang digunakan:

```text
https://wger.de/api/v2/exerciseinfo/
```

Aplikasi mengirim permintaan HTTP dengan parameter `limit` dan `language`, kemudian membaca daftar latihan dari respons JSON. Jika permintaan gagal atau status HTTP bukan 200, aplikasi menampilkan informasi error melalui halaman Profil.

Koneksi internet diperlukan untuk mengambil data dari API. Pencatatan air minum dan olahraga secara lokal tidak bergantung pada API tersebut.

## Notifikasi

Service notifikasi berada pada:

```text
lib/services/notification_service.dart
```

Notifikasi saat ini digunakan untuk:
- Pengingat manual dari tombol notifikasi Dashboard.
- Pengingat manual dari menu Pengingat pada Profil.
- Konfirmasi setelah catatan aktivitas berhasil disimpan.

**Batasan:** Proyek belum mengimplementasikan penjadwalan pengingat berulang berdasarkan jam tertentu. Menu Pengingat saat ini mengirim notifikasi uji coba secara langsung.

## Pengujian

### Analisis dan pengujian otomatis

Jalankan:

```bash
flutter analyze
flutter test
```

Pengujian otomatis yang tersedia saat ini memeriksa serialisasi dan pembacaan kembali model `HealthEntry` melalui map yang digunakan oleh SQLite.

### Pengujian manual

Uji fungsi berikut pada perangkat atau emulator:

- Registrasi akun baru dan login.
- Logout dan login kembali.
- Penanganan email atau password yang salah.
- Menambahkan air melalui tombol 250 ml, 500 ml, dan 750 ml.
- Menambahkan aktivitas olahraga dan durasinya.
- Mengubah target air dan olahraga.
- Memeriksa ringkasan Dashboard.
- Memeriksa daftar riwayat dan grafik.
- Membuat booking dan memeriksa daftar jadwal.
- Mengambil referensi latihan dari wger API.
- Mengambil foto profil melalui kamera.
- Menguji notifikasi dari Dashboard, Profil, dan setelah pencatatan.
- Memeriksa data lokal SQLite.
- Memeriksa data pengguna, catatan, dan booking di Firestore setelah login dengan konfigurasi Firebase yang benar.

## Membuat APK

Untuk membuat APK release:

```bash
flutter build apk --release
```

Hasil build berada di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Konfigurasi signing pada repository masih menggunakan debug signing untuk build release. Untuk distribusi resmi, siapkan konfigurasi release signing sendiri.

## Batasan Implementasi Saat Ini

README ini menjelaskan fungsi yang ditemukan pada source code repository. Beberapa kemampuan yang belum tersedia atau masih sederhana adalah:

- Tracker air menggunakan pilihan cepat 250 ml, 500 ml, dan 750 ml; belum tersedia input jumlah manual.
- Grafik progress belum menghitung agregasi harian atau mingguan secara lengkap.
- Booking hanya memilih konsultan, tanggal, dan catatan; belum tersedia pilihan jam, pembatalan, atau pengelolaan status booking.
- Tips kesehatan di Dashboard masih berupa teks statis. Referensi latihan dari wger API ditampilkan melalui menu Profil.
- Notifikasi masih berupa notifikasi langsung/manual, belum pengingat otomatis terjadwal.
- Foto profil dari kamera hanya disimpan sementara di memori aplikasi selama aplikasi berjalan; belum diunggah ke Firebase Storage atau disimpan permanen.
- Pengaturan target disimpan lokal dan belum disinkronkan ke Firestore.
- Sinkronisasi cloud hanya mencoba mengirim catatan baru dan booking; belum ada sinkronisasi dua arah atau retry otomatis.
- Pengaturan edit nama dan tema terang/gelap belum tersedia pada UI saat ini.
- Pengujian otomatis masih terbatas pada model `HealthEntry`.

## Pembagian Tugas Kelompok

Proyek SehatKu dikembangkan oleh tiga anggota. Pembagian berikut merupakan pembagian tanggung jawab yang disarankan berdasarkan modul dan struktur source code. Sesuaikan nama anggota dan rincian kontribusi dengan pekerjaan yang benar-benar dilakukan.

### Anggota 1 – Frontend & UI/UX

Tanggung jawab:
1. Merancang dan mengembangkan tampilan UI/UX aplikasi.
2. Mengembangkan halaman Login dan Register dari sisi antarmuka.
3. Mengembangkan Dashboard.
4. Mengembangkan navigasi utama dan komponen UI yang digunakan ulang.
5. Mengembangkan halaman Profil dan Pengaturan.
6. Mengintegrasikan pengambilan foto profil menggunakan kamera.
7. Menjaga konsistensi tampilan antarhalaman.

Modul terkait:
- `lib/app/app_theme.dart`
- `lib/app/routes.dart`
- `lib/screens/auth_screen.dart`
- `lib/screens/home_screen.dart`
- `lib/screens/main_shell.dart`
- `lib/screens/profile_screen.dart`
- `lib/widgets/`

### Anggota 2 – Firebase, Database & Tracker

Tanggung jawab:
1. Mengintegrasikan Firebase Authentication untuk registrasi, login, dan logout.
2. Mengelola data profil pengguna di Cloud Firestore.
3. Mengembangkan database SQLite dan tabel penyimpanan lokal.
4. Mengembangkan logika pencatatan air minum.
5. Mengembangkan logika pencatatan olahraga.
6. Mengembangkan pengaturan target kesehatan harian.
7. Mengembangkan pengiriman catatan dan booking baru ke Firestore.

Modul terkait:
- `lib/controllers/auth_controller.dart`
- `lib/controllers/health_controller.dart`
- `lib/models/health_entry.dart`
- `lib/services/auth_service.dart`
- `lib/services/cloud_sync_service.dart`
- `lib/services/local_database_service.dart`
- `lib/screens/tracking_screen.dart`

### Anggota 3 – Progress, Booking, API, Notifikasi & Testing

Tanggung jawab:
1. Mengembangkan halaman riwayat dan progress.
2. Mengembangkan visualisasi grafik.
3. Mengembangkan fitur booking konsultasi sederhana.
4. Mengintegrasikan REST API wger untuk referensi latihan.
5. Mengembangkan service notifikasi lokal.
6. Melakukan pengujian manual dan otomatis.
7. Menyusun dokumentasi serta membantu integrasi akhir aplikasi.

Modul terkait:
- `lib/screens/progress_screen.dart`
- `lib/screens/booking_screen.dart`
- `lib/services/exercise_api_service.dart`
- `lib/services/notification_service.dart`
- `test/`

### Tanggung Jawab Bersama

Seluruh anggota bertanggung jawab untuk:
- Mengintegrasikan modul masing-masing.
- Melakukan code review dan memperbaiki bug.
- Menguji aplikasi sebelum demonstrasi.
- Menjaga konsistensi struktur dan kualitas kode.
- Mengelola repository GitHub dan menyelesaikan konflik perubahan kode.
- Menyiapkan APK, dokumentasi, dan presentasi proyek akhir.

## Informasi Proyek

**Nama aplikasi:** SehatKu  
**Jenis proyek:** Proyek Akhir Mobile Programming  
**Platform:** Android (Flutter)  
**Program Studi:** Sistem Informasi  
**Fakultas:** Sains dan Teknologi  
**Universitas:** Universitas Pesantren Tinggi Darul Ulum (Unipdu) Jombang

---
