// Logika murni Sprint 2 (tanpa Flutter) agar mudah diuji: vendor, anggaran,
// pembayaran, notifikasi, daftar tamu, dan seserahan.
//
// Semua nama vendor, harga, rating, dan jumlah tamu di berkas ini adalah DATA
// CONTOH yang mengikuti desain HiFi Sesi 8, bukan data nyata.

import 'planner.dart';

// ------------------------------------------------------------------ Format

/// 800000 -> "Rp0,8 jt"; selalu satu angka desimal (dipakai layar Seserahan).
String jtSatuDesimal(num value) =>
    'Rp${(value / 1e6).toStringAsFixed(1).replaceAll('.', ',')} jt';

/// Selisih bertanda: 5000000 -> "+Rp5 jt", -2000000 -> "-Rp2 jt", 0 -> "Rp0".
String selisihLabel(int delta) {
  if (delta == 0) return 'Rp0';
  final sign = delta > 0 ? '+' : '-';
  return '$sign${shortRupiah(delta.abs())}';
}

/// "H-30" untuk tanggal [due] terhadap hari-H [wedding] (H-0 menjadi "Hari-H").
String offsetHariH(DateTime due, DateTime wedding) =>
    countdownLabel(daysUntil(wedding, due));

// ------------------------------------------------------------------ Vendor

class VendorCategory {
  const VendorCategory(this.id, this.label, this.budgetId);
  final String id;
  final String label;

  /// Kategori anggaran tempat biaya vendor ini dicatat.
  final String budgetId;
}

const List<VendorCategory> kVendorCategories = [
  VendorCategory('venue', 'Venue', 'venue'),
  VendorCategory('katering', 'Katering', 'katering'),
  VendorCategory('mua', 'MUA', 'mua'),
  VendorCategory('dekorasi', 'Dekorasi', 'dekorasi'),
  VendorCategory('foto', 'Foto', 'dokumentasi'),
];

VendorCategory vendorCategory(String id) =>
    kVendorCategories.firstWhere((c) => c.id == id);

class VendorPackage {
  const VendorPackage(this.name, this.detail, this.price, this.summary);
  final String name; // "Silver"
  final String detail; // "250 tamu, 8 jam, dekor dasar"
  final int price; // rupiah
  final String summary; // "Silver, 8 jam" (baris Paket di perbandingan)
}

class Vendor {
  const Vendor({
    required this.id,
    required this.name,
    required this.category,
    required this.city,
    required this.rating,
    required this.packages,
    this.capacity,
    this.fullDates = const [],
    this.priceUpdated = '18 Jun 2027',
  });

  final String id;
  final String name;
  final String category; // id VendorCategory
  final String city;
  final double rating;
  final int? capacity; // hanya venue
  final List<VendorPackage> packages;

  /// Tanggal penuh (yyyy-MM-dd).
  final List<String> fullDates;
  final String priceUpdated;

  /// Paket pertama dipakai sebagai paket bawaan pada daftar dan perbandingan.
  VendorPackage get basePackage => packages.first;
  int get startPrice =>
      packages.map((p) => p.price).reduce((a, b) => a < b ? a : b);

  bool availableOn(DateTime d) => !fullDates.contains(isoDate(d));
}

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

