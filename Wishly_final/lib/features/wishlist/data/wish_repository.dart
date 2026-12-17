import '../models/wish.dart';

/// R7 / R8: the collection — full CRUD on our own backend.
abstract interface class WishRepository {
  Future<List<Wish>> getAll();
  Future<Wish> getById(String id);

  /// Returns the item AS THE SERVER SAVED IT (with its new id).
  Future<Wish> create(Wish draft);
  Future<Wish> update(Wish wish);
  Future<void> delete(String id);
}
