# Rencove Journey (Sprint 1)

Aplikasi Flutter (Android) perencana pernikahan mandiri. Kode ini adalah hasil
**Sprint 1** pada Sprint Planning Sesi 10 (Rabu 9 sampai Selasa 15 Desember 2026).

## Status Sprint 1
- 12 dari 13 item selesai penuh; 1 item sebagian (US14, menunggu modul pembayaran Sprint 2).
- Velocity: 33,5 dari 35,5 jam rencana (sekitar 94%).
- Pengujian: 11 tes otomatis lulus (`flutter test`), `flutter analyze` tanpa isu, dan
  uji manual 30 dari 30 butir lulus (lihat `docs/uji-manual-sprint1.md`).
- Daily Scrum, Sprint Review, dan Retrospective ada di `docs/daily-log.md`.

## Isi Sprint 1 dan lokasi kodenya

| Item | Layar HiFi | Berkas utama |
|---|---|---|
| TK01 Setup proyek, Firebase, repository | - | `pubspec.yaml`, `lib/main.dart`, `lib/firebase_options.dart`, `android/app/google-services.json`, `firebase.json`, README ini |
| TK02 Dasar tampilan Flutter | semua | `lib/theme.dart`, `lib/widgets/common.dart`, `lib/screens/shell.dart` |
| US01 Onboarding | H01 | `lib/screens/onboarding_page.dart` |
| US02 Daftar dan masuk (Firebase Authentication) | H02 | `lib/screens/auth_page.dart`, `lib/services/auth_service.dart` |
| US03 Profil pernikahan | H03 | `lib/screens/profile_form_page.dart` |
| US22 Kondisi kosong dan memuat (dasar) | - | `EmptyState`, `LoadingView` di `lib/widgets/common.dart` |
| US04 Beranda | H04 | `lib/screens/home_page.dart` |
| US05 Garis waktu dan checklist | H05, H06 | `lib/screens/timeline_page.dart`, `lib/screens/stage_detail_page.dart` |
| US11 Dokumen nikah dan alur KUA | H13, H25 | `lib/screens/documents_page.dart`, `lib/screens/kua_flow_page.dart` |
| US14 Checklist selesai | H17 | `lib/screens/stage_detail_page.dart` (banner tahap selesai) |
| US28 Menu Lainnya (dasar) | H24 | `lib/screens/more_page.dart` |
| US19 Tabungan | H22 | `lib/screens/savings_page.dart` |
| TK03 Pengujian | - | `test/logic_test.dart`, `docs/uji-manual-sprint1.md` |

Logika yang dapat diuji (tanggal, rupiah, tahap, checklist, tabungan) ada di
`lib/logic/planner.dart`. Penyimpanan lokal dan status aplikasi ada di
`lib/state/app_state.dart`.

### Catatan jujur tentang cakupan
- **US14**: umpan balik "semua checklist selesai" sudah ada. Status "semua lunas"
  bergantung pada pembayaran vendor (Sprint 2), jadi Beranda baru menampilkan
  "Belum ada tagihan".
- Tab **Vendor** dan **Anggaran** hanya halaman "Segera hadir" (Sprint 2).
- Tombol bagi fitur bertanda "-" di backlog (Google Sign-In, Lupa kata sandi,
  Tambah item checklist, Tambah dokumen lain, Ubah adat atau daerah, dan lainnya)
  menampilkan pesan "segera hadir", bukan halaman kosong.
- Login memakai **Firebase Authentication (Email/Password)**. Data checklist, dokumen,
  dan setoran disimpan lokal (shared_preferences) per akun; Firebase belum dipakai
  untuk data lain pada Sprint 1.

## Cara menjalankan

Prasyarat: Flutter SDK, serta emulator atau HP Android.

```bash
git clone https://github.com/rensygifani/rencove-journey.git
cd rencove-journey

flutter pub get
flutter test        # 11 tes otomatis
flutter analyze     # tanpa isu
flutter run         # jalankan di emulator atau HP Android
```

Repository ini sudah memuat folder `android/` dan konfigurasi Firebase
(project `rencove-journey-f5fdd`, aplikasi Android `com.example.rencove_journey`),
jadi tidak perlu `flutter create` atau `flutterfire configure` untuk menjalankannya.

Bila inisialisasi Firebase gagal (misalnya konfigurasi dihapus), aplikasi otomatis
memakai **mode lokal** (login simulasi di perangkat) agar tetap bisa didemokan.

### Memakai project Firebase sendiri
1. Buat project di https://console.firebase.google.com.
2. Authentication > Sign-in method > aktifkan **Email/Password**.
3. Di folder proyek:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --platforms=android
   ```
   Perintah ini mendaftarkan aplikasi Android (`com.example.rencove_journey`) dan menimpa
   `lib/firebase_options.dart` serta `android/app/google-services.json`.
4. Jika muncul galat `minSdkVersion`, ubah `minSdk` di `android/app/build.gradle.kts`
   menjadi 23 atau lebih.

### Build APK untuk demo
```bash
flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk
```

## Struktur folder
```
lib/
  logic/       planner.dart (logika yang diuji)
  screens/     halaman aplikasi
  services/    auth_service.dart (Firebase dan mode lokal)
  state/       app_state.dart
  widgets/     komponen bersama
  main.dart, theme.dart, firebase_options.dart
test/          logic_test.dart
docs/          daily-log.md, uji-manual-sprint1.md
android/       proyek Android dan google-services.json
```

## Riwayat dan rencana
Sprint 1 diunggah ke GitHub pada 15 Desember 2026; riwayat perubahan ada di tab Commits.
Rencana Sprint 2 (16 sampai 22 Desember): vendor, perbandingan, pilih vendor, tagihan,
notifikasi, proyeksi dan anggaran, daftar tamu, seserahan, serta build APK untuk demo,
dengan commit kecil dan rutin tiap hari kerja.

## Catatan teknis
- Palet warna dan ukuran mengikuti desain HiFi Sesi 8 (primer `#B03A5B`).
- Font memakai bawaan Android (Roboto); desain HiFi memakai Arial.