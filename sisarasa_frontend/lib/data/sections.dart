import 'models.dart';

/// Section di halaman Home. Tiap section punya judul dan aturan urutan.
enum StoreSection { bestDeals, nearby, endingSoon, topRated }

extension StoreSectionX on StoreSection {
  String get title => switch (this) {
        StoreSection.nearby => 'Nearby',
        StoreSection.endingSoon => 'Ending Soon',
        StoreSection.bestDeals => 'Best Deals',
        StoreSection.topRated => 'Top Rated',
      };

  List<Store> apply(List<Store> stores) {
    final list = [...stores];
    switch (this) {
      case StoreSection.nearby:
        list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      case StoreSection.endingSoon:
        list.removeWhere((s) => s.totalStock == 0);
        list.sort((a, b) => a.earliestPickupEnd.compareTo(b.earliestPickupEnd));
      case StoreSection.bestDeals:
        list.sort((a, b) => b.maxDiscount.compareTo(a.maxDiscount));
      case StoreSection.topRated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }
}
