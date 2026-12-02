import 'package:flutter/material.dart';
import '../../core/theme.dart';
import 'profile_widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _terms =
      'By using SisaRasa you agree to collect your orders only within the stated pickup window and to use the app for personal, non-commercial purposes.\n\n'
      'Stores are responsible for the quality and safety of the food they list. SisaRasa acts as a marketplace that connects you with those stores.\n\n'
      'Paid orders cannot be cancelled once confirmed. Orders that are not collected before the pickup window ends will expire.\n\n'
      '(Placeholder text for the course project — replace with your final terms.)';

  static const _privacy =
      'We only collect the information needed to run the app: your name, email, phone number, saved addresses and order history.\n\n'
      'Your location is used to show nearby stores and is never sold to third parties.\n\n'
      'You can edit your information at any time in Account → Edit profile.\n\n'
      '(Placeholder text for the course project — replace with your final policy.)';

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: 'About',
      children: [
        const SizedBox(height: 16),
        Center(
          child: Container(
            width: 84,
            height: 84,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(24)),
            child: const Text('🥐', style: TextStyle(fontSize: 42)),
          ),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text('SisaRasa',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 4),
        const Center(
          child: Text('Version 1.0.0',
              style: TextStyle(color: AppColors.textSecondary)),
        ),
        const SizedBox(height: 16),
        const Text(
          'SisaRasa connects you with nearby stores that have surplus food at the end of the day. Eat well, spend less, and help reduce food waste.',
          textAlign: TextAlign.center,
          style: TextStyle(height: 1.5, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 28),
        SettingsGroup(children: [
          SettingsTile(
            icon: Icons.description_outlined,
            title: 'Terms of Service',
            onTap: () => showInfoSheet(context, 'Terms of Service', _terms),
          ),
          SettingsTile(
            icon: Icons.privacy_tip_outlined,
            color: const Color(0xFF2563EB),
            title: 'Privacy Policy',
            onTap: () => showInfoSheet(context, 'Privacy Policy', _privacy),
          ),
          SettingsTile(
            icon: Icons.code,
            color: AppColors.textSecondary,
            title: 'Open-source licenses',
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'SisaRasa',
              applicationVersion: '1.0.0',
            ),
          ),
        ]),
      ],
    );
  }
}
