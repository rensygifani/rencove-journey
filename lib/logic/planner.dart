// Logika murni (tanpa Flutter) agar mudah diuji: tanggal, rupiah, tahap, checklist.

const List<String> _bulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String bulanSingkat(int month) => _bulan[month - 1];

String formatTanggal(DateTime d) =>
    '${d.day} ${bulanSingkat(d.month)} ${d.year}';

/// 100000000 -> "Rp 100.000.000"
String formatRupiah(num value) {
  final s = value.round().abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    b.write(s[i]);
    final remaining = s.length - i - 1;
    if (remaining > 0 && remaining % 3 == 0) b.write('.');
  }
  return '${value < 0 ? '-' : ''}Rp $b';
}

String _angka(double x) => x == x.roundToDouble()
    ? x.round().toString()
    : x.toStringAsFixed(1).replaceAll('.', ',');

/// 100000000 -> "Rp100 jt", 2500000 -> "Rp2,5 jt"
String shortRupiah(num value) {
  final v = value.toDouble();
  if (v >= 1e9) return 'Rp${_angka(v / 1e9)} M';
  if (v >= 1e6) return 'Rp${_angka(v / 1e6)} jt';
  return formatRupiah(value);
}

/// Selisih hari (tanggal saja) dari [now] sampai [target].
int daysUntil(DateTime target, DateTime now) {
  final a = DateTime.utc(target.year, target.month, target.day);
  final b = DateTime.utc(now.year, now.month, now.day);
  return a.difference(b).inDays;
}

String countdownLabel(int days) {
  if (days > 0) return 'H-$days';
  if (days == 0) return 'Hari-H';
  return 'H+${-days}';
}

// ---------------------------------------------------------------- Tahap

class Stage {
  const Stage({
    required this.id,
    required this.title,
    required this.shortName,
    required this.startOffset,
    required this.endOffset,
    required this.hint,
    required this.items,
  });

  final String id;
  final String title;
  final String shortName;

  /// Hari relatif terhadap hari-H (negatif = sebelum hari-H).
  final int startOffset;
  final int endOffset;
  final String hint;
  final List<String> items;
}

const List<Stage> kStages = [
  Stage(
    id: 'lamaran',
    title: 'Persiapan Lamaran',
    shortName: 'Lamaran',
    startOffset: -120,
    endOffset: -75,
    hint: 'Cek kebutuhan lighting dan konsumsi kru.',
    items: [
      'Tentukan tanggal rencana',
      'Tetapkan anggaran awal',
      'Diskusikan daftar tamu dengan keluarga',
      'Pilih dan pesan venue lamaran',
      'Pesan katering lamaran',
      'Siapkan busana lamaran',
      'Pesan dokumentasi (foto)',
      'Siapkan cincin',
    ],
  ),
  Stage(
    id: 'seserahan',
    title: 'Persiapan Seserahan dan Mahar',
    shortName: 'Seserahan dan Mahar',
    startOffset: -90,
    endOffset: -45,
    hint: 'Bandingkan harga emas sebelum membeli mahar.',
    items: [
      'Tentukan daftar seserahan',
      'Tetapkan anggaran seserahan',
      'Beli mahar perhiasan emas',
      'Beli alat ibadah',
      'Beli pakaian dan sepatu',
      'Beli kosmetik',
      'Siapkan makanan dan kue',
      'Hias dan susun kotak seserahan',
      'Konfirmasi waktu serah terima',
    ],
  ),
  Stage(
    id: 'akad',
    title: 'Persiapan Akad',
    shortName: 'Akad',
    startOffset: -60,
    endOffset: -3,
    hint: 'Cocokkan persyaratan dengan KUA setempat.',
    items: [
      'Daftar ke KUA',
      'Siapkan dokumen nikah',
      'Tentukan jadwal akad',
      'Tentukan wali dan saksi nikah',
      'Siapkan busana akad',
      'Siapkan mas kawin',
      'Pesan dekorasi akad',
      'Pesan dokumentasi akad',
      'Pesan konsumsi akad',
      'Undang keluarga inti',
      'Latihan ijab kabul',
      'Siapkan perlengkapan akad',
    ],
  ),
  Stage(
    id: 'resepsi',
    title: 'Persiapan Resepsi',
    shortName: 'Resepsi',
    startOffset: -45,
    endOffset: -3,
    hint: 'Konfirmasi jumlah tamu sebelum memesan katering.',
    items: [
      'Pilih dan pesan venue resepsi',
      'Pesan katering',
      'Pesan MUA dan busana',
      'Pesan dekorasi',
      'Pesan dokumentasi',
      'Pilih hiburan atau MC',
      'Cetak dan kirim undangan',
      'Konfirmasi jumlah tamu',
      'Susun rundown resepsi',
      'Siapkan souvenir',
      'Siapkan transportasi',
      'Cek jadwal semua vendor',
    ],
  ),
  Stage(
    id: 'harih',
    title: 'Persiapan Hari-H',
    shortName: 'Hari-H',
    startOffset: -7,
    endOffset: 0,
    hint: 'Istirahat cukup malam sebelumnya.',
    items: [
      'Konfirmasi final jumlah tamu',
      'Konfirmasi jadwal semua vendor',
      'Siapkan rundown akad dan resepsi',
      'Cek lighting dan konsumsi kru',
      'Siapkan dokumen yang dibawa ke KUA',
      'Siapkan busana dan perlengkapan',
      'Siapkan dana cadangan',
      'Briefing keluarga inti',
      'Atur transportasi hari-H',
      'Istirahat cukup malam sebelumnya',
    ],
  ),
];

