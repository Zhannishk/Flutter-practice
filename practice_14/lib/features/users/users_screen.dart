import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/nav_button.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'user_detail_screen.dart';
import 'users_model.dart';
import 'widgets/error_view.dart';
import 'widgets/filter_row.dart';
import 'widgets/offline_banner.dart';
import 'widgets/user_list.dart';
import 'widgets/users_header.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  Future<void> _push(BuildContext context, Widget page) =>
      Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    // nullable: the widget test pumps this screen without a SettingsModel
    final settings = context.watch<SettingsModel?>();
    final city = settings?.city;
    final retry = model.loading ? null : model.load;
    final error = model.error;
    final visible = model.visible(city);
    return Scaffold(
      appBar: AppBar(title: const Text('Users'), actions: [
        NavButton(
            icon: Icons.person,
            tooltip: 'Profile',
            page: Scaffold(
                appBar: AppBar(title: const Text('Profile')),
                body: const SafeArea(child: ProfileScreen()))),
        NavButton(
            icon: Icons.settings,
            tooltip: 'Settings',
            page: Scaffold(
                appBar: AppBar(title: const Text('Settings')),
                body: const SettingsScreen())),
        IconButton(
            tooltip: 'Refresh',
            onPressed: retry,
            icon: const Icon(Icons.refresh)),
      ]),
      body: model.loading && model.items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? ErrorView.forError(error, onRetry: retry)
              : Column(children: [
                  if (model.fromCache) OfflineBanner(onRetry: retry),
                  UsersHeader(count: visible.length, city: city),
                  FilterRow(
                    cities: model.cities,
                    selected: city,
                    onSelected: settings == null
                        ? null
                        : (c) => unawaited(settings.setCity(c)),
                  ),
                  Expanded(
                    child: UserList(
                      items: visible,
                      onRefresh: model.load,
                      onOpen: (user) =>
                          _push(context, UserDetailScreen(user: user)),
                    ),
                  ),
                ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _push(context, const NewUserScreen()),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('New user'),
      ),
    );
  }
}
