import 'package:flutter/material.dart';

import '../logic/planner.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// H22 - Tabungan (US19): target, setoran, sisa target, setoran tersisa.
class SavingsPage extends StatelessWidget {
  const SavingsPage({super.key});

  Future<void> _addSheet(BuildContext context) async {
    final app = AppScope.of(context);
    final ctrl = TextEditingController(text: '$kMonthlySaving');
    final amount = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Catat setoran',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Jumlah setoran',
                prefixText: 'Rp ',
              ),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Simpan setoran',
              onPressed: () {
                final v = int.tryParse(ctrl.text.replaceAll('.', '')) ?? 0;
                if (v <= 0) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('Jumlah setoran harus lebih dari 0.'),
                    ),
                  );
                  return;
                }
                Navigator.of(ctx).pop(v);
              },
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
    if (amount != null) await app.addSaving(amount);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.profile;
    final days = p == null ? null : daysUntil(p.weddingDate, DateTime.now());
    final pct = (app.totalSaved * 100 / kSavingTarget).clamp(0, 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tabungan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: C.pink),
            onPressed: () => _addSheet(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: C.plum,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Target tabungan',
                      style: TextStyle(color: Color(0xFFF6D9E1), fontSize: 12),
                    ),
                    if (days != null && days > 0)
                      Text(
                        'sisa $days hari',
                        style: const TextStyle(
                          color: Color(0xFFF6D9E1),
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
                Text(
                  shortRupiah(kSavingTarget),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ThinProgress(
                  value: app.totalSaved / kSavingTarget,
                  color: C.success,
                  track: const Color(0xFF6B3A4A),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Terkumpul ${shortRupiah(app.totalSaved)} ($pct%)',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      '${shortRupiah(kMonthlySaving)} per bulan',
                      style: const TextStyle(
                        color: Color(0xFFF6D9E1),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _InfoCard(
                  label: 'Sisa target',
                  value: shortRupiah(app.sisaTarget),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InfoCard(
                  label: 'Setoran tersisa',
                  value: '${app.setoranSisa} kali',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Riwayat setoran',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 8),
          if (app.savings.isEmpty)
            SizedBox(
              height: 220,
              child: EmptyState(
                icon: Icons.savings_outlined,
                title: 'Belum ada setoran',
                message: 'Catat setoran bulanan pertamamu untuk melihat progres menuju target.',
                actionLabel: '+ Catat setoran',
                onAction: () => _addSheet(context),
              ),
            )
          else
            ...app.savings.map(
              (s) => AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    const CircleCheck(checked: true, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Setoran bulanan',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            formatTanggal(s.date),
                            style: const TextStyle(
                              color: C.muted,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatRupiah(s.amount),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          if (app.savings.isNotEmpty) ...[
            const SizedBox(height: 8),
            PrimaryButton(
              label: '+ Catat setoran',
              onPressed: () => _addSheet(context),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: C.muted, fontSize: 11.5)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
        ],
      ),
    );
  }
}
