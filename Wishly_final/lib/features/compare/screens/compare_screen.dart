import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/empty_view.dart';
import '../state/compare_notifier.dart';
import '../widgets/compare_list.dart';
import '../widgets/compare_table.dart';

/// Compare up to three products. F6: the second screen whose layout
/// changes at 600 px — a table (products = columns) or a list of cards.
class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});

  static const breakpoint = 600.0;

  /// F7: a destructive action asks first.
  Future<void> _clear(BuildContext context) async {
    final notifier = context.read<CompareNotifier>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Clear the comparison?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Clear')),
        ],
      ),
    );
    if (yes ?? false) await notifier.clear();
  }

  @override
  Widget build(BuildContext context) {
    final comparison = context.watch<CompareNotifier>().comparison;
    void remove(int id) =>
        unawaited(context.read<CompareNotifier>().remove(id));
    return Scaffold(
      appBar: AppBar(title: const Text('Compare'), actions: [
        if (!comparison.isEmpty)
          IconButton(
            tooltip: 'Clear',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () => _clear(context),
          ),
      ]),
      body: comparison.isEmpty
          ? EmptyView(
              icon: Icons.compare_arrows,
              message: 'Nothing to compare yet.\n'
                  'Open a product and tap ⇄ to add it (up to three).',
              actionLabel: 'Browse the catalogue',
              onAction: () => Navigator.pop(context),
            )
          : LayoutBuilder(
              builder: (context, box) => box.maxWidth >= breakpoint
                  ? CompareTable(comparison: comparison, onRemove: remove)
                  : CompareList(comparison: comparison, onRemove: remove),
            ),
    );
  }
}
