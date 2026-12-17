import 'package:flutter/material.dart';

import '../logic/budget.dart';
import '../logic/planner.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'choose_vendor_sheet.dart';
import 'vendor_page.dart' show vendorColor;

/// H08 - Detail Vendor (US06): paket, harga, dan ketersediaan jadwal.
class VendorDetailPage extends StatefulWidget {
  const VendorDetailPage({super.key, required this.vendor});
  final Vendor vendor;

  @override
  State<VendorDetailPage> createState() => _VendorDetailPageState();
}

class _VendorDetailPageState extends State<VendorDetailPage> {
  int _pkg = 0;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final v = widget.vendor;
    final p = app.profile;
    final chosen = app.choices[v.category];
    final isChosen = chosen != null && chosen.vendorId == v.id;
    final date = p?.weddingDate;
    final available = date == null ? true : v.availableOn(date);
    final cat = vendorCategory(v.category).label;
    final cap = v.capacity == null ? '' : ' - kapasitas ${v.capacity} tamu';
    final inCompare = app.compareIds.contains(v.id);
    final pkg = v.packages[_pkg];

    return Scaffold(
      appBar: AppBar(title: Text(v.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: vendorColor(v),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Icon(Icons.storefront_outlined, color: Colors.white, size: 48),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  v.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              if (isChosen)
                const Pill('Terpilih', bg: C.successTint, fg: C.successDark),
            ],
          ),
          Text(
            '$cat - ${v.city}$cap',
            style: const TextStyle(color: C.muted, fontSize: 12.5),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.star, size: 16, color: C.warnBar),
              Text(
                ' ${v.rating.toString().replaceAll('.', ',')}   ',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Pill('Harga diperbarui ${v.priceUpdated}', bg: C.line, fg: C.muted),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Paket',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < v.packages.length; i++)
            AppCard(
              color: i == _pkg ? C.tint : Colors.white,
              borderColor: i == _pkg ? C.pink : C.border,
              onTap: () => setState(() => _pkg = i),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Paket ${v.packages[i].name}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          v.packages[i].detail,
                          style: const TextStyle(color: C.muted, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    shortRupiah(v.packages[i].price),
                    style: const TextStyle(
                      color: C.pink,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          const Text(
            'Ketersediaan jadwal',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 6),
          AppCard(
            color: available ? C.successTint : C.warnTint,
            borderColor: available ? C.success : C.warnBar,
            child: Row(
              children: [
                Icon(
                  Icons.event_outlined,
                  color: available ? C.successDark : C.warnText,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    date == null ? 'Tanggal hari-H belum diisi' : formatTanggal(date),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  available ? 'Tersedia' : 'Penuh',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: available ? C.successDark : C.warnText,
                  ),
                ),
              ],
            ),
          ),
          if (!available)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Banner2(
                text:
                    'Vendor ini penuh pada tanggal hari-H, jadi tidak bisa dipilih. Coba vendor lain.',
                icon: Icons.warning_amber_rounded,
              ),
            ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: isChosen ? 'Ganti paket ${pkg.name}' : 'Pilih paket ${pkg.name}',
            onPressed: !available || p == null
                ? null
                : () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final ok = await showChooseVendorSheet(context, v, _pkg);
                    if (ok) {
                      messenger.showSnackBar(
                        SnackBar(content: Text('${v.name} dipilih.')),
                      );
                    }
                  },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    final ok = app.toggleCompare(v);
                    if (!ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Maksimal 3 vendor dalam perbandingan.'),
                        ),
                      );
                    }
                  },
                  child: Text(
                    inCompare ? 'Hapus dari Bandingkan' : 'Tambah ke Bandingkan',
                    style: const TextStyle(color: C.pink),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => showSoon(context, 'Hubungi vendor'),
                  child: const Text(
                    'Hubungi vendor',
                    style: TextStyle(color: C.pink),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Harga, rating, dan kapasitas adalah data contoh.',
            textAlign: TextAlign.center,
            style: TextStyle(color: C.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
