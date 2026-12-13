import 'package:flutter/material.dart';

/// An AppBar icon that pushes [page]. Shared by every feature.
class NavButton extends StatelessWidget {
  const NavButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.page,
  });

  final IconData icon;
  final String tooltip;
  final Widget page;

  @override
  Widget build(BuildContext context) => IconButton(
        icon: Icon(icon),
        tooltip: tooltip,
        onPressed: () => Navigator.of(context)
            .push<void>(MaterialPageRoute(builder: (_) => page)),
      );
}
