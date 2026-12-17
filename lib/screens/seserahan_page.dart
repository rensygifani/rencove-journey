import 'package:flutter/material.dart';

import '../logic/budget.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// H26 - Pelacak Seserahan dan Mahar (US21): perkiraan, aktual, dan label lebih mahal atau hemat.
class SeserahanPage extends StatelessWidget {
  const SeserahanPage({super.key});

  Future<void> _edit(BuildContext context, SeserahanItem item) async {
    final app = AppScope.of(context);
    final entry = app.seserahan[item.id];
    final result = await showModalBottomSheet<_EditResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => _EditSheet(item: item, entry: entry),
    );
    if (result == null) return;
    await app.setSeserahan(item.id, result.actual, result.store);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final entries = app.seserahan;
    final over = mostOverEstimate(kSeserahan, entries);
    final overDelta = over == null
        ? 0
        : entries[over.id]!.actual! - over.estimate;
    final bought = boughtCount(entries);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seserahan dan Mahar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: C.pink),
            onPressed: () => showSoon(context, 'Tambah item seserahan'),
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
                        'Perkiraan',
                        style: TextStyle(color: C.muted, fontSize: 11.5),
                      ),
                      Text(
                        jtSatuDesimal(totalEstimate(kSeserahan)),
                        style: const TextStyle(
                          color: C.plum,
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Pill(
                        '$bought dari ${kSeserahan.length} item dibeli',
                        bg: C.successTint,
                        fg: C.successDark,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Aktual sejauh ini',
                        style: TextStyle(color: C.muted, fontSize: 11.5),
                      ),
                      Text(
                        jtSatuDesimal(totalActual(entries)),
                        style: const TextStyle(
                          color: C.plum,
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (over != null)
            Banner2(
              text:
                  '${over.name} lebih mahal ${jtSatuDesimal(overDelta)}. Periksa kembali anggaran seserahan.',
              icon: Icons.warning_amber_rounded,
            ),
          const SizedBox(height: 4),
          const Text(
            'Tiap baris: perkiraan menjadi aktual. Hijau lebih hemat, kuning lebih mahal. Ketuk item untuk mengisi harga aktual.',
            style: TextStyle(color: C.muted, fontSize: 11),
          ),
          const SizedBox(height: 8),
          for (final item in kSeserahan)
            _ItemCard(
              item: item,
              entry: entries[item.id],
              onTap: () => _edit(context, item),
            ),
          const SizedBox(height: 4),
          const Text(
            'Harga dan toko pada awal adalah data contoh.',
            textAlign: TextAlign.center,
            style: TextStyle(color: C.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.entry,
    required this.onTap,
  });
  final SeserahanItem item;
  final SeserahanEntry? entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final actual = entry?.actual;
    final note = priceNote(item.estimate, actual);
    final Color noteColor;
    switch (note) {
      case PriceNote.lebihMahal:
        noteColor = C.warnText;
      case PriceNote.lebihHemat:
      case PriceNote.sesuai:
        noteColor = C.successDark;
      case PriceNote.belumDibeli:
        noteColor = C.muted;
    }
    final store = (entry?.store ?? '').trim();
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  actual == null || store.isEmpty ? 'Belum dipilih' : store,
                  style: const TextStyle(color: C.muted, fontSize: 11.5),
                ),
                const SizedBox(height: 2),
                Text(
                  'Isi: ${item.contents}',
                  style: const TextStyle(color: C.muted, fontSize: 11.5),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                actual == null
                    ? jtSatuDesimal(item.estimate)
                    : '${jtSatuDesimal(item.estimate)} -> ${jtSatuDesimal(actual)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                priceNoteText(item.estimate, actual),
                style: TextStyle(
                  color: noteColor,
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditResult {
  const _EditResult(this.actual, this.store);
  final int? actual;
  final String? store;
}

class _EditSheet extends StatefulWidget {
  const _EditSheet({required this.item, required this.entry});
  final SeserahanItem item;
  final SeserahanEntry? entry;

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late final TextEditingController _actual = TextEditingController(
    text: widget.entry?.actual?.toString() ?? '',
  );
  late final TextEditingController _store = TextEditingController(
    text: widget.entry?.store ?? '',
  );

  @override
  void dispose() {
    _actual.dispose();
    _store.dispose();
    super.dispose();
  }

  void _save() {
    final v = int.tryParse(_actual.text.replaceAll('.', '')) ?? 0;
    if (v <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harga aktual harus lebih dari 0.')),
      );
      return;
    }
    Navigator.of(context).pop(_EditResult(v, _store.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            item.name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Text(
            'Perkiraan ${jtSatuDesimal(item.estimate)}',
            style: const TextStyle(color: C.muted, fontSize: 12),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _actual,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Harga aktual',
              prefixText: 'Rp ',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _store,
            decoration: const InputDecoration(labelText: 'Toko'),
          ),
          const SizedBox(height: 12),
          PrimaryButton(label: 'Simpan', onPressed: _save),
          if (widget.entry?.actual != null)
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(const _EditResult(null, null)),
              child: const Text(
                'Tandai belum dibeli',
                style: TextStyle(color: C.pink),
              ),
            ),
        ],
      ),
    );
  }
}
