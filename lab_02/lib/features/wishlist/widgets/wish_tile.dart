import 'package:flutter/material.dart';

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
      WishStatus.planned => (Icons.favorite_border, scheme.primary),
    };
    return ListTile(
      onTap: onEdit,
      leading: Icon(icon, color: color),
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
