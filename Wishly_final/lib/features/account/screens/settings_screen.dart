import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/routes.dart';
import '../../catalogue/models/categories.dart';
import '../../catalogue/state/catalogue_notifier.dart';
import '../state/auth_notifier.dart';
import '../state/settings_notifier.dart';
import '../widgets/profile_photo.dart';

/// Screen — settings and profile.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  /// F7: a destructive action asks first. After signOut() the AuthGate
  /// (widgets/auth_gate.dart) clears the user's data and opens login —
  /// this screen does not navigate itself.
  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthNotifier>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You will need to sign in again.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Sign out')),
        ],
      ),
    );
    if (yes ?? false) await auth.signOut();
  }

  void _setCategory(BuildContext context, String? slug) {
    unawaited(context.read<SettingsNotifier>().setDefaultCategory(slug));
    unawaited(context.read<CatalogueNotifier>().setCategory(slug));
  }

  List<Widget> _debugTiles(BuildContext context) => [
        const Divider(),
        ListTile(
          leading: const Icon(Icons.lock_clock),
          title: const Text('Debug: simulate an expired session (401)'),
          onTap: () => unawaited(context.read<AuthNotifier>().sessionExpired()),
        ),
        ListTile(
          leading: const Icon(Icons.slideshow),
          title: const Text('Debug: show onboarding on next start'),
          onTap: () => unawaited(
              context.read<SettingsNotifier>().setOnboardingDone(false)),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    final profile = context.watch<AuthNotifier>().profile;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const ProfilePhoto(),
        const SizedBox(height: 8),
        Center(child: Text(profile?.fullName ?? 'Signed in')),
        const Divider(height: 32),
        SwitchListTile(
          title: const Text('Dark mode'),
          value: settings.dark,
          onChanged: (v) => unawaited(settings.setDark(v)),
        ),
        DropdownButtonFormField<String>(
          initialValue: settings.defaultCategory ?? '',
          isExpanded: true,
          decoration:
              const InputDecoration(labelText: 'Default catalogue filter'),
          items: [
            const DropdownMenuItem(value: '', child: Text('All products')),
            for (final slug in Categories.all)
              DropdownMenuItem(
                  value: slug, child: Text(Categories.label(slug))),
          ],
          onChanged: (v) =>
              _setCategory(context, (v == null || v.isEmpty) ? null : v),
        ),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('About'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.pushNamed(context, Routes.about),
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Sign out'),
          onTap: () => _signOut(context),
        ),
        // kDebugMode is a const: in release these tiles do not exist
        if (kDebugMode) ..._debugTiles(context),
      ]),
    );
  }
}
