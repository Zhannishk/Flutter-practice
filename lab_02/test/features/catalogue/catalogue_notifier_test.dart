import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/models/country.dart';
import 'package:travel_planner/features/catalogue/repositories/fake_country_repository.dart';
import 'package:travel_planner/features/catalogue/state/catalogue_notifier.dart';
import 'package:travel_planner/shared/state/list_state.dart';

void main() {
  test('a matching search moves to loaded data', () async {
    final notifier = CatalogueNotifier(FakeCountryRepository());
    await notifier.load('japan');
    final state = notifier.state;
    expect(state, isA<ListLoaded<Country>>());
    expect((state as ListLoaded<Country>).items.single.name, 'Japan');
    notifier.dispose();
  });

  test('a search with no match moves to the empty state', () async {
    final notifier = CatalogueNotifier(FakeCountryRepository());
    await notifier.load('zzzz');
    expect(notifier.state, isA<ListEmpty<Country>>());
    notifier.dispose();
  });

  test('being offline moves to a failed state with NoConnectionException', () async {
    final notifier = CatalogueNotifier(FakeCountryRepository(failOnDemand: true));
    await notifier.load('');
    final state = notifier.state;
    expect(state, isA<ListFailed<Country>>());
    expect((state as ListFailed<Country>).error, isA<NoConnectionException>());
    notifier.dispose();
  });
}
