import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../profile/profile_widgets.dart';
import '../store/review_sheet.dart';
import 'vendor_state.dart';

/// Penjual melihat dan membalas ulasan pelanggan.
class VendorReviewsScreen extends ConsumerStatefulWidget {
  const VendorReviewsScreen({super.key});

  @override
  ConsumerState<VendorReviewsScreen> createState() => _VendorReviewsScreenState();
}

class _VendorReviewsScreenState extends ConsumerState<VendorReviewsScreen> {
  bool _needsReplyOnly = false;

  void _replySheet(Review r) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => _ReplySheet(review: r),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(vendorStoreProvider);
    if (store == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Reviews')),
        body: const Center(child: Text('Your store is not live yet.')),
      );
    }
    final needsReply = store.reviews.where((r) => r.reply == null).length;
    final shown = _needsReplyOnly
        ? store.reviews.where((r) => r.reply == null).toList()
        : store.reviews;

    return Scaffold(
      appBar: AppBar(title: const Text('Reviews')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(),
          child: Row(children: [
            Text(store.reviewCount == 0 ? '–' : store.rating.toStringAsFixed(1),
                style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800)),
            const SizedBox(width: 16),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              StarRow(rating: store.rating, size: 22),
              const SizedBox(height: 4),
              Text('${store.reviewCount} reviews',
                  style: const TextStyle(color: AppColors.textSecondary)),
            ]),
          ]),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, children: [
          ChoiceChip(
            label: const Text('All'),
            selected: !_needsReplyOnly,
            showCheckmark: false,
            onSelected: (_) => setState(() => _needsReplyOnly = false),
            selectedColor: AppColors.primaryTint,
          ),
          ChoiceChip(
            label: Text('Needs reply ($needsReply)'),
            selected: _needsReplyOnly,
            showCheckmark: false,
            onSelected: (_) => setState(() => _needsReplyOnly = true),
            selectedColor: AppColors.primaryTint,
          ),
        ]),
        const SizedBox(height: 12),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 32),
            child: Center(
              child: Text(
                  _needsReplyOnly ? 'All caught up!' : 'No reviews yet. They appear after customers pick up.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary)),
            ),
          ),
        for (final r in shown) ...[
          ReviewCard(review: r),
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(children: [
              TextButton.icon(
                onPressed: r.id == null ? null : () => _replySheet(r),
                icon: Icon(r.reply == null ? Icons.reply : Icons.edit_outlined, size: 18),
                label: Text(r.reply == null ? 'Reply' : 'Edit reply'),
              ),
              if (r.reply != null)
                TextButton(
                  onPressed: () {
                    ref.read(storesProvider.notifier).deleteReply(vendorStoreId, r.id!);
                    showSnack(context, 'Reply deleted');
                  },
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  child: const Text('Delete reply'),
                ),
            ]),
          ),
        ],
        const SizedBox(height: 8),
        const Text('DEMO CONTROLS',
            style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        // Di aplikasi sungguhan ulasan datang dari pelanggan yang sudah mengambil pesanan.
        OutlinedButton.icon(
          onPressed: () {
            ref.read(storesProvider.notifier).simulateReview(vendorStoreId);
            showSnack(context, 'A customer left a new review');
          },
          icon: const Icon(Icons.rate_review_outlined),
          label: const Text('Simulate: customer review'),
        ),
      ]),
    );
  }
}

/// Sheet balasan. Controller dimiliki dan di-dispose oleh State-nya sendiri,
/// supaya aman selama animasi menutup sheet.
class _ReplySheet extends ConsumerStatefulWidget {
  final Review review;
  const _ReplySheet({required this.review});

  @override
  ConsumerState<_ReplySheet> createState() => _ReplySheetState();
}

class _ReplySheetState extends ConsumerState<_ReplySheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.review.reply ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _post() {
    final r = widget.review;
    final text = _controller.text.trim();
    if (text.isEmpty || r.id == null) return;
    ref.read(storesProvider.notifier).replyToReview(vendorStoreId, r.id!, text);
    showSnack(context, 'Reply posted');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.review;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(r.reply == null ? 'Reply to ${r.name}' : 'Edit your reply',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('"${r.comment.isEmpty ? '${r.rating} stars' : r.comment}"',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            maxLines: 4,
            maxLength: 300,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
                hintText: 'Thank them, or explain what happened. Be polite and helpful.'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _post, child: const Text('Post reply')),
        ],
      ),
    );
  }
}
