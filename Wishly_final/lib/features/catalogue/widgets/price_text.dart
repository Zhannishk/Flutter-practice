import 'package:flutter/material.dart';

import '../models/product.dart';

/// "$477.85  $549.00" — the final price, and the old one crossed out.
class PriceText extends StatelessWidget {
  const PriceText({super.key, required this.product, this.large = false});

  final Product product;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style =
        large ? theme.textTheme.headlineSmall : theme.textTheme.titleMedium;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 6,
      children: [
        Text('\$${product.finalPrice.toStringAsFixed(2)}',
            style: style?.copyWith(color: theme.colorScheme.primary)),
        if (product.hasDiscount)
          Text(
            '\$${product.price.toStringAsFixed(2)}',
            style: theme.textTheme.bodySmall
                ?.copyWith(decoration: TextDecoration.lineThrough),
          ),
      ],
    );
  }
}
