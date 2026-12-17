import 'package:flutter/material.dart';

import '../logic/budget.dart';
import '../logic/planner.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'choose_vendor_sheet.dart';
import 'vendor_page.dart' show vendorColor;

/// H09 - Bandingkan Vendor (US07), dengan keterangan cara membaca selisih (perbaikan U2).
class ComparePage extends StatefulWidget {
  const ComparePage({super.key});

  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.profile;
    final vendors = [
      for (final id in app.compareIds) vendorById(id),
    ];
    if (vendors.length < 2 || p == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bandingkan Vendor')),
        body: const EmptyState(
          icon: Icons.compare_arrows,
          title: 'Pilih minimal 2 vendor',
          message: 'Kembali ke direktori vendor dan centang vendor yang ingin dibandingkan.',
        ),
      );
    }

    final category = vendors.first.category;
    final cat = vendorCategory(category);
    final bc = budgetCategory(cat.budgetId);
    final alloc = allocationOf(p.budget, bc);
    final date = p.weddingDate;
    final recommended = recommendedIndex(vendors, date);
    var selIndex = vendors.indexWhere((v) => v.id == _selectedId);
    if (selIndex < 0) selIndex = recommended;
    final selected = vendors[selIndex];
    final bestPrice = bestPriceIndex(vendors);
    final bestRating = bestRatingIndex(vendors);
    final bestCap = bestCapacityIndex(vendors);
    final isVenue = category == 'venue';

    Widget cells(
      String label,
      Widget Function(int i, Vendor v) cell, {
      double height = 34,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 2),
            child: Text(label, style: const TextStyle(color: C.muted, fontSize: 11)),
          ),
          Row(
            children: [
              for (var i = 0; i < vendors.length; i++)
                Expanded(
                  child: Container(
                    height: height,
                    alignment: Alignment.center,
                    color: i == selIndex ? C.tint : Colors.transparent,
                    child: cell(i, vendors[i]),
                  ),
                ),
            ],
          ),
          const Divider(height: 1, color: C.line),
        ],
      );
    }

    Widget text(String t, {bool bold = false, Color? color}) => Text(
      t,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontWeight: bold ? FontWeight.bold : FontWeight.w600,
        fontSize: 12.5,
        color: color ?? C.ink,
      ),
    );

    Widget pill(bool ok) => Pill(
      ok ? 'Tersedia' : 'Penuh',
      bg: ok ? C.successTint : C.warnTint,
      fg: ok ? C.successDark : C.warnText,
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bandingkan Vendor'),
            Text(
              '${vendors.length} ${cat.label.toLowerCase()} - ${p.guests} tamu - hari-H ${formatTanggal(date)}',
              style: const TextStyle(fontSize: 11.5, color: C.muted),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: [
              for (var i = 0; i < vendors.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _selectedId = vendors[i].id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: i == selIndex ? C.tint : Colors.transparent,
                        border: Border.all(
                          color: i == selIndex ? C.pink : Colors.transparent,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Container(
                            height: 44,
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: BoxDecoration(
                              color: vendorColor(vendors[i]),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          const SizedBox(height: 4),
                          text(vendors[i].name, bold: true),
                          if (i == recommended)
                            const Text(
                              'Disarankan',
                              style: TextStyle(
                                color: C.successDark,
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          cells(
            'Harga',
            (i, v) => text(
              shortRupiah(v.basePackage.price),
              bold: true,
              color: i == bestPrice ? C.pink : C.ink,
            ),
          ),
          if (isVenue)
            cells(
              'Kapasitas',
              (i, v) => text(
                '${v.capacity} tamu',
                bold: i == bestCap,
                color: i == bestCap ? C.pink : C.ink,
              ),
            ),
          cells('Paket', (i, v) => text(v.basePackage.summary), height: 40),
          cells(
            'Rating',
            (i, v) => text(
              v.rating.toString().replaceAll('.', ','),
              bold: i == bestRating,
              color: i == bestRating ? C.pink : C.ink,
            ),
          ),
          cells(
            'Jadwal ${formatTanggal(date)}',
            (i, v) => pill(v.availableOn(date)),
          ),
          cells(
            'Selisih vs alokasi ${cat.label.toLowerCase()} (${shortRupiah(alloc)})',
            (i, v) {
              final d = selisihAlokasi(v, p.budget);
              return text(
                selisihLabel(d),
                bold: true,
                color: d > 0 ? C.warnText : C.successDark,
              );
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: C.tint,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: C.blush),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Cara membaca selisih dan harga',
                  style: TextStyle(
                    color: C.pink,
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Selisih = harga ${cat.label.toLowerCase()} dikurangi alokasi ${cat.label.toLowerCase()} '
                  '${shortRupiah(alloc)} (dari anggaran ${shortRupiah(p.budget)}). '
                  'Tanda - di bawah alokasi (hemat), tanda + melebihi alokasi. '
                  'Harga mengikuti paket pada baris Paket.',
                  style: const TextStyle(fontSize: 11.5, height: 1.35),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Harga, rating, dan kapasitas adalah data contoh.',
            textAlign: TextAlign.center,
            style: TextStyle(color: C.muted, fontSize: 11),
          ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: 'Pilih ${selected.name}',
            onPressed: !selected.availableOn(date)
                ? null
                : () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final navigator = Navigator.of(context);
                    final ok = await showChooseVendorSheet(context, selected, 0);
                    if (ok) {
                      app.clearCompare();
                      messenger.showSnackBar(
                        SnackBar(content: Text('${selected.name} dipilih.')),
                      );
                      navigator.pop();
                    }
                  },
          ),
          if (!selected.availableOn(date))
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Banner2(
                text: 'Vendor ini penuh pada tanggal hari-H. Pilih kolom vendor lain.',
                icon: Icons.warning_amber_rounded,
              ),
            ),
        ],
      ),
    );
  }
}
