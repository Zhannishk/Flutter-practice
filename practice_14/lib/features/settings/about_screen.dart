import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import 'settings_model.dart';

/// Tells you which build you are holding:
/// 1.0.1 (2) · release · prod · jsonplaceholder.typicode.com
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static String get buildMode => kReleaseMode
      ? 'release'
      : kProfileMode
          ? 'profile'
          : 'debug';

  @override
  Widget build(BuildContext context) {
    // nullable so the screen can be pumped alone in a widget test
    final devHost = context.watch<SettingsModel?>()?.devHost;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snap) {
          final info = snap.data;
          return ListView(children: [
            ListTile(
              leading: const Icon(Icons.tag),
              title: const Text('Version'),
              subtitle: Text(info == null
                  ? '…'
                  : 'Version ${info.version} (${info.buildNumber})'),
            ),
            ListTile(
              leading: const Icon(Icons.build_outlined),
              title: const Text('Build mode'),
              subtitle: Text(buildMode),
            ),
            const ListTile(
              leading: Icon(Icons.layers_outlined),
              title: Text('Environment'),
              subtitle: Text(Env.useFakes ? '${Env.name} · fakes' : Env.name),
            ),
            const ListTile(
              leading: Icon(Icons.dns_outlined),
              title: Text('API host'),
              subtitle: Text(Env.host),
            ),
            if (kDebugMode && devHost != null)
              ListTile(
                leading: const Icon(Icons.developer_mode),
                title: const Text('Developer override (debug only)'),
                subtitle: Text(devHost),
              ),
            if (info != null)
              ListTile(
                leading: const Icon(Icons.badge_outlined),
                title: const Text('Package'),
                subtitle: Text(info.packageName),
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Open-source licences'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'Users',
                applicationVersion: info == null
                    ? null
                    : '${info.version} (${info.buildNumber})',
              ),
            ),
          ]);
        },
      ),
    );
  }
}
