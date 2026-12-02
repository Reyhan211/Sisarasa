import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../profile/profile_widgets.dart';
import 'vendor_state.dart';

/// Pusat bantuan khusus penjual: komisi, pembayaran, kebijakan, dan kontak support.
class VendorHelpScreen extends StatelessWidget {
  const VendorHelpScreen({super.key});

  static List<(String, String)> get _faqs => [
        (
          'How much does SisaRasa charge?',
          'There is no listing fee. We take a ${(platformFeeRate * 100).round()}% platform fee from each sale, and you keep the rest.'
        ),
        (
          'When do I get paid?',
          'Money from an order is held until the customer picks it up. After that it becomes available balance. You can withdraw from the Earnings tab (minimum ${rupiah(minWithdrawal)}) to the bank account in your own name, and it arrives in 1–2 business days.'
        ),
        (
          'What if a customer does not show up?',
          'The order expires after the pickup window ends and you are still paid for it. The food stays with you, so consider a smaller quantity if no-shows are common.'
        ),
        (
          'What if I cannot fulfil an order?',
          'Open the order and tap Reject. The customer is refunded automatically and the stock returns to your package. Please reject only when really necessary, because repeated rejections can affect your store.'
        ),
        (
          'Can customers order after my pickup time ends?',
          'No. A package closes for orders when its pickup window ends. Turn on "Repeat every day" and its stock is restored each new day.'
        ),
        (
          'Why are my store name and address locked?',
          'They were verified when you registered, which protects customers from fake stores. To change them, contact support and we will re-verify your store.'
        ),
        (
          'Why was my application rejected?',
          'The reason is shown on your application page. Fix it and resubmit. Common reasons are a blurry ID photo, a selfie that does not match the ID, or a bank account name that differs from the KTP.'
        ),
        (
          'Tips for a great store page',
          'Add a clear store photo, pin your exact location on the map, set your opening hours, add package photos, and reply to reviews. Stores with photos and replies get more orders.'
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: 'Vendor help',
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
                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                  children: [
                    Text(_faqs[i].$2,
                        style: const TextStyle(height: 1.5, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              if (i < _faqs.length - 1) const Divider(height: 1, color: AppColors.border),
            ],
          ]),
        ),
        const SizedBox(height: 24),
        SettingsGroup(title: 'Contact vendor support', children: [
          SettingsTile(
            icon: Icons.mail_outline,
            title: 'Email',
            subtitle: 'vendors@sisarasa.id',
            trailing: const Icon(Icons.copy_rounded, size: 18, color: AppColors.textSecondary),
            onTap: () {
              Clipboard.setData(const ClipboardData(text: 'vendors@sisarasa.id'));
              showSnack(context, 'Email address copied');
            },
          ),
          SettingsTile(
            icon: Icons.chat_bubble_outline,
            color: const Color(0xFF16A34A),
            title: 'WhatsApp',
            subtitle: '+62 812-0000-0001',
            trailing: const Icon(Icons.copy_rounded, size: 18, color: AppColors.textSecondary),
            onTap: () {
              Clipboard.setData(const ClipboardData(text: '+6281200000001'));
              showSnack(context, 'Number copied');
            },
          ),
        ]),
      ],
    );
  }
}
