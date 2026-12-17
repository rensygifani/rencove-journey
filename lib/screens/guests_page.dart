import 'package:flutter/material.dart';

import '../logic/budget.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// H20 - Daftar Tamu (US17): kelompok tamu, filter status undangan, porsi katering otomatis.
class GuestsPage extends StatefulWidget {
  const GuestsPage({super.key});

  @override
  State<GuestsPage> createState() => _GuestsPageState();
}

class _GuestsPageState extends State<GuestsPage> {
  InviteFilter _filter = InviteFilter.semua;

  String _label(InviteFilter f) {
    switch (f) {
      case InviteFilter.semua:
        return 'Semua';
      case InviteFilter.belumTerkirim:
        return 'Belum terkirim';
      case InviteFilter.terkirim:
        return 'Terkirim';
    }
  }

  @override
  Widget build(BuildContext context) {
    const groups = kGuestGroups;
    final shown = filterGuests(groups, _filter);

    Widget stat(String label, int value) => Padding(
      padding: const EdgeInsets.only(left: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: C.muted, fontSize: 11)),
          Text(
            '$value',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tamu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: C.pink),
            onPressed: () => showSoon(context, 'Tambah tamu'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total tamu',
                        style: TextStyle(color: C.muted, fontSize: 11.5),
                      ),
                      Text(
                        '${totalGuests(groups)}',
                        style: const TextStyle(
                          color: C.plum,
                          fontWeight: FontWeight.bold,
                          fontSize: 30,
                        ),
                      ),
                    ],
                  ),
                ),
                stat('Pria', guestsOf(groups, 'Pria')),
                stat('Wanita', guestsOf(groups, 'Wanita')),
                stat('Orang tua', guestsOf(groups, 'Orang tua')),
              ],
            ),
          ),
          Banner2(
            text: 'Katering dihitung untuk ${cateringPortions(groups)} porsi',
            icon: Icons.check,
            bg: C.successTint,
            fg: C.successDark,
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              for (final f in InviteFilter.values)
                ChoiceChip(
                  label: Text(_label(f)),
                  selected: _filter == f,
                  showCheckmark: false,
                  selectedColor: C.pink,
                  labelStyle: TextStyle(
                    color: _filter == f ? Colors.white : C.ink,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _filter = f),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (shown.isEmpty)
            SizedBox(
              height: 220,
              child: EmptyState(
                icon: Icons.mark_email_read_outlined,
                title: _filter == InviteFilter.belumTerkirim
                    ? 'Semua undangan sudah terkirim'
                    : 'Belum ada kelompok',
                message: _filter == InviteFilter.belumTerkirim
                    ? 'Tidak ada kelompok tamu yang masih menunggu undangan.'
                    : 'Tidak ada kelompok tamu pada filter ini.',
              ),
            )
          else
            for (final g in shown)
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            g.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${g.gender} - undangan ${g.invitation}',
                            style: const TextStyle(color: C.muted, fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${g.count} orang',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Terkirim ${g.sent} / ${g.count}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: g.complete ? C.successDark : C.warnText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          const SizedBox(height: 6),
          const Text(
            'Data tamu adalah data contoh. Tambah dan ubah tamu menyusul pada sprint berikutnya.',
            textAlign: TextAlign.center,
            style: TextStyle(color: C.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