const List<Vendor> kVendors = [
  // Venue (HiFi H07 sampai H09)
  Vendor(
    id: 'harmoni',
    name: 'Gedung Harmoni',
    category: 'venue',
    city: 'Mojokerto',
    rating: 4.8,
    capacity: 500,
    packages: [
      VendorPackage('Gold', '500 tamu, 10 jam, dekor lengkap', 35000000, 'Gold, 10 jam'),
      VendorPackage('Platinum', '500 tamu, 12 jam, dekor premium', 46000000, 'Platinum, 12 jam'),
    ],
  ),
  Vendor(
    id: 'bunga',
    name: 'Taman Bunga Hall',
    category: 'venue',
    city: 'Mojokerto',
    rating: 4.6,
    capacity: 350,
    packages: [
      VendorPackage('Silver', '250 tamu, 8 jam, dekor dasar', 28000000, 'Silver, 8 jam'),
      VendorPackage('Gold', '250 tamu, 10 jam, dekor lengkap', 34000000, 'Gold, 10 jam'),
    ],
  ),
  Vendor(
    id: 'joglo',
    name: 'Rumah Joglo Asri',
    category: 'venue',
    city: 'Mojokerto',
    rating: 4.5,
    capacity: 250,
    fullDates: ['2027-10-20'],
    packages: [
      VendorPackage('Standar', '250 tamu, 6 jam, dekor dasar', 22000000, 'Standar, 6 jam'),
      VendorPackage('Plus', '250 tamu, 8 jam, dekor lengkap', 26000000, 'Plus, 8 jam'),
    ],
  ),
  // Katering
  Vendor(
    id: 'nusantara',
    name: 'Dapur Nusantara',
    category: 'katering',
    city: 'Surabaya',
    rating: 4.7,
    packages: [
      VendorPackage('Prasmanan 250', '250 porsi, prasmanan 5 menu', 30000000, '250 porsi'),
      VendorPackage('Prasmanan 300', '300 porsi, prasmanan 5 menu', 36000000, '300 porsi'),
    ],
  ),
  Vendor(
    id: 'busari',
    name: 'Warung Bu Sari Catering',
    category: 'katering',
    city: 'Mojokerto',
    rating: 4.5,
    packages: [
      VendorPackage('Hemat 250', '250 porsi, prasmanan 4 menu', 27000000, '250 porsi'),
      VendorPackage('Hemat 300', '300 porsi, prasmanan 4 menu', 32000000, '300 porsi'),
    ],
  ),
  // MUA
  Vendor(
    id: 'ayu',
    name: 'Ayu Makeup Artist',
    category: 'mua',
    city: 'Mojokerto',
    rating: 4.8,
    packages: [
      VendorPackage('Akad dan Resepsi', 'Rias akad dan resepsi, 2 pengantin', 15000000, 'Akad + resepsi'),
      VendorPackage('Lengkap', 'Rias, busana, dan keluarga inti', 17000000, 'Lengkap'),
    ],
  ),
  Vendor(
    id: 'sekar',
    name: 'Sekar Rias',
    category: 'mua',
    city: 'Sidoarjo',
    rating: 4.6,
    packages: [
      VendorPackage('Standar', 'Rias akad dan resepsi', 12000000, 'Standar'),
      VendorPackage('Premium', 'Rias, busana, dan keluarga inti', 16000000, 'Premium'),
    ],
  ),
  // Dekorasi
  Vendor(
    id: 'citra',
    name: 'Bunga Cita Decor',
    category: 'dekorasi',
    city: 'Surabaya',
    rating: 4.7,
    packages: [
      VendorPackage('Dekor Lengkap', 'Pelaminan, gerbang, dan meja', 15000000, 'Lengkap'),
      VendorPackage('Dekor Dasar', 'Pelaminan dan meja tamu', 12000000, 'Dasar'),
    ],
  ),
  Vendor(
    id: 'pelaminan',
    name: 'Pelaminan Indah',
    category: 'dekorasi',
    city: 'Mojokerto',
    rating: 4.4,
    packages: [
      VendorPackage('Hemat', 'Pelaminan sederhana', 9000000, 'Hemat'),
      VendorPackage('Gold', 'Pelaminan dan gerbang bunga', 14000000, 'Gold'),
    ],
  ),
  // Foto
  Vendor(
    id: 'lensa',
    name: 'Lensa Kenangan',
    category: 'foto',
    city: 'Surabaya',
    rating: 4.9,
    packages: [
      VendorPackage('Foto 8 jam', 'Fotografer 8 jam, album', 5000000, 'Foto 8 jam'),
      VendorPackage('Foto dan Video', 'Foto dan video sinematik', 8000000, 'Foto + video'),
    ],
  ),
  Vendor(
    id: 'frame',
    name: 'Kisah Frame',
    category: 'foto',
    city: 'Mojokerto',
    rating: 4.5,
    packages: [
      VendorPackage('Foto 6 jam', 'Fotografer 6 jam', 4000000, 'Foto 6 jam'),
      VendorPackage('Foto dan Video', 'Foto dan video', 7000000, 'Foto + video'),
    ],
  ),
];

Vendor vendorById(String id) => kVendors.firstWhere((v) => v.id == id);

