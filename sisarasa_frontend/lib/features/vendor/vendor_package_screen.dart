import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../profile/profile_widgets.dart';
import 'photo_field.dart';
import 'vendor_state.dart';

/// Tambah / ubah paket makanan. Kalau [packageId] diisi, mode ubah.
class VendorPackageScreen extends ConsumerStatefulWidget {
  final String? packageId;
  const VendorPackageScreen({super.key, this.packageId});

  @override
  ConsumerState<VendorPackageScreen> createState() => _VendorPackageScreenState();
}

class _VendorPackageScreenState extends ConsumerState<VendorPackageScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _contents;
  late final TextEditingController _normal;
  late final TextEditingController _promo;
  late final TextEditingController _stock;
  late String _start;
  late String _end;
  FoodPackage? _existing;
  bool _timeError = false;
  bool _daily = false;
  String? _photo;

  bool get _editing => _existing != null;

  @override
  void initState() {
    super.initState();
    final store = ref.read(vendorStoreProvider);
    if (store != null && widget.packageId != null) {
      for (final p in store.packages) {
        if (p.id == widget.packageId) _existing = p;
      }
    }
    final e = _existing;
    _name = TextEditingController(text: e?.name ?? '');
    _contents = TextEditingController(text: e?.contents ?? '');
    _normal = TextEditingController(text: e == null ? '' : '${e.normalPrice}');
    _promo = TextEditingController(text: e == null ? '' : '${e.promoPrice}');
    _stock = TextEditingController(text: e == null ? '' : '${e.stock}');
    _daily = e?.daily ?? false;
    _photo = e?.photo;
    _start = e?.pickupStart ?? '19:00';
    _end = e?.pickupEnd ?? '21:00';
    _normal.addListener(() => setState(() {}));
    _promo.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _contents.dispose();
    _normal.dispose();
    _promo.dispose();
    _stock.dispose();
    super.dispose();
  }

  int _minutes(String hhmm) {
    final p = hhmm.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime(bool isStart) async {
    final current = _minutes(isStart ? _start : _end);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _start = _fmt(picked);
      } else {
        _end = _fmt(picked);
      }
      _timeError = _minutes(_end) <= _minutes(_start);
    });
  }

  void _save() {
    final valid = _form.currentState!.validate();
    final timeBad = _minutes(_end) <= _minutes(_start);
    setState(() => _timeError = timeBad);
    if (!valid || timeBad) return;

    final pkg = FoodPackage(
      id: _existing?.id ?? 'vp${DateTime.now().microsecondsSinceEpoch}',
      name: _name.text.trim(),
      contents: _contents.text.trim(),
      normalPrice: int.parse(_normal.text),
      promoPrice: int.parse(_promo.text),
      stock: int.parse(_stock.text),
      pickupStart: _start,
      pickupEnd: _end,
      daily: _daily,
      photo: _photo,
      enforceWindow: true, // paket penjual tidak bisa dipesan setelah jam pickup berakhir
    );
    final stores = ref.read(storesProvider.notifier);
    if (_editing) {
      stores.updatePackage(vendorStoreId, pkg);
    } else {
      stores.addPackage(vendorStoreId, pkg);
    }
    context.pop();
    showSnack(context, _editing ? 'Package updated' : 'Package added');
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete package?'),
        content: const Text('Customers will no longer be able to order it.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    ref.read(storesProvider.notifier).deletePackage(vendorStoreId, _existing!.id);
    context.pop();
    showSnack(context, 'Package deleted');
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      );

  Widget _money(String label, TextEditingController c, String? Function(String?) v) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label(label),
        TextFormField(
          controller: c,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(prefixText: 'Rp '),
          validator: v,
        ),
      ]);

  Widget _timeBox(String label, String value, bool isStart) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _label(label),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _pickTime(isStart),
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: _timeError ? AppColors.error : AppColors.border),
              ),
              child: Row(children: [
                const Icon(Icons.schedule, size: 18, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Text(value,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final normal = int.tryParse(_normal.text);
    final promo = int.tryParse(_promo.text);
    final showDiscount =
        normal != null && promo != null && normal > 0 && promo > 0 && promo < normal;

    return SubPage(
      title: _editing ? 'Edit package' : 'New package',
      bottom: Column(mainAxisSize: MainAxisSize.min, children: [
        ElevatedButton(
          onPressed: _save,
          child: Text(_editing ? 'Save changes' : 'Add package'),
        ),
        if (_editing)
          TextButton(
            onPressed: _delete,
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete package'),
          ),
      ]),
      children: [
        Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PhotoField(
              label: 'Package photo (optional)',
              hint: 'Add a photo of what customers can expect.',
              path: _photo,
              allowGallery: true,
              height: 130,
              onChanged: (p) => setState(() => _photo = p),
            ),
            const SizedBox(height: 16),
            _label('Package name'),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'e.g. Mixed Bread Pack'),
              validator: (v) =>
                  (v == null || v.trim().length < 3) ? 'Enter a package name' : null,
            ),
            const SizedBox(height: 16),
            _label("What's inside?"),
            TextFormField(
              controller: _contents,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                  hintText: 'e.g. 4 assorted breads (sweet & savory)'),
              validator: (v) => (v == null || v.trim().length < 5)
                  ? 'Describe what customers get'
                  : null,
            ),
            const SizedBox(height: 16),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: _money('Normal price', _normal,
                    (v) => (int.tryParse(v ?? '') ?? 0) <= 0 ? 'Required' : null),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _money('Sale price', _promo, (v) {
                  final p = int.tryParse(v ?? '') ?? 0;
                  final n = int.tryParse(_normal.text) ?? 0;
                  if (p <= 0) return 'Required';
                  if (n > 0 && p >= n) return 'Must be lower';
                  return null;
                }),
              ),
            ]),
            if (showDiscount)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Customers save ${rupiah(normal - promo)} (${((1 - promo / normal) * 100).round()}% off)',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF065F46)),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            _label('Quantity available'),
            TextFormField(
              controller: _stock,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(hintText: 'How many packages'),
              validator: (v) =>
                  (int.tryParse(v ?? '') == null) ? 'Enter a number' : null,
            ),
            const SizedBox(height: 16),
            Row(children: [
              _timeBox('Pickup from', _start, true),
              const SizedBox(width: 12),
              _timeBox('Pickup until', _end, false),
            ]),
            if (_timeError)
              const Padding(
                padding: EdgeInsets.only(top: 6, left: 4),
                child: Text('The end time must be after the start time',
                    style: TextStyle(fontSize: 12.5, color: AppColors.error)),
              ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Repeat every day',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text(
                  'Stock goes back to this quantity each new day, so you do not have to re-create the package.'),
              value: _daily,
              onChanged: (v) => setState(() => _daily = v),
            ),
          ]),
        ),
      ],
    );
  }
}
