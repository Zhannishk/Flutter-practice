import 'package:flutter/material.dart';

import '../models/product.dart';
import 'price_text.dart';
import 'product_thumb.dart';

/// One cell of the catalogue grid (tablets / wide windows, ≥ 600 px).
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) =>
                    ProductThumb(url: product.thumbnail, size: box.maxWidth),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.title,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    PriceText(product: product),
                  ]),
            ),
          ]),
        ),
      );
}
