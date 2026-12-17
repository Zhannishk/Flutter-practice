import 'package:flutter/material.dart';

import '../models/deals_summary.dart';

/// The three numbers at the top of the Deals screen.
class DealsSummaryCard extends StatelessWidget {
  const DealsSummaryCard({super.key, required this.summary});

  final DealsSummary summary;

  Widget _stat(BuildContext context, String value, String label) => Expanded(
        child: Column(children: [
          Text(value, style: Theme.of(context).textTheme.titleLarge),
          Text(label, textAlign: TextAlign.center),
        ]),
      );

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.all(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _stat(context, '${summary.readyCount}', 'ready to buy'),
            _stat(context, '\$${summary.savedSoFar.toStringAsFixed(2)}',
                'cheaper since saved'),
            _stat(context, '\$${summary.stillToGo.toStringAsFixed(2)}',
                'still to go'),
          ]),
        ),
      );
}
