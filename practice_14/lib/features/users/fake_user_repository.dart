import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

/// Answers instantly (or after [delay]) with two users built in Dart.
/// Used by tests and by the offline demo mode in main.dart.
class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  /// true → every call throws NoConnectionException.
  bool fail;

  /// How long each call "takes". Zero in unit tests.
  Duration delay;

  final List<User> _created = [];
  int _nextId = 11;

  static const List<Map<String, dynamic>> seed = [
    {
      'id': 1,
      'name': 'Leanne Graham',
      'username': 'Bret',
      'email': 'Sincere@april.biz',
      'address': {
        'street': 'Kulas Light',
        'suite': 'Apt. 556',
        'city': 'Gwenborough',
        'zipcode': '92998-3874',
        'geo': {'lat': '-37.3159', 'lng': '81.1496'},
      },
      'phone': '1-770-736-8031 x56442',
      'website': 'hildegard.org',
      'company': {
        'name': 'Romaguera-Crona',
        'catchPhrase': 'Multi-layered client-server neural-net',
      },
    },
    {
      'id': 2,
      'name': 'Ervin Howell',
      'username': 'Antonette',
      'email': 'Shanna@melissa.tv',
      'address': {
        'street': 'Victor Plains',
        'suite': 'Suite 879',
        'city': 'Wisokyburgh',
        'zipcode': '90566-7771',
        'geo': {'lat': '-43.9509', 'lng': '-34.4618'},
      },
      'phone': '010-692-6593 x09125',
      'website': 'anastasia.net',
      'company': {
        'name': 'Deckow-Crist',
        'catchPhrase': 'Proactive didactic contingency',
      },
    },
  ];

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  List<User> _all() => [
        ..._created,
        for (final json in seed) User.fromJson(json),
      ];

  @override
  Future<UsersResult> getAll() async {
    await _wait();
    return (items: _all(), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _wait();
    return _all().firstWhere(
      (u) => u.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<User> create(User draft) async {
    await _wait();
    final user = User.fromJson({...draft.toJson(), 'id': _nextId++});
    _created.insert(0, user);
    return user;
  }
}
