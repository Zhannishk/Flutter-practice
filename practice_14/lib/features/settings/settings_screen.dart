import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../../core/ui/show_message.dart';
import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'about_screen.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  /// Hosts a tester can switch between in a debug build.
  static const _devHosts = [
    'jsonplaceholder.typicode.com',
    'example.invalid',
    '10.0.2.2:8080',
  ];

  Future<void> _pickHost(BuildContext context) async {
    final settings = context.read<SettingsModel>();
    final current = settings.devHost ?? Env.host;
    final picked = await showDialog<String>(
      context: context,
      builder: (c) => SimpleDialog(
        title: const Text('Developer: API host'),
        children: [
          for (final host in _devHosts)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(c, host),
              child: Text(host == current ? '✓ $host' : host),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(c, ''),
            child: const Text('Reset to build default (${Env.host})'),
          ),
        ],
      ),
    );
    if (picked == null) return;
    await settings.setDevHost(picked.isEmpty ? null : picked);
    if (context.mounted) {
      showMessage(context, 'Saved. Restart the app to use the new host.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final cities = {
      ...context.watch<UsersModel>().cities,
      if (settings.city case final c?) c,
    }.toList()
      ..sort();
    return ListView(padding: const EdgeInsets.all(16), children: [
      SwitchListTile(
        title: const Text('Dark mode'),
        value: settings.dark,
        onChanged: settings.setDark,
      ),
      DropdownButtonFormField<String>(
        key: ValueKey(settings.city),
        initialValue: settings.city ?? '',
        decoration: const InputDecoration(labelText: 'City filter'),
        items: [
          const DropdownMenuItem(value: '', child: Text('All cities')),
          for (final city in cities)
            DropdownMenuItem(value: city, child: Text(city)),
        ],
        onChanged: (v) => unawaited(settings.setCity(v == '' ? null : v)),
      ),
      ListTile(
        leading: const Icon(Icons.info_outline),
        title: const Text('About'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context)
            .push<void>(MaterialPageRoute(builder: (_) => const AboutScreen())),
      ),
      // Developer options exist only in debug builds: in release kDebugMode
      // is a const false and the compiler removes this tile entirely.
      if (kDebugMode)
        ListTile(
          leading: const Icon(Icons.developer_mode),
          title: const Text('Developer: API host'),
          subtitle: Text(settings.devHost ?? '${Env.host} (build default)'),
          onTap: () => _pickHost(context),
        ),
      ListTile(
        leading: const Icon(Icons.logout),
        title: const Text('Sign out'),
        onTap: () => context.read<AuthModel>().logout(),
      ),
    ]);
  }
}
