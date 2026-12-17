import 'package:flutter/material.dart';

import '../logic/budget.dart';
import '../logic/planner.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// H11 - Pembayaran dan Pengingat (US09). Saat semua lunas menampilkan H16 (US14).
class PaymentsPage extends StatelessWidget {
  const PaymentsPage({super.key});

  Future<void> _add(BuildContext context) async {
    final app = AppScope.of(context);
    final p = app.profile;
    if (p == null) return;
    final result = await showModalBottomSheet<Payment>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => _AddPaymentSheet(wedding: p.weddingDate),
    );
    if (result != null) await app.addPayment(result);
  }

  Future<void> _detail(BuildContext context, Payment pay) async {
    final app = AppScope.of(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      builder: (ctx) => _PaymentSheet(payment: pay, app: app),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.profile;
    final upcoming = upcomingPayments(app.payments);
    final done = paidPayments(app.payments);
    final next = app.next;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: C.pink),
            onPressed: p == null ? null : () => _add(context),
          ),
        ],
      ),
      body: app.payments.isEmpty
          ? EmptyState(
              icon: Icons.payments_outlined,
              title: 'Belum ada pembayaran',
              message:
                  'Pilih vendor dan catat DP, atau tambahkan pembayaran manual untuk mulai memantau tagihan.',
              actionLabel: '+ Tambah pembayaran',
              onAction: p == null ? null : () => _add(context),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                if (app.everythingPaid)
                  const Banner2(
                    text:
                        'Semua pembayaran lunas. Tidak ada tagihan yang menunggu.',
                    icon: Icons.check_circle_outline,
                    bg: C.successTint,
                    fg: C.successDark,
                  )
                else if (next != null && p != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: C.plum,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Tagihan berikutnya',
                                style: TextStyle(
                                  color: Color(0xFFF6D9E1),
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                formatRupiah(next.amount),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${next.title} - ${offsetHariH(next.due, p.weddingDate)}',
                          style: const TextStyle(
                            color: Color(0xFFF6D9E1),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                if (upcoming.isNotEmpty) ...[
                  const Text(
                    'Akan datang',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  for (final pay in upcoming)
                    _PaymentTile(
                      payment: pay,
                      wedding: p?.weddingDate,
                      onTap: () => _detail(context, pay),
                    ),
                ],
                if (done.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  const Text(
                    'Selesai',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  for (final pay in done)
                    _PaymentTile(
                      payment: pay,
                      wedding: p?.weddingDate,
                      onTap: () => _detail(context, pay),
                    ),
                ],
                const SizedBox(height: 6),
                PrimaryButton(
                  label: '+ Tambah pembayaran',
                  onPressed: p == null ? null : () => _add(context),
                ),
              ],
            ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({
    required this.payment,
    required this.wedding,
    required this.onTap,
  });
  final Payment payment;
  final DateTime? wedding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pay = payment;
    final offset = wedding == null ? '' : ' (${offsetHariH(pay.due, wedding!)})';
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: pay.paid ? C.successTint : C.blush,
              shape: BoxShape.circle,
            ),
            child: Icon(
              pay.paid ? Icons.check : Icons.account_balance_wallet_outlined,
              color: pay.paid ? C.successDark : C.pink,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pay.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  pay.paid
                      ? 'Dibayar ${formatTanggal(pay.paidOn!)}'
                      : '${formatTanggal(pay.due)}$offset',
                  style: const TextStyle(color: C.muted, fontSize: 11.5),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatRupiah(pay.amount),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              if (pay.paid)
                const Pill('Lunas', bg: C.successTint, fg: C.successDark)
              else if (pay.reminder)
                const Pill('Pengingat aktif')
              else
                const Pill('Tanpa pengingat', bg: C.line, fg: C.muted),
            ],
          ),
        ],
      ),
    );
  }
}

/// Rincian satu pembayaran: tandai lunas, pengingat, dan hapus (pembayaran manual).
class _PaymentSheet extends StatefulWidget {
  const _PaymentSheet({required this.payment, required this.app});
  final Payment payment;
  final AppState app;

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  late bool _reminder = widget.payment.reminder;

  @override
  Widget build(BuildContext context) {
    final pay = widget.payment;
    final app = widget.app;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              pay.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 4),
            Text(
              '${formatRupiah(pay.amount)} - ${budgetCategory(pay.category).label}',
              style: const TextStyle(color: C.pink, fontWeight: FontWeight.bold),
            ),
            Text(
              pay.paid
                  ? 'Dibayar ${formatTanggal(pay.paidOn!)}'
                  : 'Jatuh tempo ${formatTanggal(pay.due)}',
              style: const TextStyle(color: C.muted, fontSize: 12.5),
            ),
            if (!pay.paid)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: C.pink,
                title: const Text('Pengingat H-3'),
                subtitle: const Text(
                  'Muncul di Notifikasi 3 hari sebelum jatuh tempo',
                  style: TextStyle(fontSize: 12),
                ),
                value: _reminder,
                onChanged: (v) {
                  setState(() => _reminder = v);
                  app.setReminder(pay.id, v);
                },
              ),
            const SizedBox(height: 8),
            if (!pay.paid)
              PrimaryButton(
                label: 'Tandai lunas',
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  await app.markPaid(pay.id);
                  navigator.pop();
                },
              ),
            if (pay.source == null)
              TextButton(
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  await app.removePayment(pay.id);
                  navigator.pop();
                },
                child: const Text(
                  'Hapus pembayaran',
                  style: TextStyle(color: C.pink),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Form pembayaran manual.
class _AddPaymentSheet extends StatefulWidget {
  const _AddPaymentSheet({required this.wedding});
  final DateTime wedding;

  @override
  State<_AddPaymentSheet> createState() => _AddPaymentSheetState();
}

class _AddPaymentSheetState extends State<_AddPaymentSheet> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  String _category = 'katering';
  late DateTime _due = DateTime.now().add(const Duration(days: 7));

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _due = d);
  }

  void _save() {
    final amount = int.tryParse(_amount.text.replaceAll('.', '')) ?? 0;
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama pembayaran wajib diisi.')),
      );
      return;
    }
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah harus lebih dari 0.')),
      );
      return;
    }
    Navigator.of(context).pop(
      Payment(
        id: 'm-${DateTime.now().millisecondsSinceEpoch}',
        title: _name.text.trim(),
        category: _category,
        amount: amount,
        due: _due,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          const Text(
            'Tambah pembayaran',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Nama pembayaran',
              hintText: 'mis. DP Katering',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Jumlah',
              prefixText: 'Rp ',
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final c in kBudgetCategories)
                ChoiceChip(
                  label: Text(c.label),
                  selected: _category == c.id,
                  showCheckmark: false,
                  selectedColor: C.blush,
                  onSelected: (_) => setState(() => _category = c.id),
                ),
            ],
          ),
          const SizedBox(height: 6),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined, color: C.pink),
            title: const Text('Jatuh tempo'),
            subtitle: Text(
              '${formatTanggal(_due)} (${offsetHariH(_due, widget.wedding)})',
            ),
            onTap: _pickDate,
          ),
          const SizedBox(height: 6),
          PrimaryButton(label: 'Simpan pembayaran', onPressed: _save),
        ],
      ),
    );
  }
}
