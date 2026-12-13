import 'package:flutter/material.dart';

/// One labelled value on the detail screen. Tappable when [onTap] is set.
class InfoTile extends StatelessWidget {
  const InfoTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
        color: Theme.of(context).colorScheme.surface,
        elevation: 0,
        child: ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(value),
          onTap: onTap,
        ),
      );
}
