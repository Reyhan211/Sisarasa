import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';
import 'orders_screen.dart';

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(ordersProvider).firstWhere((o) => o.id == orderId);
    final isActive = order.status == OrderStatus.paid;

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
              Icon(
                order.status == OrderStatus.completed
                    ? Icons.check_circle
                    : Icons.timer_off,
                size: 120,
                color: order.status == OrderStatus.completed
                    ? AppColors.success
                    : AppColors.error,
              ),
            const SizedBox(height: 8),
            Text(order.code,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
            if (isActive) ...[
              const SizedBox(height: 4),
              const Text('Show this QR code to the store cashier',
                  style: TextStyle(color: AppColors.textSecondary)),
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
            const Divider(height: 24),
            _row('Package', '${order.package.name} ×${order.qty}'),
            _row('Pickup time', 'Today, ${order.package.pickupLabel}'),
            _row('Payment', order.method),
            _row('Total', rupiah(order.total)),
          ]),
        ),
        if (isActive) ...[
          const SizedBox(height: 24),
          // Demo button: in the real app the store changes the status after scanning the QR.
          OutlinedButton.icon(
            onPressed: () => ref
                .read(ordersProvider.notifier)
                .setStatus(order.id, OrderStatus.completed),
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Simulate: store scans QR'),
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
