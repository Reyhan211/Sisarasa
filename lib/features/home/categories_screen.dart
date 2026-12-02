import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../data/mock_data.dart';
import '../../providers.dart';

/// Halaman "See All" kategori: semua kategori dalam bentuk grid.
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stores = ref.watch(visibleStoresProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('All Categories')),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 20,
          crossAxisSpacing: 12,
          childAspectRatio: 0.78,
        ),
        itemCount: storeCategories.length,
        itemBuilder: (_, i) {
          final c = storeCategories[i];
          final count = stores.where((s) => s.category == c.name).length;
          return GestureDetector(
            onTap: () =>
                context.push('/category/${Uri.encodeComponent(c.name)}'),
            child: Column(children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.primaryTint,
                child: Text(c.emoji, style: const TextStyle(fontSize: 34)),
              ),
              const SizedBox(height: 8),
              Text(c.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('$count ${count == 1 ? 'store' : 'stores'}',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12)),
            ]),
          );
        },
      ),
    );
  }
}
