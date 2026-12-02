import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../notifications/notification_state.dart';
import '../profile/profile_widgets.dart';

/// Pelanggan bisa melaporkan toko yang mencurigakan (toko palsu, minta bayar di luar aplikasi, dll).
Future<void> showReportStoreSheet(BuildContext context, Store store) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (_) => _ReportStoreSheet(store: store),
  );
}

class _ReportStoreSheet extends ConsumerStatefulWidget {
  final Store store;
  const _ReportStoreSheet({required this.store});

  @override
  ConsumerState<_ReportStoreSheet> createState() => _ReportStoreSheetState();
}

class _ReportStoreSheetState extends ConsumerState<_ReportStoreSheet> {
  static const _reasons = [
    'This store seems fake or does not exist',
    'The store asked me to pay outside the app',
    'The food was not as described',
    'The food was unsafe or spoiled',
    'Something else',
  ];

  final _message = TextEditingController();
  String? _reason;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  void _submit() {
    final reason = _reason;
    if (reason == null) return;
    // TODO: kirim laporan toko (store id, alasan, pesan) ke API moderasi.
    ref.read(notificationsProvider.notifier).add(
          channel: 'orders',
          title: 'Store report received',
          body:
              'Thanks for reporting ${widget.store.name}. Our safety team will review it.',
        );
    showSnack(context, 'Report sent. Thank you for keeping SisaRasa safe!');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Report this store',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(widget.store.name,
                style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.shield_outlined, size: 18, color: AppColors.accent),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Stay safe: always pay inside the app. Never send money to a vendor directly.',
                    style: TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.textSecondary),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 8),
            for (final r in _reasons)
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _reason = r),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(children: [
                    Expanded(
                      child: Text(r,
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight:
                                  _reason == r ? FontWeight.w700 : FontWeight.w500)),
                    ),
                    Icon(
                      _reason == r
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: _reason == r ? AppColors.primary : AppColors.textSecondary,
                    ),
                  ]),
                ),
              ),
            const SizedBox(height: 8),
            TextField(
              controller: _message,
              maxLines: 3,
              maxLength: 300,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Add details (optional)'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _reason == null ? null : _submit,
              child: const Text('Send report'),
            ),
          ],
        ),
      ),
    );
  }
}
