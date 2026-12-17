import 'package:flutter/material.dart';

import '../models/product.dart';
import 'product_card.dart';
import 'product_tile.dart';

/// R27 / F6: a list on a phone, a grid from 600 px — decided by
/// LayoutBuilder (the space this widget actually gets), not the screen size.
/// F4: when the user scrolls within [loadMoreExtent] of the end,
/// [onEndReached] asks for the next page.
class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.items,
    required this.onOpen,
    this.onEndReached,
  });

  static const gridBreakpoint = 600.0;
  static const loadMoreExtent = 400.0;

  final List<Product> items;
  final ValueChanged<Product> onOpen;
  final VoidCallback? onEndReached;

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.extentAfter < loadMoreExtent) onEndReached?.call();
    return false; // let RefreshIndicator see the notification too
  }

  Widget _layout(BuildContext context, BoxConstraints box) {
    // AlwaysScrollable → pull-to-refresh works even with 2 items
    const physics = AlwaysScrollableScrollPhysics();
    if (box.maxWidth >= gridBreakpoint) {
      // the cell grows with the system font size (F6: largest font)
      final scale = MediaQuery.textScalerOf(context).scale(1);
      return GridView.builder(
        physics: physics,
        padding: const EdgeInsets.all(12),
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 240,
          mainAxisExtent: 190 + 70 * scale,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: items.length,
        itemBuilder: (_, i) =>
            ProductCard(product: items[i], onTap: () => onOpen(items[i])),
      );
    }
    return ListView.separated(
      physics: physics,
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) =>
          ProductTile(product: items[i], onTap: () => onOpen(items[i])),
    );
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: LayoutBuilder(builder: _layout),
      );
}
