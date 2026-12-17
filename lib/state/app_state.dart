import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/budget.dart';
import '../logic/planner.dart';
import '../services/auth_service.dart';

class Profile {
  const Profile({
    required this.weddingDate,
    required this.concept,
    required this.guests,
    required this.budget,
    required this.wo,
    required this.region,
  });

  final DateTime weddingDate;
  final String concept; // Intimate | Standar | Besar
  final int guests;
  final int budget; // rupiah
  final String wo; // Mandiri | Hari-H saja | Penuh
  final String region;

  Map<String, dynamic> toJson() => {
    'weddingDate': weddingDate.toIso8601String(),
    'concept': concept,
    'guests': guests,
    'budget': budget,
    'wo': wo,
    'region': region,
  };

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
    weddingDate: DateTime.parse(j['weddingDate'] as String),
    concept: j['concept'] as String,
    guests: j['guests'] as int,
    budget: j['budget'] as int,
    wo: j['wo'] as String,
    region: (j['region'] as String?) ?? 'Jawa Timur',
  );
}

class Saving {
  const Saving(this.amount, this.date);
  final int amount;
  final DateTime date;

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'date': date.toIso8601String(),
  };
  factory Saving.fromJson(Map<String, dynamic> j) =>
      Saving(j['amount'] as int, DateTime.parse(j['date'] as String));
}

/// Target tabungan bawaan (dapat diubah pada sprint berikutnya).
const int kSavingTarget = 50000000;
const int kMonthlySaving = 2500000;

class AppState extends ChangeNotifier {
  AppState(this._prefs, this.auth);

  final SharedPreferences _prefs;
  final AuthService auth;
  StreamSubscription<AppUser?>? _sub;

  bool loading = true;
  bool onboardingSeen = false;
  AppUser? user;
  Profile? profile;
  Set<String> doneItems = {};
  Set<String> doneDocs = {};
  Set<int> doneKua = {};
  List<Saving> savings = [];
  List<Payment> payments = [];
  Map<String, VendorChoice> choices = {}; // id kategori vendor -> pilihan
  Map<String, SeserahanEntry> seserahan = Map.of(kSeserahanDefaults);
  final Set<String> compareIds = {}; // sementara, tidak disimpan
  final Set<String> snoozed = {}; // pengingat ditunda, hanya sesi ini
  String? _loadedUid;

  String get _k => user?.uid ?? 'guest';

  // ------------------------------------------------------------------ Siklus

