enum OrderStatus { dibayar, selesai, kedaluwarsa }

class FoodPackage {
  final String id;
  final String name;
  final String contents;
  final int normalPrice;
  final int promoPrice;
  int stock;
  final String pickupStart;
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
    this.status = OrderStatus.dibayar,
  });

  int get total => package.promoPrice * qty;
  String get code => 'SR-$id';
}
