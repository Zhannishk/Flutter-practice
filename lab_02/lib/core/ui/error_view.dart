import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import 'describe_error.dart';

/// State 2 of 4: error with Retry.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
  });

  /// R6: picks icon and title for every kind of failure — exhaustive switch.
  factory ErrorView.forError(ApiException error, {VoidCallback? onRetry}) {
    final (icon, title) = switch (error) {
      NoConnectionException() => (Icons.wifi_off, 'No connection'),
      UnauthorizedException() => (Icons.lock_outline, 'Signed out'),
      NotFoundException() => (Icons.search_off, 'Not found'),
      RequestException(:final status) => (
          Icons.block,
          'Request refused ($status)'
        ),
      ServerException(:final status) => (Icons.cloud_off, 'Server error $status'),
      BadResponseException() => (Icons.error_outline, 'Unexpected answer'),
    };
    return ErrorView(
      icon: icon,
      title: title,
      message: describeError(error),
      onRetry: onRetry,
    );
  }

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 64, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ]),
      ),
    );
  }
}
