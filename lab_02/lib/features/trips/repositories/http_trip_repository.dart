import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/core/api/api_response.dart';
import 'package:travel_planner/features/trips/models/trip.dart';
import 'package:travel_planner/features/trips/repositories/trip_repository.dart';

/// The team's CRUD mock (MockAPI, Beeceptor, Mockoon...) through ApiClient only (R8).
/// Status expectations: 201 on create, 200 on update, 200 or 204 on delete.
final class HttpTripRepository implements TripRepository {
  HttpTripRepository(this._api);

  final ApiClient _api;
  static const _collection = '/trips';

  @override
  Future<List<Trip>> getAll() async {
    final response = await _api.send('GET', _collection, authorized: true);
    final body = response.body;
    if (body is! List<Object?>) {
      throw const BadResponseException('trips: expected a JSON list');
    }
    return body.map(_parse).toList(growable: false);
  }

  @override
  Future<Trip> getById(String id) async {
    final response = await _api.send('GET', '$_collection/$id', authorized: true);
    return _parse(response.body);
  }

  @override
  Future<Trip> create(Trip trip) async {
    final response = await _api.send(
      'POST',
      _collection,
      body: trip.toJson(),
      authorized: true,
    );
    _expect(response, 201);
    return _parse(response.body);
  }

  @override
  Future<Trip> update(Trip trip) async {
    final id = trip.id;
    if (id == null) {
      throw ArgumentError.value(trip, 'trip', 'update needs an id');
    }
    final response = await _api.send(
      'PUT',
      '$_collection/$id',
      body: trip.toJson(),
      authorized: true,
    );
    _expect(response, 200);
    return _parse(response.body);
  }

  @override
  Future<void> delete(String id) async {
    final response = await _api.send('DELETE', '$_collection/$id', authorized: true);
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw BadResponseException('trips: DELETE expected 200 or 204, got ${response.statusCode}');
    }
  }

  void _expect(ApiResponse response, int status) {
    if (response.statusCode != status) {
      throw BadResponseException('trips: expected $status, got ${response.statusCode}');
    }
  }

  Trip _parse(Object? json) {
    try {
      return Trip.fromJson(json as Map<String, Object?>);
    } on TypeError catch (e) {
      throw BadResponseException('trip: unexpected field shape ($e)');
    }
  }
}
