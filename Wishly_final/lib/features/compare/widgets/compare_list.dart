import 'package:flutter/material.dart';

import '../models/comparison.dart';
import 'compare_value.dart';

/// F6, narrow layout (< 600 px): one card per ATTRIBUTE, the products
/// listed inside it — three columns would not fit on a phone.
class CompareList extends StatelessWidget {
  const CompareList({
    super.key,
    required this.comparison,
    required this.onRemove,
  });

  final Comparison comparison;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final products = comparison.products;
    return ListView(padding: const EdgeInsets.all(12), children: [
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final p in products)
          InputChip(label: Text(p.title), onDeleted: () => onRemove(p.id)),
      ]),
      const SizedBox(height: 8),
      for (final row in comparison.rows)
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(row.label,
                    style: Theme.of(context).textTheme.titleSmall),
              ),
              for (var i = 0; i < products.length; i++)
                ListTile(
                  dense: true,
                  title: Text(products[i].title),
                  trailing:
                      CompareValue(text: row.values[i], best: row.best == i),
                ),
            ]),
          ),
        ),
    ]);
  }
}
