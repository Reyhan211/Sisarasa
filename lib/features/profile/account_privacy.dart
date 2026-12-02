import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/reminders.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../auth/auth_state.dart';
import '../vendor/vendor_state.dart';
import 'profile_state.dart';
import 'profile_widgets.dart';

/// Alasan akun belum bisa dihapus. Kosong berarti boleh dihapus.
List<String> deletionBlockersFor({
  required int myActiveOrders,
  required bool vendorApproved,
  required int vendorActiveOrders,
  required int vendorBalance,
}) {
  final blockers = <String>[];
  if (myActiveOrders > 0) {
    blockers.add(
        'You have $myActiveOrders order${myActiveOrders > 1 ? 's' : ''} waiting for pickup. Collect or cancel ${myActiveOrders > 1 ? 'them' : 'it'} first.');
  }
  if (vendorApproved) {
    if (vendorActiveOrders > 0) {
      blockers.add(
          'Your store has $vendorActiveOrders order${vendorActiveOrders > 1 ? 's' : ''} waiting for pickup. Complete or reject ${vendorActiveOrders > 1 ? 'them' : 'it'} first.');
    }
    if (vendorBalance >= minWithdrawal) {
      blockers.add(
          'Withdraw your available balance (${rupiah(vendorBalance)}) from the Earnings tab first.');
    }
  }
  return blockers;
}

/// Salinan data pengguna dalam bentuk map (dipakai untuk fitur "Export my data").
/// Data identitas vendor hanya disertakan dalam bentuk tersamarkan.
Map<String, Object?> buildDataExport({
  required UserProfile profile,
  required AppSettings settings,
  required List<Order> orders,
  required Set<String> favorites,
  required VendorState vendor,
  required List<Store> stores,
  required DateTime now,
}) {
  final myReviews = <Map<String, Object?>>[
    for (final s in stores)
      for (final r in s.reviews)
        if (r.mine)
          {
            'store': s.name,
            'rating': r.rating,
            'comment': r.comment,
            'date': r.date?.toIso8601String(),
          }
  ];
  return {
    'exportedAt': now.toIso8601String(),
    'profile': {
      'name': profile.name,
      'email': profile.email,
      'phone': profile.phone,
      'phoneVerified': profile.phoneVerified,
    },
    'addresses': [
      for (final a in settings.addresses) {'label': a.label, 'detail': a.detail}
    ],
    'preferences': {
      'dietary': settings.diets.toList()..sort(),
      'searchRadiusKm': settings.radiusKm,
      'language': settings.language,
      'defaultPayment': settings.defaultPayment,
      'notifications': settings.notifications,
    },
    'favorites': favorites.toList()..sort(),
    'orders': [
      for (final o in orders)
        {
          'code': o.code,
          'store': o.store.name,
          'package': o.package.name,
          'quantity': o.qty,
          'total': o.total,
          'paymentMethod': o.method,
          'status': o.status.name,
          'createdAt': o.createdAt.toIso8601String(),
        }
    ],
    'reviews': myReviews,
    if (vendor.status != VendorStatus.none && vendor.profile != null)
      'vendor': {
        'status': vendor.status.name,
        'storeName': vendor.profile!.storeName,
        'category': vendor.profile!.category,
        'address': vendor.profile!.address,
        'ownerName': vendor.profile!.verification.ownerName,
        'nik': vendor.profile!.verification.maskedNik,
        'bank': vendor.profile!.verification.bankName,
        'account': vendor.profile!.verification.maskedAccount,
        'withdrawals': vendor.payouts.length,
      },
  };
}

/// Menyalin data pengguna (JSON) ke clipboard.
void exportMyData(BuildContext context, WidgetRef ref) {
  final data = buildDataExport(
    profile: ref.read(profileProvider),
    settings: ref.read(settingsProvider),
    orders: ref.read(myOrdersProvider),
    favorites: ref.read(favoritesProvider),
    vendor: ref.read(vendorProvider),
    stores: ref.read(storesProvider),
    now: DateTime.now(),
  );
  Clipboard.setData(
      ClipboardData(text: const JsonEncoder.withIndent('  ').convert(data)));
  showSnack(context, 'Your data was copied to the clipboard (JSON).');
}

/// Alur hapus akun: cek syarat -> minta konfirmasi mengetik DELETE -> hapus data lokal.
Future<void> showDeleteAccountFlow(BuildContext context, WidgetRef ref) async {
  final earnings = ref.read(earningsProvider);
  final vendor = ref.read(vendorProvider);
  final blockers = deletionBlockersFor(
    myActiveOrders:
        ref.read(myOrdersProvider).where((o) => o.status == OrderStatus.paid).length,
    vendorApproved: vendor.status == VendorStatus.approved,
    vendorActiveOrders: ref
        .read(vendorOrdersProvider)
        .where((o) => o.status == OrderStatus.paid)
        .length,
    vendorBalance: earnings.available,
  );

  if (blockers.isNotEmpty) {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("You can't delete your account yet"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final b in blockers)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.error_outline, size: 18, color: AppColors.accent),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(b)),
                ]),
              ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
    return;
  }

  final hasStore = vendor.status != VendorStatus.none;
  final leftover = vendor.status == VendorStatus.approved ? earnings.available : 0;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => _DeleteConfirmDialog(hasStore: hasStore, leftoverBalance: leftover),
  );
  if (confirmed != true || !context.mounted) return;

  // Ambil router & messenger sebelum state direset (context bisa tidak valid setelahnya).
  final router = GoRouter.of(context);
  final messenger = ScaffoldMessenger.of(context);

  // TODO: panggil API penghapusan akun di server.
  await Reminders.cancelAll();
  signOutAndReset(ref);
  router.go('/login');
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(
      content: Text('Your account has been deleted.'),
      behavior: SnackBarBehavior.floating,
    ));
}

/// Dialog konfirmasi. Controller dimiliki dan di-dispose oleh State-nya sendiri.
class _DeleteConfirmDialog extends StatefulWidget {
  final bool hasStore;
  final int leftoverBalance;
  const _DeleteConfirmDialog({required this.hasStore, required this.leftoverBalance});

  @override
  State<_DeleteConfirmDialog> createState() => _DeleteConfirmDialogState();
}

class _DeleteConfirmDialogState extends State<_DeleteConfirmDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _controller.text.trim() == 'DELETE';
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Delete your account?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This permanently removes your profile, saved addresses, favorites, order history and reviews. This cannot be undone.',
              style: TextStyle(height: 1.4),
            ),
            if (widget.hasStore) ...[
              const SizedBox(height: 8),
              const Text('Your vendor store and its packages will also be removed.',
                  style: TextStyle(height: 1.4)),
            ],
            if (widget.leftoverBalance > 0) ...[
              const SizedBox(height: 8),
              Text(
                  'Your remaining balance of ${rupiah(widget.leftoverBalance)} will be transferred to your bank account.',
                  style: const TextStyle(height: 1.4)),
            ],
            const SizedBox(height: 16),
            const Text('Type DELETE to confirm',
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(hintText: 'DELETE'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        TextButton(
          onPressed: ready ? () => Navigator.pop(context, true) : null,
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: const Text('Delete account'),
        ),
      ],
    );
  }
}
