import 'package:flutter/material.dart';

import '../models/categories.dart';

/// "All · Smartphones · Laptops …" — a horizontal row of ChoiceChips.
/// No fixed height: with the largest system font the chips grow (F6).
class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(children: [
          for (final slug in <String?>[null, ...Categories.all])
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(slug == null ? 'All' : Categories.label(slug)),
                selected: slug == selected,
                onSelected: (_) => onSelected(slug),
              ),
            ),
        ]),
      );
}
