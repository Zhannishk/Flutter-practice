import 'package:flutter/material.dart';

import '../../catalogue/widgets/product_thumb.dart';
import '../models/deal.dart';

/// One wish with today's price, the target, and a progress bar.
class DealTile extends StatelessWidget {
  const DealTile({super.key, required this.deal, this.onTap});

  final Deal deal;
  final VoidCallback? onTap;

  String _money(double v) => '\$${v.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (label, color) = !deal.hasPrice
        ? ('Price unavailable', scheme.outline)
        : deal.reached
            ? ('Buy now ✓', Colors.green)
            : ('${_money(deal.gap)} to go', scheme.primary);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: ProductThumb(url: deal.thumbnail),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
          Row(children: [
            Expanded(
              child: Text(deal.wish.title,
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            Text(label,
                style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 4),
          Text('Now ${_money(deal.currentPrice)} · '
              'target ${_money(deal.wish.targetPrice)}'
              '${deal.dropSinceSaved > 0 ? ' · ${_money(deal.dropSinceSaved)} cheaper than when saved' : ''}'),
          const SizedBox(height: 6),
          LinearProgressIndicator(value: deal.progress, minHeight: 6),
            ]),
          ),
        ]),
      ),
    );
  }
}
