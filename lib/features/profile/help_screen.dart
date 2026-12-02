import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme.dart';
import 'profile_widgets.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _faqs = [
    (
      'How does SisaRasa work?',
      'Stores list their surplus food at a discount. Pick a package, pay in the app, then show your order QR code at the store during the pickup window.'
    ),
    (
      'What if I miss the pickup time?',
      'Orders must be collected within the pickup window shown on the package. Missed orders expire and are not refundable, so set a pickup reminder in Notifications.'
    ),
    (
      'Can I cancel an order?',
      'Because surplus food is prepared for you right away, paid orders cannot be cancelled. Contact support if the store could not fulfil your order.'
    ),
    (
      'Which payment methods are supported?',
      'GoPay, OVO, DANA and QRIS. You can set a default in Account → Payment methods.'
    ),
    (
      'How is "CO₂ avoided" calculated?',
      'It is an estimate of roughly 2.5 kg of CO₂ saved for every meal rescued from going to waste.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: 'Help center',
      children: [
        const Text('Frequently asked',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Material(
          color: Colors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Column(children: [
            for (var i = 0; i < _faqs.length; i++) ...[
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  title: Text(_faqs[i].$1,
                      style: const TextStyle(
                          fontSize: 14.5, fontWeight: FontWeight.w600)),
                  children: [
                    Text(_faqs[i].$2,
                        style: const TextStyle(
                            height: 1.5, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              if (i < _faqs.length - 1)
                const Divider(height: 1, color: AppColors.border),
            ],
          ]),
        ),
        const SizedBox(height: 24),
        SettingsGroup(title: 'Still need help?', children: [
          SettingsTile(
            icon: Icons.mail_outline,
            title: 'Email support',
            subtitle: 'support@sisarasa.id',
            trailing: const Icon(Icons.copy_rounded,
                size: 18, color: AppColors.textSecondary),
            onTap: () {
              Clipboard.setData(const ClipboardData(text: 'support@sisarasa.id'));
              showSnack(context, 'Email address copied');
            },
          ),
          SettingsTile(
            icon: Icons.chat_bubble_outline,
            color: const Color(0xFF16A34A),
            title: 'WhatsApp',
            subtitle: '+62 812-0000-0000',
            trailing: const Icon(Icons.copy_rounded,
                size: 18, color: AppColors.textSecondary),
            onTap: () {
              Clipboard.setData(const ClipboardData(text: '+6281200000000'));
              showSnack(context, 'Number copied');
            },
          ),
        ]),
      ],
    );
  }
}
