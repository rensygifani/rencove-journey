import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// H01 - Onboarding 3 slide dengan tombol Lanjut dan Lewati (US01).
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = <({IconData icon, String title, String body})>[
    (
      icon: Icons.favorite_outline,
      title: 'Dari lamaran sampai hari-H',
      body: 'Satu tempat untuk merencanakan setiap tahap, membandingkan vendor, dan menjaga anggaran tetap terkendali.',
    ),
    (
      icon: Icons.compare_arrows,
      title: 'Bandingkan vendor dengan cepat',
      body: 'Lihat harga, kapasitas, dan jadwal berdampingan tanpa bertanya satu per satu.',
    ),
    (
      icon: Icons.notifications_active_outlined,
      title: 'Tidak ada pembayaran terlewat',
      body: 'Pengingat sebelum jatuh tempo membantu anggaran pernikahan tetap aman.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() => AppScope.of(context).finishOnboarding();

  void _next() {
    if (_page == _slides.length - 1) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == _slides.length - 1;
    return Scaffold(
      backgroundColor: C.tint,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) {
                    final s = _slides[i];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 260,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [C.blush, Color(0xFFE8A9BC)],
                            ),
                          ),
                          child: Icon(s.icon, size: 96, color: C.pink),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          s.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: C.plum,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          s.body,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: C.muted,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _page ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page ? C.pink : C.blush,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(label: last ? 'Mulai' : 'Lanjut', onPressed: _next),
              const SizedBox(height: 6),
              TextButton(
                onPressed: _finish,
                child: const Text(
                  'Lewati',
                  style: TextStyle(color: C.pink, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
