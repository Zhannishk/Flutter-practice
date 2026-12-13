import 'package:flutter/material.dart';

import '../user.dart';
import 'empty_view.dart';
import 'user_tile.dart';

/// Pull-to-refresh list of users, or [EmptyView] when there are none.
class UserList extends StatelessWidget {
  const UserList({
    super.key,
    required this.items,
    required this.onRefresh,
    required this.onOpen,
  });

  final List<User> items;
  final Future<void> Function() onRefresh;
  final ValueChanged<User> onOpen;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: onRefresh,
        child: items.isEmpty
            ? const EmptyView()
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (_, index) => UserTile(
                  user: items[index],
                  onTap: () => onOpen(items[index]),
                ),
              ),
      );
}
