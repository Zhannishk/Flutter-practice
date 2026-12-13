import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/routes.dart';
import '../../catalogue/models/categories.dart';
import '../../catalogue/state/catalogue_notifier.dart';
import '../../wishlist/state/wishlist_notifier.dart';
import '../state/auth_notifier.dart';
import '../state/settings_notifier.dart';
import '../widgets/profile_photo.dart';

/// Screen 6 — settings and profile.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthNotifier>();
    final wishlist = context.read<WishlistNotifier>();
    await auth.signOut(); // the token is deleted from secure storage
    wishlist.reset();
    if (!context.mounted) return;
    unawaited(Navigator.pushNamedAndRemoveUntil(
        context, Routes.login, (_) => false));
  }

  void _setCategory(BuildContext context, String? slug) {
    unawaited(context.read<SettingsNotifier>().setDefaultCategory(slug));
    unawaited(context.read<CatalogueNotifier>().setCategory(slug));
  }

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
          decoration:
              const InputDecoration(labelText: 'Default catalogue filter'),
          items: [
            const DropdownMenuItem(value: '', child: Text('All products')),
            for (final slug in Categories.all)
              DropdownMenuItem(value: slug, child: Text(Categories.label(slug))),
          ],
          onChanged: (v) => _setCategory(context, (v == null || v.isEmpty) ? null : v),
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
      ]),
    );
  }
}
