import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/wish_repository.dart';
import '../models/wish.dart';
import '../models/wish_status.dart';

/// R17: one ChangeNotifier for the wishlist. No BuildContext, no SnackBar,
/// no Navigator: failures of create/update/delete are THROWN to the
/// screen, which decides how to show them.
class WishlistNotifier extends ChangeNotifier {
  WishlistNotifier(this._repo);

  final WishRepository _repo;

  List<Wish> _items = const [];
  ApiException? _error;
  bool _loading = false;
  bool _saving = false;
  final _deleting = <String>{};
  Future<Wish>? _pendingSave;
  WishStatus? _filter;
  bool _disposed = false;

  ApiException? get error => _error;
  bool get loading => _loading;
  bool get saving => _saving;
  int get count => _items.length;
  bool isDeleting(String id) => _deleting.contains(id);

  /// Sorted by title into a NEW list — the server order in _items is never
  /// mutated in place (sort() on _items would change it for everyone).
  List<Wish> get visible => [..._items]
    ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));

  /// The chip row: null = all statuses.
  WishStatus? get filter => _filter;

  void setFilter(WishStatus? value) {
    if (value == _filter) return;
    _filter = value;
    notifyListeners();
  }

  /// The list the screen shows: [visible] narrowed to the chosen status.
  /// [now] is a parameter so a test can fix the date.
  List<Wish> filtered(DateTime now) {
    final status = _filter;
    if (status == null) return visible;
    return [
      for (final w in visible)
        if (w.status(now) == status) w,
    ];
  }

  /// Rule: a product cannot be added twice.
  bool containsProduct(int productId) =>
      _items.any((w) => w.productId == productId);

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _repo.getAll();
    } on ApiException catch (e, st) {
      // F9: the last loaded list STAYS; the screen shows it with a banner
      _error = e;
      log('wishlist load failed', name: 'wishlist', error: e, stackTrace: st);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// POST. The list gets the item the SERVER returned (with its id),
  /// not our local draft (R23).
  Future<Wish> create(Wish draft) {
    if (containsProduct(draft.productId)) {
      return Future.error(const RequestException(
          409, 'This product is already in your wishlist.'));
    }
    return _save(() => _repo.create(draft), (saved) {
      _items = [..._items, saved];
    });
  }

  /// PUT. The edited item is replaced by the server's answer.
  /// F10: 404 → it was deleted elsewhere; it leaves the list and the form
  /// gets the exception ("It's gone").
  Future<Wish> update(Wish wish) async {
    try {
      return await _save(() => _repo.update(wish), (saved) {
        _items = [for (final w in _items) w.id == saved.id ? saved : w];
      });
    } on NotFoundException {
      _remove(wish.id);
      notifyListeners();
      rethrow;
    }
  }

  /// R26: a second tap while a save is in flight gets the SAME Future —
  /// one request reaches the server, never two.
  Future<Wish> _save(
      Future<Wish> Function() request, void Function(Wish) apply) {
    final pending = _pendingSave;
    if (pending != null) return pending;
    return _pendingSave = _run(request, apply);
  }

  Future<Wish> _run(
      Future<Wish> Function() request, void Function(Wish) apply) async {
    _saving = true;
    notifyListeners();
    try {
      final saved = await request();
      apply(saved);
      return saved;
    } finally {
      _saving = false;
      _pendingSave = null;
      notifyListeners();
    }
  }

  /// DELETE. The item leaves the list only after the server said OK.
  Future<void> delete(String id) async {
    if (_deleting.contains(id)) return;
    _deleting.add(id);
    notifyListeners();
    try {
      await _repo.delete(id);
      _remove(id);
    } on NotFoundException {
      _remove(id); // already gone on the server — that IS the answer
    } finally {
      _deleting.remove(id);
      notifyListeners();
    }
  }

  void _remove(String id) => _items = [
        for (final w in _items)
          if (w.id != id) w
      ];

  /// Sign-out: forget the previous user's data.
  void reset() {
    _items = const [];
    _error = null;
    _filter = null;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
