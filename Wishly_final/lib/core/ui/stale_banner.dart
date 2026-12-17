import 'package:flutter/material.dart';

/// R30: shown ONLY when the list came from the offline cache.
/// Defence task 8: says how old the cache is ("saved 2 h ago").
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.savedAt, this.onRetry, this.now});

  final DateTime? savedAt;
  final VoidCallback? onRetry;

  /// Injectable clock for widget tests; null = DateTime.now().
  final DateTime? now;

  static String age(DateTime savedAt, DateTime now) {
    final d = now.difference(savedAt);
    if (d.inMinutes < 1) return 'just now';
    if (d.inHours < 1) return '${d.inMinutes} min ago';
    if (d.inDays < 1) return '${d.inHours} h ago';
    return '${d.inDays} d ago';
  }

  @override
  Widget build(BuildContext context) {
    final saved = savedAt;
    final when =
        saved == null ? '' : ' · saved ${age(saved, now ?? DateTime.now())}';
    return MaterialBanner(
      leading: const Icon(Icons.cloud_off),
      content: Text('Offline: showing saved data$when'),
      actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
    );
  }
}
