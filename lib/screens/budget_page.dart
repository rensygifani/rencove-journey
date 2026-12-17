import 'package:flutter/material.dart';

import '../logic/budget.dart';
import '../logic/planner.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'payments_page.dart';

/// Tab Anggaran: Proyeksi (H12, US10 dan perbaikan U4) dan Realisasi (H15, US13).
class BudgetPage extends StatefulWidget {
  const BudgetPage({super.key});

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  int _tab = 0; // 0 proyeksi, 1 realisasi
  int? _guests; // simulasi; null berarti mengikuti profil
  String? _concept;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.profile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Anggaran'),
        actions: [
          IconButton(
            tooltip: 'Pembayaran',
            icon: const Icon(Icons.receipt_long_outlined, color: C.pink),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PaymentsPage()),
            ),
          ),
        ],
      ),
      body: p == null
          ? const EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Profil belum diisi',
              message: 'Isi profil pernikahan untuk melihat proyeksi anggaran.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('Proyeksi')),
                    ButtonSegment(value: 1, label: Text('Realisasi')),
                  ],
                  selected: {_tab},
                  onSelectionChanged: (s) => setState(() => _tab = s.first),
                ),
                const SizedBox(height: 12),
                if (_tab == 0)
                  _projection(context, app, p)
                else
                  _realization(context, app, p),
              ],
            ),
    );
  }

  // ---------------------------------------------------------------- Proyeksi

  Widget _projection(BuildContext context, AppState app, Profile p) {
    final guests = _guests ?? p.guests;
    final concept = _concept ?? p.concept;
    final proj = app.projectionFor(guests: guests, concept: concept)!;
    final big = proj.biggestOver;
    final over = proj.overBy > 0;
    const scale = 1000;
    final okPart = (proj.total < proj.budget ? proj.total : proj.budget) ~/ scale;
    final overPart = proj.overBy ~/ scale;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text('Jumlah tamu', style: TextStyle(color: C.muted)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$guests orang',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'sebelumnya ${p.guests}',
                  style: const TextStyle(color: C.muted, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
        Slider(
          value: guests.clamp(50, 1000).toDouble(),
          min: 50,
          max: 1000,
          divisions: 95,
          activeColor: C.pink,
          label: '$guests',
          onChanged: (v) => setState(() => _guests = (v / 10).round() * 10),
        ),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'Intimate', label: Text('Intimate')),
            ButtonSegment(value: 'Standar', label: Text('Standar')),
            ButtonSegment(value: 'Besar', label: Text('Besar')),
          ],
          selected: {concept},
          onSelectionChanged: (s) => setState(() => _concept = s.first),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Proyeksi total', style: TextStyle(color: C.muted)),
                  Text(
                    'Anggaran ${shortRupiah(proj.budget)}',
                    style: const TextStyle(color: C.muted, fontSize: 12),
                  ),
                ],
              ),
              Text(
                shortRupiah(proj.total),
                style: const TextStyle(
                  color: C.plum,
                  fontWeight: FontWeight.bold,
                  fontSize: 28,
                ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  height: 8,
                  child: Row(
                    children: [
                      Expanded(
                        flex: okPart < 1 ? 1 : okPart,
                        child: const ColoredBox(color: C.pink),
                      ),
                      if (over)
                        Expanded(
                          flex: overPart < 1 ? 1 : overPart,
                          child: const ColoredBox(color: C.warnBar),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Bar: proyeksi ${proj.percentOfBudget.round()}% dari anggaran ${shortRupiah(proj.budget)}',
                style: const TextStyle(color: C.muted, fontSize: 10.5),
              ),
            ],
          ),
        ),
        if (over)
          Banner2(
            text:
                'Melebihi anggaran ${shortRupiah(proj.overBy)} (${proj.overPercent}%).'
                '${big == null ? '' : ' ${big.category.label} menjadi pos terbesar yang naik.'}',
            icon: Icons.warning_amber_rounded,
          )
        else
          Banner2(
            text:
                'Proyeksi masih dalam anggaran. Sisa ${shortRupiah(proj.budget - proj.total)}.',
            icon: Icons.check_circle_outline,
            bg: C.successTint,
            fg: C.successDark,
          ),
        const SizedBox(height: 10),
        const _Legend(),
        const SizedBox(height: 6),
        for (final l in proj.lines) _LineRow(line: l),
        const SizedBox(height: 8),
        Text(
          app.venuePrice == null
              ? 'Venue memakai perkiraan ${shortRupiah(kDefaultVenuePrice)} sampai vendor dipilih. Kategori lain diperkirakan dari jumlah tamu dan konsep acara.'
              : 'Venue memakai harga vendor terpilih. Kategori lain diperkirakan dari jumlah tamu dan konsep acara.',
          style: const TextStyle(color: C.muted, fontSize: 11),
        ),
        const SizedBox(height: 10),
        PrimaryButton(
          label: 'Ubah alokasi anggaran',
          onPressed: () => showSoon(context, 'Ubah alokasi anggaran'),
        ),
      ],
    );
  }

  // --------------------------------------------------------------- Realisasi

  Widget _realization(BuildContext context, AppState app, Profile p) {
    final r = app.realization!;
    final proj = app.projectionFor()!;
    final paid = paidAmount(app.payments);
    if (app.payments.isEmpty) {
      return Column(
        children: [
          SizedBox(
            height: 260,
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Belum ada pembayaran tercatat',
              message:
                  'Pilih vendor atau tambahkan pembayaran untuk melihat realisasi per kategori.',
              actionLabel: 'Buka Pembayaran',
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PaymentsPage()),
              ),
            ),
          ),
          Text(
            'Proyeksi saat ini ${shortRupiah(proj.total)} dari anggaran ${shortRupiah(p.budget)}.',
            style: const TextStyle(color: C.muted, fontSize: 11.5),
          ),
        ],
      );
    }
    final ok = isControlled(r);
    final overLines = r.lines.where((l) => l.over).length;
    final pct = r.budget == 0 ? 0.0 : r.total / r.budget;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Terpakai', style: TextStyle(color: C.muted)),
                  Pill(
                    ok ? 'Terkendali' : 'Perlu perhatian',
                    bg: ok ? C.successTint : C.warnTint,
                    fg: ok ? C.successDark : C.warnText,
                  ),
                ],
              ),
              Text(
                shortRupiah(r.total),
                style: const TextStyle(
                  color: C.plum,
                  fontWeight: FontWeight.bold,
                  fontSize: 28,
                ),
              ),
              Text(
                'dari anggaran ${shortRupiah(r.budget)}',
                style: const TextStyle(color: C.muted, fontSize: 12),
              ),
              const SizedBox(height: 8),
              ThinProgress(
                value: pct.clamp(0.0, 1.0),
                color: ok ? C.success : C.warnBar,
              ),
              const SizedBox(height: 6),
              Text(
                'Terbayar ${shortRupiah(paid)} dari ${shortRupiah(r.total)} yang tercatat',
                style: const TextStyle(color: C.muted, fontSize: 11.5),
              ),
            ],
          ),
        ),
        if (ok)
          Banner2(
            text:
                'Sisa ${shortRupiah(r.budget - r.total)}; tidak ada pos yang melebihi alokasi.',
            icon: Icons.check,
            bg: C.successTint,
            fg: C.successDark,
          )
        else if (r.total > r.budget)
          Banner2(
            text: 'Terpakai melebihi anggaran ${shortRupiah(r.overBy)}.',
            icon: Icons.warning_amber_rounded,
          )
        else
          Banner2(
            text: '$overLines pos melebihi alokasinya, tetapi total masih dalam anggaran.',
            icon: Icons.warning_amber_rounded,
          ),
        const SizedBox(height: 10),
        const Text(
          'Realisasi per kategori',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        const SizedBox(height: 6),
        for (final l in r.lines) _LineRow(line: l),
        const SizedBox(height: 8),
        Text(
          'Terpakai dihitung dari semua pembayaran tercatat, lunas maupun belum. Proyeksi saat ini ${shortRupiah(proj.total)}.',
          style: const TextStyle(color: C.muted, fontSize: 11),
        ),
        const SizedBox(height: 10),
        SecondaryButton(
          label: 'Lihat pembayaran',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const PaymentsPage()),
          ),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    Widget dot(Color c, String t) => Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(t, style: const TextStyle(color: C.muted, fontSize: 10.5)),
      ],
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            dot(C.success, 'Sesuai alokasi'),
            const SizedBox(width: 10),
            dot(C.warnBar, 'Melebihi alokasi'),
          ],
        ),
        const Text(
          'Rp terpakai / alokasi',
          style: TextStyle(color: C.muted, fontSize: 10.5),
        ),
      ],
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.line});
  final CategoryLine line;

  @override
  Widget build(BuildContext context) {
    final over = line.over;
    final value = line.allocation == 0
        ? 0.0
        : (line.amount / line.allocation).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                line.category.label,
                style: TextStyle(
                  fontWeight: over ? FontWeight.bold : FontWeight.w500,
                ),
              ),
              Text(
                '${shortRupiah(line.amount)} / ${shortRupiah(line.allocation)}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: over ? FontWeight.bold : FontWeight.normal,
                  color: over ? C.warnText : C.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          ThinProgress(
            value: over ? 1.0 : value,
            color: over ? C.warnBar : C.success,
            track: C.line,
          ),
        ],
      ),
    );
  }
}
