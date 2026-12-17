import 'package:flutter/material.dart';

import '../logic/budget.dart';
import '../logic/planner.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'documents_page.dart';
import 'guests_page.dart';
import 'notifications_page.dart';
import 'seserahan_page.dart';
import 'savings_page.dart';
import 'settings_page.dart';

/// H24 - Menu Lainnya (US28, versi dasar). Fitur yang belum dikerjakan diberi label "Segera".
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final savedPct = (app.totalSaved * 100 / kSavingTarget).round();

    Widget row({
      required IconData icon,
      required String title,
      required String subtitle,
      VoidCallback? onTap,
      bool soon = false,
    }) {
      return AppCard(
        onTap: onTap ?? () => showSoon(context, title),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: C.blush,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: C.pink, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(color: C.muted, fontSize: 11.5),
                  ),
                ],
              ),
            ),
            if (soon)
              const Pill('Segera', bg: C.line, fg: C.muted)
            else
              const Icon(Icons.chevron_right, color: C.muted),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Lainnya')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          row(
            icon: Icons.description_outlined,
            title: 'Administrasi Nikah',
            subtitle: '${app.docsDone} dari ${kDocs.length} dokumen',
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const DocumentsPage())),
          ),
          row(
            icon: Icons.savings_outlined,
            title: 'Tabungan',
            subtitle: '$savedPct% dari target',
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const SavingsPage())),
          ),
          row(
            icon: Icons.groups_outlined,
            title: 'Daftar Tamu',
            subtitle: '${totalGuests(kGuestGroups)} tamu, status undangan tiap kelompok',
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const GuestsPage())),
          ),
          row(
            icon: Icons.favorite_border,
            title: 'Tugas dan Kolaborasi',
            subtitle: 'Bagi tugas dengan pasangan',
            soon: true,
          ),
          row(
            icon: Icons.star_border,
            title: 'Seserahan dan Mahar',
            subtitle:
                '${boughtCount(app.seserahan)} dari ${kSeserahan.length} item dibeli',
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const SeserahanPage())),
          ),
          row(
            icon: Icons.notifications_none,
            title: 'Notifikasi',
            subtitle: app.activeReminders == 0
                ? 'Pengingat pembayaran'
                : '${app.activeReminders} pengingat perlu tindakan',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationsPage()),
            ),
          ),
          row(
            icon: Icons.search,
            title: 'Asisten AI',
            subtitle: 'Saran penghematan anggaran',
            soon: true,
          ),
          row(
            icon: Icons.person_outline,
            title: 'Profil dan Pengaturan',
            subtitle: app.user?.email ?? '',
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const SettingsPage())),
          ),
        ],
      ),
    );
  }
}
