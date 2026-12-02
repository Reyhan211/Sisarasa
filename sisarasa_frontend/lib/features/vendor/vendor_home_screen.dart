import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../order/orders_screen.dart' show StatusChip;
import '../profile/profile_widgets.dart';
import 'vendor_earnings_tab.dart';
import 'vendor_orders_tab.dart';
import 'vendor_packages_tab.dart';
import 'vendor_state.dart';
import 'vendor_validators.dart';
import 'vendor_store_tab.dart';

/// Pintu masuk area penjual: menyesuaikan tampilan dengan status pendaftaran.
class VendorHomeScreen extends ConsumerStatefulWidget {
  const VendorHomeScreen({super.key});

  @override
  ConsumerState<VendorHomeScreen> createState() => _VendorHomeScreenState();
}

class _VendorHomeScreenState extends ConsumerState<VendorHomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final vendor = ref.watch(vendorProvider);
    final store = ref.watch(vendorStoreProvider);

    if (vendor.status == VendorStatus.none) return const _NoVendorView();
    if (vendor.status == VendorStatus.rejected) return const _RejectedView();
    if (vendor.status == VendorStatus.pending || store == null) {
      return const _PendingView();
    }

    final activeOrders = ref
        .watch(vendorOrdersProvider)
        .where((o) => o.status == OrderStatus.paid)
        .length;

    const titles = ['Dashboard', 'Packages', 'Orders', 'Earnings', 'My store'];
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_tab]),
        leading: IconButton(
          tooltip: 'Back to SisaRasa',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/profile'),
        ),
      ),
      body: IndexedStack(index: _tab, children: [
        _OverviewTab(onOpenTab: (i) => setState(() => _tab = i)),
        const VendorPackagesTab(),
        const VendorOrdersTab(),
        const VendorEarningsTab(),
        const VendorStoreTab(),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard'),
          const NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2),
              label: 'Packages'),
          NavigationDestination(
              icon: Badge(
                isLabelVisible: activeOrders > 0,
                label: Text('$activeOrders'),
                child: const Icon(Icons.receipt_long_outlined),
              ),
              selectedIcon: const Icon(Icons.receipt_long),
              label: 'Orders'),
          const NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(Icons.account_balance_wallet),
              label: 'Earnings'),
          const NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon: Icon(Icons.storefront),
              label: 'My store'),
        ],
      ),
    );
  }
}

class _NoVendorView extends StatelessWidget {
  const _NoVendorView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vendor')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.storefront_outlined, size: 64, color: AppColors.primary),
            const SizedBox(height: 16),
            const Text('Sell on SisaRasa',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Register your restaurant, cafe or bakery and sell surplus food to nearby customers.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.pushReplacement('/vendor/register'),
              child: const Text('Become a vendor'),
            ),
          ]),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final VendorProfile profile;
  const _SummaryCard(this.profile);

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 100,
            child: Text(k,
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(v,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final v = profile.verification;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${categoryEmoji(profile.category)}  ${profile.storeName}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        _row('Address', profile.address),
        _row('Owner', v.ownerName),
        _row('NIK', v.maskedNik),
        _row('NIB', v.nib),
        _row('Payout', '${v.bankName} ${v.maskedAccount}'),
      ]),
    );
  }
}

class _PendingView extends ConsumerWidget {
  const _PendingView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(vendorProvider).profile;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vendor application'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/profile'),
        ),
      ),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: cardDecoration(),
          child: Column(children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                  color: Color(0xFFFFF7ED), shape: BoxShape.circle),
              child: const Icon(Icons.hourglass_top_rounded,
                  size: 36, color: AppColors.accent),
            ),
            const SizedBox(height: 16),
            const Text('Application under review',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text(
              'Our team is verifying your identity and business documents. This usually takes 1–2 business days, and we will notify you of the result.',
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.4, color: AppColors.textSecondary),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('What we check',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            SizedBox(height: 8),
            _Check('Your KTP matches your selfie'),
            _Check('Your NIB and business details are valid'),
            _Check('Your storefront photo matches the address'),
            _Check('Your bank account is in your own name'),
          ]),
        ),
        if (p != null) ...[
          const SizedBox(height: 16),
          _SummaryCard(p),
        ],
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => context.push('/vendor/register'),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit application'),
        ),
        const SizedBox(height: 20),
        const Text('DEMO CONTROLS',
            style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        // Di aplikasi sungguhan keputusan dibuat oleh tim verifikasi lewat backend.
        ElevatedButton.icon(
          onPressed: () {
            ref.read(vendorProvider.notifier).approve();
            showSnack(context, 'Store verified. Welcome aboard!');
          },
          icon: const Icon(Icons.verified_outlined),
          label: const Text('Simulate: team approves'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () async {
            final reason = await showChoiceSheet(
              context,
              title: 'Rejection reason',
              options: vendorRejectReasons,
              selected: '',
            );
            if (reason != null) ref.read(vendorProvider.notifier).reject(reason);
          },
          icon: const Icon(Icons.gpp_bad_outlined),
          label: const Text('Simulate: team rejects'),
        ),
      ]),
    );
  }
}

class _Check extends StatelessWidget {
  final String text;
  const _Check(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.check_circle, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
              child: Text(text,
                  style: const TextStyle(fontSize: 13.5, color: Color(0xFF065F46)))),
        ]),
      );
}

