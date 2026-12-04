import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/models.dart';

/// Path file di perangkat (foto yang dipilih dari kamera/galeri), bukan aset atau URL.
bool isLocalPhotoPath(String p) =>
    p.startsWith('/') || RegExp(r'^[A-Za-z]:[\\/]').hasMatch(p);

/// Foto toko dengan cadangan emoji.
///
/// Urutan: `store.photo` (URL atau path aset) -> `assets/images/stores/<id>.jpg`
/// -> `assets/images/stores/<id>.png` -> emoji + warna toko.
/// Jadi cukup taruh file bernama `s1.jpg`, `s2.jpg`, dst. di folder
/// `assets/images/stores/` tanpa mengubah kode.
///
/// Widget ini mengisi ruang induknya (pakai di dalam Positioned.fill / Container ber-ukuran).
class StorePhoto extends StatelessWidget {
  final Store store;
  final double emojiSize;
  final BorderRadius? radius;
  const StorePhoto({
    super.key,
    required this.store,
    this.emojiSize = 48,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: Color(store.color),
      child: Center(child: Text(store.emoji, style: TextStyle(fontSize: emojiSize))),
    );

    Widget image;
    final photo = store.photo;
    if (photo != null && isLocalPhotoPath(photo)) {
      image = Image.file(
        File(photo),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    } else if (photo != null && photo.startsWith('http')) {
      image = Image.network(
        photo,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    } else {
      final base = photo ?? 'assets/images/stores/${store.id}';
      final hasExt = photo != null;
      image = Image.asset(
        hasExt ? base : '$base.jpg',
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => hasExt
            ? const SizedBox.shrink()
            : Image.asset(
                '$base.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
      );
    }

    final stack = Stack(fit: StackFit.expand, children: [fallback, image]);
    return radius == null ? stack : ClipRRect(borderRadius: radius!, child: stack);
  }
}

/// Foto paket makanan. Urutan: `package.photo` (path file / URL / path aset)
/// -> `assets/images/packages/<id>.jpg` -> `.png` -> tidak menampilkan apa-apa.
/// Jadi cukup taruh `p1.jpg`, `p2.jpg`, dst. di folder `assets/images/packages/`.
///
/// Kalau tidak ada foto, widget ini tidak memakai ruang sama sekali (padding ikut hilang).
class PackagePhoto extends StatelessWidget {
  final FoodPackage package;
  final double height;
  final double? width; // null = selebar induknya
  final double radius;
  final EdgeInsets padding;
  const PackagePhoto({
    super.key,
    required this.package,
    required this.height,
    this.width,
    this.radius = 12,
    this.padding = EdgeInsets.zero,
  });

  /// Daftar aset aplikasi, dimuat sekali lalu disimpan.
  static Set<String>? _assets;
  static Future<Set<String>> _loadAssets() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    return _assets = manifest.listAssets().toSet();
  }

  /// Sumber foto yang pasti ada tanpa perlu cek aset (file lokal, URL, atau path aset eksplisit).
  String? _direct() {
    final p = package.photo;
    if (p == null || p.isEmpty) return null;
    return (isLocalPhotoPath(p) || p.startsWith('http') || p.startsWith('assets/')) ? p : null;
  }

  String? _pick(Set<String> assets) {
    for (final ext in const ['jpg', 'png']) {
      final path = 'assets/images/packages/${package.id}.$ext';
      if (assets.contains(path)) return path;
    }
    return null;
  }

  Widget _image(String src) {
    final Widget image;
    if (isLocalPhotoPath(src)) {
      image = Image.file(File(src),
          width: width, height: height, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => SizedBox(width: width, height: height));
    } else if (src.startsWith('http')) {
      image = Image.network(src,
          width: width, height: height, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => SizedBox(width: width, height: height));
    } else {
      image = Image.asset(src,
          width: width, height: height, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => SizedBox(width: width, height: height));
    }
    return Padding(
      padding: padding,
      child: ClipRRect(borderRadius: BorderRadius.circular(radius), child: image),
    );
  }

  @override
  Widget build(BuildContext context) {
    final direct = _direct();
    if (direct != null) return _image(direct);

    final cached = _assets;
    if (cached != null) {
      final path = _pick(cached);
      return path == null ? const SizedBox.shrink() : _image(path);
    }

    return FutureBuilder<Set<String>>(
      future: _loadAssets(),
      builder: (context, snapshot) {
        final assets = snapshot.data;
        final path = assets == null ? null : _pick(assets);
        return path == null ? const SizedBox.shrink() : _image(path);
      },
    );
  }
}
