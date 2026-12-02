import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../order/orders_screen.dart' show StatusChip;
import '../profile/profile_widgets.dart';
import 'vendor_state.dart';

class VendorOrdersTab extends ConsumerStatefulWidget {
  const VendorOrdersTab({super.key});

  @override
  ConsumerState<VendorOrdersTab> createState() => _VendorOrdersTabState();
}

class _VendorOrdersTabState extends ConsumerState<VendorOrdersTab> {
  final _code = TextEditingController();
  bool _history = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _verify() {
    final text = _code.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Enter the pickup code');
      return;
    }
    final order =
        ref.read(ordersProvider.notifier).completeByCode(vendorStoreId, text);
    if (order == null) {
      setState(() => _error = 'No active order with this code');
      return;
    }
    FocusScope.of(context).unfocus();
    _code.clear();
    setState(() => _error = null);
    showSnack(context, '${order.code} completed. Enjoy!');
  }

  Future<void> _reject(Order o) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Reject this order?'),
        content: Text(
            '${o.customerName ?? 'The customer'} will be refunded and the stock is returned to your package.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    ref.read(ordersProvider.notifier).rejectByStore(o.id);
    showSnack(context, 'Order rejected and refunded');
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(vendorOrdersProvider);
    final active = orders.where((o) => o.status == OrderStatus.paid).toList();
    final history = orders.where((o) => o.status != OrderStatus.paid).toList();
    final shown = _history ? history : active;

    return ListView(padding: const EdgeInsets.all(20), children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: cardDecoration(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Verify pickup code',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 4),
          const Text('Ask the customer for the code under their QR (e.g. SR-1001).',
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: TextField(
                controller: _code,
                textCapitalization: TextCapitalization.characters,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                onSubmitted: (_) => _verify(),
                decoration: InputDecoration(
                  hintText: 'SR-1001',
                  errorText: _error,
                  prefixIcon: const Icon(Icons.qr_code_2),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _verify,
                style: ElevatedButton.styleFrom(minimumSize: const Size(88, 52)),
                child: const Text('Verify'),
              ),
            ),
          ]),
        ]),
      ),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        onPressed: () => context.push('/vendor/scan'),
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Scan customer QR'),
      ),
      const SizedBox(height: 16),
      Wrap(spacing: 8, children: [
        ChoiceChip(
          label: Text('To pick up (${active.length})'),
          selected: !_history,
          showCheckmark: false,
          onSelected: (_) => setState(() => _history = false),
          selectedColor: AppColors.primaryTint,
        ),
        ChoiceChip(
          label: Text('History (${history.length})'),
          selected: _history,
          showCheckmark: false,
          onSelected: (_) => setState(() => _history = true),
          selectedColor: AppColors.primaryTint,
        ),
      ]),
      const SizedBox(height: 12),
      if (shown.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Center(
            child: Text(_history ? 'No order history yet' : 'No orders to pick up',
                style: const TextStyle(color: AppColors.textSecondary)),
          ),
        ),
      for (final o in shown)
        GestureDetector(
          onTap: () => context.push('/vendor/order/${o.id}'),
          child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(o.customerName ?? 'You (this account)',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              ),
              StatusChip(status: o.status),
            ]),
            const SizedBox(height: 6),
            Text('${o.package.name} ×${o.qty}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text('${o.code} · ${rupiah(o.total)} · ${o.method}',
                style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
            Text('Pickup ${o.package.pickupLabel}',
                style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
            if (o.status == OrderStatus.paid) ...[
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      ref
                          .read(ordersProvider.notifier)
                          .setStatus(o.id, OrderStatus.completed);
                      showSnack(context, '${o.code} marked as picked up');
                    },
                    style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
                    child: const Text('Mark as picked up'),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => _reject(o),
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  child: const Text('Reject'),
                ),
              ]),
            ],
          ]),
        ),
        ),
    ]);
  }
}
