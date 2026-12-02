import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import 'profile_state.dart';
import 'profile_widgets.dart';

class PaymentMethodsScreen extends ConsumerWidget {
  const PaymentMethodsScreen({super.key});

  static const _methods = [
    ('GoPay', 'E-wallet', Color(0xFF00AA13)),
    ('OVO', 'E-wallet', Color(0xFF4C2A86)),
    ('DANA', 'E-wallet', Color(0xFF118EEA)),
    ('QRIS', 'Scan any QR payment', Color(0xFFDC2626)),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(settingsProvider).defaultPayment;
    return SubPage(
      title: 'Payment methods',
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Text('Choose your default method. You can still change it at checkout.',
              style: TextStyle(color: AppColors.textSecondary)),
        ),
        for (final (name, sub, color) in _methods)
          GestureDetector(
            onTap: () => ref.read(settingsProvider.notifier).setPayment(name),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: selected == name ? AppColors.primaryTint : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: selected == name ? AppColors.primary : AppColors.border),
              ),
              child: Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(name.substring(0, 1),
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800, color: color)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    Text(sub,
                        style: const TextStyle(
                            fontSize: 12.5, color: AppColors.textSecondary)),
                  ]),
                ),
                if (selected == name)
                  const Icon(Icons.check_circle, color: AppColors.primary)
                else
                  const Icon(Icons.radio_button_unchecked,
                      color: AppColors.textSecondary),
              ]),
            ),
          ),
      ],
    );
  }
}
