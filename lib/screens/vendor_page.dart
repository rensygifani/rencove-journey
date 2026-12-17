import 'package:flutter/material.dart';

import '../logic/budget.dart';
import '../logic/planner.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'compare_page.dart';
import 'vendor_detail_page.dart';

const List<Color> _kThumbColors = [
  Color(0xFFE8B7C4),
  Color(0xFFE9C98F),
  Color(0xFFA9CDBB),
];

/// Warna pengganti foto vendor (data contoh).
Color vendorColor(Vendor v) =>
    _kThumbColors[kVendors.indexWhere((x) => x.id == v.id) % 3];

/// H07 - Direktori Vendor (US06): pencarian, filter, dan pilih untuk dibandingkan.
class VendorPage extends StatefulWidget {
  const VendorPage({super.key});

  @override
  State<VendorPage> createState() => _VendorPageState();
}

class _VendorPageState extends State<VendorPage> {
  final _search = TextEditingController();
  String _category = 'venue';
  String _city = 'Semua kota';
  PriceFilter _price = PriceFilter.semua;
  bool _rating4 = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<T?> _pick<T>(
    String title,
    List<T> options,
    String Function(T) labelOf,
    T current,
  ) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            for (final o in options)
              ListTile(
                title: Text(labelOf(o)),
                trailing: o == current
                    ? const Icon(Icons.check, color: C.pink)
                    : null,
                onTap: () => Navigator.of(ctx).pop(o),
              ),
          ],
        ),
      ),
    );
  }

  void _resetFilters() {
    _search.clear();
    setState(() {
      _city = 'Semua kota';
      _price = PriceFilter.semua;
      _rating4 = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final vendors = filterVendors(
      category: _category,
      query: _search.text,
      city: _city,
      price: _price,
      ratingMin4: _rating4,
    );
    final catLabel = vendorCategory(_category).label;
    final selected = app.compareIds.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Vendor')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari venue, katering, MUA...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final c in kVendorCategories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c.label),
                      selected: _category == c.id,
                      showCheckmark: false,
                      selectedColor: C.pink,
                      labelStyle: TextStyle(
                        color: _category == c.id ? Colors.white : C.ink,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) {
                        app.clearCompare();
                        setState(() => _category = c.id);
                      },
                    ),
                  ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    avatar: const Icon(Icons.place_outlined, size: 16),
                    label: Text(_city),
                    onPressed: () async {
                      final v = await _pick<String>(
                        'Kota',
                        kCities,
                        (c) => c,
                        _city,
                      );
                      if (v != null) setState(() => _city = v);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(
                      _price == PriceFilter.semua
                          ? 'Harga'
                          : priceFilterLabel(_price),
                    ),
                    onPressed: () async {
                      final v = await _pick<PriceFilter>(
                        'Harga mulai dari',
                        PriceFilter.values,
                        priceFilterLabel,
                        _price,
                      );
                      if (v != null) setState(() => _price = v);
                    },
                  ),
                ),
                FilterChip(
                  label: const Text('Rating 4+'),
                  selected: _rating4,
                  onSelected: (v) => setState(() => _rating4 = v),
                ),
              ],
            ),
          ),
          Expanded(
            child: vendors.isEmpty
                ? EmptyState(
                    icon: Icons.search_off,
                    title: 'Vendor tidak ditemukan',
                    message:
                        'Tidak ada ${catLabel.toLowerCase()} yang cocok dengan pencarian dan filter saat ini.',
                    actionLabel: 'Reset filter',
                    onAction: _resetFilters,
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    children: [
                      for (final v in vendors) _VendorCard(vendor: v),
                    ],
                  ),
          ),
          if (selected > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: PrimaryButton(
                label: 'Bandingkan ($selected vendor)',
                onPressed: () {
                  if (selected < 2) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Pilih minimal 2 vendor untuk dibandingkan.'),
                      ),
                    );
                    return;
                  }
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ComparePage()),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _VendorCard extends StatelessWidget {
  const _VendorCard({required this.vendor});
  final Vendor vendor;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final v = vendor;
    final cat = vendorCategory(v.category).label;
    final cap = v.capacity == null ? '' : ' - ${v.capacity} tamu';
    final inCompare = app.compareIds.contains(v.id);
    return AppCard(
      padding: const EdgeInsets.all(10),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => VendorDetailPage(vendor: v)),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: vendorColor(v),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.storefront_outlined, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        v.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.5,
                        ),
                      ),
                    ),
                    if (app.isChosen(v)) ...[
                      const SizedBox(width: 6),
                      const Pill('Terpilih', bg: C.successTint, fg: C.successDark),
                    ],
                  ],
                ),
                Text(
                  '$cat - ${v.city}$cap',
                  style: const TextStyle(color: C.muted, fontSize: 11.5),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: C.warnBar),
                    Text(
                      ' ${v.rating.toString().replaceAll('.', ',')}   ',
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      'mulai ${shortRupiah(v.startPrice)}',
                      style: const TextStyle(
                        color: C.pink,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
                Text(
                  'Harga diperbarui ${v.priceUpdated}',
                  style: const TextStyle(color: C.muted, fontSize: 10.5),
                ),
              ],
            ),
          ),
          Checkbox(
            value: inCompare,
            activeColor: C.pink,
            onChanged: (_) {
              final ok = app.toggleCompare(v);
              if (!ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Maksimal 3 vendor dalam perbandingan.'),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
