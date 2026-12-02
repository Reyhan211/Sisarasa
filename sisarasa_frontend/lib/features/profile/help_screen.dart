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
      'Orders must be collected before the pickup window ends. Missed orders expire automatically and are not refundable, so keep Pickup reminders on in Notifications.'
    ),
    (
      'Can I cancel an order?',
      'Yes, within 10 minutes of paying: open Orders, choose your order, then tap Cancel order and your payment is refunded. After that the food is already set aside for you, so the order cannot be cancelled.'
    ),
    (
      'How do I sell my food on SisaRasa?',
      'Open Account and tap Become a vendor. Fill in your store details and submit. Once the team approves it, you can add packages, set prices and pickup times, and manage orders from the Vendor dashboard.'
    ),
    (
      'How do you make sure vendors are real?',
      'Every vendor is verified before going live: we check their KTP with a live selfie, their NIB and business details, a storefront photo, and that payouts go to a bank account in their own name. Payments are released only after pickup is confirmed. If something looks suspicious, tap Report this store on the store page.'
    ),
    (
      'How do I report a problem with an order?',
      'Open the order in Orders and tap Report a problem. Pick a reason, add details if you like, and our team will get back to you within 24 hours.'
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
