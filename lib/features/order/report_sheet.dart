import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../notifications/notification_state.dart';
import '../profile/profile_widgets.dart';

/// Bottom sheet "Report a problem" untuk sebuah pesanan.
Future<void> showReportSheet(BuildContext context, Order order) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (_) => _ReportSheet(order: order),
  );
}

class _ReportSheet extends ConsumerStatefulWidget {
  final Order order;
  const _ReportSheet({required this.order});

  @override
  ConsumerState<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<_ReportSheet> {
  static const _reasons = [
    'The store was closed',
    'Items were missing or wrong',
    'Food quality problem',
    'Pickup took too long',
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
    // TODO: kirim laporan (order id, alasan, pesan) ke API.
    ref.read(notificationsProvider.notifier).add(
          channel: 'orders',
          title: 'Report received',
          body:
              'We received your report for ${widget.order.code} ($reason). We will get back to you within 24 hours.',
          orderId: widget.order.id,
        );
    showSnack(context, 'Report sent. Thank you!');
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
            const Text('Report a problem',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${widget.order.code} · ${widget.order.store.name}',
                style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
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
              decoration: const InputDecoration(
                hintText: 'Add details (optional)',
              ),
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
