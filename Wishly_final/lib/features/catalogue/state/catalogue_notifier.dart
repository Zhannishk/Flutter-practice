import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/product_repository.dart';
import '../models/product.dart';

/// R17: one ChangeNotifier for the catalogue. Owns loading / error / items.
/// Gets its repository through the constructor; knows nothing about
/// BuildContext, mounted, SnackBar or Navigator.
class CatalogueNotifier extends ChangeNotifier {
  CatalogueNotifier(this._repo, {String? category}) : _category = category;

  final ProductRepository _repo;

  List<Product> _items = const [];
  ApiException? _error;
  bool _loading = false;
  bool _fromCache = false;
  DateTime? _savedAt;

  /// F4: how many products the API has for this query; more pages are
  /// asked for while _items.length < _total.
  int _total = 0;
  bool _loadingMore = false;
  ApiException? _moreError;
  String _query = '';
  String? _category;

  /// Every load gets a ticket; an answer to an older ticket is ignored
  /// (the user typed again while the previous search was in flight).
  int _ticket = 0;
  bool _disposed = false;

  List<Product> get items => _items;
  ApiException? get error => _error;
  bool get loading => _loading;
  bool get fromCache => _fromCache;
  DateTime? get savedAt => _savedAt;
  String get query => _query;
  String? get category => _category;
  bool get loadingMore => _loadingMore;

  /// The last failed "next page" (the list itself stays on screen).
  ApiException? get moreError => _moreError;

  /// F4: there is another page on the server (never for cached data).
  bool get hasMore => !_fromCache && _items.length < _total;

  Future<void> load() async {
    final ticket = ++_ticket;
    _loading = true;
    _loadingMore = false;
    _error = null;
    _moreError = null;
    notifyListeners();
    try {
      final result = await _repo.search(query: _query, category: _category);
      if (ticket != _ticket) return; // a newer search already started
      _items = result.items;
      _total = result.total;
      _fromCache = result.fromCache;
      _savedAt = result.savedAt;
    } on ApiException catch (e, st) {
      if (ticket != _ticket) return;
      _error = e;
      log('catalogue load failed', name: 'catalogue', error: e, stackTrace: st);
    } finally {
      if (ticket == _ticket) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  /// F4: the next page — called when the user scrolls near the end.
  /// skip = what we already have; the answer is APPENDED. A new search
  /// (a new ticket) makes an old page answer worthless → ignored.
  Future<void> loadMore() async {
    if (_loading || _loadingMore || !hasMore) return;
    final ticket = _ticket;
    _loadingMore = true;
    _moreError = null;
    notifyListeners();
    try {
      final result = await _repo.search(
          query: _query, category: _category, skip: _items.length);
      if (ticket != _ticket) return;
      _items = [..._items, ...result.items];
      // an empty page means the server has nothing more, whatever total said
      _total = result.items.isEmpty ? _items.length : result.total;
    } on ApiException catch (e, st) {
      if (ticket != _ticket) return;
      _moreError = e;
      log('next page failed', name: 'catalogue', error: e, stackTrace: st);
    } finally {
      if (ticket == _ticket) {
        _loadingMore = false;
        notifyListeners();
      }
    }
  }

  /// Called after the debounce / on Done. Same text → no new request.
  Future<void> search(String text) async {
    final q = text.trim();
    if (q == _query && _items.isNotEmpty) return;
    _query = q;
    await load();
  }

  Future<void> setCategory(String? value) async {
    if (value == _category && _query.isEmpty) return;
    _category = value;
    _query = '';
    await load();
  }

  /// The detail screen refreshes one product. The screen itself checks
  /// `mounted` before using the answer (R12).
  Future<Product> fetchProduct(int id) => _repo.getById(id);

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
