import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/users_cache.dart';

/// A cache in RAM: no path_provider, no disk. Unit tests never touch the disk.
class MemoryUsersCache implements UsersCache {
  MemoryUsersCache([this.saved]);

  List<User>? saved;

  @override
  Future<void> save(List<User> users) async => saved = users;

  @override
  Future<List<User>?> load() async => saved;
}
