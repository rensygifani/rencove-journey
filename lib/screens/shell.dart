import 'package:flutter/material.dart';

import '../widgets/common.dart';
import 'home_page.dart';
import 'more_page.dart';
import 'timeline_page.dart';

/// Kerangka dengan bilah navigasi bawah (5 tab sesuai desain HiFi).
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomePage(onOpenJourney: () => setState(() => _index = 1)),
      const TimelinePage(),
      const _SoonTab(
        icon: Icons.storefront_outlined,
        title: 'Direktori Vendor',
        message: 'Pencarian, perbandingan, dan pemilihan vendor dikerjakan pada Sprint 2.',
      ),
      const _SoonTab(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Anggaran',
        message: 'Proyeksi anggaran dan pembayaran dikerjakan pada Sprint 2.',
      ),
      const MorePage(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(icon: Icon(Icons.timeline), label: 'Journey'),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Vendor',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Anggaran',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'Lainnya',
          ),
        ],
      ),
    );
  }
}

class _SoonTab extends StatelessWidget {
  const _SoonTab({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: EmptyState(icon: icon, title: 'Segera hadir', message: message),
    );
  }
}
