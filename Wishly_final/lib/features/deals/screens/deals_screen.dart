import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/empty_view.dart';
import '../../../core/ui/list_state_view.dart';
import '../../../core/ui/routes.dart';
import '../models/deal.dart';
import '../state/deals_notifier.dart';
import '../widgets/deal_tile.dart';
import '../widgets/deals_summary_card.dart';

/// F5: the screen that composes both resources — every wish with the
/// product's price as the catalogue sells it today.
class DealsScreen extends StatefulWidget {
  const DealsScreen({super.key});

  @override
  State<DealsScreen> createState() => _DealsScreenState();
}

class _DealsScreenState extends State<DealsScreen> {
  @override
  void initState() {
    super.initState();
    // fresh prices every time the screen opens (after the first frame)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<DealsNotifier>().load());
    });
  }

  void _open(Deal deal) {
    final product = deal.product;
    if (product == null) return;
    Navigator.pushNamed(context, Routes.product, arguments: product);
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<DealsNotifier>();
    final retry = model.loading ? null : model.load;
    return Scaffold(
      appBar: AppBar(title: const Text('Deals')),
      body: ListStateView(
        loading: model.loading,
        error: model.error,
        isEmpty: model.items.isEmpty,
        onRetry: retry,
        empty: EmptyView(
          icon: Icons.local_offer_outlined,
          message: 'Nothing to track yet.\n'
              'Add products to your wishlist with a target price.',
          actionLabel: 'Browse the catalogue',
          onAction: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
        child: RefreshIndicator(
          onRefresh: model.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              DealsSummaryCard(summary: model.summary),
              for (final deal in model.items) ...[
                DealTile(
                  deal: deal,
                  onTap: deal.hasPrice ? () => _open(deal) : null,
                ),
                const Divider(height: 1),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
