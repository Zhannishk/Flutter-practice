import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/routes.dart';
import '../state/compare_notifier.dart';

/// AppBar button with how many products are picked for comparison.
class CompareButton extends StatelessWidget {
  const CompareButton({super.key});

  @override
  Widget build(BuildContext context) {
    // select: rebuild only when the COUNT changes
    final count = context.select<CompareNotifier, int>((c) => c.count);
    return IconButton(
      tooltip: 'Compare',
      onPressed: () => Navigator.pushNamed(context, Routes.compare),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.compare_arrows),
      ),
    );
  }
}
