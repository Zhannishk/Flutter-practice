import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';

/// Where the last good list of users is kept for offline start.
/// Real: [FileUsersCache] (a JSON file). Tests: an in-memory fake.
abstract interface class UsersCache {
  Future<void> save(List<User> users);
  Future<List<User>?> load();
}

class FileUsersCache implements UsersCache {
  Future<File> _file() async =>
      File('${(await getApplicationDocumentsDirectory()).path}/users.json');

  @override
  Future<void> save(List<User> users) async {
    await (await _file())
        .writeAsString(jsonEncode([for (final u in users) u.toJson()]));
  }

  @override
  Future<List<User>?> load() async {
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      return [
        for (final j in jsonDecode(await file.readAsString()) as List<dynamic>)
          User.fromJson(j as Map<String, dynamic>),
      ];
    } on FormatException {
      throw const BadResponseException('Invalid cache JSON');
    } on TypeError {
      throw const BadResponseException('Invalid cache structure');
    } on FileSystemException {
      throw const BadResponseException('Unable to read cache');
    }
  }
}
