import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  /// Asks for the interface, never builds a concrete repository itself.
  UsersModel(this._repo);

  final UserRepository _repo;

  List<User> items = const [];
  ApiException? error;
  bool loading = false;
  bool fromCache = false;
  bool saving = false;
  bool _disposed = false;

  /// Rule: the filter. null city → everyone.
  List<User> visible(String? city) => city == null
      ? items
      : items.where((u) => u.address.city == city).toList();

  /// Rule: the cities you can filter by, unique and sorted.
  List<String> get cities => {
        for (final u in items)
          if (u.address.city.isNotEmpty) u.address.city,
      }.toList()
        ..sort();

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  Future<void> load() async {
    if (loading) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.getAll();
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (e, st) {
      error = e;
      log('load failed', name: 'users', error: e, stackTrace: st);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> create(User draft) async {
    if (saving) return;
    saving = true;
    notifyListeners();
    try {
      final created = await _repo.create(draft);
      items = [created, ...items];
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
