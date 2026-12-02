enum OrderStatus { paid, completed, expired, cancelled }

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

  /// Stok kembali ke [baseStock] setiap hari baru (untuk paket harian milik penjual).
  final bool daily;
  final int baseStock;

  /// Foto paket (path file lokal atau URL), opsional.
  final String? photo;

  /// true: paket tidak bisa dipesan lagi setelah jam akhir pickup.
  /// Dipakai untuk paket buatan penjual; data contoh tidak dibatasi agar demo tidak kosong.
  final bool enforceWindow;

  FoodPackage({
    required this.id,
    required this.name,
    required this.contents,
    required this.normalPrice,
    required this.promoPrice,
    required this.stock,
    required this.pickupStart,
    required this.pickupEnd,
    this.daily = false,
    int? baseStock,
    this.photo,
    this.enforceWindow = false,
  }) : baseStock = baseStock ?? stock;

  int get discountPercent => ((1 - promoPrice / normalPrice) * 100).round();
  String get pickupLabel => '$pickupStart - $pickupEnd';

  int get pickupEndMinutes {
    final p = pickupEnd.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  /// Jam pickup hari ini sudah lewat (hanya berlaku kalau [enforceWindow]).
  bool windowEnded(DateTime now) =>
      enforceWindow && now.hour * 60 + now.minute >= pickupEndMinutes;

  /// Masih bisa dipesan: ada stok dan jam pickup belum berakhir.
  bool orderable(DateTime now) => stock > 0 && !windowEnded(now);
}

class Review {
  final String? id; // hanya untuk ulasan buatan pengguna
  final String name;
  final int rating;
  final String comment;
  final List<String> tags;
  final String? orderId; // pesanan yang diulas (null untuk data awal)
  final DateTime? date;
  final bool mine; // ulasan milik pengguna saat ini (boleh diedit/dihapus)

  /// Balasan dari pemilik toko (opsional).
  final String? reply;
  final DateTime? replyDate;

  const Review(this.name, this.rating, this.comment,
      {this.id,
      this.tags = const [],
      this.orderId,
      this.date,
      this.mine = false,
      this.reply,
      this.replyDate});

  Review copyWith({
    int? rating,
    String? comment,
    List<String>? tags,
    String? reply,
    DateTime? replyDate,
    bool clearReply = false,
  }) =>
      Review(
        name,
        rating ?? this.rating,
        comment ?? this.comment,
        id: id,
        tags: tags ?? this.tags,
        orderId: orderId,
        date: date,
        mine: mine,
        reply: clearReply ? null : (reply ?? this.reply),
        replyDate: clearReply ? null : (replyDate ?? this.replyDate),
      );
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

  /// Preferensi makanan yang dipenuhi toko ini (mis. Halal, Vegetarian).
  final Set<String> diets;

  /// Opsional: URL atau path aset foto. Kalau kosong dipakai assets/images/stores/<id>.jpg
  final String? photo;

  /// false kalau penjual sedang menutup toko (tidak muncul di daftar pelanggan).
  final bool open;

  /// true untuk toko milik penjual yang mendaftar lewat aplikasi.
  final bool isVendorStore;

  /// Jam buka per hari (1 = Senin ... 7 = Minggu), contoh {1: '08:00–21:00'}.
  /// Hari yang tidak ada berarti tutup. Kosong = jam buka tidak ditampilkan.
  final Map<int, String> hours;

  /// Nomor telepon toko (untuk tombol Call / WhatsApp), opsional.
  final String? phone;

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
    this.diets = const {},
    this.photo,
    this.open = true,
    this.isVendorStore = false,
    this.hours = const {},
    this.phone,
  });

  /// Teks jam buka hari ini, atau null kalau toko tidak mengisi jam buka.
  String? hoursToday(DateTime now) {
    if (hours.isEmpty) return null;
    final h = hours[now.weekday];
    return h == null ? 'Closed today' : 'Open today $h';
  }

  /// Label rating untuk tampilan ("New" kalau belum ada ulasan).
  String get ratingLabel => reviewCount == 0 ? 'New' : '$rating';

  /// Salinan toko dengan nilai baru (paket dipakai ulang agar stok tetap sinkron).
  Store copyWith({
    String? name,
    String? category,
    String? address,
    String? emoji,
    int? color,
    double? rating,
    int? reviewCount,
    double? distanceKm,
    List<FoodPackage>? packages,
    List<Review>? reviews,
    Set<String>? diets,
    bool? open,
    double? lat,
    double? lng,
    String? photo,
    Map<int, String>? hours,
    String? phone,
  }) =>
      Store(
        id: id,
        name: name ?? this.name,
        category: category ?? this.category,
        address: address ?? this.address,
        emoji: emoji ?? this.emoji,
        color: color ?? this.color,
        rating: rating ?? this.rating,
        reviewCount: reviewCount ?? this.reviewCount,
        distanceKm: distanceKm ?? this.distanceKm,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        packages: packages ?? this.packages,
        reviews: reviews ?? this.reviews,
        diets: diets ?? this.diets,
        photo: photo ?? this.photo,
        open: open ?? this.open,
        isVendorStore: isVendorStore,
        hours: hours ?? this.hours,
        phone: phone ?? this.phone,
      );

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
  bool reviewed; // sudah memberi ulasan untuk pesanan ini

  /// Nama pelanggan. null berarti pesanan milik pengguna aplikasi ini.
  final String? customerName;

  Order({
    required this.id,
    required this.store,
    required this.package,
    required this.qty,
    required this.method,
    required this.createdAt,
    this.status = OrderStatus.paid,
    this.reviewed = false,
    this.customerName,
  });

  bool get isMine => customerName == null;

  int get total => package.promoPrice * qty;
  String get code => 'SR-$id';

  /// Batas akhir pengambilan: jam akhir pickup pada hari pemesanan
  /// (kalau memesan setelah jam itu, dihitung hari berikutnya).
  DateTime get pickupDeadline {
    final p = package.pickupEnd.split(':');
    var d = DateTime(createdAt.year, createdAt.month, createdAt.day,
        int.parse(p[0]), int.parse(p[1]));
    if (!d.isAfter(createdAt)) d = d.add(const Duration(days: 1));
    return d;
  }

  /// Waktu jendela pickup dibuka pada hari batas pengambilan.
  DateTime get pickupWindowStart {
    final p = package.pickupStart.split(':');
    final d = pickupDeadline;
    return DateTime(d.year, d.month, d.day, int.parse(p[0]), int.parse(p[1]));
  }

  bool get isOverdue => DateTime.now().isAfter(pickupDeadline);

  /// Pesanan aktif boleh dibatalkan dalam 10 menit pertama setelah dibayar.
  static const cancelWindow = Duration(minutes: 10);
  bool get canCancel =>
      status == OrderStatus.paid &&
      DateTime.now().difference(createdAt) <= cancelWindow;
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
