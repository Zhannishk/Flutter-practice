import 'package:travel_planner/features/trips/models/trip.dart';

/// Everything the trips screens need from storage (R8).
abstract interface class TripRepository {
  Future<List<Trip>> getAll();
  Future<Trip> getById(String id);
  Future<Trip> create(Trip trip);
  Future<Trip> update(Trip trip);
  Future<void> delete(String id);
}
