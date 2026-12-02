import 'dart:async';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'data/mock_data.dart';
import 'data/models.dart';
import 'data/store_filter.dart';
import 'core/geo.dart';
import 'core/reminders.dart';
import 'features/location/location_state.dart';
import 'features/notifications/notification_state.dart';
import 'features/profile/profile_state.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');
final filterProvider = StateProvider<StoreFilter>((ref) => const StoreFilter());

/// Jarak contoh bawaan tiap toko (dipakai kalau GPS tidak aktif / di luar area demo).
final _baseDistances = {for (final s in mockStores()) s.id: s.distanceKm};

double _round1(double v) => (v * 10).round() / 10;

List<Store> _withDistances(List<Store> stores, UserLocation loc) {
  final useGps = loc.hasFix && !loc.outOfArea;
  return [
    for (final s in stores)
      s.copyWith(
        distanceKm: useGps
            ? _round1(distanceKm(loc.lat!, loc.lng!, s.lat, s.lng))
            : (_baseDistances[s.id] ?? s.distanceKm),
      )
  ];
}

class StoresNotifier extends Notifier<List<Store>> {
  @override
  List<Store> build() {
    // Jarak ikut berubah saat lokasi pengguna berubah.
    ref.listen<UserLocation>(locationProvider, (_, loc) {
      state = _withDistances(state, loc);
    });
    // Paket harian: stok kembali penuh saat hari berganti.
    var lastDay = DateTime.now().day;
    final timer = Timer.periodic(const Duration(minutes: 1), (_) {
      final today = DateTime.now().day;
      if (today != lastDay) {
        lastDay = today;
        startNewDay();
      }
    });
    ref.onDispose(timer.cancel);
    return _withDistances(mockStores(), ref.read(locationProvider));
  }

  /// Mengembalikan stok semua paket harian ke jumlah awalnya.
  void startNewDay() {
    for (final s in state) {
      for (final p in s.packages) {
        if (p.daily) p.stock = p.baseStock;
      }
    }
    state = [...state];
  }

  void reduceStock(String packageId, int qty) {
    for (final s in state) {
      for (final p in s.packages) {
        if (p.id == packageId) p.stock = math.max(0, p.stock - qty);
      }
    }
    state = [...state];
  }

  void restoreStock(String packageId, int qty) {
    for (final s in state) {
      for (final p in s.packages) {
        if (p.id == packageId) p.stock += qty;
      }
    }
    state = [...state];
  }

  // ---- Fitur penjual ----

  void upsertStore(Store store) {
    final exists = state.any((s) => s.id == store.id);
    state = exists
        ? [for (final s in state) s.id == store.id ? store : s]
        : [...state, store];
  }

  void _change(String storeId, Store Function(Store) change) {
    state = [for (final s in state) s.id == storeId ? change(s) : s];
  }

  void addPackage(String storeId, FoodPackage p) =>
      _change(storeId, (s) => s.copyWith(packages: [...s.packages, p]));

  void updatePackage(String storeId, FoodPackage p) => _change(
      storeId,
      (s) => s.copyWith(
          packages: [for (final x in s.packages) x.id == p.id ? p : x]));

  void deletePackage(String storeId, String packageId) => _change(
      storeId,
      (s) => s.copyWith(
          packages: s.packages.where((x) => x.id != packageId).toList()));

  void setStock(String packageId, int stock) {
    for (final s in state) {
      for (final p in s.packages) {
        if (p.id == packageId) p.stock = math.max(0, stock);
      }
    }
    state = [...state];
  }

  void setOpen(String storeId, bool open) =>
      _change(storeId, (s) => s.copyWith(open: open));

  void setLocation(String storeId, double lat, double lng) =>
      _change(storeId, (s) => s.copyWith(lat: lat, lng: lng));

  void setPhoto(String storeId, String path) =>
      _change(storeId, (s) => s.copyWith(photo: path));

  void setHours(String storeId, Map<int, String> hours) =>
      _change(storeId, (s) => s.copyWith(hours: hours));

