import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String label, {VoidCallback? onTap, Color? color}) =>
        ListTile(
          leading: Icon(icon, color: color ?? AppColors.text),
          title: Text(label, style: TextStyle(color: color)),
          trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          onTap: onTap ?? () {},
        );

    return SafeArea(
      child: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Account',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 20),
        Row(children: [
          const CircleAvatar(
            radius: 32,
            backgroundColor: AppColors.primaryTint,
            child: Icon(Icons.person, size: 36, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('SisaRasa User',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            Text('user@email.com', style: TextStyle(color: AppColors.textSecondary)),
          ]),
        ]),
        const SizedBox(height: 24),
        Container(
          decoration: cardDecoration(),
          child: Column(children: [
            item(Icons.edit_outlined, 'Edit profile'),
            item(Icons.notifications_none, 'Notifications'),
            item(Icons.help_outline, 'Help'),
            item(Icons.logout, 'Log out',
                color: AppColors.error, onTap: () => context.go('/login')),
          ]),
        ),
      ]),
    );
  }
}
