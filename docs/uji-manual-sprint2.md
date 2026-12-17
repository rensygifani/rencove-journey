# Uji manual Sprint 2 (TK04)

Jalankan di emulator atau HP Android. Tandai [x] hanya bila benar-benar sudah dicoba dan lulus.

- Penguji: Rensy Indra Gifani
- Tanggal: 17 Des 2026
- Perangkat: emulator Android

Persiapan: masuk, isi profil (mis. tanggal hari-H 20 Okt 2027, 250 tamu, anggaran Rp100.000.000).

## Direktori dan detail vendor (US06)
- [x] Tab Vendor menampilkan chip Venue, Katering, MUA, Dekorasi, Foto; Venue menampilkan 3 vendor.
- [x] Kolom cari memfilter nama atau kota (mis. "joglo" menyisakan 1 vendor).
- [x] Filter kota, harga, dan Rating 4+ mengubah daftar; hasil kosong menampilkan "Vendor tidak ditemukan" dan "Reset filter" berfungsi.
- [x] Ketuk vendor membuka detail: paket, harga, dan ketersediaan tanggal hari-H.
- [x] Rumah Joglo Asri pada 20 Okt 2027 berstatus Penuh dan tombol pilih nonaktif.

## Perbandingan (US07)
- [x] Centang 2 atau 3 vendor memunculkan tombol "Bandingkan (n vendor)"; centang 1 lalu ketuk menampilkan pesan minimal 2.
- [x] Centang vendor ke-4 ditolak dengan pesan.
- [x] Tabel membandingkan harga, kapasitas, paket, rating, jadwal, dan selisih terhadap alokasi.
- [x] Kotak "Cara membaca selisih dan harga" tampil; vendor termurah yang tersedia ditandai "Disarankan".
- [x] Mengganti kategori mengosongkan centang perbandingan.

## Pilih vendor (US08)
- [x] "Pilih vendor" menampilkan lembar konfirmasi dengan tiga pilihan (Anggaran, DP 30%, pengingat).
- [x] Taman Bunga Hall Paket Silver: DP Rp8.400.000 dan sisa Rp19.600.000 tercatat di Pembayaran.
- [x] Mematikan "Masukkan ke Anggaran" tidak membuat pembayaran.
- [x] Memilih vendor lain pada kategori yang sama mengganti pilihan dan pembayarannya.
- [x] Kartu vendor yang dipilih berlabel "Terpilih".

## Pembayaran dan notifikasi (US09, US12, US14)
- [x] Pembayaran kosong menampilkan "Belum ada pembayaran".
- [x] Tambah pembayaran manual: nama kosong atau jumlah 0 ditolak; yang valid muncul di "Akan datang".
- [x] Ketuk pembayaran: "Tandai lunas" memindahkannya ke "Selesai" dengan label Lunas.
- [x] Pengingat H-3: pembayaran jatuh tempo dalam 3 hari muncul di Notifikasi "Hari ini".
- [x] "Ingatkan nanti" menyembunyikan pengingat; "Tandai lunas" dari Notifikasi bekerja.
- [x] Saat semua lunas, halaman Pembayaran menampilkan "Semua pembayaran lunas" dan Beranda menampilkan "Semua lunas".
- [x] Kartu Pembayaran terdekat di Beranda memuat tagihan berikutnya dan membuka halaman Pembayaran.

## Anggaran (US10, US13)
- [x] Proyeksi: menggeser tamu ke 300 dengan konsep Standar menampilkan Rp110 jt dan peringatan melebihi Rp10 jt (10%).
- [x] Konsep Intimate menurunkan dan Besar menaikkan proyeksi.
- [x] Rincian kategori menampilkan "terpakai / alokasi" dengan warna sesuai atau melebihi.
- [x] Realisasi kosong menampilkan pesan dan tombol ke Pembayaran.
- [x] Realisasi setelah memilih vendor menampilkan Terpakai, status, dan rincian kategori.
- [x] Beranda: kotak Terpakai berubah setelah ada pembayaran.

## Daftar tamu (US17)
- [x] Total 300 tamu (Pria 140, Wanita 120, Orang tua 40) dan "Katering dihitung untuk 300 porsi".
- [x] Filter Belum terkirim menampilkan 3 kelompok; Terkirim menampilkan 4 kelompok.

## Seserahan dan mahar (US21)
- [x] Awal: Perkiraan Rp11,0 jt, Aktual Rp8,9 jt, "3 dari 5 item dibeli".
- [x] Mahar emas berlabel "Lebih mahal Rp0,8 jt"; alat ibadah "Lebih hemat Rp0,1 jt"; kosmetik "Sesuai".
- [x] Ketuk item, isi harga aktual: total dan label berubah; harga 0 ditolak; "Tandai belum dibeli" bekerja.
- [x] Tutup lalu buka aplikasi: data pembayaran, pilihan vendor, dan seserahan tetap tersimpan.

## Otomatis
- [x] `flutter test` lulus (logic_test dan budget_test).
- [x] `flutter analyze` tanpa isu.