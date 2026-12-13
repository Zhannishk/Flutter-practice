import 'package:flutter/material.dart';

/// "You are looking at saved data" banner with a Retry action.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => MaterialBanner(
        content: const Text('Saved data · no connection'),
        actions: [
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      );
}
