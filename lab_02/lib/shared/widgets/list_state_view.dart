import 'package:flutter/material.dart';
import 'package:travel_planner/shared/errors/describe_error.dart';
import 'package:travel_planner/shared/state/list_state.dart';

/// One widget for all four states: loading, error with Retry, empty, data (R21).
/// The non-data states are scrollable, so pull-to-refresh still works on them.
class ListStateView<T> extends StatelessWidget {
  const ListStateView({
    super.key,
    required this.state,
    required this.onRetry,
    required this.emptyMessage,
    required this.loadedBuilder,
  });

  final ListState<T> state;
  final VoidCallback onRetry;
  final String emptyMessage;
  final Widget Function(BuildContext context, List<T> items) loadedBuilder;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      ListLoading<T>() => const _Scrollable(child: CircularProgressIndicator()),
      ListFailed<T>(:final error) => _Scrollable(
          child: _ErrorBody(message: describeError(error), onRetry: onRetry),
        ),
      ListEmpty<T>() => _Scrollable(
          child: Text(emptyMessage, textAlign: TextAlign.center),
        ),
      ListLoaded<T>(:final items) => loadedBuilder(context, items),
    };
  }
}

class _Scrollable extends StatelessWidget {
  const _Scrollable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(padding: const EdgeInsets.all(24), child: child),
          ),
        ),
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton.tonal(onPressed: onRetry, child: const Text('Retry')),
      ],
    );
  }
}
