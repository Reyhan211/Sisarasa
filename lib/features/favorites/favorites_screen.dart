import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../providers.dart';
import '../home/store_card.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favIds = ref.watch(favoritesProvider);
    final stores =
        ref.watch(storesProvider).where((s) => favIds.contains(s.id)).toList();

    return SafeArea(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text('Favorit',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        ),
        Expanded(
          child: stores.isEmpty
              ? const Center(
                  child: Text('Belum ada toko favorit',
                      style: TextStyle(color: AppColors.textSecondary)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: stores.length,
                  itemBuilder: (_, i) => StoreCard(store: stores[i]),
                ),
        ),
      ]),
    );
  }
}