const List<String> kCities = ['Semua kota', 'Mojokerto', 'Surabaya', 'Sidoarjo'];

/// Pilihan filter harga pada direktori (rupiah, berdasarkan harga mulai).
enum PriceFilter { semua, bawah10, antara10dan25, atas25 }

String priceFilterLabel(PriceFilter f) {
  switch (f) {
    case PriceFilter.semua:
      return 'Semua harga';
    case PriceFilter.bawah10:
      return 'Di bawah Rp10 jt';
    case PriceFilter.antara10dan25:
      return 'Rp10 jt sampai Rp25 jt';
    case PriceFilter.atas25:
      return 'Di atas Rp25 jt';
  }
}

bool _priceMatches(int price, PriceFilter f) {
  switch (f) {
    case PriceFilter.semua:
      return true;
    case PriceFilter.bawah10:
      return price < 10000000;
    case PriceFilter.antara10dan25:
      return price >= 10000000 && price <= 25000000;
    case PriceFilter.atas25:
      return price > 25000000;
  }
}

/// Pencarian dan filter direktori vendor (US06).
List<Vendor> filterVendors({
  required String category,
  String query = '',
  String city = 'Semua kota',
  PriceFilter price = PriceFilter.semua,
  bool ratingMin4 = false,
  List<Vendor> source = kVendors,
}) {
  final q = query.trim().toLowerCase();
  return source.where((v) {
    if (v.category != category) return false;
    if (q.isNotEmpty &&
        !v.name.toLowerCase().contains(q) &&
        !v.city.toLowerCase().contains(q)) {
      return false;
    }
    if (city != 'Semua kota' && v.city != city) return false;
    if (!_priceMatches(v.startPrice, price)) return false;
    if (ratingMin4 && v.rating < 4.0) return false;
    return true;
  }).toList();
}

// -------------------------------------------------------- Pilihan vendor

class VendorChoice {
  const VendorChoice(this.vendorId, this.packageIndex, this.chosenOn);
  final String vendorId;
  final int packageIndex;
  final DateTime chosenOn;

  Vendor get vendor => vendorById(vendorId);
  VendorPackage get package => vendor.packages[packageIndex];

  Map<String, dynamic> toJson() => {
    'vendorId': vendorId,
    'packageIndex': packageIndex,
    'chosenOn': chosenOn.toIso8601String(),
  };

  factory VendorChoice.fromJson(Map<String, dynamic> j) => VendorChoice(
    j['vendorId'] as String,
    j['packageIndex'] as int,
    DateTime.parse(j['chosenOn'] as String),
  );
}

// ------------------------------------------------------------- Anggaran

class BudgetCategory {
  const BudgetCategory(this.id, this.label, this.share);
  final String id;
  final String label;
  final double share; // porsi alokasi dari anggaran total
}

const List<BudgetCategory> kBudgetCategories = [
  BudgetCategory('venue', 'Venue', 0.30),
  BudgetCategory('katering', 'Katering', 0.30),
  BudgetCategory('dekorasi', 'Dekorasi', 0.15),
  BudgetCategory('mua', 'MUA dan busana', 0.15),
  BudgetCategory('dokumentasi', 'Dokumentasi', 0.05),
  BudgetCategory('lain', 'Lain-lain', 0.05),
];

BudgetCategory budgetCategory(String id) =>
    kBudgetCategories.firstWhere((c) => c.id == id);

int allocationOf(int budget, BudgetCategory c) => (budget * c.share).round();

/// Biaya perkiraan per tamu untuk katering (rupiah).
const int kCateringPerGuest = 120000;
const int kBaseGuests = 250;
const int kExtraPerGuest = 40000;
const int kDefaultVenuePrice = 28000000;

double conceptFactor(String concept) {
  switch (concept) {
    case 'Intimate':
      return 0.8;
    case 'Besar':
      return 1.25;
    default:
      return 1.0;
  }
}

class CategoryLine {
  const CategoryLine({
    required this.category,
    required this.amount,
    required this.allocation,
  });
  final BudgetCategory category;
  final int amount; // proyeksi atau terpakai
  final int allocation;
  bool get over => amount > allocation;
}

class Projection {
  const Projection({
    required this.budget,
    required this.total,
    required this.lines,
  });
  final int budget;
  final int total;
  final List<CategoryLine> lines;

