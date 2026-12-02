import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../providers.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  final String storeId;
  final String packageId;
  final int qty;
  const CheckoutScreen({
    super.key,
    required this.storeId,
    required this.packageId,
    required this.qty,
  });

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  static const methods = ['GoPay', 'OVO', 'DANA', 'QRIS'];
  String method = 'GoPay';
  bool loading = false;

  Future<void> _pay() async {
    final store =
        ref.read(storesProvider).firstWhere((s) => s.id == widget.storeId);
    final pkg = store.packages.firstWhere((p) => p.id == widget.packageId);
    setState(() => loading = true);

    // TODO: ganti dengan Midtrans Snap (sandbox) + panggilan API order
    await Future.delayed(const Duration(milliseconds: 1200));

    final order =
        ref.read(ordersProvider.notifier).create(store, pkg, widget.qty, method);
    ref.read(storesProvider.notifier).reduceStock(pkg.id, widget.qty);
    if (!mounted) return;
    context.go('/order/${order.id}');
  }

  @override
  Widget build(BuildContext context) {
    final store =
        ref.watch(storesProvider).firstWhere((s) => s.id == widget.storeId);
    final pkg = store.packages.firstWhere((p) => p.id == widget.packageId);
    final total = pkg.promoPrice * widget.qty;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(store.name,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 8),
            Text('${pkg.name}  ×${widget.qty}'),
            const SizedBox(height: 4),
            Text('Ambil hari ini, ${pkg.pickupLabel}',
                style: const TextStyle(color: AppColors.textSecondary)),
            const Divider(height: 28),
            Row(children: [
              const Text('Total', style: TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              Text(rupiah(total),
                  style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: AppColors.primary)),
            ]),
          ]),
        ),
        const SizedBox(height: 24),
        const Text('Metode pembayaran',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        for (final m in methods)
          GestureDetector(
            onTap: () => setState(() => method = m),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: method == m ? AppColors.primaryTint : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: method == m ? AppColors.primary : AppColors.border),
              ),
              child: Row(children: [
                const Icon(Icons.account_balance_wallet_outlined),
                const SizedBox(width: 12),
                Text(m, style: const TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                if (method == m)
                  const Icon(Icons.check_circle, color: AppColors.primary),
              ]),
            ),
          ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ElevatedButton(
            onPressed: loading ? null : _pay,
            child: loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: Colors.white))
                : Text('Bayar ${rupiah(total)}'),
          ),
        ),
      ),
    );
  }
}
