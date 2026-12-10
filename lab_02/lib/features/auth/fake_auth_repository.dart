import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/core/storage/token_store.dart';
import 'package:travel_planner/features/auth/auth_repository.dart';

/// Accepts any email and any password of 6+ characters. For the defence and the offline demo.
final class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._tokens, {this.failOnDemand = false});

  final TokenStore _tokens;
  bool failOnDemand;

  @override
  Future<void> signIn({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (failOnDemand) throw const NoConnectionException();
    if (password.length < 6) throw const UnauthorizedException('Wrong email or password');
    await _tokens.write('fake-token-${email.hashCode}');
  }

  @override
  Future<void> signOut() => _tokens.clear();
}
