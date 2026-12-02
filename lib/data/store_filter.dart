import 'models.dart';

enum SortOption { nearest, biggestDiscount, topRated, lowestPrice }

/// Kondisi filter + urutan di halaman Home.
/// Nilai 0 pada maxPrice / minRating / maxDistance berarti "Any" (tanpa batas).
class StoreFilter {
  final SortOption sort;
  final Set<String> categories;
  final int maxPrice;
  final double minRating;
  final double maxDistance;
  final bool onlyAvailable;

  const StoreFilter({
    this.sort = SortOption.nearest,
    this.categories = const {},
    this.maxPrice = 0,
    this.minRating = 0,
    this.maxDistance = 0,
    this.onlyAvailable = false,
  });

  StoreFilter copyWith({
    SortOption? sort,
    Set<String>? categories,
    int? maxPrice,
    double? minRating,
    double? maxDistance,
    bool? onlyAvailable,
  }) =>
      StoreFilter(
        sort: sort ?? this.sort,
        categories: categories ?? this.categories,
        maxPrice: maxPrice ?? this.maxPrice,
        minRating: minRating ?? this.minRating,
        maxDistance: maxDistance ?? this.maxDistance,
        onlyAvailable: onlyAvailable ?? this.onlyAvailable,
      );

  int get activeCount =>
      (sort != SortOption.nearest ? 1 : 0) +
      (categories.isNotEmpty ? 1 : 0) +
      (maxPrice > 0 ? 1 : 0) +
      (minRating > 0 ? 1 : 0) +
      (maxDistance > 0 ? 1 : 0) +
      (onlyAvailable ? 1 : 0);

  bool get isActive => activeCount > 0;

  bool matches(Store s) {
    if (categories.isNotEmpty && !categories.contains(s.category)) return false;
    if (maxPrice > 0 && s.lowestPrice > maxPrice) return false;
    if (minRating > 0 && s.rating < minRating) return false;
    if (maxDistance > 0 && s.distanceKm > maxDistance) return false;
    if (onlyAvailable && s.totalStock == 0) return false;
    return true;
  }

  List<Store> apply(List<Store> stores) {
    final list = stores.where(matches).toList();
    switch (sort) {
      case SortOption.nearest:
        list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      case SortOption.biggestDiscount:
        list.sort((a, b) => b.maxDiscount.compareTo(a.maxDiscount));
      case SortOption.topRated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case SortOption.lowestPrice:
        list.sort((a, b) => a.lowestPrice.compareTo(b.lowestPrice));
    }
    return list;
  }
}
