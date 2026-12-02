import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'data/mock_data.dart';
import 'data/models.dart';
import 'data/store_filter.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');
final filterProvider = StateProvider<StoreFilter>((ref) => const StoreFilter());

class StoresNotifier extends Notifier<List<Store>> {
  @override
  List<Store> build() => mockStores();

  void reduceStock(String packageId, int qty) {
    for (final s in state) {
      for (final p in s.packages) {
        if (p.id == packageId) p.stock = math.max(0, p.stock - qty);
      }
    }
    state = [...state];
  }
}

final storesProvider =
    NotifierProvider<StoresNotifier, List<Store>>(StoresNotifier.new);

final filteredStoresProvider = Provider<List<Store>>((ref) {
  final stores = ref.watch(storesProvider);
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
  List<Order> build() => [];

  Order create(Store store, FoodPackage pkg, int qty, String method) {
    final order = Order(
      id: '${1001 + state.length}',
      store: store,
      package: pkg,
      qty: qty,
      method: method,
      createdAt: DateTime.now(),
    );
    state = [order, ...state];
    return order;
  }

  void setStatus(String id, OrderStatus status) {
    for (final o in state) {
      if (o.id == id) o.status = status;
    }
    state = [...state];
  }
}

final ordersProvider =
    NotifierProvider<OrdersNotifier, List<Order>>(OrdersNotifier.new);

/// Keranjang: satu baris per paket. Maksimal 5 porsi per paket (dan tidak melebihi stok).
class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => [];

  int _max(FoodPackage p) => math.min(p.stock, 5);

  void add(Store store, FoodPackage pkg, int qty) {
    final max = _max(pkg);
    if (max <= 0) return;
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
