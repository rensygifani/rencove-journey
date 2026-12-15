import 'package:flutter/material.dart';

import '../logic/planner.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// H06 - Detail Tahap dan Checklist (US05). Umpan balik tahap selesai (US14).
class StageDetailPage extends StatelessWidget {
  const StageDetailPage({super.key, required this.stageIndex});
  final int stageIndex;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = kStages[stageIndex];
    final done = stageDone(s, app.doneItems);
    final complete = done == s.items.length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.shortName),
            Text(
              '$done dari ${s.items.length} selesai',
              style: const TextStyle(
                fontSize: 12,
                color: C.muted,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          ThinProgress(
            value: s.items.isEmpty ? 0 : done / s.items.length,
            color: complete ? C.success : C.pink,
          ),
          const SizedBox(height: 12),
          if (complete)
            Banner2(
              text:
                  'Semua checklist ${s.title.toLowerCase()} selesai. Tidak ada yang tertinggal.',
              icon: Icons.check_circle_outline,
              bg: C.successTint,
              fg: C.successDark,
            )
          else
            Banner2(text: 'Saran: ${s.hint}', icon: Icons.lightbulb_outline),
          for (var i = 0; i < s.items.length; i++)
            Builder(
              builder: (context) {
                final id = itemId(s, i);
                final checked = app.doneItems.contains(id);
                return AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  onTap: () => app.toggleItem(id),
                  child: Row(
                    children: [
                      CircleCheck(checked: checked),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          s.items[i],
                          style: TextStyle(
                            decoration: checked
                                ? TextDecoration.lineThrough
                                : null,
                            color: checked ? C.muted : C.ink,
                            fontWeight: checked
                                ? FontWeight.normal
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          const SizedBox(height: 6),
          SecondaryButton(
            label: '+ Tambah item',
            onPressed: () => showSoon(context, 'Tambah item checklist'),
          ),
        ],
      ),
    );
  }
}
