import 'package:flutter/material.dart';

import '../models/comparison.dart';
import 'compare_value.dart';

/// F6, wide layout (≥ 600 px): products are COLUMNS, attributes are rows.
class CompareTable extends StatelessWidget {
  const CompareTable({
    super.key,
    required this.comparison,
    required this.onRemove,
  });

  final Comparison comparison;
  final ValueChanged<int> onRemove;

  TableRow _header(BuildContext context) => TableRow(children: [
        const SizedBox.shrink(),
        for (final p in comparison.products)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(children: [
              Expanded(
                child: Text(p.title,
                    style: Theme.of(context).textTheme.titleSmall),
              ),
              IconButton(
                tooltip: 'Remove ${p.title}',
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => onRemove(p.id),
              ),
            ]),
          ),
      ]);

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          columnWidths: const {0: IntrinsicColumnWidth()},
          border: TableBorder.symmetric(
              inside: BorderSide(color: Theme.of(context).dividerColor)),
          children: [
            _header(context),
            for (final row in comparison.rows)
              TableRow(children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(row.label,
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                ),
                for (var i = 0; i < row.values.length; i++)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child:
                        CompareValue(text: row.values[i], best: row.best == i),
                  ),
              ]),
          ],
        ),
      );
}
