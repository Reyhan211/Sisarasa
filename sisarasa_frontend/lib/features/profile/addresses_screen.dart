import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import 'profile_state.dart';
import 'profile_widgets.dart';

class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return SubPage(
      title: 'Saved addresses',
      bottom: ElevatedButton.icon(
        onPressed: () => _addSheet(context, notifier),
        icon: const Icon(Icons.add),
        label: const Text('Add new address'),
      ),
      children: [
        if (s.addresses.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 80),
            child: Column(children: [
              Text('📍', style: TextStyle(fontSize: 48)),
              SizedBox(height: 12),
              Text('No saved addresses yet',
                  style: TextStyle(color: AppColors.textSecondary)),
            ]),
          ),
        for (final a in s.addresses)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
            decoration: BoxDecoration(
              color: a.id == s.defaultAddressId ? AppColors.primaryTint : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: a.id == s.defaultAddressId
                      ? AppColors.primary
                      : AppColors.border),
            ),
            child: Row(children: [
              IconBadge(
                a.label.toLowerCase() == 'home'
                    ? Icons.home_outlined
                    : Icons.location_on_outlined,
                color: const Color(0xFF2563EB),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Flexible(
                      child: Text(a.label,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                    if (a.id == s.defaultAddressId) ...[
                      const SizedBox(width: 8),
                      const Text('Default',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary)),
                    ],
                  ]),
                  const SizedBox(height: 2),
                  Text(a.detail,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textSecondary)),
                ]),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
                onSelected: (v) {
                  if (v == 'default') notifier.setDefaultAddress(a.id);
                  if (v == 'delete') notifier.removeAddress(a.id);
                },
                itemBuilder: (_) => [
                  if (a.id != s.defaultAddressId)
                    const PopupMenuItem(value: 'default', child: Text('Set as default')),
                  const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete', style: TextStyle(color: AppColors.error))),
                ],
              ),
            ]),
          ),
      ],
    );
  }

  void _addSheet(BuildContext context, SettingsNotifier notifier) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => _AddAddressSheet(notifier: notifier),
    );
  }
}

/// Sheet tambah alamat. Controller dimiliki dan di-dispose oleh State-nya sendiri.
class _AddAddressSheet extends StatefulWidget {
  final SettingsNotifier notifier;
  const _AddAddressSheet({required this.notifier});

  @override
  State<_AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends State<_AddAddressSheet> {
  final _label = TextEditingController();
  final _detail = TextEditingController();

  @override
  void dispose() {
    _label.dispose();
    _detail.dispose();
    super.dispose();
  }

  void _save() {
    if (_label.text.trim().isEmpty || _detail.text.trim().isEmpty) return;
    widget.notifier.addAddress(_label.text.trim(), _detail.text.trim());
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: Text('New address',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _label,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
              hintText: 'Label (e.g. Home, Office)',
              prefixIcon: Icon(Icons.label_outline)),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _detail,
          decoration: const InputDecoration(
              hintText: 'Full address', prefixIcon: Icon(Icons.place_outlined)),
        ),
        const SizedBox(height: 20),
        ElevatedButton(onPressed: _save, child: const Text('Save address')),
      ]),
    );
  }
}
