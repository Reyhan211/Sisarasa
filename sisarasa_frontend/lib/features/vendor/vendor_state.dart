import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../notifications/notification_state.dart';
import 'vendor_validators.dart';

/// Id toko milik penjual (satu akun = satu toko).
const vendorStoreId = 'v1';

/// Potongan platform dari setiap penjualan, dan batas minimum penarikan dana.
const platformFeeRate = 0.10;
const minWithdrawal = 50000;

/// Perkiraan CO₂ yang dihindari per porsi makanan yang diselamatkan.
const co2PerMealKg = 2.5;

const vendorDietOptions = [
  'Halal',
  'Vegetarian',
  'Vegan',
  'No seafood',
  'No nuts',
  'No dairy',
  'Low sugar',
];

enum VendorStatus { none, pending, rejected, approved }

/// Data verifikasi identitas & legalitas penjual (untuk mencegah toko palsu).
class VendorVerification {
  final String ownerName; // sesuai KTP
  final String nik;
  final String ktpPath; // foto KTP (langsung dari kamera)
  final String selfiePath; // selfie memegang KTP
  final String nib; // Nomor Induk Berusaha
  final String npwp; // opsional
  final String foodPermit; // PIRT / izin edar, opsional
  final String halalCert; // wajib kalau mengklaim Halal
  final String storefrontPath; // foto tampak depan toko
  final String bankName;
  final String accountNumber;
  final String accountHolder; // harus sama dengan nama di KTP

  const VendorVerification({
    this.ownerName = '',
    this.nik = '',
    this.ktpPath = '',
    this.selfiePath = '',
    this.nib = '',
    this.npwp = '',
    this.foodPermit = '',
    this.halalCert = '',
    this.storefrontPath = '',
    this.bankName = '',
    this.accountNumber = '',
    this.accountHolder = '',
  });

  String get maskedNik => maskNik(nik);
  String get maskedAccount => maskAccount(accountNumber);
}

class VendorProfile {
  final String storeName;
  final String category;
  final String address;
  final String phone;
  final String description;
  final Set<String> diets;
  final VendorVerification verification;

  const VendorProfile({
    required this.storeName,
    required this.category,
    required this.address,
    required this.phone,
    this.description = '',
    this.diets = const {},
    this.verification = const VendorVerification(),
  });

  /// Hanya data yang aman diubah setelah toko disetujui.
  VendorProfile copyWith({String? phone, String? description, Set<String>? diets}) =>
      VendorProfile(
        storeName: storeName,
        category: category,
        address: address,
        phone: phone ?? this.phone,
        description: description ?? this.description,
        diets: diets ?? this.diets,
        verification: verification,
      );
}

class Payout {
  final int amount;
  final DateTime date;
  final String destination; // mis. "BCA ******7890"
  const Payout(this.amount, this.date, this.destination);
}

class VendorState {
  final VendorStatus status;
  final VendorProfile? profile;
  final String? rejectionReason;
  final List<Payout> payouts;

  const VendorState({
    this.status = VendorStatus.none,
    this.profile,
    this.rejectionReason,
    this.payouts = const [],
  });

  int get withdrawn => payouts.fold(0, (s, p) => s + p.amount);

  VendorState copyWith({List<Payout>? payouts}) => VendorState(
        status: status,
        profile: profile,
        rejectionReason: rejectionReason,
        payouts: payouts ?? this.payouts,
      );
}

/// Ringkasan pendapatan penjual, dihitung dari daftar pesanan.
class Earnings {
  final int gross; // penjualan kotor (selesai + tidak diambil)
  final int fee; // potongan platform
  final int net; // diterima penjual
  final int held; // bersih dari pesanan yang belum diambil (ditahan)
  final int available; // bersih - sudah ditarik
  final int mealsRescued;
  final int noShows;
  final int customerSavings; // total hemat pelanggan
  final List<int> last7Days; // penjualan kotor per hari, terlama -> hari ini

  const Earnings({
    required this.gross,
    required this.fee,
    required this.net,
    required this.held,
    required this.available,
    required this.mealsRescued,
    required this.noShows,
    required this.customerSavings,
    required this.last7Days,
  });

  double get co2Kg => mealsRescued * co2PerMealKg;
}

/// Pesanan selesai dan pesanan tidak diambil (pelanggan tidak datang) dibayarkan ke penjual;
/// pesanan yang masih menunggu ditahan; pesanan dibatalkan tidak dihitung.
Earnings computeEarnings(List<Order> orders, int withdrawn, DateTime now) {
  int fee(int amount) => (amount * platformFeeRate).round();

  var gross = 0, heldGross = 0, meals = 0, noShows = 0, savings = 0;
  final days = List<int>.filled(7, 0);
  final today = DateTime(now.year, now.month, now.day);

  for (final o in orders) {
    switch (o.status) {
      case OrderStatus.completed:
      case OrderStatus.expired:
        gross += o.total;
        if (o.status == OrderStatus.completed) {
          meals += o.qty;
          savings += (o.package.normalPrice - o.package.promoPrice) * o.qty;
        } else {
          noShows++;
        }
        final d = DateTime(o.createdAt.year, o.createdAt.month, o.createdAt.day);
        final ago = today.difference(d).inDays;
        if (ago >= 0 && ago < 7) days[6 - ago] += o.total;
      case OrderStatus.paid:
        heldGross += o.total;
      case OrderStatus.cancelled:
        break;
    }
  }
  final net = gross - fee(gross);
  return Earnings(
    gross: gross,
    fee: fee(gross),
    net: net,
    held: heldGross - fee(heldGross),
    available: net - withdrawn,
    mealsRescued: meals,
    noShows: noShows,
    customerSavings: savings,
    last7Days: days,
  );
}

