import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/profile.dart';
import 'auth_repository.dart';

/// POST https://dummyjson.com/auth/login  {username, password, expiresInMins}
/// → 200 {id, username, email, firstName, lastName, image, accessToken, …}
/// ApiClient.signIn keeps the accessToken in secure storage and hands us
/// the rest — this class never sees the token (R9).
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<Profile> signIn(String username, String password) async {
    final json = await _api.signIn('/auth/login', {
      'username': username,
      'password': password,
      'expiresInMins': 1440, // one day: no surprise logout mid-demo
    });
    try {
      return Profile.fromJson(json);
    } on TypeError catch (e) {
      throw BadResponseException('auth/login: $e');
    }
  }

  @override
  Future<void> signOut() => _api.signOut();
}
