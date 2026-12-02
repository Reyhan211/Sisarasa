import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../providers.dart';
import '../profile/profile_widgets.dart';
import 'vendor_state.dart';

const _dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

/// Jam buka mingguan toko. Hari yang dimatikan berarti tutup.
class VendorHoursScreen extends ConsumerStatefulWidget {
  const VendorHoursScreen({super.key});

  @override
  ConsumerState<VendorHoursScreen> createState() => _VendorHoursScreenState();
}

class _VendorHoursScreenState extends ConsumerState<VendorHoursScreen> {
  // index 0 = Senin ... 6 = Minggu; null = tutup
  late final List<(String, String)?> _days;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(vendorStoreProvider)?.hours ?? const <int, String>{};
    _days = List.generate(7, (i) {
      final h = saved[i + 1];
      if (h != null && h.contains('–')) {
        final parts = h.split('–');
        return (parts[0], parts[1]);
      }
      // Default pertama kali: buka setiap hari 09:00–21:00.
      return saved.isEmpty ? ('09:00', '21:00') : null;
    });
  }

  int _minutes(String hhmm) {
    final p = hhmm.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pick(int i, bool isOpen) async {
    final day = _days[i]!;
    final current = _minutes(isOpen ? day.$1 : day.$2);
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (t == null) return;
    setState(() => _days[i] = isOpen ? (_fmt(t), day.$2) : (day.$1, _fmt(t)));
  }

  void _save() {
    for (var i = 0; i < 7; i++) {
      final d = _days[i];
      if (d != null && _minutes(d.$2) <= _minutes(d.$1)) {
        showSnack(context, '${_dayNames[i]}: closing time must be after opening time.');
        return;
      }
    }
    ref.read(storesProvider.notifier).setHours(vendorStoreId, {
      for (var i = 0; i < 7; i++)
        if (_days[i] != null) i + 1: '${_days[i]!.$1}–${_days[i]!.$2}',
    });
    context.pop();
    showSnack(context, 'Opening hours saved');
  }

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: 'Opening hours',
      bottom: ElevatedButton(onPressed: _save, child: const Text('Save hours')),
      children: [
        for (var i = 0; i < 7; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
            decoration: cardDecoration(),
            child: Row(children: [
              Expanded(
                child: Text(_dayNames[i],
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              if (_days[i] == null)
                const Text('Closed', style: TextStyle(color: AppColors.textSecondary))
              else ...[
                TextButton(
                  onPressed: () => _pick(i, true),
                  child: Text(_days[i]!.$1),
                ),
                const Text('–'),
                TextButton(
                  onPressed: () => _pick(i, false),
                  child: Text(_days[i]!.$2),
                ),
              ],
              Switch(
                value: _days[i] != null,
                onChanged: (v) => setState(() => _days[i] = v ? ('09:00', '21:00') : null),
              ),
            ]),
          ),
        TextButton.icon(
          onPressed: () => setState(() {
            final first = _days.firstWhere((d) => d != null, orElse: () => null);
            if (first == null) return;
            for (var i = 0; i < 7; i++) {
              _days[i] = first;
            }
          }),
          icon: const Icon(Icons.copy_all, size: 18),
          label: const Text('Copy the first open day to all days'),
        ),
      ],
    );
  }
}
