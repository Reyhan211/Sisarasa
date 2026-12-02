import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../profile/profile_state.dart';
import '../profile/profile_widgets.dart';

/// Kalau true, hanya pengguna yang punya pesanan SELESAI di toko itu yang bisa mengulas
/// (mencegah review palsu). Ubah ke false untuk mengizinkan semua orang mengulas.
const kRequireCompletedOrder = true;

enum ReviewSort { newest, highest, lowest }

/// Mengurutkan ulasan. "Newest" mempertahankan urutan asli (ulasan baru ada di depan).
List<Review> sortReviews(List<Review> reviews, ReviewSort sort) {
  if (sort == ReviewSort.newest) return reviews;
  final indexed = reviews.asMap().entries.toList();
  indexed.sort((a, b) {
    final c = sort == ReviewSort.highest
        ? b.value.rating.compareTo(a.value.rating)
        : a.value.rating.compareTo(b.value.rating);
    return c != 0 ? c : a.key.compareTo(b.key); // stabil
  });
  return [for (final e in indexed) e.value];
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String reviewDateLabel(DateTime d) {
  final now = DateTime.now();
  if (d.year == now.year && d.month == now.month && d.day == now.day) return 'Today';
  return '${d.day} ${_months[d.month - 1]} ${d.year}';
}

/// Baris bintang untuk menampilkan rating (mendukung setengah bintang).
class StarRow extends StatelessWidget {
  final double rating;
  final double size;
  const StarRow({super.key, required this.rating, this.size = 16});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 1; i <= 5; i++)
        Icon(
          rating >= i
              ? Icons.star_rounded
              : rating >= i - 0.5
                  ? Icons.star_half_rounded
                  : Icons.star_outline_rounded,
          size: size,
          color: AppColors.accent,
        ),
    ]);
  }
}

class ReviewCard extends StatelessWidget {
  final Review review;

  /// Kalau diisi (ulasan milik pengguna), muncul menu Edit / Delete.
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  const ReviewCard({super.key, required this.review, this.onEdit, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final name = review.name.trim();
    final hasMenu = review.mine && (onEdit != null || onDelete != null);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: cardDecoration(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primaryTint,
            child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.primary)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Text(name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                if (review.mine) ...[
                  const SizedBox(width: 6),
                  const Text('You',
                      style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary)),
                ],
              ]),
              if (review.date != null)
                Text(reviewDateLabel(review.date!),
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
            ]),
          ),
          StarRow(rating: review.rating.toDouble()),
          if (hasMenu)
            PopupMenuButton<String>(
              tooltip: 'Review options',
              icon: const Icon(Icons.more_vert, size: 20, color: AppColors.textSecondary),
              onSelected: (v) {
                if (v == 'edit') onEdit?.call();
                if (v == 'delete') onDelete?.call();
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete', style: TextStyle(color: AppColors.error))),
              ],
            ),
        ]),
        if (review.tags.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final t in review.tags)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(t,
                    style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary)),
              ),
          ]),
        ],
        if (review.comment.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(review.comment,
              style: const TextStyle(height: 1.4, color: AppColors.textSecondary)),
        ],
        if (review.reply != null) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [
                Icon(Icons.storefront, size: 16, color: AppColors.primary),
                SizedBox(width: 6),
                Text('Reply from the store',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary)),
              ]),
              const SizedBox(height: 4),
              Text(review.reply!, style: const TextStyle(height: 1.4)),
            ]),
          ),
        ],
      ]),
    );
  }
}

/// Bottom sheet menulis ulasan. Kalau [existing] diisi, sheet dipakai untuk mengedit.
Future<void> showReviewSheet(
  BuildContext context, {
  required Store store,
  Order? order,
  Review? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (_) => _ReviewSheet(store: store, order: order, existing: existing),
  );
}

class _ReviewSheet extends ConsumerStatefulWidget {
  final Store store;
  final Order? order;
  final Review? existing;
  const _ReviewSheet({required this.store, this.order, this.existing});

  @override
  ConsumerState<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<_ReviewSheet> {
  static const _labels = ['Poor', 'Fair', 'Good', 'Very good', 'Excellent'];
  static const _tagOptions = [
    'Fresh',
    'Big portion',
    'Easy pickup',
    'Good value',
    'Friendly staff',
    'On time',
  ];

  late final TextEditingController _comment;
  late final Set<String> _tags;
  late int _rating;

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _comment = TextEditingController(text: e?.comment ?? '');
    _tags = {...?e?.tags};
    _rating = e?.rating ?? 0;
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _submit() {
    if (_rating == 0) return;
    final stores = ref.read(storesProvider.notifier);
    final tags = _tagOptions.where(_tags.contains).toList();

    if (_editing) {
      stores.updateReview(
        widget.store.id,
        widget.existing!.copyWith(
          rating: _rating,
          comment: _comment.text.trim(),
          tags: tags,
        ),
      );
      showSnack(context, 'Review updated');
    } else {
      final now = DateTime.now();
      stores.addReview(
        widget.store.id,
        Review(
          ref.read(profileProvider).name,
          _rating,
          _comment.text.trim(),
          id: now.microsecondsSinceEpoch.toString(),
          tags: tags,
          orderId: widget.order?.id,
          date: now,
          mine: true,
        ),
      );
      if (widget.order != null) {
        ref.read(ordersProvider.notifier).setReviewed(widget.order!.id, true);
      }
      showSnack(context, 'Thanks for your review!');
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_editing ? 'Edit your review' : 'Rate your experience',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(widget.store.name,
                style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  tooltip: '$i star${i > 1 ? 's' : ''}',
                  iconSize: 38,
                  onPressed: () => setState(() => _rating = i),
                  icon: Icon(
                    i <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: i <= _rating ? AppColors.accent : const Color(0xFFD1D5DB),
                  ),
                ),
            ]),
            Center(
              child: Text(
                _rating == 0 ? 'Tap a star to rate' : _labels[_rating - 1],
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: _rating == 0 ? AppColors.textSecondary : AppColors.text,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('What went well?',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final t in _tagOptions)
                FilterChip(
                  label: Text(t),
                  selected: _tags.contains(t),
                  showCheckmark: false,
                  onSelected: (v) => setState(() {
                    v ? _tags.add(t) : _tags.remove(t);
                  }),
                  backgroundColor: Colors.white,
                  selectedColor: AppColors.primaryTint,
                  side: BorderSide(
                      color: _tags.contains(t) ? AppColors.primary : AppColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _tags.contains(t) ? AppColors.primary : AppColors.text,
                  ),
                ),
            ]),
            const SizedBox(height: 16),
            TextField(
              controller: _comment,
              maxLines: 4,
              maxLength: 300,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Tell others about the food and pickup (optional)',
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _rating == 0 ? null : _submit,
              child: Text(_editing ? 'Save changes' : 'Submit review'),
            ),
          ],
        ),
      ),
    );
  }
}
