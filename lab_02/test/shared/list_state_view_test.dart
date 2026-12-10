import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/shared/state/list_state.dart';
import 'package:travel_planner/shared/widgets/list_state_view.dart';

Widget _host(ListState<String> state, {required VoidCallback onRetry}) {
  return MaterialApp(
    home: Scaffold(
      body: ListStateView<String>(
        state: state,
        onRetry: onRetry,
        emptyMessage: 'Nothing here',
        loadedBuilder: (context, items) => Text(items.join(',')),
      ),
    ),
  );
}

void main() {
  testWidgets('the error state explains the problem and Retry calls back', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      _host(
        const ListFailed<String>(NoConnectionException()),
        onRetry: () {
          retries++;
        },
      ),
    );

    expect(find.textContaining('offline'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });

  testWidgets('the empty state shows its message', (tester) async {
    await tester.pumpWidget(
      _host(const ListEmpty<String>(), onRetry: () {}),
    );
    expect(find.text('Nothing here'), findsOneWidget);
  });

  testWidgets('the loaded state renders the items', (tester) async {
    await tester.pumpWidget(
      _host(const ListLoaded<String>(['a', 'b']), onRetry: () {}),
    );
    expect(find.text('a,b'), findsOneWidget);
  });
}
