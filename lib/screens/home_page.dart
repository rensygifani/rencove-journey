import 'package:flutter/material.dart';

import '../logic/budget.dart';
import '../logic/planner.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'payments_page.dart';
import 'stage_detail_page.dart';

/// H04 - Beranda (US04): hitung mundur, anggaran, pembayaran terdekat, progres, tugas hari ini.
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onOpenJourney});
  final VoidCallback onOpenJourney;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.profile;
    if (p == null) {
      return const Scaffold(body: LoadingView());
    }
    final days = app.daysToWedding ?? 0;
    final first = (app.user?.name ?? 'Pengguna').split(' ').first;
    final stage = kStages[app.activeStage];
    final tasks = app.todayTasks;
    final pct = (app.progress * 100).round();

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 16,
              20,
              20,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [C.pink, C.plum],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, $first',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                const Text(
                  'Persiapan pernikahanmu',
                  style: TextStyle(color: Color(0xFFF6D9E1), fontSize: 12),
                ),
                const SizedBox(height: 14),
                Text(
                  countdownLabel(days),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'menuju hari-H, ${formatTanggal(p.weddingDate)}',
                  style: const TextStyle(
                    color: Color(0xFFF6D9E1),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _MiniStat(
                        label: 'Anggaran',
                        value: shortRupiah(p.budget),
                        note: 'total rencana',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MiniStat(
                        label: 'Terpakai',
                        value: totalAmount(app.payments) == 0
                            ? 'Rp0'
                            : shortRupiah(totalAmount(app.payments)),
                        note: app.choices.isEmpty
                            ? 'belum ada vendor'
                            : '${app.choices.length} vendor dipilih',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pembayaran terdekat berada di atas progres (perbaikan U8).
                AppCard(
                  color: C.tint,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PaymentsPage()),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_outlined,
                        color: C.pink,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pembayaran terdekat',
                              style: TextStyle(color: C.muted, fontSize: 11.5),
                            ),
                            Text(
                              app.paymentSummary,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: C.muted),
                    ],
                  ),
                ),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Progres persiapan',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '$pct%',
                            style: const TextStyle(
                              color: C.pink,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ThinProgress(value: app.progress),
                      const SizedBox(height: 6),
                      Text(
                        '${app.doneTotal} dari ${app.totalCount} item selesai',
                        style: const TextStyle(color: C.muted, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tugas hari ini',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                if (tasks.isEmpty)
                  const Banner2(
                    text: 'Semua checklist selesai. Tinggal menikmati hari-H.',
                    icon: Icons.check_circle_outline,
                    bg: C.successTint,
                    fg: C.successDark,
                  )
                else
                  ...tasks.map(
                    (t) => AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => StageDetailPage(stageIndex: t.stage),
                        ),
                      ),
                      child: Row(
                        children: [
                          const CircleCheck(checked: false, size: 22),
                          const SizedBox(width: 10),
                          Expanded(child: Text(t.title)),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: 'Mulai dari tahap ${stage.shortName}',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          StageDetailPage(stageIndex: app.activeStage),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onOpenJourney,
                  child: const Text(
                    'Lihat garis waktu',
                    style: TextStyle(color: C.pink),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.note,
  });
  final String label;
  final String value;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: C.muted, fontSize: 11.5)),
          Text(
            value,
            style: const TextStyle(
              color: C.pink,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          Text(note, style: const TextStyle(color: C.muted, fontSize: 10.5)),
        ],
      ),
    );
  }
}