  int get overBy => total > budget ? total - budget : 0;
  double get percentOfBudget => budget == 0 ? 0 : total * 100 / budget;
  int get overPercent => budget == 0 ? 0 : (overBy * 100 / budget).round();

  /// Pos yang paling banyak melebihi alokasi, atau null bila tidak ada.
  CategoryLine? get biggestOver {
    CategoryLine? best;
    for (final l in lines) {
      if (!l.over) continue;
      if (best == null || l.amount - l.allocation > best.amount - best.allocation) {
        best = l;
      }
    }
    return best;
  }
}

/// Proyeksi biaya (US10). Venue memakai harga vendor terpilih bila ada;
/// kategori lain adalah perkiraan dari jumlah tamu dan konsep acara.
Projection buildProjection({
  required int budget,
  required int guests,
  required String concept,
  int? venuePrice,
}) {
  final f = conceptFactor(concept);
  final extra = guests > kBaseGuests ? (guests - kBaseGuests) * kExtraPerGuest : 0;
  final amounts = <String, int>{
    'venue': venuePrice ?? kDefaultVenuePrice,
    'katering': guests * kCateringPerGuest,
    'dekorasi': (15000000 * f).round(),
    'mua': ((15000000 + extra) * f).round(),
    'dokumentasi': ((5000000 + extra) * f).round(),
    'lain': ((5000000 + extra) * f).round(),
  };
  final lines = [
    for (final c in kBudgetCategories)
      CategoryLine(
        category: c,
        amount: amounts[c.id]!,
        allocation: allocationOf(budget, c),
      ),
  ];
  final total = lines.fold<int>(0, (a, l) => a + l.amount);
  return Projection(budget: budget, total: total, lines: lines);
}

// ----------------------------------------------------------- Pembayaran

class Payment {
  const Payment({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.due,
    this.paidOn,
    this.reminder = true,
    this.source,
  });

  final String id;
  final String title;
  final String category; // id BudgetCategory
  final int amount;
  final DateTime due;
  final DateTime? paidOn;
  final bool reminder;

  /// Berformat "vendor:idKategori" bila dibuat dari pemilihan vendor.
  final String? source;

  bool get paid => paidOn != null;

  Payment copyWith({DateTime? paidOn, bool? reminder, bool clearPaid = false}) =>
      Payment(
        id: id,
        title: title,
        category: category,
        amount: amount,
        due: due,
        paidOn: clearPaid ? null : (paidOn ?? this.paidOn),
        reminder: reminder ?? this.reminder,
        source: source,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'amount': amount,
    'due': due.toIso8601String(),
    'paidOn': paidOn?.toIso8601String(),
    'reminder': reminder,
    'source': source,
  };

  factory Payment.fromJson(Map<String, dynamic> j) => Payment(
    id: j['id'] as String,
    title: j['title'] as String,
    category: j['category'] as String,
    amount: j['amount'] as int,
    due: DateTime.parse(j['due'] as String),
    paidOn: j['paidOn'] == null ? null : DateTime.parse(j['paidOn'] as String),
    reminder: (j['reminder'] as bool?) ?? true,
    source: j['source'] as String?,
  );
}

/// Pengingat H-3 (US09): belum lunas, pengingat aktif, dan jatuh tempo dalam
/// [leadDays] hari atau sudah lewat.
bool needsReminder(Payment p, DateTime now, {int leadDays = 3}) =>
    !p.paid && p.reminder && daysUntil(p.due, now) <= leadDays;

/// Tagihan belum lunas, diurutkan dari jatuh tempo terdekat.
List<Payment> upcomingPayments(List<Payment> all) =>
    all.where((p) => !p.paid).toList()..sort((a, b) => a.due.compareTo(b.due));

/// Pembayaran lunas, yang terbaru lebih dulu.
List<Payment> paidPayments(List<Payment> all) =>
    all.where((p) => p.paid).toList()
      ..sort((a, b) => b.paidOn!.compareTo(a.paidOn!));

Payment? nextPayment(List<Payment> all) {
  final up = upcomingPayments(all);
  return up.isEmpty ? null : up.first;
}

bool allPaid(List<Payment> all) => all.isNotEmpty && all.every((p) => p.paid);

