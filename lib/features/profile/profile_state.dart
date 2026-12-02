import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Data profil pengguna (sementara disimpan di memori; nanti sambungkan ke API).
class UserProfile {
  final String name;
  final String email;
  final String phone;

  const UserProfile({required this.name, required this.email, this.phone = ''});

  UserProfile copyWith({String? name, String? email, String? phone}) =>
      UserProfile(
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
      );

  String get initial => name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
}

class ProfileNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() =>
      const UserProfile(name: 'SisaRasa User', email: 'user@email.com');

  void save(UserProfile profile) => state = profile;
}

final profileProvider =
    NotifierProvider<ProfileNotifier, UserProfile>(ProfileNotifier.new);

class SavedAddress {
  final String id;
  final String label;
  final String detail;
  const SavedAddress(this.id, this.label, this.detail);
}

/// Semua pengaturan aplikasi dalam satu state.
class AppSettings {
  final Map<String, bool> notifications;
  final double radiusKm;
  final Set<String> diets;
  final String language;
  final String defaultPayment;
  final List<SavedAddress> addresses;
  final String defaultAddressId;

  const AppSettings({
    required this.notifications,
    required this.radiusKm,
    required this.diets,
    required this.language,
    required this.defaultPayment,
    required this.addresses,
    required this.defaultAddressId,
  });

  AppSettings copyWith({
    Map<String, bool>? notifications,
    double? radiusKm,
    Set<String>? diets,
    String? language,
    String? defaultPayment,
    List<SavedAddress>? addresses,
    String? defaultAddressId,
  }) =>
      AppSettings(
        notifications: notifications ?? this.notifications,
        radiusKm: radiusKm ?? this.radiusKm,
        diets: diets ?? this.diets,
        language: language ?? this.language,
        defaultPayment: defaultPayment ?? this.defaultPayment,
        addresses: addresses ?? this.addresses,
        defaultAddressId: defaultAddressId ?? this.defaultAddressId,
      );

  SavedAddress? get defaultAddress {
    for (final a in addresses) {
      if (a.id == defaultAddressId) return a;
    }
    return null;
  }
}

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings(
        notifications: {
          'orders': true,
          'pickup': true,
          'nearby': true,
          'promo': false,
          'email': false,
        },
        radiusKm: 5,
        diets: {},
        language: 'English',
        defaultPayment: 'GoPay',
        addresses: [
          SavedAddress('a1', 'Home', 'Gubeng, Surabaya'),
          SavedAddress('a2', 'Campus', 'Kampus C Unair, Mulyorejo, Surabaya'),
        ],
        defaultAddressId: 'a1',
      );

  void setNotification(String key, bool value) =>
      state = state.copyWith(notifications: {...state.notifications, key: value});

  void setRadius(double km) => state = state.copyWith(radiusKm: km);

  void toggleDiet(String diet) {
    final next = {...state.diets};
    next.contains(diet) ? next.remove(diet) : next.add(diet);
    state = state.copyWith(diets: next);
  }

  void setLanguage(String v) => state = state.copyWith(language: v);

  void setPayment(String v) => state = state.copyWith(defaultPayment: v);

  void addAddress(String label, String detail) {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    state = state.copyWith(
      addresses: [...state.addresses, SavedAddress(id, label, detail)],
      defaultAddressId: state.addresses.isEmpty ? id : null,
    );
  }

  void removeAddress(String id) {
    final next = state.addresses.where((a) => a.id != id).toList();
    state = state.copyWith(
      addresses: next,
      defaultAddressId: state.defaultAddressId == id
          ? (next.isEmpty ? '' : next.first.id)
          : null,
    );
  }

  void setDefaultAddress(String id) =>
      state = state.copyWith(defaultAddressId: id);
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
