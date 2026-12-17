import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/deals_repository.dart';
import '../models/deal.dart';
import '../models/deals_summary.dart';

/// R17: loading / error / deals for the Deals screen.
class DealsNotifier extends ChangeNotifier {
  DealsNotifier(this._repo);

  final DealsRepository _repo;

  List<Deal> _items = const [];
  ApiException? _error;
  bool _loading = false;
  bool _disposed = false;

  List<Deal> get items => _items;
  ApiException? get error => _error;
  bool get loading => _loading;
  DealsSummary get summary => DealsSummary(_items);
  int get readyCount => summary.readyCount;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _repo.load();
    } on ApiException catch (e, st) {
      _error = e;
      log('deals load failed', name: 'deals', error: e, stackTrace: st);
    } finally {
      _loading = false;
      notifyListeners();
    }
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
