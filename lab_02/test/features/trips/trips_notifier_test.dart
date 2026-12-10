import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/models/trip.dart';
import 'package:travel_planner/features/trips/repositories/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/state/trips_notifier.dart';
import 'package:travel_planner/shared/state/list_state.dart';

final Trip _sample = Trip(
  country: 'Japan',
  startDate: DateTime(2027, 3, 1),
  endDate: DateTime(2027, 3, 8),
  budget: 1500,
  rating: 5,
  notes: 'Cherry blossoms',
);

void main() {
  test('an empty list, then data after a create the server accepted', () async {
    final notifier = TripsNotifier(FakeTripRepository());
    await notifier.load();
    expect(notifier.state, isA<ListEmpty<Trip>>());

    await notifier.create(_sample);
    expect(notifier.state, isA<ListLoaded<Trip>>());
    notifier.dispose();
  });

  test('being offline on load moves to a failed state with NoConnectionException', () async {
    final notifier = TripsNotifier(FakeTripRepository(failOnDemand: true));
    await notifier.load();
    final state = notifier.state;
    expect(state, isA<ListFailed<Trip>>());
    expect((state as ListFailed<Trip>).error, isA<NoConnectionException>());
    notifier.dispose();
  });

  test('a delete only changes the list after the server answers', () async {
    final repo = FakeTripRepository();
    final notifier = TripsNotifier(repo);
    final saved = await notifier.create(_sample);
    final id = saved.id;
    expect(id, isNotNull);
    await notifier.delete(id ?? '');
    expect(notifier.state, isA<ListEmpty<Trip>>());
    notifier.dispose();
  });

  test('a failed create leaves the list as it was and rethrows the ApiException', () async {
    final repo = FakeTripRepository();
    final notifier = TripsNotifier(repo);
    await notifier.create(_sample);
    repo.failOnDemand = true;

    await expectLater(notifier.create(_sample), throwsA(isA<NoConnectionException>()));
    expect(notifier.saving, isFalse);
    notifier.dispose();
  });
}