  Future<void> init() async {
    onboardingSeen = _prefs.getBool('onboarding_seen') ?? false;
    _sub = auth.changes.listen(_applyUser);
    _applyUser(auth.current);
    loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _applyUser(AppUser? u) {
    if (u != null && user != null && u.uid == _loadedUid) {
      user = u;
      notifyListeners();
      return;
    }
    user = u;
    _loadedUid = u?.uid;
    if (u == null) {
      profile = null;
      doneItems = {};
      doneDocs = {};
      doneKua = {};
      savings = [];
      payments = [];
      choices = {};
      seserahan = Map.of(kSeserahanDefaults);
      compareIds.clear();
      snoozed.clear();
    } else {
      _loadData();
    }
    notifyListeners();
  }

  void _loadData() {
    final p = _prefs.getString('$_k:profile');
    profile = p == null
        ? null
        : Profile.fromJson(jsonDecode(p) as Map<String, dynamic>);
    doneItems = _prefs.getStringList('$_k:items')?.toSet() ?? <String>{};
    doneDocs =
        _prefs.getStringList('$_k:docs')?.toSet() ??
        {for (var i = 0; i < 6; i++) docId(i)};
    doneKua = _prefs.getStringList('$_k:kua')?.map(int.parse).toSet() ?? {0};
    final s = _prefs.getString('$_k:savings');
    savings = s == null
        ? []
        : (jsonDecode(s) as List)
              .map((e) => Saving.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
    final pay = _prefs.getString('$_k:payments');
    payments = pay == null
        ? []
        : (jsonDecode(pay) as List)
              .map((e) => Payment.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
    final ch = _prefs.getString('$_k:choices');
    choices = ch == null
        ? {}
        : (jsonDecode(ch) as Map<String, dynamic>).map(
            (k, v) => MapEntry(
              k,
              VendorChoice.fromJson(Map<String, dynamic>.from(v as Map)),
            ),
          );
    final ses = _prefs.getString('$_k:seserahan');
    seserahan = ses == null
        ? Map.of(kSeserahanDefaults)
        : (jsonDecode(ses) as Map<String, dynamic>).map(
            (k, v) => MapEntry(
              k,
              SeserahanEntry.fromJson(Map<String, dynamic>.from(v as Map)),
            ),
          );
    compareIds.clear();
    snoozed.clear();
  }

  // -------------------------------------------------------------- Autentikasi

  Future<void> finishOnboarding() async {
    onboardingSeen = true;
    await _prefs.setBool('onboarding_seen', true);
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    _applyUser(await auth.signIn(email, password));
  }

  Future<void> register(String name, String email, String password) async {
    _applyUser(await auth.register(name, email, password));
  }

  Future<void> signOut() async {
    await auth.signOut();
    _applyUser(null);
  }

  // ------------------------------------------------------------------ Profil

  Future<void> saveProfile(Profile p) async {
    final first = profile == null;
    profile = p;
    await _prefs.setString('$_k:profile', jsonEncode(p.toJson()));
    if (first && doneItems.isEmpty) {
      // Tanggal dan anggaran sudah ditetapkan lewat profil.
      doneItems = {'lamaran-0', 'lamaran-1'};
      await _saveItems();
    }
    notifyListeners();
  }

  // --------------------------------------------------------------- Checklist

  Future<void> _saveItems() =>
      _prefs.setStringList('$_k:items', doneItems.toList());

  Future<void> toggleItem(String id) async {
    if (!doneItems.remove(id)) doneItems.add(id);
    notifyListeners();
    await _saveItems();
  }

  int get totalCount => totalItems();
  int get doneTotal => doneCount(doneItems);
  double get progress => overallProgress(doneItems);
  int get activeStage => activeStageIndex(doneItems);

  /// Tiga tugas pertama yang belum selesai pada tahap aktif dan sesudahnya.
  List<({int stage, int index, String title})> get todayTasks {
    final out = <({int stage, int index, String title})>[];
    for (var s = activeStage; s < kStages.length && out.length < 3; s++) {
      final st = kStages[s];
      for (var i = 0; i < st.items.length && out.length < 3; i++) {
        if (!doneItems.contains(itemId(st, i))) {
          out.add((stage: s, index: i, title: st.items[i]));
        }
      }
    }
    return out;
  }

  // ----------------------------------------------------------------- Dokumen

  Future<void> toggleDoc(int index) async {
    final id = docId(index);
    if (!doneDocs.remove(id)) doneDocs.add(id);
    notifyListeners();
    await _prefs.setStringList('$_k:docs', doneDocs.toList());
  }

  int get docsDone => doneDocs.length;

  Future<void> toggleKua(int index) async {
    if (!doneKua.remove(index)) doneKua.add(index);
    notifyListeners();
    await _prefs.setStringList('$_k:kua', doneKua.map((e) => '$e').toList());
  }

  int get kuaCurrent {
    for (var i = 0; i < kKuaSteps.length; i++) {
      if (!doneKua.contains(i)) return i;
    }
    return kKuaSteps.length;
  }

  // ---------------------------------------------------------------- Tabungan

  int get totalSaved => savings.fold(0, (a, s) => a + s.amount);
  int get sisaTarget =>
      (kSavingTarget - totalSaved).clamp(0, kSavingTarget).toInt();
  int get setoranSisa => setoranTersisa(sisaTarget, kMonthlySaving);

  Future<void> addSaving(int amount) async {
    savings = [Saving(amount, DateTime.now()), ...savings];
    notifyListeners();
    await _prefs.setString(
      '$_k:savings',
      jsonEncode(savings.map((s) => s.toJson()).toList()),
    );
  }

  // ------------------------------------------------------------------ Vendor

  bool isChosen(Vendor v) => choices[v.category]?.vendorId == v.id;

  /// Harga paket venue terpilih (dipakai proyeksi), atau null.
  int? get venuePrice => choices['venue']?.package.price;

  /// Menambah atau mengeluarkan vendor dari perbandingan. Mengembalikan false
  /// bila sudah ada tiga vendor.
  bool toggleCompare(Vendor v) {
    if (compareIds.remove(v.id)) {
      notifyListeners();
      return true;
    }
    if (compareIds.length >= 3) return false;
    compareIds.add(v.id);
    notifyListeners();
    return true;
  }

  void clearCompare() {
    compareIds.clear();
    notifyListeners();
  }

  /// Memilih vendor (H10): mencatat pilihan dan, bila diminta, pembayarannya.
  Future<void> chooseVendor({
    required Vendor vendor,
    required int packageIndex,
    required bool addToBudget,
    required bool recordDp,
    required bool reminder,
  }) async {
    final p = profile;
    if (p == null) return;
    final now = DateTime.now();
    final source = 'vendor:${vendor.category}';
    payments = payments.where((x) => x.source != source).toList();
    choices = {
      ...choices,
      vendor.category: VendorChoice(vendor.id, packageIndex, now),
    };
    if (addToBudget) {
      payments = [
        ...payments,
        ...paymentsForChoice(
          vendor: vendor,
          package: vendor.packages[packageIndex],
          wedding: p.weddingDate,
          now: now,
          recordDp: recordDp,
          reminder: reminder,
        ),
      ];
    }
    notifyListeners();
    await _savePayments();
    await _saveChoices();
  }

  Future<void> _saveChoices() => _prefs.setString(
    '$_k:choices',
    jsonEncode(choices.map((k, v) => MapEntry(k, v.toJson()))),
  );

  // --------------------------------------------------------------- Pembayaran

  Future<void> _savePayments() => _prefs.setString(
    '$_k:payments',
    jsonEncode(payments.map((p) => p.toJson()).toList()),
  );

  Future<void> addPayment(Payment p) async {
    payments = [...payments, p];
    notifyListeners();
    await _savePayments();
  }

  Future<void> markPaid(String id) async {
    final now = DateTime.now();
    payments = [
      for (final p in payments) p.id == id ? p.copyWith(paidOn: now) : p,
    ];
    notifyListeners();
    await _savePayments();
  }

  Future<void> setReminder(String id, bool on) async {
    payments = [
      for (final p in payments) p.id == id ? p.copyWith(reminder: on) : p,
    ];
    notifyListeners();
    await _savePayments();
  }

  Future<void> removePayment(String id) async {
    payments = payments.where((p) => p.id != id).toList();
    notifyListeners();
    await _savePayments();
  }

  /// Menunda satu pengingat sampai aplikasi dibuka kembali.
  void snooze(String paymentId) {
    snoozed.add(paymentId);
    notifyListeners();
  }

  Payment? get next => nextPayment(payments);
  bool get everythingPaid => allPaid(payments);

  /// Ringkasan untuk Beranda: tagihan terdekat, "Semua lunas", atau kosong.
  String get paymentSummary => profile == null
      ? 'Belum ada tagihan'
      : paymentSummaryText(payments, profile!.weddingDate);

  // ----------------------------------------------------------------- Anggaran

  Projection? projectionFor({int? guests, String? concept}) {
    final p = profile;
    if (p == null) return null;
    return buildProjection(
      budget: p.budget,
      guests: guests ?? p.guests,
      concept: concept ?? p.concept,
      venuePrice: venuePrice,
    );
  }

  Projection? get realization =>
      profile == null ? null : buildRealization(profile!.budget, payments);

  List<AppNotification> get notifications {
    final proj = projectionFor();
    if (proj == null) return const [];
    return buildNotifications(
      payments: payments,
      now: DateTime.now(),
      projection: proj,
      docsDone: docsDone,
      docsTotal: kDocs.length,
      snoozed: snoozed,
    );
  }

  int get activeReminders =>
      notifications.where((n) => n.kind == NotifKind.due).length;

  // ---------------------------------------------------------------- Seserahan

  Future<void> setSeserahan(String id, int? actual, String? store) async {
    seserahan = {...seserahan, id: SeserahanEntry(actual: actual, store: store)};
    notifyListeners();
    await _prefs.setString(
      '$_k:seserahan',
      jsonEncode(seserahan.map((k, v) => MapEntry(k, v.toJson()))),
    );
  }

  // ----------------------------------------------------------------- Turunan

  int? get daysToWedding =>
      profile == null ? null : daysUntil(profile!.weddingDate, DateTime.now());
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
