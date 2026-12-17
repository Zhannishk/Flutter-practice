import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import 'describe_error.dart';

/// F9: the honest offline view of a collection — the last loaded list
/// stays on screen, this banner says it may be out of date and why.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, required this.error, this.onRetry});

  final ApiException error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => MaterialBanner(
        leading: Icon(error is NoConnectionException
            ? Icons.cloud_off
            : Icons.error_outline),
        content: Text('Showing the last loaded list. ${describeError(error)}'),
        actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
      );
}
