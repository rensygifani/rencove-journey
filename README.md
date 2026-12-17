# Rencove Journey (Sprint 1 dan Sprint 2)

Aplikasi Flutter (Android) perencana pernikahan mandiri. Kode ini adalah hasil
**Sprint 1** (Rabu 9 sampai Selasa 15 Desember 2026) dan **Sprint 2** (Rabu 16 sampai
Kamis 17 Desember 2026, ditutup pada Sesi 12/AFL-3), mengikuti Sprint Planning Sesi 10.

## Status Sprint 1
- 12 dari 13 item selesai penuh; 1 item sebagian (US14, menunggu modul pembayaran Sprint 2).
- Velocity: 33,5 dari 35,5 jam rencana (sekitar 94%).
- Pengujian: 11 tes otomatis lulus (`flutter test`), `flutter analyze` tanpa isu, dan
  uji manual 30 dari 30 butir lulus (lihat `docs/uji-manual-sprint1.md`).
- Daily Scrum, Sprint Review, dan Retrospective ada di `docs/daily-log.md`.

## Status Sprint 2
- Kode semua item Sprint 2 sudah ada (tabel di bawah). Uji manual ada di
  `docs/uji-manual-sprint2.md` sudah **dijalankan pada 17 Des 2026: 34 skenario lulus**.
- Tes otomatis logika Sprint 2: `test/budget_test.dart` (20 kasus uji), selain
  `test/logic_test.dart` (11 kasus uji).
- Semua nama vendor, harga, rating, data tamu, dan harga seserahan awal adalah **data contoh**
  mengikuti desain HiFi Sesi 8.

## Isi Sprint 2 dan lokasi kodenya

| Item | Layar HiFi | Berkas utama |
|---|---|---|
| US06 Direktori dan detail vendor | H07, H08 | `lib/screens/vendor_page.dart`, `lib/screens/vendor_detail_page.dart` |
| US07 Perbandingan vendor (perbaikan U2) | H09 | `lib/screens/compare_page.dart` |
| US08 Pilih vendor, masuk Anggaran, catat DP | H10 | `lib/screens/choose_vendor_sheet.dart`, `AppState.chooseVendor` |
| US09 Pembayaran, tandai lunas, pengingat H-3 | H11 | `lib/screens/payments_page.dart`, `needsReminder` di `lib/logic/budget.dart` |
| US12 Notifikasi pembayaran | H14 | `lib/screens/notifications_page.dart` |
| US10 Proyeksi anggaran (perbaikan U4) | H12 | `lib/screens/budget_page.dart` (tab Proyeksi), `buildProjection` |
| US13 Anggaran kondisi akhir | H15 | `lib/screens/budget_page.dart` (tab Realisasi), `buildRealization` |
| US17 Daftar tamu dan porsi katering (perbaikan F4) | H20 | `lib/screens/guests_page.dart` |
| US21 Seserahan dan mahar (perbaikan F1, U3) | H26 | `lib/screens/seserahan_page.dart` |
| US14 (sisa) Status Semua lunas | H16 | `AppState.paymentSummary`, banner di `payments_page.dart` |
| TK04 Pengujian Sprint 2 | - | `test/budget_test.dart`, `docs/uji-manual-sprint2.md` |
| TK15 Build APK demo | - | bagian "Build APK untuk demo" di bawah |

Logika murni Sprint 2 (vendor, anggaran, pembayaran, notifikasi, tamu, seserahan) ada di
`lib/logic/budget.dart`.

### Catatan cakupan Sprint 2
- Vendor dipilih per kategori (Venue, Katering, MUA, Dekorasi, Foto); memilih ulang pada
  kategori yang sama mengganti pilihan beserta pembayarannya.
- DP 30% dicatat lunas hari ini; sisanya jatuh tempo H-3 sebelum hari-H. Pengingat H-3
  muncul di layar Notifikasi (bukan notifikasi dorong ke HP).
- Proyeksi: venue memakai harga vendor terpilih; kategori lain diperkirakan dari jumlah
  tamu dan konsep acara. Tombol "Ubah alokasi anggaran" masih "segera hadir".
- Daftar tamu memakai data contoh; menambah atau mengubah tamu belum ada.
- Fitur bertanda "-" (Hubungi vendor, Tugas dan Kolaborasi, Asisten AI, dan lainnya)
  tetap menampilkan "segera hadir".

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
- **US14**: umpan balik "semua checklist selesai" ada sejak Sprint 1. Status "Semua lunas"
  dilengkapi pada Sprint 2 setelah modul pembayaran selesai.
- Tab **Vendor** dan **Anggaran** pada Sprint 1 hanya halaman "Segera hadir"; keduanya
  dikerjakan pada Sprint 2.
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
flutter test        # logic_test (11) dan budget_test (20)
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
  logic/       planner.dart (Sprint 1) dan budget.dart (Sprint 2), logika yang diuji
  screens/     halaman aplikasi
  services/    auth_service.dart (Firebase dan mode lokal)
  state/       app_state.dart
  widgets/     komponen bersama
  main.dart, theme.dart, firebase_options.dart
test/          logic_test.dart, budget_test.dart
docs/          daily-log.md, uji-manual-sprint1.md, uji-manual-sprint2.md
android/       proyek Android dan google-services.json
```

## Riwayat dan rencana
Sprint 1 diunggah ke GitHub pada 15 Desember 2026; riwayat perubahan ada di tab Commits.
Sprint 2 (16 sampai 17 Desember) ditutup pada Sesi 12: vendor, perbandingan, pilih vendor,
tagihan, notifikasi, proyeksi dan anggaran, daftar tamu, serta seserahan sudah selesai.
Build APK (TK15) belum dibangun dan dikembalikan ke Product Backlog.

## Catatan teknis
- Palet warna dan ukuran mengikuti desain HiFi Sesi 8 (primer `#B03A5B`).
- Font memakai bawaan Android (Roboto); desain HiFi memakai Arial.