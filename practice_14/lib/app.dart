import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  static const _seed = Color(0xFF00897B);

  @override
  Widget build(BuildContext context) {
    final signedIn = context.watch<AuthModel>().signedIn;
    final dark = context.watch<SettingsModel>().dark;
    final app = MaterialApp(
      key: ValueKey(signedIn),
      title: 'Users API',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: _seed,
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF7F8FC)),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: _seed,
        brightness: Brightness.dark,
      ),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: signedIn ? const UsersScreen() : const LoginScreen(),
    );
    if (!signedIn) return app;
    return ChangeNotifierProvider(
      create: (context) {
        final model = UsersModel(context.read<UserRepository>());
        unawaited(model.load());
        return model;
      },
      child: app,
    );
  }
}
