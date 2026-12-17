# Daily Scrum Log - Rencove Journey

Format: yang selesai kemarin, rencana hari ini, hambatan. Isi 5 menit di awal sesi kerja.

## Sprint 1 (Rabu 9 sampai Selasa 15 Des 2026)

> Catatan: bagian "Selesai" dan "Hambatan" Day 1 sampai Day 6 diisi berdasarkan ingatan dan hasil kerja di repository, bukan dicatat harian pada saat itu.

### Day 1 - Rabu 9 Des
- Selesai:
- Rencana hari ini: TK01 (setup Flutter, Firebase, repo, Kanban), TK02 (dasar tampilan)
- Hambatan:

### Day 2 - Kamis 10 Des
- Selesai:
- Rencana hari ini: TK02, US01 onboarding, US02 daftar dan masuk
- Hambatan:

### Day 3 - Jumat 11 Des
- Selesai:
- Rencana hari ini: US03 profil, US22 kondisi kosong dan memuat, mulai US04 Beranda
- Hambatan:

### Day 4 - Sabtu 12 Des
- Selesai:
- Rencana hari ini: US04 Beranda, US05 garis waktu dan checklist
- Hambatan:

### Day 5 - Minggu 13 Des
- Selesai:
- Rencana hari ini: US05 checklist, US11 dokumen nikah dan alur KUA
- Hambatan:

### Day 6 - Senin 14 Des
- Selesai:
- Rencana hari ini: US14, US28 menu Lainnya, US19 tabungan, TK03 pengujian
- Hambatan:

## Sprint Review 1 (Selasa 15 Des)
- Pekerjaan hari ini: konfigurasi Firebase (flutterfire configure), uji daftar akun di Firebase Authentication, flutter test (11 tes lulus), push ke GitHub, dan finalisasi laporan.
- Hambatan: project Firebase pertama dibuat di akun Google yang salah sehingga flutterfire configure tidak menemukan project; diselesaikan dengan membuat ulang project di akun yang benar dan mengaktifkan kembali login Email/Password.
- Yang didemokan: aplikasi Android dengan alur onboarding sampai tabungan.
- Masukan: menunggu komentar dosen setelah laporan dikumpulkan.

## Sprint Retrospective 1
- Berjalan baik: Logika tanggal, tahap, checklist, dan tabungan dipisah di planner.dart sehingga dapat diuji (11 tes otomatis lulus); Firebase Authentication terpasang dengan mode lokal sebagai cadangan; cakupan dicatat di README; fitur belum jadi diberi label Segera, bukan halaman kosong.
- Perlu diperbaiki: Konfigurasi Firebase baru dikerjakan di akhir sprint dan sempat salah akun; pencatatan Daily Scrum dan hasil uji manual perlu lebih rutin; estimasi Sprint 1 hampir penuh (35,5 dari 36 jam) tanpa cadangan.
- Tindakan untuk Sprint 2: Pastikan akun Google yang sama dipakai di Firebase Console, Firebase CLI, dan Android Studio sejak hari pertama; isi daily-log setiap sesi kerja; commit kecil tiap hari; sisakan cadangan jam; selesaikan sisa US14 setelah modul pembayaran.

## Sprint 2 (Rabu 16 sampai Kamis 17 Des 2026, ditutup pada Sesi 12/AFL-3)

> Ringkasan ini ditulis pada penutupan sprint (17 Des), bukan catatan harian. Commit Sprint 2 juga baru dibuat pada 17 Des.
>
> Sebagian pekerjaan Sprint 2 sudah dikerjakan bersamaan dengan Sprint 1 karena khawatir waktunya tidak cukup. Pada 16–17 Des dilakukan penyelesaian, pengujian, dan commit, sehingga velocity Sprint 2 tidak mencerminkan kapasitas kerja dua hari.

### Hasil
- Selesai: US06, US07, US08, US09, US10, US12, US13, US17, US21, dan TK04 (10 item, 31,5 dari 33 jam).
- Belum: TK15 build APK (1,5 jam), dikembalikan ke Product Backlog.
- Pengujian: flutter test 31 lulus, flutter analyze tanpa isu, uji manual 34 skenario lulus.
- Hambatan: aplikasi sempat dikira tidak bisa dibuka karena emulator yang dipilih keliru.

## Sprint Retrospective 2
- Berjalan baik: logika Sprint 2 dipisah di budget.dart dan diuji otomatis; fitur Sprint 1 tetap lolos tes.
- Perlu diperbaiki: commit tidak harian; TK15 belum dikerjakan.
- Tindakan: commit kecil per fitur setiap hari kerja; jadwal sprint diselaraskan dengan jadwal kuliah sejak Planning; build APK lebih awal.