int totalAmount(List<Payment> all) => all.fold(0, (a, p) => a + p.amount);

int paidAmount(List<Payment> all) =>
    all.where((p) => p.paid).fold(0, (a, p) => a + p.amount);

/// Ringkasan untuk Beranda (US14): tagihan terdekat, "Semua lunas", atau kosong.
String paymentSummaryText(List<Payment> all, DateTime wedding) {
  if (all.isEmpty) return 'Belum ada tagihan';
  final next = nextPayment(all);
  if (next == null) return 'Semua lunas';
  return '${next.title}: ${formatRupiah(next.amount)} (${offsetHariH(next.due, wedding)})';
}

/// Pembayaran dari pemilihan vendor (H10): DP 30% dicatat lunas hari ini bila
/// [recordDp], sisanya jatuh tempo H-3 sebelum hari-H.
List<Payment> paymentsForChoice({
  required Vendor vendor,
  required VendorPackage package,
  required DateTime wedding,
  required DateTime now,
  required bool recordDp,
  required bool reminder,
}) {
  final cat = vendorCategory(vendor.category);
  final source = 'vendor:${cat.id}';
  final dueFinal = wedding.subtract(const Duration(days: 3));
  if (!recordDp) {
    return [
      Payment(
        id: '${cat.id}-lunas',
        title: 'Pelunasan ${cat.label}',
        category: cat.budgetId,
        amount: package.price,
        due: dueFinal,
        reminder: reminder,
        source: source,
      ),
    ];
  }
  final dp = (package.price * 0.30).round();
  return [
    Payment(
      id: '${cat.id}-dp',
      title: 'DP ${cat.label}',
      category: cat.budgetId,
      amount: dp,
      due: now,
      paidOn: now,
      reminder: false,
      source: source,
    ),
    Payment(
      id: '${cat.id}-lunas',
      title: 'Pelunasan ${cat.label}',
      category: cat.budgetId,
      amount: package.price - dp,
      due: dueFinal,
      reminder: reminder,
      source: source,
    ),
  ];
}

/// Realisasi per kategori (US13): terpakai = jumlah semua pembayaran tercatat.
Projection buildRealization(int budget, List<Payment> payments) {
  final lines = [
    for (final c in kBudgetCategories)
      CategoryLine(
        category: c,
        amount: payments
            .where((p) => p.category == c.id)
            .fold<int>(0, (a, p) => a + p.amount),
        allocation: allocationOf(budget, c),
      ),
  ];
  final total = lines.fold<int>(0, (a, l) => a + l.amount);
  return Projection(budget: budget, total: total, lines: lines);
}

/// Anggaran terkendali: total tidak melebihi anggaran dan tidak ada pos yang
/// melebihi alokasi.
bool isControlled(Projection r) =>
    r.total <= r.budget && !r.lines.any((l) => l.over);

// ----------------------------------------------------------- Perbandingan

/// Selisih harga paket dasar terhadap alokasi kategori vendornya.
int selisihAlokasi(Vendor v, int budget) {
  final cat = vendorCategory(v.category);
  final alloc = allocationOf(budget, budgetCategory(cat.budgetId));
  return v.basePackage.price - alloc;
}

/// Indeks kolom dengan nilai terbaik: harga terendah, kapasitas dan rating
/// tertinggi. Mengembalikan indeks pertama bila seri.
int bestPriceIndex(List<Vendor> vs) {
  var best = 0;
  for (var i = 1; i < vs.length; i++) {
    if (vs[i].basePackage.price < vs[best].basePackage.price) best = i;
  }
  return best;
}

int bestRatingIndex(List<Vendor> vs) {
  var best = 0;
  for (var i = 1; i < vs.length; i++) {
    if (vs[i].rating > vs[best].rating) best = i;
  }
  return best;
}

int bestCapacityIndex(List<Vendor> vs) {
  var best = 0;
  for (var i = 1; i < vs.length; i++) {
    if ((vs[i].capacity ?? 0) > (vs[best].capacity ?? 0)) best = i;
  }
  return best;
}

