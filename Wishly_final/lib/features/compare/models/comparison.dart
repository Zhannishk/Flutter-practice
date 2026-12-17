import 'package:flutter/foundation.dart';

import '../../catalogue/models/product.dart';
import 'compare_row.dart';

/// Up to [max] products side by side. Everything the screen shows is
/// derived HERE (R16): the rows, and which column wins each row.
@immutable
class Comparison {
  const Comparison(this.products);

  static const max = 3;

  final List<Product> products;

  bool get isEmpty => products.isEmpty;
  bool get isFull => products.length >= max;
  int get count => products.length;
  bool contains(int id) => products.any((p) => p.id == id);

  /// The cheapest product after its discount, or null when nothing to compare.
  Product? get cheapest {
    final i = _best([for (final p in products) p.finalPrice], lower: true);
    return i == null ? null : products[i];
  }

  List<CompareRow> get rows => [
        CompareRow(
          'Price',
          [for (final p in products) '\$${p.finalPrice.toStringAsFixed(2)}'],
          _best([for (final p in products) p.finalPrice], lower: true),
        ),
        CompareRow(
          'Rating',
          [for (final p in products) '★ ${p.rating.toStringAsFixed(1)}'],
          _best([for (final p in products) p.rating]),
        ),
        CompareRow(
          'Discount',
          [
            for (final p in products)
              '${p.discountPercentage.toStringAsFixed(0)} %'
          ],
          _best([for (final p in products) p.discountPercentage]),
        ),
        CompareRow(
          'In stock',
          [for (final p in products) '${p.stock}'],
          _best([for (final p in products) p.stock.toDouble()]),
        ),
        CompareRow(
          'Reviews',
          [for (final p in products) '${p.reviews.length}'],
          _best([for (final p in products) p.reviews.length.toDouble()]),
        ),
        CompareRow('Brand', [for (final p in products) p.brand ?? '—'], null),
        CompareRow(
            'Size', [for (final p in products) p.dimensions.label], null),
      ];

  /// Index of the winning value; null with fewer than two products or when
  /// all values are equal (nobody wins). A tie goes to the first column.
  static int? _best(List<double> values, {bool lower = false}) {
    if (values.length < 2) return null;
    if (values.every((v) => v == values.first)) return null;
    var best = 0;
    for (var i = 1; i < values.length; i++) {
      final better =
          lower ? values[i] < values[best] : values[i] > values[best];
      if (better) best = i;
    }
    return best;
  }

  Comparison copyWith({List<Product>? products}) =>
      Comparison(products ?? this.products);
}
