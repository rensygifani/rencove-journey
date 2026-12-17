import 'package:flutter_test/flutter_test.dart';
import 'package:rencove_journey/logic/budget.dart';

void main() {
  group('proyeksi anggaran', () {
    test('300 tamu, Standar, venue Rp28 jt = Rp110 jt (HiFi H12)', () {
      final p = buildProjection(
        budget: 100000000,
        guests: 300,
        concept: 'Standar',
        venuePrice: 28000000,
      );
      expect(p.total, 110000000);
      expect(p.overBy, 10000000);
      expect(p.overPercent, 10);
      expect(p.biggestOver!.category.id, 'katering');
      expect(p.lines.where((l) => l.over).length, 4);
    });

    test('250 tamu masih di bawah anggaran', () {
      final p = buildProjection(
        budget: 100000000,
        guests: 250,
        concept: 'Standar',
      );
      expect(p.total, 98000000);
      expect(p.overBy, 0);
      expect(p.biggestOver, null);
    });

    test('konsep Intimate lebih hemat dan Besar lebih mahal', () {
      int total(String c) =>
          buildProjection(budget: 100000000, guests: 250, concept: c).total;
      expect(total('Intimate') < total('Standar'), true);
      expect(total('Besar') > total('Standar'), true);
    });

    test('alokasi mengikuti porsi anggaran', () {
      expect(allocationOf(100000000, budgetCategory('venue')), 30000000);
      expect(allocationOf(100000000, budgetCategory('lain')), 5000000);
    });
  });

  group('vendor', () {
    test('pencarian, kota, rating, dan harga', () {
      expect(filterVendors(category: 'venue').length, 3);
      expect(filterVendors(category: 'venue', query: 'joglo').length, 1);
      expect(filterVendors(category: 'katering', city: 'Surabaya').length, 1);
      expect(filterVendors(category: 'foto', ratingMin4: true).length, 2);
      expect(
        filterVendors(category: 'venue', price: PriceFilter.antara10dan25)
            .map((v) => v.id)
            .toList(),
        ['joglo'],
      );
      expect(filterVendors(category: 'venue', query: 'tidak ada').isEmpty, true);
    });

    test('ketersediaan tanggal 20 Okt 2027', () {
      final d = DateTime(2027, 10, 20);
      expect(vendorById('bunga').availableOn(d), true);
      expect(vendorById('joglo').availableOn(d), false);
    });

    test('selisih terhadap alokasi venue (HiFi H09)', () {
      expect(selisihAlokasi(vendorById('harmoni'), 100000000), 5000000);
      expect(selisihAlokasi(vendorById('bunga'), 100000000), -2000000);
      expect(selisihAlokasi(vendorById('joglo'), 100000000), -8000000);
      expect(selisihLabel(5000000), '+Rp5 jt');
      expect(selisihLabel(-2000000), '-Rp2 jt');
    });

    test('nilai terbaik pada perbandingan', () {
      final vs = [vendorById('harmoni'), vendorById('bunga'), vendorById('joglo')];
      expect(bestPriceIndex(vs), 2);
      expect(bestRatingIndex(vs), 0);
      expect(bestCapacityIndex(vs), 0);
    });

    test('vendor yang disarankan: termurah yang tersedia (HiFi H09)', () {
      final vs = [vendorById('harmoni'), vendorById('bunga'), vendorById('joglo')];
      expect(recommendedIndex(vs, DateTime(2027, 10, 20)), 1);
      expect(recommendedIndex(vs, DateTime(2027, 11, 20)), 2);
    });
  });

  group('pembayaran', () {
    final wedding = DateTime(2027, 10, 20);
    final now = DateTime(2027, 6, 22);

    test('pilih vendor mencatat DP 30% lunas dan pelunasan H-3', () {
      final ps = paymentsForChoice(
        vendor: vendorById('bunga'),
        package: vendorById('bunga').basePackage,
        wedding: wedding,
        now: now,
        recordDp: true,
        reminder: true,
      );
      expect(ps.length, 2);
      expect(ps[0].amount, 8400000);
      expect(ps[0].paid, true);
      expect(ps[1].amount, 19600000);
      expect(ps[1].paid, false);
      expect(ps[1].due, DateTime(2027, 10, 17));
      expect(offsetHariH(ps[1].due, wedding), 'H-3');
      expect(ps[0].amount + ps[1].amount, 28000000);
    });

    test('tanpa catat DP hanya ada satu pelunasan penuh', () {
      final ps = paymentsForChoice(
        vendor: vendorById('bunga'),
        package: vendorById('bunga').basePackage,
        wedding: wedding,
        now: now,
        recordDp: false,
        reminder: true,
      );
      expect(ps.length, 1);
      expect(ps.first.amount, 28000000);
    });

    test('pengingat H-3', () {
      final p = Payment(
        id: 'a',
        title: 'DP Katering',
        category: 'katering',
        amount: 5000000,
        due: DateTime(2027, 9, 20),
      );
      expect(needsReminder(p, DateTime(2027, 9, 16)), false);
      expect(needsReminder(p, DateTime(2027, 9, 17)), true);
      expect(needsReminder(p, DateTime(2027, 9, 25)), true);
      expect(needsReminder(p.copyWith(reminder: false), DateTime(2027, 9, 19)), false);
      expect(
        needsReminder(p.copyWith(paidOn: DateTime(2027, 9, 18)), DateTime(2027, 9, 19)),
        false,
      );
    });

    test('ringkasan Beranda: kosong, tagihan terdekat, semua lunas', () {
      expect(paymentSummaryText([], wedding), 'Belum ada tagihan');
      final ps = paymentsForChoice(
        vendor: vendorById('bunga'),
        package: vendorById('bunga').basePackage,
        wedding: wedding,
        now: now,
        recordDp: true,
        reminder: true,
      );
      expect(paymentSummaryText(ps, wedding), 'Pelunasan Venue: Rp 19.600.000 (H-3)');
      expect(nextPayment(ps)!.id, 'venue-lunas');
      expect(allPaid(ps), false);
      final lunas = [for (final p in ps) p.copyWith(paidOn: now)];
      expect(allPaid(lunas), true);
      expect(paymentSummaryText(lunas, wedding), 'Semua lunas');
      expect(paidAmount(ps), 8400000);
      expect(totalAmount(ps), 28000000);
    });

    test('realisasi per kategori dan status terkendali', () {
      final ps = paymentsForChoice(
        vendor: vendorById('bunga'),
        package: vendorById('bunga').basePackage,
        wedding: wedding,
        now: now,
        recordDp: true,
        reminder: true,
      );
      final r = buildRealization(100000000, ps);
      expect(r.total, 28000000);
      expect(r.lines.first.amount, 28000000);
      expect(isControlled(r), true);
      final over = buildRealization(100000000, [
        ...ps,
        Payment(
          id: 'x',
          title: 'Katering',
          category: 'katering',
          amount: 36000000,
          due: wedding,
        ),
      ]);
      expect(isControlled(over), false);
    });
  });

  group('notifikasi', () {
    test('tagihan H-3, proyeksi melebihi anggaran, dan dokumen', () {
      final p = Payment(
        id: 'k',
        title: 'DP Katering',
        category: 'katering',
        amount: 5000000,
        due: DateTime(2027, 9, 20),
      );
      final proj = buildProjection(
        budget: 100000000,
        guests: 300,
        concept: 'Standar',
        venuePrice: 28000000,
      );
      final list = buildNotifications(
        payments: [p],
        now: DateTime(2027, 9, 17),
        projection: proj,
        docsDone: 6,
        docsTotal: 12,
      );
      expect(list.first.title, 'DP Katering jatuh tempo 3 hari lagi');
      expect(list.first.today, true);
      expect(list.first.paymentId, 'k');
      expect(list.where((n) => n.id == 'projection').length, 1);
      expect(list.where((n) => n.id == 'docs').first.title, 'Dokumen nikah 6 dari 12');
      final snoozed = buildNotifications(
        payments: [p],
        now: DateTime(2027, 9, 17),
        projection: proj,
        docsDone: 12,
        docsTotal: 12,
        snoozed: {'k'},
      );
      expect(snoozed.where((n) => n.today).isEmpty, true);
    });
  });

  group('daftar tamu', () {
    test('total, jenis kelamin, dan porsi katering (HiFi H20)', () {
      expect(totalGuests(kGuestGroups), 300);
      expect(guestsOf(kGuestGroups, 'Pria'), 140);
      expect(guestsOf(kGuestGroups, 'Wanita'), 120);
      expect(guestsOf(kGuestGroups, 'Orang tua'), 40);
      expect(cateringPortions(kGuestGroups), 300);
    });

    test('filter status undangan', () {
      expect(filterGuests(kGuestGroups, InviteFilter.semua).length, 7);
      expect(filterGuests(kGuestGroups, InviteFilter.belumTerkirim).length, 3);
      expect(filterGuests(kGuestGroups, InviteFilter.terkirim).length, 4);
    });
  });

  group('seserahan', () {
    test('total perkiraan, aktual, dan item dibeli (HiFi H26)', () {
      expect(totalEstimate(kSeserahan), 11000000);
      expect(totalActual(kSeserahanDefaults), 8900000);
      expect(boughtCount(kSeserahanDefaults), 3);
      expect(jtSatuDesimal(11000000), 'Rp11,0 jt');
      expect(jtSatuDesimal(8900000), 'Rp8,9 jt');
    });

    test('label lebih mahal, lebih hemat, dan sesuai', () {
      expect(priceNoteText(6000000, 6800000), 'Lebih mahal Rp0,8 jt');
      expect(priceNoteText(1000000, 900000), 'Lebih hemat Rp0,1 jt');
      expect(priceNoteText(1200000, 1200000), 'Sesuai');
      expect(priceNoteText(1500000, null), '-');
      expect(mostOverEstimate(kSeserahan, kSeserahanDefaults)!.id, 'mahar');
    });
  });

  test('data JSON bolak-balik', () {
    final p = Payment(
      id: 'a',
      title: 'DP',
      category: 'venue',
      amount: 1,
      due: DateTime(2027, 1, 2),
      paidOn: DateTime(2027, 1, 1),
    );
    final back = Payment.fromJson(p.toJson());
    expect(back.paid, true);
    expect(back.amount, 1);
    final c = VendorChoice('bunga', 1, DateTime(2027, 6, 22));
    expect(VendorChoice.fromJson(c.toJson()).package.name, 'Gold');
    final e = SeserahanEntry.fromJson(
      const SeserahanEntry(actual: 5, store: 'x').toJson(),
    );
    expect(e.actual, 5);
  });
}