/// Vendor yang disarankan: termurah di antara yang tersedia pada [date];
/// bila seri, rating lebih tinggi. Bila tidak ada yang tersedia, indeks 0.
int recommendedIndex(List<Vendor> vs, DateTime date) {
  var best = -1;
  for (var i = 0; i < vs.length; i++) {
    if (!vs[i].availableOn(date)) continue;
    if (best == -1) {
      best = i;
      continue;
    }
    final a = vs[i], b = vs[best];
    if (a.basePackage.price < b.basePackage.price ||
        (a.basePackage.price == b.basePackage.price && a.rating > b.rating)) {
      best = i;
    }
  }
  return best == -1 ? 0 : best;
}

// ------------------------------------------------------------ Notifikasi

enum NotifKind { due, warning, info, done }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.today,
    this.paymentId,
  });
  final String id;
  final NotifKind kind;
  final String title;
  final String subtitle;
  final bool today; // kelompok "Hari ini" (butuh tindakan) atau "Sebelumnya"
  final String? paymentId;
}

String _hariLabel(int days) {
  if (days > 1) return 'jatuh tempo $days hari lagi';
  if (days == 1) return 'jatuh tempo besok';
  if (days == 0) return 'jatuh tempo hari ini';
  return 'terlambat ${-days} hari';
}

/// Notifikasi pembayaran dan peringatan (US12).
List<AppNotification> buildNotifications({
  required List<Payment> payments,
  required DateTime now,
  required Projection projection,
  required int docsDone,
  required int docsTotal,
  Set<String> snoozed = const {},
}) {
  final out = <AppNotification>[];
  for (final p in upcomingPayments(payments)) {
    if (!needsReminder(p, now) || snoozed.contains(p.id)) continue;
    final days = daysUntil(p.due, now);
    out.add(
      AppNotification(
        id: 'due-${p.id}',
        kind: NotifKind.due,
        title: '${p.title} ${_hariLabel(days)}',
        subtitle: '${formatRupiah(p.amount)} - ${formatTanggal(p.due)}',
        today: true,
        paymentId: p.id,
      ),
    );
  }
  if (projection.overBy > 0) {
    out.add(
      AppNotification(
        id: 'projection',
        kind: NotifKind.warning,
        title: 'Proyeksi melebihi anggaran ${projection.overPercent}%',
        subtitle:
            'Proyeksi ${shortRupiah(projection.total)} dari anggaran ${shortRupiah(projection.budget)}',
        today: false,
      ),
    );
  }
  if (docsDone < docsTotal) {
    out.add(
      AppNotification(
        id: 'docs',
        kind: NotifKind.info,
        title: 'Dokumen nikah $docsDone dari $docsTotal',
        subtitle: 'Lengkapi checklist dokumen sebelum mendaftar ke KUA',
        today: false,
      ),
    );
  }
  for (final p in paidPayments(payments)) {
    out.add(
      AppNotification(
        id: 'paid-${p.id}',
        kind: NotifKind.done,
        title: '${p.title} tercatat',
        subtitle: '${formatRupiah(p.amount)} - ${formatTanggal(p.paidOn!)}',
        today: false,
      ),
    );
  }
  return out;
}

// ----------------------------------------------------------- Daftar tamu

class GuestGroup {
  const GuestGroup(this.name, this.gender, this.invitation, this.count, this.sent);
  final String name;
  final String gender; // Pria | Wanita | Orang tua
  final String invitation; // cetak | digital
  final int count;
  final int sent;
  bool get complete => sent >= count;
}

const List<GuestGroup> kGuestGroups = [
  GuestGroup('Keluarga inti pria', 'Pria', 'cetak', 40, 40),
  GuestGroup('Keluarga besar pria', 'Pria', 'cetak', 60, 60),
  GuestGroup('Teman pria', 'Pria', 'digital', 40, 28),
  GuestGroup('Keluarga inti wanita', 'Wanita', 'cetak', 35, 35),
  GuestGroup('Keluarga besar wanita', 'Wanita', 'cetak', 50, 44),
  GuestGroup('Teman wanita', 'Wanita', 'digital', 35, 20),
  GuestGroup('Orang tua dan sesepuh', 'Orang tua', 'cetak', 40, 40),
];

enum InviteFilter { semua, belumTerkirim, terkirim }

int totalGuests(List<GuestGroup> g) => g.fold(0, (a, x) => a + x.count);

int guestsOf(List<GuestGroup> g, String gender) =>
    g.where((x) => x.gender == gender).fold(0, (a, x) => a + x.count);

