import 'package:flutter/material.dart';

import '../logic/planner.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'kua_flow_page.dart';

/// H13 - Administrasi dan Dokumen Nikah (US11): checklist 12 dokumen.
class DocumentsPage extends StatelessWidget {
  const DocumentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final done = app.docsDone;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Administrasi Nikah'),
            Text(
              '$done dari ${kDocs.length} dokumen',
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
          ThinProgress(value: done / kDocs.length),
          const SizedBox(height: 12),
          for (var i = 0; i < kDocs.length; i++)
            Builder(
              builder: (context) {
                final checked = app.doneDocs.contains(docId(i));
                final d = kDocs[i];
                return AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  onTap: () => app.toggleDoc(i),
                  child: Row(
                    children: [
                      CircleCheck(checked: checked),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          d.name,
                          style: TextStyle(
                            fontWeight: d.conditional
                                ? FontWeight.normal
                                : FontWeight.w600,
                            color: checked ? C.muted : C.ink,
                          ),
                        ),
                      ),
                      if (!checked)
                        Pill(
                          d.conditional ? 'Sesuai kondisi' : 'Belum',
                          bg: C.warnTint,
                          fg: C.warnText,
                        ),
                    ],
                  ),
                );
              },
            ),
          SecondaryButton(
            label: '+ Tambah dokumen lain',
            onPressed: () => showSoon(context, 'Tambah dokumen lain'),
          ),
          const SizedBox(height: 12),
          AppCard(
            color: C.tint,
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const KuaFlowPage())),
            child: const Row(
              children: [
                Icon(Icons.description_outlined, color: C.pink),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alur pendaftaran ke KUA',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: C.pink,
                        ),
                      ),
                      Text(
                        'Langkah demi langkah',
                        style: TextStyle(color: C.muted, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: C.muted),
              ],
            ),
          ),
          const Banner2(
            text: 'Panduan umum. Selalu cocokkan persyaratan dengan KUA setempat.',
            icon: Icons.warning_amber_outlined,
          ),
        ],
      ),
    );
  }
}
