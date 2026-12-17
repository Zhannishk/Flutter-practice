import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import 'describe_error.dart';

/// State 2 of 4: the error, with the action that fits it (F10):
///   404           → "It's gone" + Go back
///   5xx           → the status in the title + Retry
///   no connection → the offline view + Retry
///   bad response  → a generic message + Retry (the field is in the log)
///   401           → never stays here: the AuthGate opens the login screen.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
    this.offerBack = false,
  });

  /// R6: picks icon, title and actions for every kind of failure —
  /// an exhaustive switch, no default.
  factory ErrorView.forError(ApiException error, {VoidCallback? onRetry}) {
    final (icon, title) = switch (error) {
      NoConnectionException() => (Icons.wifi_off, 'No connection'),
      UnauthorizedException() => (Icons.lock_outline, 'Signed out'),
      NotFoundException() => (Icons.search_off, "It's gone"),
      RequestException(:final status) => (
          Icons.block,
          'Request refused ($status)'
        ),
      ServerException(:final status) => (
          Icons.cloud_off,
          'Server error $status'
        ),
      BadResponseException() => (Icons.error_outline, 'Unexpected answer'),
    };
    return ErrorView(
      icon: icon,
      title: title,
      message: describeError(error),
      onRetry: onRetry,
      offerBack: error is NotFoundException,
    );
  }

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  /// 404: the thing was deleted — going back is the useful action.
  final bool offerBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final retry = onRetry;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 64, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text(title,
              style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                if (offerBack)
                  OutlinedButton.icon(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Go back'),
                  ),
                if (retry != null)
                  FilledButton.icon(
                    onPressed: retry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
              ]),
        ]),
      ),
    );
  }
}
