import 'package:flutter/material.dart';

import '../models/wish_status.dart';

/// The filter row over the wishlist: All · Planned · Due soon · Overdue · Bought.
class StatusChips extends StatelessWidget {
  const StatusChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final WishStatus? selected;
  final ValueChanged<WishStatus?> onSelected;

  static String label(WishStatus? s) => switch (s) {
        null => 'All',
        WishStatus.planned => 'Planned',
        WishStatus.dueSoon => 'Due soon',
        WishStatus.overdue => 'Overdue',
        WishStatus.bought => 'Bought',
      };

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(children: [
          for (final s in <WishStatus?>[null, ...WishStatus.values])
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(label(s)),
                selected: s == selected,
                onSelected: (_) => onSelected(s),
              ),
            ),
        ]),
      );
}