String itemId(Stage s, int index) => '${s.id}-$index';

int totalItems([List<Stage> stages = kStages]) =>
    stages.fold(0, (sum, s) => sum + s.items.length);

int stageDone(Stage s, Set<String> done) {
  var n = 0;
  for (var i = 0; i < s.items.length; i++) {
    if (done.contains(itemId(s, i))) n++;
  }
  return n;
}

int doneCount(Set<String> done, [List<Stage> stages = kStages]) =>
    stages.fold(0, (sum, s) => sum + stageDone(s, done));

double overallProgress(Set<String> done, [List<Stage> stages = kStages]) {
  final total = totalItems(stages);
  return total == 0 ? 0 : doneCount(done, stages) / total;
}

/// Tahap aktif = tahap pertama yang belum selesai (atau tahap terakhir).
int activeStageIndex(Set<String> done, [List<Stage> stages = kStages]) {
  for (var i = 0; i < stages.length; i++) {
    if (stageDone(stages[i], done) < stages[i].items.length) return i;
  }
  return stages.length - 1;
}

String stageRange(Stage s, DateTime wedding) {
  final a = wedding.add(Duration(days: s.startOffset));
  final b = wedding.add(Duration(days: s.endOffset));
  if (a.year == b.year) {
    if (a.month == b.month) return '${bulanSingkat(a.month)} ${a.year}';
    return '${bulanSingkat(a.month)} - ${bulanSingkat(b.month)} ${b.year}';
  }
  return '${bulanSingkat(a.month)} ${a.year} - ${bulanSingkat(b.month)} ${b.year}';
}

// ------------------------------------------------------------- Dokumen & KUA

class DocItem {
  const DocItem(this.name, {this.conditional = false});
  final String name;
  final bool conditional;
}

const List<DocItem> kDocs = [
  DocItem('KTP'),
  DocItem('Kartu Keluarga'),
  DocItem('Akta kelahiran'),
  DocItem('Pas foto'),
  DocItem('Surat pengantar RT/RW'),
  DocItem('Surat keterangan sehat'),
  DocItem('Surat N1-N4 (kelurahan)'),
  DocItem('Materai'),
  DocItem('Surat izin orang tua (bila di bawah 21 tahun)', conditional: true),
  DocItem(
    'Akta cerai atau surat kematian (bila pernah menikah)',
    conditional: true,
  ),
  DocItem('Surat izin komandan (bila TNI atau Polri)', conditional: true),
  DocItem('Surat rekomendasi nikah (bila beda wilayah)', conditional: true),
];

String docId(int index) => 'doc-$index';

class KuaStep {
  const KuaStep(this.title, this.subtitle);
  final String title;
  final String subtitle;
}

const List<KuaStep> kKuaSteps = [
  KuaStep('Siapkan dokumen', 'KTP, KK, akta, pas foto'),
  KuaStep('Ambil surat N1-N4', 'Di kelurahan atau desa'),
  KuaStep('Daftar ke KUA', 'Bawa berkas lengkap'),
  KuaStep('Verifikasi berkas', 'Oleh petugas KUA'),
  KuaStep('Tentukan jadwal akad', 'Sesuaikan dengan hari-H'),
];

// ------------------------------------------------------------------ Tabungan

/// Berapa kali setoran bulanan lagi agar target tercapai.
int setoranTersisa(num sisaTarget, num setoranBulanan) {
  if (sisaTarget <= 0 || setoranBulanan <= 0) return 0;
  return (sisaTarget / setoranBulanan).ceil();
}
