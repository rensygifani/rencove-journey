import 'package:flutter/material.dart';

import '../logic/planner.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// H25 - Alur Pendaftaran KUA (US11, pendukung).
class KuaFlowPage extends StatelessWidget {
  const KuaFlowPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final current = app.kuaCurrent;
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Alur Pendaftaran KUA'),
            Text(
              'Panduan umum',
              style: TextStyle(
                fontSize: 12,
                color: C.muted,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          for (var i = 0; i < kKuaSteps.length; i++)
            AppCard(
              color: i == current ? C.tint : Colors.white,
              borderColor: i == current ? C.pink : C.border,
              onTap: () => app.toggleKua(i),
              child: Row(
                children: [
                  CircleCheck(checked: app.doneKua.contains(i)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          kKuaSteps[i].title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          kKuaSteps[i].subtitle,
                          style: const TextStyle(
                            color: C.muted,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i == current) const Pill('Sekarang'),
                ],
              ),
            ),
          const Banner2(
            text: 'Selalu cocokkan persyaratan dengan KUA setempat.',
            icon: Icons.warning_amber_outlined,
          ),
        ],
      ),
    );
  }
}
