import 'package:flutter/material.dart';

/// One value of a comparison row; the winner is bold, coloured and starred.
class CompareValue extends StatelessWidget {
  const CompareValue({super.key, required this.text, required this.best});

  final String text;
  final bool best;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      best ? '$text  ✓' : text,
      style: best
          ? TextStyle(fontWeight: FontWeight.bold, color: scheme.primary)
          : null,
    );
  }
}
