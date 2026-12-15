import 'package:flutter/material.dart';

import '../logic/planner.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'stage_detail_page.dart';

/// H05 - Garis Waktu (US05): lima tahap berlabel "Persiapan" dengan progres tiap tahap.
class TimelinePage extends StatelessWidget {
  const TimelinePage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.profile;
    final active = app.activeStage;
    return Scaffold(
      appBar: AppBar(title: const Text('Garis Waktu')),
      body: p == null
          ? const LoadingView()
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: kStages.length,
              itemBuilder: (context, i) {
                final s = kStages[i];
                final done = stageDone(s, app.doneItems);
                final isActive = i == active;
                final finished = done == s.items.length;
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 32,
                        child: Column(
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              margin: const EdgeInsets.only(top: 16),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: finished
                                    ? C.success
                                    : (isActive ? C.pink : Colors.white),
                                border: Border.all(
                                  color: finished
                                      ? C.success
                                      : (isActive ? C.pink : C.line),
                                  width: 2,
                                ),
                              ),
                              child: finished
                                  ? const Icon(
                                      Icons.check,
                                      size: 14,
                                      color: Colors.white,
                                    )
                                  : (isActive
                                        ? const Center(
                                            child: CircleAvatar(
                                              radius: 4,
                                              backgroundColor: Colors.white,
                                            ),
                                          )
                                        : null),
                            ),
                            if (i < kStages.length - 1)
                              Expanded(
                                child: Container(width: 2, color: C.line),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: AppCard(
                          color: isActive ? C.tint : Colors.white,
                          borderColor: isActive ? C.pink : C.border,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => StageDetailPage(stageIndex: i),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      s.title,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: isActive ? 15.5 : 14,
                                      ),
                                    ),
                                  ),
                                  if (isActive) const Pill('Sekarang'),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: C.muted,
                                  ),
                                ],
                              ),
                              Text(
                                stageRange(s, p.weddingDate),
                                style: const TextStyle(
                                  color: C.muted,
                                  fontSize: 11.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ThinProgress(
                                value: s.items.isEmpty
                                    ? 0
                                    : done / s.items.length,
                                color: finished ? C.success : C.pink,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$done dari ${s.items.length} selesai',
                                style: const TextStyle(
                                  color: C.muted,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
