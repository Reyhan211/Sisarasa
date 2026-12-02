import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../profile/profile_widgets.dart';
import 'notification_state.dart';

String timeAgo(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'Just now';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  if (d.inHours < 24) return '${d.inHours} h ago';
  if (d.inDays < 7) return '${d.inDays} d ago';
  return '${t.day}/${t.month}/${t.year}';
}

/// Tombol lonceng bulat dengan lencana jumlah notifikasi belum dibaca.
class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider);
    return Semantics(
      button: true,
      label: unread > 0 ? 'Notifications, $unread unread' : 'Notifications',
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => context.push('/notifications'),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Stack(alignment: Alignment.center, children: [
              const Icon(Icons.notifications_none, size: 22, color: AppColors.text),
              if (unread > 0)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                      child: Text(unread > 9 ? '9+' : '$unread',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  static (IconData, Color) _style(String channel) => switch (channel) {
        'orders' => (Icons.receipt_long_outlined, AppColors.primary),
        'pickup' => (Icons.alarm, AppColors.accent),
        'nearby' => (Icons.storefront_outlined, const Color(0xFF2563EB)),
        'vendor' => (Icons.storefront, AppColors.primary),
        _ => (Icons.local_offer_outlined, const Color(0xFF7C3AED)),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(notificationsProvider);
    final notifier = ref.read(notificationsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            tooltip: 'Mark all as read',
            onPressed: items.any((n) => !n.read) ? notifier.markAllRead : null,
            icon: const Icon(Icons.done_all),
          ),
          IconButton(
            tooltip: 'Clear all',
            onPressed: items.isEmpty ? null : notifier.clear,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
          IconButton(
            tooltip: 'Notification settings',
            onPressed: () => context.push('/profile/notifications'),
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: items.isEmpty
          ? const Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.notifications_off_outlined,
                    size: 56, color: AppColors.textSecondary),
                SizedBox(height: 12),
                Text("You're all caught up",
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                SizedBox(height: 4),
                Text('New updates will show up here.',
                    style: TextStyle(color: AppColors.textSecondary)),
              ]),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final n = items[i];
                final (icon, color) = _style(n.channel);
                return Dismissible(
                  key: ValueKey(n.id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => notifier.remove(n.id),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.delete_outline, color: Colors.white),
                  ),
                  child: Material(
                    color: n.read ? Colors.white : AppColors.primaryTint.withValues(alpha: 0.45),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        notifier.markRead(n.id);
                        if (n.route != null) {
                          context.push(n.route!);
                        } else if (n.orderId != null) {
                          context.push('/order/${n.orderId}');
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          IconBadge(icon, color: color),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Expanded(
                                  child: Text(n.title,
                                      style: TextStyle(
                                          fontWeight:
                                              n.read ? FontWeight.w600 : FontWeight.w800)),
                                ),
                                if (!n.read)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                        color: AppColors.accent, shape: BoxShape.circle),
                                  ),
                              ]),
                              const SizedBox(height: 2),
                              Text(n.body,
                                  style: const TextStyle(
                                      fontSize: 13, height: 1.35, color: AppColors.textSecondary)),
                              const SizedBox(height: 6),
                              Text(timeAgo(n.time),
                                  style: const TextStyle(
                                      fontSize: 11.5, color: AppColors.textSecondary)),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
