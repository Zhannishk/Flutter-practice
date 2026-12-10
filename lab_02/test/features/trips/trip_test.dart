import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/trips/models/trip.dart';

Map<String, Object?> _sample() => {
      'id': '7',
      'country': 'Japan',
      'startDate': '2027-03-01',
      'endDate': '2027-03-08',
      'budget': 1500,
      'rating': 5,
      'notes': 'Cherry blossoms',
    };

void main() {
  test('fromJson parses dates, numbers and the string id', () {
    final trip = Trip.fromJson(_sample());
    expect(trip.id, '7');
    expect(trip.startDate, DateTime(2027, 3, 1));
    expect(trip.budget, 1500.0);
    expect(trip.rating, 5);
  });

  test('toJson writes dates as yyyy-mm-dd and leaves id out until the server has one', () {
    final draft = Trip.fromJson(_sample()).copyWith(id: null);
    final json = draft.toJson();
    expect(json['startDate'], '2027-03-01');
    expect(json.containsKey('id'), isFalse);
  });

  test('nights and datesAreValid are derived in the model', () {
    final trip = Trip.fromJson(_sample());
    expect(trip.nights, 7);
    expect(trip.datesAreValid, isTrue);
    expect(trip.copyWith(endDate: DateTime(2027, 2, 1)).datesAreValid, isFalse);
  });

  test('a wrong type in a field throws TypeError', () {
    final broken = _sample()..['rating'] = 'five';
    expect(() => Trip.fromJson(broken), throwsA(isA<TypeError>()));
  });
}
