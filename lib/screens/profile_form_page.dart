import 'package:flutter/material.dart';

import '../logic/planner.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// H03 - Profil Pernikahan (US03). Dipakai untuk isian awal dan untuk mengubah data.
class ProfileFormPage extends StatefulWidget {
  const ProfileFormPage({super.key, this.firstTime = true});
  final bool firstTime;

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  late DateTime _date;
  late String _concept;
  late int _guests;
  late String _wo;
  late String _region;
  final _guestCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  bool _inited = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inited) return;
    _inited = true;
    final p = AppScope.of(context).profile;
    _date = p?.weddingDate ?? DateTime.now().add(const Duration(days: 180));
    _concept = p?.concept ?? 'Standar';
    _guests = p?.guests ?? 250;
    _wo = p?.wo ?? 'Mandiri';
    _region = p?.region ?? 'Jawa Timur';
    _guestCtrl.text = '$_guests';
    _budgetCtrl.text = '${p?.budget ?? 100000000}';
  }

  @override
  void dispose() {
    _guestCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(now) ? now : _date,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _setGuests(int v) {
    final value = v.clamp(1, 5000).toInt();
    setState(() => _guests = value);
  }

  Future<void> _save() async {
    final budget = int.tryParse(_budgetCtrl.text.replaceAll('.', '')) ?? 0;
    if (_guests <= 0 || budget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jumlah tamu dan anggaran harus lebih dari 0.'),
        ),
      );
      return;
    }
    final app = AppScope.of(context);
    final nav = Navigator.of(context);
    await app.saveProfile(
      Profile(
        weddingDate: _date,
        concept: _concept,
        guests: _guests,
        budget: budget,
        wo: _wo,
        region: _region,
      ),
    );
    if (!widget.firstTime) nav.pop();
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 6),
    child: Text(
      t,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 12.5,
        color: C.ink,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final budget = int.tryParse(_budgetCtrl.text.replaceAll('.', '')) ?? 0;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.firstTime,
        title: const Text('Profil Pernikahan'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const Text(
            'Data awal untuk proyeksi dan garis waktu',
            style: TextStyle(color: C.muted, fontSize: 12.5),
          ),
          _label('Tanggal rencana pernikahan'),
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: const InputDecoration(
                suffixIcon: Icon(Icons.calendar_today_outlined, color: C.pink),
              ),
              child: Text(formatTanggal(_date)),
            ),
          ),
          _label('Konsep acara'),
          Wrap(
            spacing: 8,
            children: ['Intimate', 'Standar', 'Besar']
                .map(
                  (c) => ChoiceChip(
                    label: Text(c),
                    selected: _concept == c,
                    selectedColor: C.pink,
                    labelStyle: TextStyle(
                      color: _concept == c ? Colors.white : C.ink,
                    ),
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _concept = c),
                  ),
                )
                .toList(),
          ),
          _label('Perkiraan jumlah tamu'),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: _guests.clamp(50, 1000).toDouble(),
                  min: 50,
                  max: 1000,
                  divisions: 95,
                  activeColor: C.pink,
                  onChanged: (v) {
                    _setGuests(v.round());
                    _guestCtrl.text = '$_guests';
                  },
                ),
              ),
              SizedBox(
                width: 84,
                child: TextField(
                  controller: _guestCtrl,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(
                    suffixText: 'orang',
                    isDense: true,
                  ),
                  onChanged: (t) => _setGuests(int.tryParse(t) ?? 0),
                ),
              ),
            ],
          ),
          const Text(
            'Geser penggeser atau ketik angka pada kolom.',
            style: TextStyle(color: C.muted, fontSize: 11.5),
          ),
          _label('Anggaran awal'),
          TextField(
            controller: _budgetCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              prefixText: 'Rp ',
              helperText: budget > 0 ? formatRupiah(budget) : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          _label('Peran Wedding Organizer'),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Mandiri', label: Text('Mandiri')),
              ButtonSegment(value: 'Hari-H saja', label: Text('Hari-H saja')),
              ButtonSegment(value: 'Penuh', label: Text('Penuh')),
            ],
            selected: {_wo},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _wo = s.first),
          ),
          _label('Adat atau daerah'),
          AppCard(
            child: Row(
              children: [
                Expanded(child: Text(_region)),
                TextButton(
                  onPressed: () => showSoon(context, 'Pilih adat atau daerah'),
                  child: const Text(
                    'Ubah',
                    style: TextStyle(
                      color: C.pink,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Row(
            children: [
              Icon(Icons.lock_outline, size: 14, color: C.muted),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Semua isian bisa diubah kapan saja.',
                  style: TextStyle(color: C.muted, fontSize: 11.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: widget.firstTime ? 'Simpan dan mulai' : 'Simpan',
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
