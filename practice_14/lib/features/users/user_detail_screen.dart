import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/ui/show_message.dart';
import '../auth/auth_model.dart';
import 'user.dart';
import 'widgets/info_tile.dart';
import 'widgets/user_hero.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  Future<void> _open(BuildContext context, Uri uri) async {
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) showMessage(context, 'No app can open this');
  }

  @override
  Widget build(BuildContext context) {
    final a = user.address;
    final website = user.website;
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        UserHero(user: user),
        InfoTile(
            icon: Icons.email_outlined,
            title: 'Email',
            value: user.email,
            onTap: () =>
                _open(context, Uri(scheme: 'mailto', path: user.email))),
        InfoTile(
            icon: Icons.phone_outlined,
            title: 'Phone',
            value: user.phone,
            onTap: () =>
                _open(context, Uri(scheme: 'tel', path: user.phoneDigits))),
        InfoTile(
            icon: Icons.language,
            title: 'Website',
            value: website ?? 'Not provided',
            onTap: website == null
                ? null
                : () => _open(context, Uri.parse('https://$website'))),
        InfoTile(icon: Icons.location_city, title: 'Street', value: a.street),
        InfoTile(icon: Icons.home_outlined, title: 'Suite', value: a.suite),
        InfoTile(
            icon: Icons.location_on_outlined, title: 'City', value: a.city),
        InfoTile(
            icon: Icons.markunread_mailbox_outlined,
            title: 'Zipcode',
            value: a.zipcode),
        InfoTile(
            icon: Icons.map_outlined,
            title: 'Geo',
            value: '${a.geo.lat}, ${a.geo.lng}'),
        InfoTile(
            icon: Icons.business_outlined,
            title: 'Company',
            value: user.company.name),
        InfoTile(
            icon: Icons.format_quote,
            title: 'Catch phrase',
            value: user.company.catchPhrase),
        if (kDebugMode)
          ListTile(
              title: const Text('Copy token to clipboard'),
              onTap: context.read<AuthModel>().copyToken),
      ]),
    );
  }
}
