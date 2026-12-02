import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../data/mock_data.dart';
import '../../data/store_filter.dart';
import '../../providers.dart';

void showFilterSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => const FilterSheet(),
  );
}

class FilterSheet extends ConsumerStatefulWidget {
  const FilterSheet({super.key});

  @override
  ConsumerState<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<FilterSheet> {
  late StoreFilter draft;

  @override
  void initState() {
    super.initState();
    draft = ref.read(filterProvider);
  }

  void _set(StoreFilter f) => setState(() => draft = f);

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.85;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
          child: Row(children: [
            const Text('Filters',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const Spacer(),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
              onPressed: () => _set(const StoreFilter()),
              child: const Text('Reset'),
            ),
          ]),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _ChipGroup<SortOption>(
                title: 'Sort by',
                selected: draft.sort,
                options: const [
                  ('Nearest', SortOption.nearest),
                  ('Biggest discount', SortOption.biggestDiscount),
                  ('Top rated', SortOption.topRated),
                  ('Lowest price', SortOption.lowestPrice),
                ],
                onSelected: (v) => _set(draft.copyWith(sort: v)),
              ),
              const _Title('Category'),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final c in storeCategories)
                  FilterChip(
                    label: Text('${c.emoji} ${c.name}'),
                    selected: draft.categories.contains(c.name),
                    showCheckmark: false,
                    selectedColor: AppColors.primaryTint,
                    backgroundColor: Colors.white,
                    onSelected: (on) {
                      final next = {...draft.categories};
                      on ? next.add(c.name) : next.remove(c.name);
                      _set(draft.copyWith(categories: next));
                    },
                  ),
              ]),
              _ChipGroup<int>(
                title: 'Max price',
                selected: draft.maxPrice,
                options: const [
                  ('Any', 0),
                  ('Under Rp10.000', 10000),
                  ('Under Rp15.000', 15000),
                  ('Under Rp25.000', 25000),
                ],
                onSelected: (v) => _set(draft.copyWith(maxPrice: v)),
              ),
              _ChipGroup<double>(
                title: 'Minimum rating',
                selected: draft.minRating,
                options: const [
                  ('Any', 0.0),
                  ('4.0+', 4.0),
                  ('4.5+', 4.5),
                ],
                onSelected: (v) => _set(draft.copyWith(minRating: v)),
              ),
              _ChipGroup<double>(
                title: 'Distance',
                selected: draft.maxDistance,
                options: const [
                  ('Any', 0.0),
                  ('Within 1 km', 1.0),
                  ('Within 2 km', 2.0),
                  ('Within 3 km', 3.0),
                ],
                onSelected: (v) => _set(draft.copyWith(maxDistance: v)),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Only show available'),
                subtitle: const Text('Hide sold-out stores'),
                value: draft.onlyAvailable,
                onChanged: (v) => _set(draft.copyWith(onlyAvailable: v)),
              ),
            ]),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ElevatedButton(
              onPressed: () {
                ref.read(filterProvider.notifier).state = draft;
                Navigator.pop(context);
              },
              child: const Text('Show results'),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Title extends StatelessWidget {
  final String text;
  const _Title(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(text,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
      );
}

class _ChipGroup<T> extends StatelessWidget {
  final String title;
  final List<(String, T)> options;
  final T selected;
  final ValueChanged<T> onSelected;
  const _ChipGroup({
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _Title(title),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final o in options)
          ChoiceChip(
            label: Text(o.$1),
            selected: selected == o.$2,
            showCheckmark: false,
            selectedColor: AppColors.primaryTint,
            backgroundColor: Colors.white,
            onSelected: (_) => onSelected(o.$2),
          ),
      ]),
    ]);
  }
}
