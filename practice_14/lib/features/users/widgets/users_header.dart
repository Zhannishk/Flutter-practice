import 'package:flutter/material.dart';

/// "10 users · in Gwenborough" above the list.
class UsersHeader extends StatelessWidget {
  const UsersHeader({super.key, required this.count, this.city});

  final int count;
  final String? city;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Row(children: [
          Text(
            '$count ${count == 1 ? 'user' : 'users'}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const Spacer(),
          if (city != null) Text('in $city'),
        ]),
      );
}
