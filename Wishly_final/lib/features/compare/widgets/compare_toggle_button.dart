import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/ui/describe_error.dart';
import '../../../core/ui/show_message.dart';
import '../../catalogue/state/catalogue_notifier.dart';
import '../models/comparison.dart';
import '../state/compare_notifier.dart';

/// ⇄ for screens that know only a product id (the wish form).
/// Removing needs nothing; adding first loads the product from the
/// catalogue — the button is disabled while that request is in flight (F7).
class CompareToggleButton extends StatefulWidget {
  const CompareToggleButton({super.key, required this.productId});

  final int productId;

  @override
  State<CompareToggleButton> createState() => _CompareToggleButtonState();
}

class _CompareToggleButtonState extends State<CompareToggleButton> {
  bool _busy = false;

  Future<void> _toggle() async {
    final compare = context.read<CompareNotifier>();
    if (compare.contains(widget.productId)) {
      await compare.remove(widget.productId);
      return;
    }
    final catalogue = context.read<CatalogueNotifier>();
    setState(() => _busy = true);
    try {
      final product = await catalogue.fetchProduct(widget.productId);
      final added = await compare.toggle(product);
      if (!mounted) return;
      showMessage(
          context,
          added
              ? 'Added to compare'
              : 'You can compare up to ${Comparison.max} products. '
                  'Remove one first.');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, describeError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inCompare = context
        .select<CompareNotifier, bool>((c) => c.contains(widget.productId));
    if (_busy) {
      return const Padding(
        padding: EdgeInsets.all(14),
        child: SizedBox.square(
            dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    return IconButton(
      tooltip: inCompare ? 'Remove from compare' : 'Add to compare',
      isSelected: inCompare,
      icon: const Icon(Icons.compare_arrows),
      selectedIcon: const Icon(Icons.check_circle_outline),
      onPressed: _toggle,
    );
  }
}
