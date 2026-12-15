# Rencove Journey (Sprint 1)

Aplikasi Flutter perencana pernikahan mandiri. Kode ini menyelesaikan **Sprint 1**
pada Sprint Planning Sesi 10 (Rabu 9 sampai Selasa 15 Desember 2026).

## Isi Sprint 1 dan lokasi kodenya

| Item | Layar HiFi | Berkas utama |
|---|---|---|
| TK01 Setup proyek, Firebase, repository | - | `pubspec.yaml`, `lib/main.dart`, `lib/firebase_options.dart`, README ini |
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
- Data checklist, dokumen, dan setoran disimpan lokal (shared_preferences) per akun.
  Firebase hanya dipakai untuk login pada Sprint 1.

## Cara menjalankan

Berkas ini hanya berisi `lib/`, `test/`, dan `pubspec.yaml`. Folder platform
(`android/` dll.) dibuat oleh Flutter:

```bash
# 1. buat proyek kosong, lalu salin berkas dari paket ini ke dalamnya
flutter create --org com.rensy --project-name rencove_journey --platforms android rencove_journey
# salin lib/, test/, docs/, README.md, pubspec.yaml dari paket ini ke rencove_journey/ (timpa)
cd rencove_journey
rm -f test/widget_test.dart   # berkas contoh bawaan, tidak dipakai

# 2. pasang dependensi dan uji
flutter pub get
flutter test

# 3. jalankan di emulator atau HP Android
flutter run
```

Tanpa konfigurasi Firebase, aplikasi otomatis memakai **mode lokal** (login simulasi
di perangkat; ada banner penjelasnya di layar masuk). Aplikasi tetap bisa didemokan.

### Mengaktifkan Firebase Authentication
1. Buat proyek di https://console.firebase.google.com, tambahkan aplikasi Android
   (package `com.rensy.rencove_journey`).
2. Authentication > Sign-in method > aktifkan **Email/Password**.
3. Di folder proyek:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Perintah ini menimpa `lib/firebase_options.dart` dengan konfigurasi asli.
4. Jika muncul galat `minSdkVersion`, ubah `minSdk` di `android/app/build.gradle(.kts)`
   menjadi 23 atau lebih.

### Build APK untuk demo
```bash
flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk
```

### GitHub (untuk laporan Sesi 11 dan 12)
```bash
git init
git add .
git commit -m "feat: sprint 1 - akun, profil, beranda, garis waktu, checklist"
git branch -M main
git remote add origin https://github.com/<username>/rencove-journey.git
git push -u origin main
```
Commit kecil dan rutin (minimal satu per hari kerja), dan mencatat Daily Scrum di
`docs/daily-log.md`.

## Catatan teknis
- Palet warna dan ukuran mengikuti desain HiFi Sesi 8 (primer `#B03A5B`).
- Font memakai bawaan Android (Roboto); desain HiFi memakai Arial.
