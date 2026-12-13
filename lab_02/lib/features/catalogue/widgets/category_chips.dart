import 'package:flutter/material.dart';

import '../models/categories.dart';

/// "All · Smartphones · Laptops …" — a horizontal row of ChoiceChips.
class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 48,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: [
            for (final slug in <String?>[null, ...Categories.all])
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(slug == null ? 'All' : Categories.label(slug)),
                  selected: slug == selected,
                  onSelected: (_) => onSelected(slug),
                ),
              ),
          ],
        ),
      );
}
