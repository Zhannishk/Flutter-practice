import 'package:flutter/material.dart';

/// Shown when the list is empty. Scrollable, so pull-to-refresh still works.
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, this.text = 'No users yet'});

  final String text;

  @override
  Widget build(BuildContext context) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 220),
          Center(child: Text(text)),
        ],
      );
}
