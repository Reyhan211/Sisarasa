import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../order/orders_screen.dart' show StatusChip;
import '../profile/profile_widgets.dart';
import 'vendor_state.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String _fmt(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}, ${d.day} ${_months[d.month - 1]}';

/// Detail satu pesanan untuk penjual: pelanggan, rincian uang, status pembayaran, dan aksi.
class VendorOrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const VendorOrderDetailScreen({super.key, required this.orderId});

  Future<void> _reject(BuildContext context, WidgetRef ref, Order o) async {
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
    if (ok != true || !context.mounted) return;
    ref.read(ordersProvider.notifier).rejectByStore(o.id);
    showSnack(context, 'Order rejected and refunded');
  }

  Widget _row(String k, String v, {bool bold = false, Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Text(k, style: const TextStyle(color: AppColors.textSecondary)),
          const Spacer(),
          Flexible(
            child: Text(v,
                textAlign: TextAlign.right,
                style: TextStyle(
                    fontWeight: bold ? FontWeight.w800 : FontWeight.w600, color: color)),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches =
        ref.watch(vendorOrdersProvider).where((o) => o.id == orderId).toList();
    if (matches.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order')),
        body: const Center(child: Text('Order not found')),
      );
    }
    final o = matches.first;
    final fee = (o.total * platformFeeRate).round();
    final net = o.total - fee;

    final (payoutNote, payoutColor) = switch (o.status) {
      OrderStatus.paid => (
          'Payment is held until the customer picks up the order.',
          AppColors.accent
        ),
      OrderStatus.completed => (
          'Picked up. This sale is counted in your earnings.',
          AppColors.success
        ),
      OrderStatus.expired => (
          'The customer did not show up. You are still paid for this order.',
          AppColors.primary
        ),
      OrderStatus.cancelled => (
          'Cancelled and refunded. It is not counted in your earnings.',
          AppColors.textSecondary
        ),
    };

    return Scaffold(
      appBar: AppBar(title: Text(o.code)),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(o.customerName ?? 'You (this account)',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              StatusChip(status: o.status),
            ]),
            const SizedBox(height: 12),
            _row('Package', '${o.package.name} ×${o.qty}'),
            _row('Pickup window', o.package.pickupLabel),
            _row('Payment', o.method),
            _row('Placed', _fmt(o.createdAt)),
            if (o.status == OrderStatus.paid)
              _row('Pick up before', _fmt(o.pickupDeadline)),
          ]),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Payment breakdown',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 6),
            _row('Order total', rupiah(o.total)),
            _row('Platform fee (${(platformFeeRate * 100).round()}%)', '-${rupiah(fee)}'),
            const Divider(height: 20),
            _row('You receive', rupiah(net), bold: true, color: AppColors.primary),
          ]),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: payoutColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(payoutNote,
              style: TextStyle(
                  fontSize: 13, height: 1.4, fontWeight: FontWeight.w600, color: payoutColor)),
        ),
        if (o.status == OrderStatus.paid) ...[
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              ref.read(ordersProvider.notifier).setStatus(o.id, OrderStatus.completed);
              showSnack(context, '${o.code} marked as picked up');
            },
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Mark as picked up'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _reject(context, ref, o),
            icon: const Icon(Icons.close_rounded),
            label: const Text('Reject order'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              minimumSize: const Size.fromHeight(50),
              side: BorderSide(color: AppColors.error.withValues(alpha: 0.4)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 20),
          const Text('DEMO CONTROLS',
              style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          // Di aplikasi sungguhan, sistem otomatis menandai pesanan "tidak diambil" setelah jam pickup lewat.
          OutlinedButton.icon(
            onPressed: () => ref
                .read(ordersProvider.notifier)
                .setStatus(o.id, OrderStatus.expired),
            icon: const Icon(Icons.timer_off_outlined),
            label: const Text('Simulate: pickup time passed (no-show)'),
          ),
        ],
      ]),
    );
  }
}
