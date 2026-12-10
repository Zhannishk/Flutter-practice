import 'package:flutter/foundation.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/models/trip.dart';
import 'package:travel_planner/features/trips/repositories/trip_repository.dart';
import 'package:travel_planner/shared/state/list_state.dart';

/// Owns loading / error / data and the save state for the user's trips (R17).
/// The list only changes after the server answers: it reloads after every write (R23).
final class TripsNotifier extends ChangeNotifier {
  TripsNotifier(this._repository);

  final TripRepository _repository;
  ListState<Trip> _state = const ListLoading<Trip>();
  bool _saving = false;
  bool _disposed = false;
  int _generation = 0;

  ListState<Trip> get state => _state;

  /// True while a create, update or delete is in flight (R26).
  bool get saving => _saving;

  Future<void> load() async {
    final generation = ++_generation;
    _state = const ListLoading<Trip>();
    _emit();

    final next = await _fetch();
    if (generation != _generation) return;
    _state = next;
    _emit();
  }

  Future<Trip> create(Trip trip) => _mutate(() => _repository.create(trip));

  Future<Trip> update(Trip trip) => _mutate(() => _repository.update(trip));

  Future<void> delete(String id) => _mutate<void>(() => _repository.delete(id));

  Future<T> _mutate<T>(Future<T> Function() action) async {
    _saving = true;
    _emit();
    try {
      final result = await action();
      await load();
      return result;
    } finally {
      _saving = false;
      _emit();
    }
  }

  Future<ListState<Trip>> _fetch() async {
    try {
      final trips = await _repository.getAll();
      return trips.isEmpty ? const ListEmpty<Trip>() : ListLoaded<Trip>(trips);
    } on ApiException catch (e) {
      return ListFailed<Trip>(e);
    }
  }

  void _emit() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
