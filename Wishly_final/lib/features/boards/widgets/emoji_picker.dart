import 'package:flutter/material.dart';

import '../models/board.dart';

/// The board icon: a grid of emoji chips (Board.emojis), one selected.
class EmojiPicker extends StatelessWidget {
  const EmojiPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 16),
        Text('Icon', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(spacing: 4, runSpacing: 4, children: [
          for (final e in Board.emojis)
            ChoiceChip(
              label: Text(e, style: const TextStyle(fontSize: 20)),
              showCheckmark: false,
              selected: e == selected,
              onSelected: (_) => onSelected(e),
            ),
        ]),
      ]);
}
