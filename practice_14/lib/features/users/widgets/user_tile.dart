import 'package:flutter/material.dart';

import '../user.dart';

/// One row in the users list.
class UserTile extends StatelessWidget {
  const UserTile({super.key, required this.user, this.onTap});

  final User user;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        color: Theme.of(context).colorScheme.surface,
        child: ListTile(
          leading: CircleAvatar(child: Text('${user.id}')),
          title: Text(
            user.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text('${user.email} • ${user.address.city}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}
