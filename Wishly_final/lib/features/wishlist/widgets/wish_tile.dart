import 'package:flutter/material.dart';

import '../../catalogue/widgets/product_thumb.dart';
import '../models/wish.dart';
import '../models/wish_status.dart';

/// One row of "My wishlist". The menu offers Edit and Delete.
class WishTile extends StatelessWidget {
  const WishTile({
    super.key,
    required this.wish,
    required this.now,
    required this.deleting,
    required this.onEdit,
    required this.onDelete,
  });

  final Wish wish;
  final DateTime now;
  final bool deleting;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, color) = switch (wish.status(now)) {
      WishStatus.bought => (Icons.check_circle, Colors.green),
      WishStatus.overdue => (Icons.error_outline, scheme.error),
      WishStatus.dueSoon => (Icons.schedule, Colors.orange),
      WishStatus.planned => (Icons.favorite, scheme.primary),
    };
    return ListTile(
      onTap: onEdit,
      // the product picture with the status as a small badge on its corner
      leading: SizedBox.square(
        dimension: 56,
        child: Stack(clipBehavior: Clip.none, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: ProductThumb(url: wish.thumbnail ?? ''),
          ),
          Positioned(
            right: -4,
            bottom: -4,
            child: CircleAvatar(
              radius: 11,
              backgroundColor: scheme.surface,
              child: Icon(icon, color: color, size: 18),
            ),
          ),
        ]),
      ),
      title: Text(wish.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '\$${wish.price.toStringAsFixed(2)} → target \$${wish.targetPrice.toStringAsFixed(2)}'
        '${wish.isGoodDeal ? ' ✓' : ''}\n'
        '${wish.priority.label} priority · ${wish.statusLabel(now)}',
      ),
      isThreeLine: true,
      trailing: deleting
          ? const SizedBox.square(
              dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  onEdit();
                } else {
                  onDelete();
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
    );
  }
}
