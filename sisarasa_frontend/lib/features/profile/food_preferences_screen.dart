import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import 'profile_state.dart';
import 'profile_widgets.dart';

class FoodPreferencesScreen extends ConsumerWidget {
  const FoodPreferencesScreen({super.key});

  static const _diets = [
    'Halal',
    'Vegetarian',
    'Vegan',
    'No seafood',
    'No nuts',
    'No dairy',
    'Low sugar',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return SubPage(
      title: 'Food preferences',
      children: [
        const Text('Dietary needs',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text("Pick any that apply — we'll use them to tailor your Explore feed.",
            style: TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final d in _diets)
            FilterChip(
              label: Text(d),
              selected: s.diets.contains(d),
              onSelected: (_) => notifier.toggleDiet(d),
              showCheckmark: false,
              backgroundColor: Colors.white,
              selectedColor: AppColors.primaryTint,
              side: BorderSide(
                  color: s.diets.contains(d) ? AppColors.primary : AppColors.border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              labelStyle: TextStyle(
                fontWeight: FontWeight.w600,
                color: s.diets.contains(d) ? AppColors.primary : AppColors.text,
              ),
            ),
        ]),
        const SizedBox(height: 28),
        Row(children: [
          const Expanded(
            child: Text('Search radius',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('${s.radiusKm.round()} km',
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.primary)),
          ),
        ]),
        const SizedBox(height: 4),
        const Text('Only show stores within this distance from you.',
            style: TextStyle(color: AppColors.textSecondary)),
        Slider(
          value: s.radiusKm,
          min: 1,
          max: 20,
          divisions: 19,
          label: '${s.radiusKm.round()} km',
          onChanged: notifier.setRadius,
        ),
        const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('1 km', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Text('20 km', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ]),
      ],
    );
  }
}
