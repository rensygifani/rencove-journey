import 'package:flutter/material.dart';

import '../logic/planner.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'profile_form_page.dart';

/// Profil dan Pengaturan: ubah data pernikahan dan keluar akun.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.profile;
    final name = app.user?.name ?? 'Pengguna';

    Widget row(String title, IconData icon, VoidCallback onTap) => AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: C.pink, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(title)),
          const Icon(Icons.chevron_right, color: C.muted),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Profil dan Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: C.pink,
                  child: Text(
                    name.isEmpty ? 'R' : name[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (p != null)
                        Text(
                          '${formatTanggal(p.weddingDate)} - ${p.guests} tamu - ${p.concept}',
                          style: const TextStyle(
                            color: C.muted,
                            fontSize: 11.5,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 6, bottom: 8),
            child: Text(
              'Pengaturan',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          row('Data pernikahan', Icons.calendar_today_outlined, () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const ProfileFormPage(firstTime: false),
              ),
            );
          }),
          row(
            'Privasi dan data keuangan',
            Icons.lock_outline,
            () => showSoon(context, 'Privasi dan data keuangan'),
          ),
          row(
            'Notifikasi pengingat',
            Icons.notifications_none,
            () => showSoon(context, 'Pengaturan notifikasi'),
          ),
          const SizedBox(height: 4),
          Banner2(
            text: app.auth.isLocal
                ? 'Mode login: lokal (simulasi). Jalankan flutterfire configure untuk memakai Firebase Authentication.'
                : 'Mode login: Firebase Authentication.',
            icon: Icons.cloud_outlined,
            bg: C.tint,
            fg: C.muted,
          ),
          const SizedBox(height: 8),
          SecondaryButton(
            label: 'Keluar',
            onPressed: () async {
              // Tutup semua halaman di atas gerbang sebelum keluar.
              Navigator.of(context).popUntil((r) => r.isFirst);
              await app.signOut();
            },
          ),
        ],
      ),
    );
  }
}
