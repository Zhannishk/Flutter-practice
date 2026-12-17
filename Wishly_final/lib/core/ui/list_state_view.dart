import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import 'empty_view.dart';
import 'error_view.dart';
import 'loading_view.dart';

/// R21: the four states, one shared widget for both lists.
///   loading (and nothing to show yet) → LoadingView
///   error                             → ErrorView with Retry
///   empty                             → [empty]
///   data                              → [child]
/// While a refresh runs over existing data the data stays on screen
/// (the RefreshIndicator shows the spinner).
class ListStateView extends StatelessWidget {
  const ListStateView({
    super.key,
    required this.loading,
    required this.error,
    required this.isEmpty,
    required this.empty,
    required this.onRetry,
    required this.child,
  });

  final bool loading;
  final ApiException? error;
  final bool isEmpty;
  final EmptyView empty;
  final VoidCallback? onRetry;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final failure = error;
    if (loading && isEmpty) return const LoadingView();
    if (failure != null) return ErrorView.forError(failure, onRetry: onRetry);
    if (isEmpty) return empty;
    return child;
  }
}
