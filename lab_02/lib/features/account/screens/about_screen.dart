import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/env.dart';

/// Screen 7 — which build am I holding? (R41)
/// "1.0.1 (2) · release · prod · xxxx.mockapi.io"
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  static String get buildMode => kReleaseMode
      ? 'release'
      : kProfileMode
          ? 'profile'
          : 'debug';

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // created ONCE in State, not in build (a Future in build restarts on
  // every rebuild)
  final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  Widget _row(IconData icon, String title, String value) => ListTile(
      leading: Icon(icon), title: Text(title), subtitle: Text(value));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('About')),
        body: FutureBuilder<PackageInfo>(
          future: _info,
          builder: (context, snap) {
            final info = snap.data;
            final version =
                info == null ? '…' : '${info.version} (${info.buildNumber})';
            return ListView(children: [
              _row(Icons.tag, 'Version', version),
              _row(Icons.build_outlined, 'Build mode', AboutScreen.buildMode),
              _row(Icons.layers_outlined, 'Environment',
                  Env.useFakes ? '${Env.name} · fakes' : Env.name),
              _row(Icons.dns_outlined, 'Wishlist API host', Env.host),
              _row(Icons.storefront_outlined, 'Catalogue API host',
                  Env.catalogueHost),
              if (info != null)
                _row(Icons.badge_outlined, 'Package', info.packageName),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Open-source licences'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'Wishly',
                    applicationVersion: version),
              ),
            ]);
          },
        ),
      );
}
