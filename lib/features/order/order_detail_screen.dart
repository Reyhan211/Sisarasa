import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/store_actions.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../profile/profile_widgets.dart';
import '../store/review_sheet.dart';
import 'orders_screen.dart';
import 'report_sheet.dart';

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref, Order order) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cancel this order?'),
        content: Text(
            'You can only cancel within ${Order.cancelWindow.inMinutes} minutes of paying. '
            'Your payment of ${rupiah(order.total)} will be refunded to ${order.method}.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep order')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Cancel order'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final done = ref.read(ordersProvider.notifier).cancel(order.id);
    showSnack(
      context,
      done
          ? 'Order cancelled. Your refund is on its way.'
          : 'This order can no longer be cancelled.',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(ordersProvider).firstWhere((o) => o.id == orderId);
    final isActive = order.status == OrderStatus.paid;
    final (statusIcon, statusColor) = switch (order.status) {
      OrderStatus.completed => (Icons.check_circle, AppColors.success),
      OrderStatus.cancelled => (Icons.cancel_outlined, AppColors.textSecondary),
      _ => (Icons.timer_off, AppColors.error),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
        leading: IconButton(
            icon: const Icon(Icons.close), onPressed: () => context.go('/orders')),
      ),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: cardDecoration(),
          child: Column(children: [
            StatusChip(status: order.status),
            const SizedBox(height: 16),
            if (isActive)
              QrImageView(data: order.code, size: 220)
            else
              Icon(statusIcon, size: 120, color: statusColor),
            const SizedBox(height: 8),
            Text(order.code,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
            if (isActive) ...[
              const SizedBox(height: 4),
              const Text('Show this QR code to the store cashier',
                  style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 2),
              Text('Pick up before ${order.package.pickupEnd}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: AppColors.accent)),
            ],
            if (order.status == OrderStatus.expired) ...[
              const SizedBox(height: 4),
              const Text('The pickup time has passed.',
                  style: TextStyle(color: AppColors.textSecondary)),
            ],
            if (order.status == OrderStatus.cancelled) ...[
              const SizedBox(height: 4),
              Text('Refunded to ${order.method}',
                  style: const TextStyle(color: AppColors.textSecondary)),
            ],
          ]),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(order.store.name,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 4),
            Text(order.store.address,
                style: const TextStyle(color: AppColors.textSecondary)),
            if (isActive) ...[
              const SizedBox(height: 12),
              StoreActions(store: order.store),
            ],
            const Divider(height: 24),
            _row('Package', '${order.package.name} ×${order.qty}'),
            _row('Pickup time', 'Today, ${order.package.pickupLabel}'),
            _row('Payment', order.method),
            _row('Total', rupiah(order.total)),
          ]),
        ),
        if (order.status == OrderStatus.completed) ...[
          const SizedBox(height: 16),
          if (order.reviewed)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: cardDecoration(),
              child: const Row(children: [
                Icon(Icons.check_circle, color: AppColors.success),
                SizedBox(width: 12),
                Expanded(
                  child: Text('Thanks! You already reviewed this order.',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ]),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFED7AA)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('How was your order?',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 4),
                Text('Rate ${order.store.name} and help others rescue good food.',
                    style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => showReviewSheet(
                    context,
                    store: ref
                        .read(storesProvider)
                        .firstWhere((s) => s.id == order.store.id),
                    order: order,
                  ),
                  icon: const Icon(Icons.star_rounded),
                  label: const Text('Rate now'),
                ),
              ]),
            ),
        ],
        if (order.canCancel) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _confirmCancel(context, ref, order),
            icon: const Icon(Icons.close_rounded),
            label: const Text('Cancel order'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              minimumSize: const Size.fromHeight(50),
              side: BorderSide(color: AppColors.error.withValues(alpha: 0.4)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'Free cancellation is available for 10 minutes after payment.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
          ),
        ],
        if (order.status != OrderStatus.cancelled) ...[
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: () => showReportSheet(context, order),
              icon: const Icon(Icons.flag_outlined, size: 18),
              label: const Text('Report a problem'),
            ),
          ),
        ],
        if (isActive) ...[
          const SizedBox(height: 16),
          const Text('DEMO CONTROLS',
              style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          // Tombol demo: di aplikasi sungguhan toko yang mengubah status setelah scan QR,
          // dan sistem yang menandai pesanan expired setelah jam pengambilan lewat.
          OutlinedButton.icon(
            onPressed: () => ref
                .read(ordersProvider.notifier)
                .setStatus(order.id, OrderStatus.completed),
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Simulate: store scans QR'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => ref
                .read(ordersProvider.notifier)
                .setStatus(order.id, OrderStatus.expired),
            icon: const Icon(Icons.timer_off_outlined),
            label: const Text('Simulate: pickup time passed'),
          ),
        ],
      ]),
    );
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Text(k, style: const TextStyle(color: AppColors.textSecondary)),
          const Spacer(),
          Flexible(
              child: Text(v,
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
      );
}