class _RejectedView extends ConsumerWidget {
  const _RejectedView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vendorProvider);
    final p = state.profile;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vendor application'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/profile'),
        ),
      ),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.error.withValues(alpha: 0.25)),
          ),
          child: Column(children: [
            const Icon(Icons.report_gmailerrorred_outlined,
                size: 48, color: AppColors.error),
            const SizedBox(height: 12),
            const Text('Your application needs changes',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(state.rejectionReason ?? 'Please review your details and try again.',
                textAlign: TextAlign.center,
                style: const TextStyle(height: 1.4, color: AppColors.textSecondary)),
          ]),
        ),
        if (p != null) ...[
          const SizedBox(height: 16),
          _SummaryCard(p),
        ],
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () => context.push('/vendor/register'),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Fix & resubmit'),
        ),
      ]),
    );
  }
}

class _OverviewTab extends ConsumerWidget {
  final ValueChanged<int> onOpenTab;
  const _OverviewTab({required this.onOpenTab});

  bool _today(DateTime d) {
    final n = DateTime.now();
    return d.year == n.year && d.month == n.month && d.day == n.day;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(vendorStoreProvider);
    if (store == null) return const SizedBox.shrink();
    final orders = ref.watch(vendorOrdersProvider);

    final completed = orders.where((o) => o.status == OrderStatus.completed);
    final revenue = ref.watch(earningsProvider).net;
    final rescued = completed.fold<int>(0, (s, o) => s + o.qty);
    final today = orders
        .where((o) => o.status != OrderStatus.cancelled && _today(o.createdAt))
        .length;
    final waiting = orders.where((o) => o.status == OrderStatus.paid).length;
    final lowStock =
        store.packages.where((p) => p.stock > 0 && p.stock <= 2).length;
    final unreplied =
        store.reviews.where((r) => r.reply == null && r.id != null).length;

    return ListView(padding: const EdgeInsets.all(20), children: [
      // Status toko
      Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        decoration: cardDecoration(),
        child: Row(children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: Color(store.color), borderRadius: BorderRadius.circular(12)),
            child: Text(store.emoji, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(store.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              Text(store.open ? 'Open for orders' : 'Closed for now',
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: store.open ? AppColors.success : AppColors.textSecondary)),
            ]),
          ),
          Switch(
            value: store.open,
            onChanged: (v) =>
                ref.read(storesProvider.notifier).setOpen(store.id, v),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(
            child: _Kpi(
                icon: Icons.payments_outlined,
                label: 'Earned (net)',
                value: rupiah(revenue))),
        const SizedBox(width: 12),
        Expanded(
            child: _Kpi(
                icon: Icons.shopping_bag_outlined,
                label: 'Orders today',
                value: '$today')),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
            child: _Kpi(
                icon: Icons.eco_outlined, label: 'Meals rescued', value: '$rescued')),
        const SizedBox(width: 12),
        Expanded(
            child: _Kpi(
                icon: Icons.star_rounded,
                label: 'Rating',
                value: store.ratingLabel)),
      ]),
      const SizedBox(height: 20),
      if (store.packages.isEmpty)
        _Alert(
          icon: Icons.add_box_outlined,
          color: AppColors.primary,
          title: 'Add your first package',
          subtitle: 'Customers can only order once you have a package with stock.',
          onTap: () => context.push('/vendor/package'),
        ),
      if (waiting > 0)
        _Alert(
          icon: Icons.notifications_active_outlined,
          color: AppColors.accent,
          title: '$waiting order${waiting > 1 ? 's' : ''} waiting for pickup',
          subtitle: 'Verify the customer’s code when they arrive.',
          onTap: () => onOpenTab(2),
        ),
      if (unreplied > 0)
        _Alert(
          icon: Icons.rate_review_outlined,
          color: const Color(0xFF2563EB),
          title: '$unreplied review${unreplied > 1 ? 's' : ''} waiting for a reply',
          subtitle: 'Replying builds trust with customers.',
          onTap: () => context.push('/vendor/reviews'),
        ),
      if (lowStock > 0)
        _Alert(
          icon: Icons.warning_amber_rounded,
          color: AppColors.error,
          title: '$lowStock package${lowStock > 1 ? 's' : ''} almost sold out',
          subtitle: 'Restock or adjust the quantity in Packages.',
          onTap: () => onOpenTab(1),
        ),
      Row(children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => context.push('/vendor/package'),
            icon: const Icon(Icons.add),
            label: const Text('Add package'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              final order = ref.read(ordersProvider.notifier).simulateIncoming(store);
              showSnack(
                context,
                order == null
                    ? 'Add a package with stock first.'
                    : 'New order from ${order.customerName}!',
              );
            },
            icon: const Icon(Icons.bolt_outlined),
            label: const Text('Demo order'),
          ),
        ),
      ]),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: () => context.push('/vendor/scan'),
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Scan customer QR'),
      ),
      const SizedBox(height: 24),
      Row(children: [
        const Expanded(
          child: Text('Recent orders',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        ),
        TextButton(onPressed: () => onOpenTab(2), child: const Text('See all')),
      ]),
      const SizedBox(height: 4),
      if (orders.isEmpty)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: cardDecoration(),
          child: const Text('No orders yet. They will show up here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary)),
        )
      else
        for (final o in orders.take(3))
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: cardDecoration(),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${o.customerName ?? 'You'} · ${o.code}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text('${o.package.name} ×${o.qty} · ${rupiah(o.total)}',
                      style: const TextStyle(
                          fontSize: 12.5, color: AppColors.textSecondary)),
                ]),
              ),
              StatusChip(status: o.status),
            ]),
          ),
    ]);
  }
}

class _Kpi extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _Kpi({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconBadge(icon),
        const SizedBox(height: 12),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
      ]),
    );
  }
}

class _Alert extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _Alert({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: color.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: color.withValues(alpha: 0.25)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              IconBadge(icon, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12.5, color: AppColors.textSecondary)),
                ]),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ]),
          ),
        ),
      ),
    );
  }
}
