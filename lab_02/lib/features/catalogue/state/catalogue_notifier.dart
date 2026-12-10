import 'package:flutter/foundation.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/models/country.dart';
import 'package:travel_planner/features/catalogue/repositories/country_repository.dart';
import 'package:travel_planner/shared/state/list_state.dart';

/// Owns loading / error / data for the catalogue (R17).
/// No BuildContext, Navigator or SnackBar in here.
final class CatalogueNotifier extends ChangeNotifier {
  CatalogueNotifier(this._repository);

  final CountryRepository _repository;
  ListState<Country> _state = const ListLoading<Country>();
  bool _disposed = false;

  /// Bumped on every load: a reply to an older request is ignored (R12).
  int _generation = 0;

  ListState<Country> get state => _state;

  Future<void> load(String query) async {
    final generation = ++_generation;
    _state = const ListLoading<Country>();
    _emit();

    final next = await _fetch(query);
    if (generation != _generation) return;
    _state = next;
    _emit();
  }

  Future<ListState<Country>> _fetch(String query) async {
    try {
      final items = await _repository.search(query);
      return items.isEmpty ? const ListEmpty<Country>() : ListLoaded<Country>(items);
    } on ApiException catch (e) {
      return ListFailed<Country>(e);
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
