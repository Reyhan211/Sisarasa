enum OrderStatus { paid, completed, expired }

class StoreCategory {
  final String name; // harus sama dengan Store.category
  final String emoji;
  const StoreCategory(this.name, this.emoji);
}

class FoodPackage {
  final String id;
  final String name;
  final String contents;
  final int normalPrice;
  final int promoPrice;
  int stock;
  final String pickupStart; // format 24 jam, contoh "19:00"
  final String pickupEnd;

  FoodPackage({
    required this.id,
    required this.name,
    required this.contents,
    required this.normalPrice,
    required this.promoPrice,
    required this.stock,
    required this.pickupStart,
    required this.pickupEnd,
  });

  int get discountPercent => ((1 - promoPrice / normalPrice) * 100).round();
  String get pickupLabel => '$pickupStart - $pickupEnd';

  int get pickupEndMinutes {
    final p = pickupEnd.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  int get pickupStartMinutes {
    final p = pickupStart.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }
}

class Review {
  final String name;
  final int rating;
  final String comment;
  const Review(this.name, this.rating, this.comment);
}

class Store {
  final String id;
  final String name;
  final String category;
  final String address;
  final String emoji;
  final int color;
  final double rating;
  final int reviewCount;
  final double distanceKm;
  final double lat;
  final double lng;
  final List<FoodPackage> packages;
  final List<Review> reviews;

  Store({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.emoji,
    required this.color,
    required this.rating,
    required this.reviewCount,
    required this.distanceKm,
    required this.lat,
    required this.lng,
    required this.packages,
    required this.reviews,
  });

  int get totalStock => packages.fold(0, (s, p) => s + p.stock);

  /// Paket dengan diskon terbesar, dipakai untuk badge & harga di kartu.
  FoodPackage get bestPackage =>
      packages.reduce((a, b) => a.discountPercent >= b.discountPercent ? a : b);

  int get lowestPrice =>
      packages.map((p) => p.promoPrice).reduce((a, b) => a < b ? a : b);

  int get maxDiscount =>
      packages.map((p) => p.discountPercent).reduce((a, b) => a > b ? a : b);

  int get earliestPickupEnd =>
      packages.map((p) => p.pickupEndMinutes).reduce((a, b) => a < b ? a : b);
}

class Order {
  final String id;
  final Store store;
  final FoodPackage package;
  final int qty;
  final String method;
  final DateTime createdAt;
  OrderStatus status;

  Order({
    required this.id,
    required this.store,
    required this.package,
    required this.qty,
    required this.method,
    required this.createdAt,
    this.status = OrderStatus.paid,
  });

  int get total => package.promoPrice * qty;
  String get code => 'SR-$id';
}

class CartItem {
  final Store store;
  final FoodPackage package;
  final int qty;

  const CartItem({required this.store, required this.package, required this.qty});

  int get total => package.promoPrice * qty;

  CartItem copyWith({int? qty}) =>
      CartItem(store: store, package: package, qty: qty ?? this.qty);
}
