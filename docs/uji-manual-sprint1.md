# Uji manual Sprint 1 (TK03)

Jalankan di emulator atau HP Android. Tandai [x] bila lulus.

- Penguji: Rensy Indra Gifani
- Tanggal: 15 Des 2026
- Perangkat: emulator Android

## Onboarding dan akun (US01, US02)
- [x] Pertama kali dibuka: tampil 3 slide; Lanjut berpindah slide; slide terakhir tombol "Mulai".
- [x] "Lewati" langsung menuju layar masuk.
- [x] Daftar dengan nama, email, kata sandi 6+ karakter berhasil dan lanjut ke Profil.
- [x] Email tidak valid atau kata sandi < 6 karakter menampilkan pesan.
- [x] Daftar dengan email yang sama: pesan "Email sudah terdaftar".
- [x] Masuk dengan kata sandi salah: pesan "Email atau kata sandi salah".
- [x] Tutup lalu buka lagi aplikasi: tetap masuk (tidak onboarding ulang).
- [x] Keluar (Lainnya > Profil dan Pengaturan > Keluar) kembali ke layar masuk.
- [x] Tombol Google dan "Lupa kata sandi?" menampilkan "segera hadir".

## Profil (US03)
- [x] Tanggal dipilih lewat kalender; konsep Intimate/Standar/Besar bisa dipilih.
- [x] Penggeser jumlah tamu dan kolom angka saling mengikuti.
- [x] Anggaran 0 atau kosong ditolak dengan pesan.
- [x] Simpan dan mulai membuka Beranda.

## Beranda, garis waktu, checklist (US04, US05, US14)
- [x] Hitung mundur sesuai tanggal profil.
- [x] Kartu "Pembayaran terdekat" berada di atas "Progres persiapan".
- [x] Garis waktu menampilkan 5 tahap berlabel "Persiapan"; tahap aktif bertanda "Sekarang".
- [x] Mencentang item mengubah progres tahap, progres Beranda, dan tugas hari ini.
- [x] Menyelesaikan semua item satu tahap: muncul banner hijau; tahap aktif berpindah.
- [x] Data tetap setelah aplikasi ditutup dan dibuka lagi.
- [x] "+ Tambah item" menampilkan "segera hadir".

## Dokumen dan KUA (US11)
- [x] Lainnya > Administrasi Nikah: 12 dokumen, 6 tercentang di awal.
- [x] Centang mengubah angka "x dari 12 dokumen" (juga di menu Lainnya).
- [x] Alur pendaftaran KUA: 5 langkah, langkah "Sekarang" berpindah saat dicentang.

## Tabungan (US19) dan menu (US28)
- [x] Awal: kondisi kosong "Belum ada setoran" dengan tombol Catat setoran.
- [x] Catat setoran: sisa target, setoran tersisa, dan progres berubah.
- [x] Setoran 0 ditolak.
- [x] Menu Lainnya: fitur belum jadi berlabel "Segera" dan tidak membuka halaman kosong.
- [x] Tab Vendor dan Anggaran menampilkan "Segera hadir".

## Tes otomatis
- [x] `flutter test` lulus (11 tes, 15 Des 2026).
- [x] `flutter analyze` tanpa isu (No issues found, 15 Des 2026).

## Ringkasan hasil
- Butir lulus: 30 dari 30
- Butir gagal atau ditunda: tidak ada