const _categoryColors = {
  'Bread': 0xFFFDE68A,
  'Drinks': 0xFFBFDBFE,
  'Rice': 0xFFFED7AA,
  'Cakes': 0xFFFBCFE8,
  'Noodles': 0xFFFEF3C7,
  'Fast Food': 0xFFFECACA,
  'Healthy': 0xFFBBF7D0,
  'Snacks': 0xFFDDD6FE,
};

String categoryEmoji(String category) => storeCategories
    .firstWhere((c) => c.name == category, orElse: () => storeCategories.first)
    .emoji;

/// Membuat (atau memperbarui) objek Store dari data pendaftaran penjual.
Store buildVendorStore(VendorProfile p, {Store? existing}) {
  final emoji = categoryEmoji(p.category);
  final color = _categoryColors[p.category] ?? 0xFFD1FAE5;
  if (existing != null) {
    return existing.copyWith(
      name: p.storeName,
      category: p.category,
      address: p.address,
      emoji: emoji,
      color: color,
      diets: p.diets,
      phone: p.phone,
    );
  }
  return Store(
    id: vendorStoreId,
    name: p.storeName,
    category: p.category,
    address: p.address,
    emoji: emoji,
    color: color,
    rating: 0,
    reviewCount: 0,
    distanceKm: 1.0,
    // TODO: ganti dengan titik lokasi yang dipilih penjual (map picker / geocoding alamat).
    lat: -7.2690,
    lng: 112.7540,
    packages: [],
    reviews: const [],
    diets: p.diets,
    isVendorStore: true,
    phone: p.phone,
  );
}

class VendorNotifier extends Notifier<VendorState> {
  @override
  VendorState build() => const VendorState();

  /// Mengirim pendaftaran (atau mengirim ulang setelah ditolak). Status menjadi "pending".
  void apply(VendorProfile profile) {
    // TODO: kirim ke API pendaftaran penjual (termasuk unggah foto KTP, selfie, toko).
    state = VendorState(status: VendorStatus.pending, profile: profile);
  }

  /// DEMO: tim verifikasi menyetujui (di aplikasi sungguhan dilakukan admin lewat backend).
  void approve() {
    final p = state.profile;
    if (p == null || state.status != VendorStatus.pending) return;
    ref.read(storesProvider.notifier).upsertStore(buildVendorStore(p));
    state = VendorState(status: VendorStatus.approved, profile: p, payouts: state.payouts);
    ref.read(notificationsProvider.notifier).add(
          channel: 'orders',
          title: 'Your store is verified and live!',
          body: '${p.storeName} is approved. Add your first package to start selling.',
        );
  }

  /// DEMO: tim verifikasi menolak dengan alasan yang jelas, penjual bisa memperbaiki dan kirim ulang.
  void reject(String reason) {
    final p = state.profile;
    if (p == null || state.status != VendorStatus.pending) return;
    state = VendorState(
        status: VendorStatus.rejected, profile: p, rejectionReason: reason);
    ref.read(notificationsProvider.notifier).add(
          channel: 'orders',
          title: 'Your vendor application needs changes',
          body: reason,
        );
  }

  /// DEMO: menarik saldo ke rekening yang terdaftar. Mengembalikan false kalau tidak memenuhi syarat.
  bool withdraw(int amount) {
    final p = state.profile;
    if (p == null || state.status != VendorStatus.approved) return false;
    final available = computeEarnings(
            ref.read(vendorOrdersProvider), state.withdrawn, DateTime.now())
        .available;
    if (amount < minWithdrawal || amount > available) return false;
    final v = p.verification;
    state = state.copyWith(payouts: [
      Payout(amount, DateTime.now(), '${v.bankName} ${v.maskedAccount}'),
      ...state.payouts,
    ]);
    // TODO: panggil API pencairan dana ke rekening penjual.
    return true;
  }

  /// Mengubah data yang aman setelah disetujui (telepon, deskripsi, info diet).
  /// Nama, kategori & alamat dikunci agar toko tidak bisa diganti jadi usaha lain.
  void updateEditable({String? phone, String? description, Set<String>? diets}) {
    final p = state.profile;
    if (p == null) return;
    final updated = p.copyWith(phone: phone, description: description, diets: diets);
    state = VendorState(
        status: state.status, profile: updated, payouts: state.payouts);
    if (state.status == VendorStatus.approved) {
      final existing = ref.read(storesProvider).where((s) => s.id == vendorStoreId);
      ref.read(storesProvider.notifier).upsertStore(buildVendorStore(
            updated,
            existing: existing.isEmpty ? null : existing.first,
          ));
    }
  }
}

final vendorProvider =
    NotifierProvider<VendorNotifier, VendorState>(VendorNotifier.new);

/// Toko milik penjual (null kalau belum disetujui).
final vendorStoreProvider = Provider<Store?>((ref) {
  if (ref.watch(vendorProvider).status != VendorStatus.approved) return null;
  for (final s in ref.watch(storesProvider)) {
    if (s.id == vendorStoreId) return s;
  }
  return null;
});

/// Semua pesanan yang masuk ke toko penjual (dari pelanggan lain maupun akun ini).
final vendorOrdersProvider = Provider<List<Order>>((ref) => ref
    .watch(ordersProvider)
    .where((o) => o.store.id == vendorStoreId)
    .toList());

final earningsProvider = Provider<Earnings>((ref) {
  final orders = ref.watch(vendorOrdersProvider);
  final withdrawn = ref.watch(vendorProvider).withdrawn;
  return computeEarnings(orders, withdrawn, DateTime.now());
});
