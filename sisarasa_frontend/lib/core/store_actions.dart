import 'package:flutter/material.dart';
import '../data/models.dart';
import 'launcher.dart';
import 'theme.dart';

/// Tombol cepat untuk toko: petunjuk arah (Google Maps), telepon, dan WhatsApp.
class StoreActions extends StatelessWidget {
  final Store store;
  const StoreActions({super.key, required this.store});

  Future<void> _run(BuildContext context, Future<bool> Function() action, String what) async {
    final ok = await action();
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text("Couldn't open $what on this device."),
          behavior: SnackBarBehavior.floating,
        ));
    }
  }

  Widget _button(IconData icon, String label, VoidCallback onTap) => OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final phone = store.phone;
    return Wrap(spacing: 8, runSpacing: 8, children: [
      _button(Icons.directions_outlined, 'Directions',
          () => _run(context, () => openDirections(store.lat, store.lng), 'Maps')),
      if (phone != null && phone.isNotEmpty) ...[
        _button(Icons.call_outlined, 'Call',
            () => _run(context, () => callPhone(phone), 'the phone app')),
        _button(
            Icons.chat_bubble_outline,
            'WhatsApp',
            () => _run(
                context,
                () => openWhatsApp(phone, text: 'Hello ${store.name}, I have a question about my SisaRasa order.'),
                'WhatsApp')),
      ],
    ]);
  }
}
