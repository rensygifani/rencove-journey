# Build APK untuk demo (TK15)

Prasyarat: `flutter doctor` tanpa masalah, serta `flutter test` dan `flutter analyze` bersih.

```bash
flutter clean
flutter pub get
flutter build apk --release
```

Hasil: `build/app/outputs/flutter-apk/app-release.apk`. Template Flutter menandatangani build
release dengan kunci debug, cukup untuk demo (bukan untuk Play Store).

## Memasang ke HP
- Kabel USB (mode pengembang aktif): `adb install -r build/app/outputs/flutter-apk/app-release.apk`
- Atau kirim berkas APK lewat chat atau Google Drive, buka di HP, lalu izinkan pemasangan dari sumber ini.

## Firebase App Distribution (opsional)
1. Firebase Console > App Distribution > mulai, pilih aplikasi Android.
2. Unggah `app-release.apk`, tambahkan penguji (email), lalu distribusikan.

## Daftar periksa sebelum demo
- [ ] APK terpasang dan terbuka di HP.
- [ ] Daftar atau masuk dengan akun demo berhasil (butuh internet untuk Firebase Authentication).
- [ ] Profil terisi (mis. hari-H 20 Okt 2027, 250 tamu, anggaran Rp100.000.000).
- [ ] Alur demo dicoba sekali: bandingkan 3 venue, pilih Taman Bunga Hall, ubah tamu ke 300, lihat Pembayaran, Notifikasi, Daftar Tamu, Seserahan.
- [ ] Salinan APK dan tangkapan layar disimpan sebagai cadangan bila demo langsung bermasalah.
