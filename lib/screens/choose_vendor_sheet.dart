import 'package:flutter/material.dart';

import '../logic/budget.dart';
import '../logic/planner.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// H10 - Pilih Vendor (konfirmasi, US08). Mengembalikan true bila vendor dipilih.
Future<bool> showChooseVendorSheet(
  BuildContext context,
  Vendor vendor,
  int packageIndex,
) async {
  final res = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (_) => _ChooseSheet(vendor: vendor, packageIndex: packageIndex),
  );
  return res ?? false;
}

class _ChooseSheet extends StatefulWidget {
  const _ChooseSheet({required this.vendor, required this.packageIndex});
  final Vendor vendor;
  final int packageIndex;

  @override
  State<_ChooseSheet> createState() => _ChooseSheetState();
}

class _ChooseSheetState extends State<_ChooseSheet> {
  bool _toBudget = true;
  bool _dp = true;
  bool _reminder = true;
  bool _busy = false;

  Future<void> _confirm() async {
    final app = AppScope.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    await app.chooseVendor(
      vendor: widget.vendor,
      packageIndex: widget.packageIndex,
      addToBudget: _toBudget,
      recordDp: _toBudget && _dp,
      reminder: _toBudget && _reminder,
    );
    navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.profile;
    final v = widget.vendor;
    final pkg = v.packages[widget.packageIndex];
    final cat = vendorCategory(v.category);
    final bc = budgetCategory(cat.budgetId);
    final alloc = p == null ? 0 : allocationOf(p.budget, bc);
    final delta = pkg.price - alloc;
    final allocText = p == null
        ? ''
        : delta <= 0
        ? ', sisa alokasi ${shortRupiah(-delta)}'
        : ', melebihi alokasi ${shortRupiah(delta)}';
    final dpAmount = (pkg.price * 0.30).round();

    Widget toggle(
      String title,
      String subtitle,
      bool value,
      ValueChanged<bool>? onChanged,
    ) {
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        activeThumbColor: C.pink,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        value: value,
        onChanged: onChanged,
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Pilih ${v.name}?',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 4),
          Text(
            '${formatRupiah(pkg.price)} - Paket ${pkg.name}'
            '${p == null ? '' : ' - ${formatTanggal(p.weddingDate)}'}',
            style: const TextStyle(
              color: C.pink,
              fontWeight: FontWeight.bold,
              fontSize: 12.5,
            ),
          ),
          if (app.choices[v.category] != null && !app.isChosen(v))
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Banner2(
                text:
                    'Pilihan vendor lain pada kategori ini akan diganti, termasuk pembayarannya.',
              ),
            ),
          const SizedBox(height: 8),
          toggle(
            'Masukkan ke Anggaran',
            'Kategori ${bc.label}$allocText',
            _toBudget,
            (x) => setState(() => _toBudget = x),
          ),
          toggle(
            'Catat DP 30%',
            '${formatRupiah(dpAmount)}, dibayar hari ini',
            _toBudget && _dp,
            _toBudget ? (x) => setState(() => _dp = x) : null,
          ),
          toggle(
            'Aktifkan pengingat pelunasan',
            'Notifikasi H-3 sebelum jatuh tempo',
            _toBudget && _reminder,
            _toBudget ? (x) => setState(() => _reminder = x) : null,
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Pilih vendor ini',
            loading: _busy,
            onPressed: _busy ? null : _confirm,
          ),
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(false),
            child: const Text('Batal', style: TextStyle(color: C.pink)),
          ),
        ],
      ),
    );
  }
}