/// Porsi katering otomatis = total tamu semua kelompok (US17).
int cateringPortions(List<GuestGroup> g) => totalGuests(g);

List<GuestGroup> filterGuests(List<GuestGroup> g, InviteFilter f) {
  switch (f) {
    case InviteFilter.semua:
      return List<GuestGroup>.of(g);
    case InviteFilter.belumTerkirim:
      return g.where((x) => !x.complete).toList();
    case InviteFilter.terkirim:
      return g.where((x) => x.complete).toList();
  }
}

// ------------------------------------------------------------- Seserahan

class SeserahanItem {
  const SeserahanItem(this.id, this.name, this.contents, this.estimate);
  final String id;
  final String name;
  final String contents;
  final int estimate;
}

const List<SeserahanItem> kSeserahan = [
  SeserahanItem('mahar', 'Mahar perhiasan emas', 'cincin dan set perhiasan emas', 6000000),
  SeserahanItem('ibadah', 'Alat ibadah', 'Al-Quran, sajadah, mukena, tasbih', 1000000),
  SeserahanItem('pakaian', 'Pakaian dan sepatu', 'setelan, kebaya, sepatu, tas', 1500000),
  SeserahanItem('kosmetik', 'Kosmetik', 'skincare, make-up set, parfum', 1200000),
  SeserahanItem('makanan', 'Makanan dan kue', 'kue basah, buah, makanan ringan', 1300000),
];

/// Harga aktual dan toko untuk satu item (kosong berarti belum dibeli).
class SeserahanEntry {
  const SeserahanEntry({this.actual, this.store});
  final int? actual;
  final String? store;

  Map<String, dynamic> toJson() => {'actual': actual, 'store': store};
  factory SeserahanEntry.fromJson(Map<String, dynamic> j) =>
      SeserahanEntry(actual: j['actual'] as int?, store: j['store'] as String?);
}

/// Data contoh awal mengikuti HiFi H26 (3 dari 5 item sudah dibeli).
const Map<String, SeserahanEntry> kSeserahanDefaults = {
  'mahar': SeserahanEntry(actual: 6800000, store: 'Toko emas (luring)'),
  'ibadah': SeserahanEntry(actual: 900000, store: 'Toko online'),
  'kosmetik': SeserahanEntry(actual: 1200000, store: 'Toko online'),
};

enum PriceNote { belumDibeli, lebihMahal, lebihHemat, sesuai }

PriceNote priceNote(int estimate, int? actual) {
  if (actual == null) return PriceNote.belumDibeli;
  if (actual > estimate) return PriceNote.lebihMahal;
  if (actual < estimate) return PriceNote.lebihHemat;
  return PriceNote.sesuai;
}

/// Teks label: "Lebih mahal Rp0,8 jt", "Lebih hemat Rp0,1 jt", "Sesuai", atau "-".
String priceNoteText(int estimate, int? actual) {
  switch (priceNote(estimate, actual)) {
    case PriceNote.belumDibeli:
      return '-';
    case PriceNote.lebihMahal:
      return 'Lebih mahal ${jtSatuDesimal(actual! - estimate)}';
    case PriceNote.lebihHemat:
      return 'Lebih hemat ${jtSatuDesimal(estimate - actual!)}';
    case PriceNote.sesuai:
      return 'Sesuai';
  }
}

int totalEstimate(List<SeserahanItem> items) =>
    items.fold(0, (a, i) => a + i.estimate);

int totalActual(Map<String, SeserahanEntry> entries) =>
    entries.values.fold(0, (a, e) => a + (e.actual ?? 0));

int boughtCount(Map<String, SeserahanEntry> entries) =>
    entries.values.where((e) => e.actual != null).length;

/// Item yang paling mahal dibanding perkiraan, atau null bila tidak ada.
SeserahanItem? mostOverEstimate(
  List<SeserahanItem> items,
  Map<String, SeserahanEntry> entries,
) {
  SeserahanItem? best;
  var bestDelta = 0;
  for (final i in items) {
    final a = entries[i.id]?.actual;
    if (a == null) continue;
    final d = a - i.estimate;
    if (d > bestDelta) {
      bestDelta = d;
      best = i;
    }
  }
  return best;
}
