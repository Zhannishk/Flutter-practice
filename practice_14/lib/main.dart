import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/settings/settings_model.dart';
import 'features/users/fake_user_repository.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';

/// Composition root: the ONLY place that names concrete classes.
/// Read top-down: storage → ApiClient → repository → models → widgets.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // storage
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter');
  final avatar = await prefs.getString('avatarPath');
  // Developer host override: read ONLY in debug builds. In release the key
  // is never even looked at, so a leftover value cannot change the host.
  final devHost =
      kDebugMode ? await prefs.getString(SettingsModel.devHostKey) : null;
  final store = SecureStore();
  final token = await store.readToken();

  // data layer — the commented line from Practice 13 is now a const switch
  final api = ApiClient(store: store, host: devHost ?? Env.host);
  final UserRepository repo = Env.useFakes
      ? FakeUserRepository(delay: const Duration(milliseconds: 300))
      : HttpUserRepository(api, FileUsersCache());

  runApp(MultiProvider(
    providers: [
      Provider<UserRepository>.value(value: repo),
      ChangeNotifierProvider(
          create: (_) => SettingsModel(prefs, dark, city, avatar, devHost)),
      ChangeNotifierProvider(create: (_) => AuthModel(store, token)),
    ],
    child: const App(),
  ));
}
