import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';

/// Full-screen error with an icon, a title and an optional Retry button.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
  });

  /// Picks the right icon and text for each kind of failure.
  factory ErrorView.forError(ApiException error, {VoidCallback? onRetry}) =>
      switch (error) {
        NoConnectionException() => ErrorView(
            icon: Icons.wifi_off,
            title: 'No connection',
            message: 'Check your connection and try again.',
            onRetry: onRetry),
        NotFoundException() => ErrorView(
            icon: Icons.search_off,
            title: 'Not found',
            message: 'The requested resource does not exist.',
            onRetry: onRetry),
        UnauthorizedException() => ErrorView(
            icon: Icons.lock_outline,
            title: 'Unauthorized',
            message: 'You do not have access to this resource.',
            onRetry: onRetry),
        ServerException(:final status) => ErrorView(
            icon: Icons.cloud_off,
            title: 'Server error $status',
            message: 'The server could not complete the request.',
            onRetry: onRetry),
        BadResponseException() => ErrorView(
            icon: Icons.error_outline,
            title: 'Invalid response',
            message: 'The server returned unexpected data.',
            onRetry: onRetry),
      };

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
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
