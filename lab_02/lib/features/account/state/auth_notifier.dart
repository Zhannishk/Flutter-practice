import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/auth_repository.dart';
import '../models/profile.dart';

/// R17: signed in or not, busy, the last error. No Navigator here —
/// the login screen navigates when signIn() returns true.
class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._repo, {required bool signedIn}) : _signedIn = signedIn;

  final AuthRepository _repo;

  bool _signedIn;
  bool _busy = false;
  ApiException? _error;
  Profile? _profile;

  bool get signedIn => _signedIn;
  bool get busy => _busy;
  ApiException? get error => _error;
  Profile? get profile => _profile;

  /// true = signed in. A second tap while busy does nothing (R26).
  Future<bool> signIn(String username, String password) async {
    if (_busy) return false;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      _profile = await _repo.signIn(username.trim(), password);
      _signedIn = true;
      return true;
    } on ApiException catch (e) {
      _error = e;
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    _signedIn = false;
    _profile = null;
    notifyListeners();
  }
}
