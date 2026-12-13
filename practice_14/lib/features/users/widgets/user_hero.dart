import 'package:flutter/material.dart';

import '../user.dart';

/// Avatar, name and @username at the top of the detail screen.
class UserHero extends StatelessWidget {
  const UserHero({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) => Column(children: [
        const SizedBox(height: 8),
        CircleAvatar(
            radius: 36,
            child: Text('${user.id}', style: const TextStyle(fontSize: 26))),
        const SizedBox(height: 16),
        Text(user.name, style: Theme.of(context).textTheme.headlineSmall),
        Text('@${user.username}'),
        const SizedBox(height: 24),
      ]);
}
