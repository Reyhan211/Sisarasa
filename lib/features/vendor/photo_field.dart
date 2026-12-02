import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme.dart';
import '../profile/profile_widgets.dart';

/// Memilih foto dari kamera (dan galeri kalau [allowGallery]). Mengembalikan path file atau null.
Future<String?> pickPhotoPath(
  BuildContext context, {
  required bool allowGallery,
  bool front = false,
}) async {
  ImageSource source = ImageSource.camera;
  if (allowGallery) {
    final choice = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Take a photo'),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Choose from gallery'),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
        ]),
      ),
    );
    if (choice == null) return null;
    source = choice;
  }
  try {
    final picked = await ImagePicker().pickImage(
      source: source,
      preferredCameraDevice: front ? CameraDevice.front : CameraDevice.rear,
      maxWidth: 1600,
      imageQuality: 80,
    );
    return picked?.path;
  } catch (_) {
    if (context.mounted) showSnack(context, 'The camera is not available.');
    return null;
  }
}

/// Kolom foto. Untuk verifikasi identitas, di rilis hanya kamera (foto langsung) supaya
/// tidak bisa memakai foto curian; di mode debug galeri juga diizinkan untuk uji coba.
/// Untuk foto produk/toko, set [allowGallery] true.
class PhotoField extends StatelessWidget {
  final String label;
  final String hint;
  final String? path;
  final bool useFrontCamera;
  final bool allowGallery;
  final double height;
  final String? errorText;
  final ValueChanged<String?> onChanged;

  const PhotoField({
    super.key,
    required this.label,
    required this.hint,
    required this.path,
    required this.onChanged,
    this.useFrontCamera = false,
    this.allowGallery = kDebugMode,
    this.height = 150,
    this.errorText,
  });

  Future<void> _pick(BuildContext context) async {
    final picked = await pickPhotoPath(context,
        allowGallery: allowGallery, front: useFrontCamera);
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = path != null && path!.isNotEmpty;
    final hasError = errorText != null;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _pick(context),
        child: Container(
          height: height,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasError ? AppColors.error : AppColors.border,
              width: 1.4,
            ),
          ),
          child: hasPhoto
              ? Stack(fit: StackFit.expand, children: [
                  Image.file(File(path!), fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(
                          child: Icon(Icons.broken_image_outlined,
                              color: AppColors.textSecondary))),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: 'Remove photo',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => onChanged(null),
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('Tap to retake',
                          style: TextStyle(color: Colors.white, fontSize: 11.5)),
                    ),
                  ),
                ])
              : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.add_a_photo_outlined,
                      size: 32, color: AppColors.primary),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(hint,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 12.5, color: AppColors.textSecondary)),
                  ),
                ]),
        ),
      ),
      if (hasError)
        Padding(
          padding: const EdgeInsets.only(top: 6, left: 4),
          child: Text(errorText!,
              style: const TextStyle(fontSize: 12.5, color: AppColors.error)),
        ),
    ]);
  }
}