  /// Membalas ulasan pelanggan sebagai pemilik toko.
  void replyToReview(String storeId, String reviewId, String text) => _change(
      storeId,
      (s) => s.copyWith(reviews: [
            for (final r in s.reviews)
              r.id == reviewId
                  ? r.copyWith(reply: text, replyDate: DateTime.now())
                  : r
          ]));

  void deleteReply(String storeId, String reviewId) => _change(
      storeId,
      (s) => s.copyWith(reviews: [
            for (final r in s.reviews)
              r.id == reviewId ? r.copyWith(clearReply: true) : r
          ]));

  /// DEMO: menambah ulasan dari pelanggan lain supaya fitur balasan bisa dicoba.
  Review? simulateReview(String storeId) {
    final rnd = math.Random();
    const samples = [
      (5, 'Super fresh and a huge portion for the price!'),
      (4, 'Tasty food, pickup was quick.'),
      (5, 'Great deal, will order again.'),
      (3, 'Good food but I had to wait a bit at pickup.'),
      (4, 'Nice surprise, everything was still warm.'),
    ];
    const names = ['Budi S.', 'Sari W.', 'Andi P.', 'Maya R.', 'Rizky A.'];
    final pick = samples[rnd.nextInt(samples.length)];
    final now = DateTime.now();
    final review = Review(
      names[rnd.nextInt(names.length)],
      pick.$1,
      pick.$2,
      id: 'sim${now.microsecondsSinceEpoch}',
      date: now,
    );
    if (!state.any((s) => s.id == storeId)) return null;
    addReview(storeId, review);
    return review;
  }

  /// Menambah ulasan dan menghitung ulang rating rata-rata toko.
  void addReview(String storeId, Review review) {
    state = [
      for (final s in state)
        if (s.id == storeId)
          s.copyWith(
            rating: _round1(
                (s.rating * s.reviewCount + review.rating) / (s.reviewCount + 1)),
            reviewCount: s.reviewCount + 1,
            reviews: [review, ...s.reviews],
          )
        else
          s
    ];
  }

  /// Mengganti isi ulasan milik pengguna (dikenali dari id) dan menyesuaikan rating toko.
  void updateReview(String storeId, Review updated) {
    state = [
      for (final s in state)
        if (s.id == storeId)
          () {
            final old = s.reviews.firstWhere((r) => r.id == updated.id,
                orElse: () => updated);
            final count = math.max(1, s.reviewCount);
            return s.copyWith(
              rating: _round1(
                  (s.rating * count - old.rating + updated.rating) / count),
              reviews: [
                for (final r in s.reviews) r.id == updated.id ? updated : r
              ],
            );
          }()
        else
          s
    ];
  }

  void removeReview(String storeId, String reviewId) {
    state = [
      for (final s in state)
        if (s.id == storeId)
          () {
            final matches = s.reviews.where((r) => r.id == reviewId);
            if (matches.isEmpty) return s;
            final old = matches.first;
            final newCount = math.max(0, s.reviewCount - 1);
            return s.copyWith(
              rating: newCount == 0
                  ? 0
                  : _round1((s.rating * s.reviewCount - old.rating) / newCount),
              reviewCount: newCount,
              reviews: s.reviews.where((r) => r.id != reviewId).toList(),
            );
          }()
        else
          s
    ];
  }
}

final storesProvider =
    NotifierProvider<StoresNotifier, List<Store>>(StoresNotifier.new);

/// Toko yang sesuai pengaturan pengguna: dalam radius pencarian dan memenuhi preferensi makanan.
final visibleStoresProvider = Provider<List<Store>>((ref) {
  final stores = ref.watch(storesProvider);
  final prefs = ref.watch(settingsProvider);
  return stores
      .where((s) =>
          s.open &&
          s.packages.isNotEmpty && // toko tanpa paket belum ditampilkan ke pelanggan
          s.distanceKm <= prefs.radiusKm &&
          s.diets.containsAll(prefs.diets))
      .toList();
});

final filteredStoresProvider = Provider<List<Store>>((ref) {
  final stores = ref.watch(visibleStoresProvider);
  final q = ref.watch(searchQueryProvider).toLowerCase();
  final filter = ref.watch(filterProvider);
  final searched = stores.where((s) {
    return q.isEmpty ||
        s.name.toLowerCase().contains(q) ||
        s.category.toLowerCase().contains(q);
  }).toList();
  return filter.apply(searched);
});

class FavoritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {'s1'};

  void toggle(String id) {
    state = state.contains(id) ? ({...state}..remove(id)) : {...state, id};
  }
}

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, Set<String>>(FavoritesNotifier.new);

class OrdersNotifier extends Notifier<List<Order>> {
  @override
  List<Order> build() {
    // Pesanan yang melewati jam pengambilan otomatis menjadi "Expired".
    final timer = Timer.periodic(const Duration(seconds: 30), (_) => expireOverdue());
    ref.onDispose(timer.cancel);
    return [];
  }

  NotificationsNotifier get _notify => ref.read(notificationsProvider.notifier);

  Order create(Store store, FoodPackage pkg, int qty, String method,
      {DateTime? createdAt, String? customerName}) {
    final order = Order(
      id: '${1001 + state.length}',
      store: store,
      package: pkg,
      qty: qty,
      method: method,
      createdAt: createdAt ?? DateTime.now(),
      customerName: customerName,
    );
    state = [order, ...state];
    if (!order.isMine && store.isVendorStore) {
      _notify.add(
        channel: 'vendor',
        title: 'New order from ${order.customerName}',
        body: '${pkg.name} ×$qty · pickup ${pkg.pickupLabel}',
        route: '/vendor',
      );
    }
    if (order.isMine) {
      if (ref.read(settingsProvider).notifications['pickup'] ?? true) {
        unawaited(Reminders.requestPermission().then((_) => Reminders.scheduleForOrder(order)));
      }
      _notify.add(
        channel: 'orders',
        title: 'Order confirmed',
        body: '${order.code}: ${pkg.name} ×$qty from ${store.name} is ready for pickup.',
        orderId: order.id,
      );
      _notify.add(
        channel: 'pickup',
        title: 'Pickup reminder',
        body: 'Collect your order at ${store.name} between ${pkg.pickupLabel}.',
        orderId: order.id,
      );
    }
    return order;
  }

  void setStatus(String id, OrderStatus status) {
    for (final o in state) {
      if (o.id != id || o.status == status) continue;
      o.status = status;
      if (status != OrderStatus.paid) unawaited(Reminders.cancelForOrder(o.id));
      if (!o.isMine) {
        // Pelanggan lain tidak menerima notifikasi di sini; penjual diberi tahu kalau tidak diambil.
        if (status == OrderStatus.expired && o.store.isVendorStore) {
          _notify.add(
            channel: 'vendor',
            title: 'Order not picked up',
            body: '${o.code} was not collected in time. You will still be paid for it.',
            route: '/vendor',
          );
        }
        continue;
      }
      if (status == OrderStatus.completed) {
        _notify.add(
          channel: 'orders',
          title: 'Order completed',
          body: 'Enjoy your food from ${o.store.name}! Tell others how it was.',
          orderId: o.id,
        );
      } else if (status == OrderStatus.expired) {
        _notify.add(
          channel: 'orders',
          title: 'Order expired',
          body: '${o.code} was not picked up in time.',
          orderId: o.id,
        );
      }
    }
    state = [...state];
  }

  /// Mengubah semua pesanan aktif yang lewat batas pengambilan jadi expired.
  int expireOverdue() {
    var changed = 0;
    for (final o in state) {
      if (o.status == OrderStatus.paid && o.isOverdue) {
        setStatus(o.id, OrderStatus.expired);
        changed++;
      }
    }
    return changed;
  }

  /// Membatalkan pesanan (hanya dalam jendela pembatalan) dan mengembalikan stok.
  bool cancel(String id) {
    for (final o in state) {
      if (o.id == id && o.canCancel) {
        o.status = OrderStatus.cancelled;
        unawaited(Reminders.cancelForOrder(o.id));
        ref.read(storesProvider.notifier).restoreStock(o.package.id, o.qty);
        _notify.add(
          channel: 'orders',
          title: 'Order cancelled',
          body: '${o.code} was cancelled. Your payment will be refunded to ${o.method}.',
          orderId: o.id,
        );
        state = [...state];
        return true;
      }
    }
    return false;
  }

