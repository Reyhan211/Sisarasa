import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../data/models.dart';

/// Jarak sebelum jam pickup berakhir saat pengingat terakhir dikirim.
const pickupReminderLead = Duration(minutes: 30);

/// Waktu pengingat untuk sebuah pesanan: saat jendela pickup dibuka, dan 30 menit
/// sebelum berakhir. Hanya waktu yang masih di masa depan yang dikembalikan.
List<DateTime> pickupReminderTimes({
  required DateTime now,
  required DateTime windowStart,
  required DateTime deadline,
}) {
  final soon = now.add(const Duration(minutes: 1));
  final times = <DateTime>[];
  if (windowStart.isAfter(soon)) times.add(windowStart);
  final last = deadline.subtract(pickupReminderLead);
  if (last.isAfter(soon) && last.isAfter(windowStart)) times.add(last);
  return times;
}

/// Pengingat pickup berupa notifikasi lokal yang dijadwalkan di perangkat.
/// Semua fungsi aman dipanggil kapan saja: kalau belum diinisialisasi (mis. saat tes)
/// atau gagal, tidak terjadi apa-apa.
class Reminders {
  Reminders._();

  static FlutterLocalNotificationsPlugin? _plugin;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'pickup_reminders',
      'Pickup reminders',
      channelDescription: 'Reminders to collect your SisaRasa orders',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  static Future<void> init() async {
    try {
      tzdata.initializeTimeZones();
      // Aplikasi ini untuk Indonesia (WIB). Titik waktunya tetap benar di zona lain
      // karena jadwal dihitung dari momen absolut (UTC).
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
      final plugin = FlutterLocalNotificationsPlugin();
      await plugin.initialize(const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ));
      _plugin = plugin;
    } catch (e) {
      debugPrint('Reminders: init failed: $e');
    }
  }

  /// Meminta izin notifikasi (Android 13+ dan iOS). Aman dipanggil berulang.
  static Future<void> requestPermission() async {
    final plugin = _plugin;
    if (plugin == null) return;
    try {
      await plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      await plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (e) {
      debugPrint('Reminders: permission request failed: $e');
    }
  }

  static int _id(String orderId, int slot) =>
      (int.tryParse(orderId) ?? (orderId.hashCode.abs() % 100000)) * 2 + slot;

  /// Menjadwalkan pengingat untuk pesanan milik pengguna.
  static Future<void> scheduleForOrder(Order o) async {
    final plugin = _plugin;
    if (plugin == null) return;
    try {
      final now = DateTime.now();
      final soon = now.add(const Duration(minutes: 1));
      final start = o.pickupWindowStart;
      final last = o.pickupDeadline.subtract(pickupReminderLead);

      if (start.isAfter(soon)) {
        await _schedule(plugin, _id(o.id, 0), 'Pickup time!',
            '${o.store.name} is ready for ${o.code}. You can collect it now.', start);
      }
      if (last.isAfter(soon) && last.isAfter(start)) {
        await _schedule(plugin, _id(o.id, 1), 'Pick up soon',
            '30 minutes left to collect ${o.code} at ${o.store.name}.', last);
      }
    } catch (e) {
      debugPrint('Reminders: scheduling failed: $e');
    }
  }

  static Future<void> _schedule(FlutterLocalNotificationsPlugin plugin, int id,
      String title, String body, DateTime when) {
    return plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(when, tz.local),
      _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Membatalkan pengingat sebuah pesanan (selesai, dibatalkan, atau kedaluwarsa).
  static Future<void> cancelForOrder(String orderId) async {
    final plugin = _plugin;
    if (plugin == null) return;
    try {
      await plugin.cancel(_id(orderId, 0));
      await plugin.cancel(_id(orderId, 1));
    } catch (e) {
      debugPrint('Reminders: cancel failed: $e');
    }
  }

  static Future<void> cancelAll() async {
    final plugin = _plugin;
    if (plugin == null) return;
    try {
      await plugin.cancelAll();
    } catch (e) {
      debugPrint('Reminders: cancelAll failed: $e');
    }
  }
}
