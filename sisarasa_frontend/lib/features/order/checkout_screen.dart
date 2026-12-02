import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../cart/cart_item_tile.dart';
import '../auth/otp_screen.dart';
import '../profile/profile_state.dart';
import '../profile/profile_widgets.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  static const methods = ['GoPay', 'OVO', 'DANA', 'QRIS'];
  static const serviceFee = 1000;

  final _couponCtrl = TextEditingController();
  late String method = ref.read(settingsProvider).defaultPayment;
  String? appliedCode;
  String? couponError;
  bool loading = false;

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  // Kupon contoh: SISA10 = diskon 10%, HEMAT5K = potongan Rp5.000
  int _discount(int subtotal) {
    switch (appliedCode) {
      case 'SISA10':
        return (subtotal * 0.1).round();
      case 'HEMAT5K':
        return math.min(5000, subtotal);
      default:
        return 0;
    }
  }

  void _applyCoupon() {
    final code = _couponCtrl.text.trim().toUpperCase();
    setState(() {
      if (code == 'SISA10' || code == 'HEMAT5K') {
        appliedCode = code;
        couponError = null;
      } else {
        appliedCode = null;
        couponError = 'Invalid coupon code';
      }
    });
  }

  void _fixPhone(UserProfile profile) {
    if (profile.phone.isNotEmpty) {
      context.push('/verify-phone', extra: VerifyArgs.phone(phone: profile.phone));
    } else {
      context.push('/profile/edit');
    }
  }

  Future<void> _confirm(List<CartItem> items) async {
    if (!ref.read(profileProvider).canOrder) return;
    final now = DateTime.now();
    if (items.any((c) => c.store.isVendorStore)) {
      showSnack(context, 'You cannot order from your own store.');
      return;
    }
    if (items.any((c) => !c.package.orderable(now))) {
      showSnack(context,
          'Some items are no longer available (sold out or pickup time ended). Please update your cart.');
      return;
    }
    final orders = ref.read(ordersProvider.notifier);
    final stores = ref.read(storesProvider.notifier);
    final cart = ref.read(cartProvider.notifier);
    setState(() => loading = true);

    // TODO: replace with Midtrans Snap (sandbox) + order API call
    await Future.delayed(const Duration(milliseconds: 1200));

    // Satu pesanan (satu QR) per paket di keranjang.
    for (final c in items) {
      orders.create(c.store, c.package, c.qty, method);
      stores.reduceStock(c.package.id, c.qty);
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    context.go('/orders');
    cart.clear();
    messenger.showSnackBar(const SnackBar(
        content: Text('Payment successful! Show your QR code at the store.')));
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(cartProvider);
    final subtotal = ref.watch(cartSubtotalProvider);
    final profile = ref.watch(profileProvider);
    final phoneReady = profile.canOrder;

    if (items.isEmpty && !loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: const Center(
            child: Text('Your cart is empty',
                style: TextStyle(color: AppColors.textSecondary))),
      );
    }

    final discount = _discount(subtotal);
    final total = subtotal + serviceFee - discount;

    // Kelompokkan item per toko untuk bagian Pickup information.
    final byStore = <String, List<CartItem>>{};
    for (final c in items) {
      byStore.putIfAbsent(c.store.id, () => []).add(c);
    }
    final groups = byStore.values.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        if (!phoneReady) ...[
          PhoneNoticeCard(
              unverified: profile.phone.isNotEmpty,
              onTap: () => _fixPhone(profile)),
          const SizedBox(height: 16),
        ],
        _Card(
          title: 'Pickup information',
          child: Column(children: [
            for (var g = 0; g < groups.length; g++) ...[
              if (g > 0) const SizedBox(height: 14),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Center(
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.accent,
                      child: Icon(Icons.place, size: 18, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Pickup at',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                    Text(groups[g].first.store.name,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(groups[g].first.store.address,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 4),
                    for (final line in groups[g])
                      Text('${line.package.name}: ${line.package.pickupLabel}',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12)),
                  ]),
                ),
              ]),
            ],
          ]),
        ),
        const SizedBox(height: 16),
        _Card(
          title: 'Order summary',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              CartItemTile(item: items[i]),
            ],
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _couponCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(hintText: 'Coupon code'),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 56),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  backgroundColor: AppColors.primaryTint,
                  foregroundColor: AppColors.primary,
                  elevation: 0,
                  textStyle:
                      const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                onPressed: _applyCoupon,
                child: const Text('Apply Now'),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                appliedCode != null
                    ? 'Coupon $appliedCode applied'
                    : (couponError ?? 'Try SISA10 or HEMAT5K'),
                style: TextStyle(
                  fontSize: 12,
                  color: appliedCode != null
                      ? AppColors.success
                      : (couponError != null
                          ? AppColors.error
                          : AppColors.textSecondary),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _priceRow('Subtotal', rupiah(subtotal)),
            _priceRow('Service fee', rupiah(serviceFee)),
            _priceRow('Coupon discount',
                discount > 0 ? '-${rupiah(discount)}' : rupiah(0)),
            const Divider(height: 24),
            _priceRow('Total', rupiah(total), bold: true),
          ]),
        ),
        const SizedBox(height: 16),
        _Card(
          title: 'Payment method',
          child: Column(children: [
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
        ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ElevatedButton(
            onPressed: loading
                ? null
                : () {
                    if (phoneReady) {
                      _confirm(items);
                    } else {
                      _fixPhone(profile);
                    }
                  },
            child: loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: Colors.white))
                : Text(phoneReady
                    ? 'Confirm Order'
                    : profile.phone.isEmpty
                        ? 'Add phone number to order'
                        : 'Verify phone number'),
          ),
        ),
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Text(label,
              style: TextStyle(
                  color: bold ? AppColors.text : AppColors.textSecondary,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
                  fontSize: bold ? 16 : 14)),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                  fontSize: bold ? 18 : 14,
                  color: bold ? AppColors.primary : AppColors.text)),
        ]),
      );
}

class _Card extends StatelessWidget {
  final String title;
  final Widget child;
  const _Card({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        child,
      ]),
    );
  }
}