  /// Penjual menandai pesanan sudah diambil dengan memasukkan kode pesanan.
  Order? completeByCode(String storeId, String code) {
    final wanted = code.trim().toUpperCase();
    for (final o in state) {
      if (o.store.id == storeId &&
          o.status == OrderStatus.paid &&
          o.code.toUpperCase() == wanted) {
        setStatus(o.id, OrderStatus.completed);
        return o;
      }
    }
    return null;
  }

  /// Penjual menolak/membatalkan pesanan aktif. Stok dikembalikan.
  bool rejectByStore(String id) {
    for (final o in state) {
      if (o.id == id && o.status == OrderStatus.paid) {
        o.status = OrderStatus.cancelled;
        unawaited(Reminders.cancelForOrder(o.id));
        ref.read(storesProvider.notifier).restoreStock(o.package.id, o.qty);
        if (o.isMine) {
          _notify.add(
            channel: 'orders',
            title: 'Order cancelled by the store',
            body: '${o.store.name} could not fulfil ${o.code}. Your payment will be refunded to ${o.method}.',
            orderId: o.id,
          );
        }
        state = [...state];
        return true;
      }
    }
    return false;
  }

  /// DEMO: membuat pesanan masuk dari pelanggan lain, supaya dashboard penjual bisa dicoba.
  Order? simulateIncoming(Store store) {
    final available = store.packages.where((p) => p.stock > 0).toList();
    if (available.isEmpty) return null;
    final rnd = math.Random();
    final pkg = available[rnd.nextInt(available.length)];
    final qty = math.min(pkg.stock, 1 + rnd.nextInt(2));
    const names = ['Budi S.', 'Sari W.', 'Andi P.', 'Maya R.', 'Rizky A.'];
    const methods = ['GoPay', 'OVO', 'DANA', 'QRIS'];
    ref.read(storesProvider.notifier).reduceStock(pkg.id, qty);
    return create(store, pkg, qty, methods[rnd.nextInt(methods.length)],
        customerName: names[rnd.nextInt(names.length)]);
  }

  void setReviewed(String id, bool value) {
    for (final o in state) {
      if (o.id == id) o.reviewed = value;
    }
    state = [...state];
  }
}

final ordersProvider =
    NotifierProvider<OrdersNotifier, List<Order>>(OrdersNotifier.new);

/// Pesanan milik pengguna aplikasi ini (tanpa pesanan pelanggan lain di toko penjual).
final myOrdersProvider = Provider<List<Order>>(
    (ref) => ref.watch(ordersProvider).where((o) => o.isMine).toList());

/// Keranjang: satu baris per paket. Maksimal 5 porsi per paket (dan tidak melebihi stok).
class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => [];

  int _max(FoodPackage p) => math.min(p.stock, 5);

  void add(Store store, FoodPackage pkg, int qty) {
    final max = _max(pkg);
    if (max <= 0 || store.isVendorStore || !pkg.orderable(DateTime.now())) return;
    final i = state.indexWhere((c) => c.package.id == pkg.id);
    if (i == -1) {
      state = [
        ...state,
        CartItem(store: store, package: pkg, qty: math.min(qty, max)),
      ];
    } else {
      final next = [...state];
      next[i] = next[i].copyWith(qty: math.min(next[i].qty + qty, max));
      state = next;
    }
  }

  void increment(String packageId) {
    state = [
      for (final c in state)
        if (c.package.id == packageId)
          c.copyWith(qty: math.min(c.qty + 1, _max(c.package)))
        else
          c
    ];
  }

  void decrement(String packageId) {
    state = [
      for (final c in state)
        if (c.package.id == packageId)
          c.copyWith(qty: math.max(1, c.qty - 1))
        else
          c
    ];
  }

  void remove(String packageId) {
    state = state.where((c) => c.package.id != packageId).toList();
  }

  void clear() => state = [];
}

final cartProvider =
    NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);

final cartCountProvider = Provider<int>(
    (ref) => ref.watch(cartProvider).fold(0, (s, c) => s + c.qty));

final cartSubtotalProvider = Provider<int>(
    (ref) => ref.watch(cartProvider).fold(0, (s, c) => s + c.total));
