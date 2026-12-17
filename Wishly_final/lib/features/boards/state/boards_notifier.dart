import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/board_repository.dart';
import '../models/board.dart';

/// R17: the boards. Same contract as WishlistNotifier: the list shows the
/// server's answers; failures of create/update/delete go to the screen.
class BoardsNotifier extends ChangeNotifier {
  BoardsNotifier(this._repo);

  final BoardRepository _repo;

  List<Board> _items = const [];
  ApiException? _error;
  bool _loading = false;
  bool _saving = false;
  final _deleting = <String>{};
  Future<Board>? _pendingSave;
  bool _disposed = false;

  ApiException? get error => _error;
  bool get loading => _loading;
  bool get saving => _saving;
  int get count => _items.length;
  bool isDeleting(String id) => _deleting.contains(id);

  /// By name, as a NEW list — the server order is never mutated.
  List<Board> get items => [..._items]
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  Board? byId(String? id) {
    for (final b in _items) {
      if (b.id == id) return b;
    }
    return null;
  }

  /// Rule: two boards cannot have the same name (case does not matter).
  bool nameTaken(String name, {String? exceptId}) => _items.any((b) =>
      b.id != exceptId && b.name.toLowerCase() == name.trim().toLowerCase());

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _repo.getAll();
    } on ApiException catch (e, st) {
      _error = e; // the last list stays: honest offline view (F9)
      log('boards load failed', name: 'boards', error: e, stackTrace: st);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Board> create(Board draft) {
    if (nameTaken(draft.name)) {
      return Future.error(const RequestException(
          409, 'You already have a board with this name.'));
    }
    return _save(() => _repo.create(draft), (saved) {
      _items = [..._items, saved];
    });
  }

  Future<Board> update(Board board) {
    if (nameTaken(board.name, exceptId: board.id)) {
      return Future.error(const RequestException(
          409, 'You already have a board with this name.'));
    }
    return _save(() => _repo.update(board), (saved) {
      _items = [for (final b in _items) b.id == saved.id ? saved : b];
    });
  }

  /// R26: a second tap while saving gets the same Future → one request.
  Future<Board> _save(
      Future<Board> Function() request, void Function(Board) apply) {
    final pending = _pendingSave;
    if (pending != null) return pending;
    return _pendingSave = _run(request, apply);
  }

  Future<Board> _run(
      Future<Board> Function() request, void Function(Board) apply) async {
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

  /// DELETE; the row leaves only after the server said OK (404 = gone).
  /// The wishes keep their boardId and simply show under no board.
  Future<void> delete(String id) async {
    if (_deleting.contains(id)) return;
    _deleting.add(id);
    notifyListeners();
    try {
      await _repo.delete(id);
      _remove(id);
    } on NotFoundException {
      _remove(id);
    } finally {
      _deleting.remove(id);
      notifyListeners();
    }
  }

  void _remove(String id) => _items = [
        for (final b in _items)
          if (b.id != id) b,
      ];

  /// Sign-out: forget the previous user's boards.
  void reset() {
    _items = const [];
    _error = null;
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
