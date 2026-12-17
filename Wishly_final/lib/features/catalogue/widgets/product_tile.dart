import 'package:flutter/material.dart';

import '../models/product.dart';
import 'price_text.dart';
import 'product_thumb.dart';

/// One row of the catalogue list (phones, < 600 px).
class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ProductThumb(url: product.thumbnail),
        ),
        title:
            Text(product.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
            '${product.brand ?? product.category} · ★ ${product.rating.toStringAsFixed(1)}'),
        trailing: PriceText(product: product),
      );
}
