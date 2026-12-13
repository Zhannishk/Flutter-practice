import 'package:flutter/material.dart';

import '../models/categories.dart';
import '../models/product.dart';

/// The facts block of the detail screen, including the nested
/// Dimensions object (R13) rendered as its own row.
class ProductFacts extends StatelessWidget {
  const ProductFacts({super.key, required this.product});

  final Product product;

  Widget _row(IconData icon, String title, String? value) => ListTile(
        dense: true,
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(value ?? '—'),
      );

  @override
  Widget build(BuildContext context) => Column(children: [
        _row(Icons.category_outlined, 'Category',
            Categories.label(product.category)),
        _row(Icons.sell_outlined, 'Brand', product.brand),
        _row(Icons.inventory_2_outlined, 'Stock',
            product.inStock ? '${product.stock} left' : 'Out of stock'),
        _row(Icons.local_shipping_outlined, 'Shipping', product.shipping),
        _row(Icons.verified_outlined, 'Warranty', product.warranty),
        _row(Icons.straighten, 'Dimensions', product.dimensions.label),
        if (product.tags.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(spacing: 6, children: [
              for (final t in product.tags) Chip(label: Text('#$t')),
            ]),
          ),
      ]);
}
