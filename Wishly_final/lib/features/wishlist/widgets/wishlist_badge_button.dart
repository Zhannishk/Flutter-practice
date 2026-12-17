import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/routes.dart';
import '../state/wishlist_notifier.dart';

/// The wishlist button with a counter badge (R18, defence task 9).
class WishlistBadgeButton extends StatelessWidget {
  const WishlistBadgeButton({super.key});

  @override
  Widget build(BuildContext context) {
    // select, not watch: WishlistNotifier notifies on loading, saving,
    // deleting… but this small widget only cares about the COUNT, so it
    // rebuilds only when the number actually changes.
    final count = context.select<WishlistNotifier, int>((w) => w.count);
    return IconButton(
      tooltip: 'My wishlist',
      onPressed: () => Navigator.pushNamed(context, Routes.wishlist),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.favorite_outline),
      ),
    );
  }
}
