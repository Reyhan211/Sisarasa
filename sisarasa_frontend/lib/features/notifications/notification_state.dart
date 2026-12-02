import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../profile/profile_state.dart';

class AppNotification {
  final String id;
  final String channel; // orders | pickup | nearby | promo
  final String title;
  final String body;
  final DateTime time;
  final bool read;
  final String? orderId;

  /// Halaman tujuan saat diketuk (mis. '/vendor'). Kalau kosong dan ada orderId, buka detail pesanan.
  final String? route;

  const AppNotification({
    required this.id,
    required this.channel,
    required this.title,
    required this.body,
    required this.time,
    this.read = false,
    this.orderId,
    this.route,
  });

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        channel: channel,
        title: title,
        body: body,
        time: time,
        read: read ?? this.read,
        orderId: orderId,
        route: route,
      );
}

class NotificationsNotifier extends Notifier<List<AppNotification>> {
  int _seq = 0;

  @override
  List<AppNotification> build() {
    // Contoh notifikasi awal (data demo), mengikuti pengaturan notifikasi pengguna.
    final enabled = ref.read(settingsProvider).notifications;
    final now = DateTime.now();
    return [
      if (enabled['nearby'] ?? true)
        AppNotification(
          id: 'seed-nearby',
          channel: 'nearby',
          title: 'New deals near you',
          body: 'Roti Kita Bakery just listed a Mixed Bread Pack at 60% off. Grab it before it sells out.',
          time: now.subtract(const Duration(hours: 1)),
        ),
      if (enabled['promo'] ?? false)
        AppNotification(
          id: 'seed-promo',
          channel: 'promo',
          title: 'Rescue more, earn badges',
          body: 'Save 5 meals to become a Food Hero.',
          time: now.subtract(const Duration(hours: 5)),
        ),
    ];
  }

  /// Menambah notifikasi baru, hanya kalau kanalnya aktif di pengaturan.
  void add({
    required String channel,
    required String title,
    required String body,
    String? orderId,
    String? route,
  }) {
    if (!(ref.read(settingsProvider).notifications[channel] ?? true)) return;
    state = [
      AppNotification(
        id: 'n${DateTime.now().microsecondsSinceEpoch}_${_seq++}',
        channel: channel,
        title: title,
        body: body,
        time: DateTime.now(),
        orderId: orderId,
        route: route,
      ),
      ...state,
    ];
  }

  void markRead(String id) => state = [
        for (final n in state) n.id == id ? n.copyWith(read: true) : n
      ];

  void markAllRead() => state = [for (final n in state) n.copyWith(read: true)];

  void remove(String id) => state = state.where((n) => n.id != id).toList();

  void clear() => state = [];
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<AppNotification>>(
        NotificationsNotifier.new);

final unreadCountProvider = Provider<int>(
    (ref) => ref.watch(notificationsProvider).where((n) => !n.read).length);
