import 'dart:io';

import 'package:flutter/material.dart';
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
