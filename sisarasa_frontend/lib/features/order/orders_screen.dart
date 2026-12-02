import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/store_photo.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(myOrdersProvider);
    final active = orders.where((o) => o.status == OrderStatus.paid).toList();
    final history = orders.where((o) => o.status != OrderStatus.paid).toList();

    return DefaultTabController(
      length: 2,
      child: SafeArea(
        child: Column(children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Orders',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800))),
          ),
          const TabBar(
            labelColor: AppColors.primary,
            indicatorColor: AppColors.primary,
            tabs: [Tab(text: 'Active'), Tab(text: 'History')],
          ),
          Expanded(
            child: TabBarView(children: [
              _OrderList(orders: active, empty: 'No active orders'),
              _OrderList(orders: history, empty: 'No order history yet'),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  final List<Order> orders;
  final String empty;
  const _OrderList({required this.orders, required this.empty});

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(
          child: Text(empty, style: const TextStyle(color: AppColors.textSecondary)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: orders.length,
      itemBuilder: (_, i) {
        final o = orders[i];
        return GestureDetector(
          onTap: () => context.push('/order/${o.id}'),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: cardDecoration(),
            child: Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                    color: Color(o.store.color),
                    borderRadius: BorderRadius.circular(12)),
                child: StorePhoto(
                  store: o.store,
                  emojiSize: 26,
                  radius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(o.store.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text('${o.package.name} ×${o.qty}',
                      style: const TextStyle(color: AppColors.textSecondary)),
                  Text(rupiah(o.total),
                      style: const TextStyle(
                          color: AppColors.primary, fontWeight: FontWeight.w700)),
                ]),
              ),
              StatusChip(status: o.status),
            ]),
          ),
        );
      },
    );
  }
}

class StatusChip extends StatelessWidget {
  final OrderStatus status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      OrderStatus.paid => ('Ready for pickup', AppColors.accent),
      OrderStatus.completed => ('Completed', AppColors.success),
      OrderStatus.expired => ('Expired', AppColors.error),
      OrderStatus.cancelled => ('Cancelled', AppColors.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}
