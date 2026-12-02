import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart'; 
import 'data/mock_data.dart';
import 'data/models.dart';

final selectedCategoryProvider = StateProvider<String>((ref) => 'Semua');
final searchQueryProvider = StateProvider<String>((ref) => '');
final showMapProvider = StateProvider<bool>((ref) => false);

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
  final cat = ref.watch(selectedCategoryProvider);
  final q = ref.watch(searchQueryProvider).toLowerCase();
  return stores.where((s) {
    final okCat = cat == 'Semua' || s.category == cat;
    final okQuery = q.isEmpty ||
        s.name.toLowerCase().contains(q) ||
        s.category.toLowerCase().contains(q);
    return okCat && okQuery;
  }).toList();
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
