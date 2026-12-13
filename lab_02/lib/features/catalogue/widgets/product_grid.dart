import 'package:flutter/material.dart';

import '../models/product.dart';
import 'product_card.dart';
import 'product_tile.dart';

/// R27: a list on a phone, a grid from 600 px — decided by LayoutBuilder
/// (the space this widget actually gets), not by the screen size.
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.items, required this.onOpen});

  static const gridBreakpoint = 600.0;

  final List<Product> items;
  final ValueChanged<Product> onOpen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          // AlwaysScrollable → pull-to-refresh works even with 2 items
          const physics = AlwaysScrollableScrollPhysics();
          if (box.maxWidth >= gridBreakpoint) {
            return GridView.builder(
              physics: physics,
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240,
                childAspectRatio: 0.78,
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
        },
      );
}
