import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/ui/describe_error.dart';

/// F4: under the catalogue — a thin progress bar while the next page loads,
/// or the reason it failed with Retry. Nothing when there is nothing to say.
class PageFooter extends StatelessWidget {
  const PageFooter({
    super.key,
    required this.loading,
    required this.error,
    required this.onRetry,
  });

  final bool loading;
  final ApiException? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final failure = error;
    if (loading) return const LinearProgressIndicator(minHeight: 3);
    if (failure == null) return const SizedBox.shrink();
    return Material(
      color: Theme.of(context).colorScheme.errorContainer,
      child: ListTile(
        dense: true,
        title: Text('More products: ${describeError(failure)}'),
        trailing: TextButton(onPressed: onRetry, child: const Text('Retry')),
      ),
    );
  }
}
