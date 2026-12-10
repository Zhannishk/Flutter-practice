import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/models/trip.dart';
import 'package:travel_planner/features/trips/repositories/trip_repository.dart';

/// In-memory trips with sequential ids. Fails with NoConnectionException when [failOnDemand] is set.
final class FakeTripRepository implements TripRepository {
  FakeTripRepository({List<Trip> seed = const [], this.failOnDemand = false})
      : _trips = List<Trip>.of(seed);

  final List<Trip> _trips;
  bool failOnDemand;
  int _nextId = 1;

  void _maybeFail() {
    if (failOnDemand) throw const NoConnectionException();
  }

  @override
  Future<List<Trip>> getAll() async {
    _maybeFail();
    return List<Trip>.unmodifiable(_trips);
  }

  @override
  Future<Trip> getById(String id) async {
    _maybeFail();
    for (final trip in _trips) {
      if (trip.id == id) return trip;
    }
    throw NotFoundException('trip $id was not found');
  }

  @override
  Future<Trip> create(Trip trip) async {
    _maybeFail();
    final saved = trip.copyWith(id: '${_nextId++}');
    _trips.add(saved);
    return saved;
  }

  @override
  Future<Trip> update(Trip trip) async {
    _maybeFail();
    final index = _trips.indexWhere((existing) => existing.id == trip.id);
    if (index < 0) throw const NotFoundException('trip was not found');
    _trips[index] = trip;
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    _maybeFail();
    final before = _trips.length;
    _trips.removeWhere((trip) => trip.id == id);
    if (_trips.length == before) throw NotFoundException('trip $id was not found');
  }
}
