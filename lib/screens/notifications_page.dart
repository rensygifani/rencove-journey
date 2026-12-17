import 'package:flutter/material.dart';

import '../logic/budget.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// H14 - Notifikasi (US12): pengingat pembayaran H-3, peringatan anggaran, dan dokumen.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final all = app.notifications;
    final today = all.where((n) => n.today).toList();
    final before = all.where((n) => !n.today).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi')),
      body: all.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none,
              title: 'Belum ada notifikasi',
              message:
                  'Pengingat pembayaran H-3 dan peringatan anggaran akan muncul di sini.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                if (today.isNotEmpty) ...[
                  const _Heading('Hari ini'),
                  for (final n in today) _NotifCard(n: n, app: app),
                ],
                if (before.isNotEmpty) ...[
                  const _Heading('Sebelumnya'),
                  for (final n in before) _NotifCard(n: n, app: app),
                ],
              ],
            ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 8),
    child: Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
    ),
  );
}

class _NotifCard extends StatelessWidget {
  const _NotifCard({required this.n, required this.app});
  final AppNotification n;
  final AppState app;

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final Color bg;
    final Color fg;
    switch (n.kind) {
      case NotifKind.due:
        icon = Icons.notifications_active_outlined;
        bg = C.blush;
        fg = C.pink;
      case NotifKind.warning:
        icon = Icons.warning_amber_rounded;
        bg = C.warnTint;
        fg = C.warnText;
      case NotifKind.info:
        icon = Icons.description_outlined;
        bg = C.blush;
        fg = C.pink;
      case NotifKind.done:
        icon = Icons.check;
        bg = C.successTint;
        fg = C.successDark;
    }
    final isDue = n.kind == NotifKind.due && n.paymentId != null;
    return AppCard(
      borderColor: isDue ? C.pink : C.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(icon, color: fg, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      n.subtitle,
                      style: const TextStyle(color: C.muted, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isDue) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: C.pink),
                    onPressed: () => app.markPaid(n.paymentId!),
                    child: const Text('Tandai lunas'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => app.snooze(n.paymentId!),
                    child: const Text(
                      'Ingatkan nanti',
                      style: TextStyle(color: C.pink),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
