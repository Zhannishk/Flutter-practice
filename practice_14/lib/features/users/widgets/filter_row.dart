import 'package:flutter/material.dart';

/// Horizontal row of city chips. "All" clears the filter.
class FilterRow extends StatelessWidget {
  const FilterRow({
    super.key,
    required this.cities,
    this.selected,
    this.onSelected,
  });

  final List<String> cities;
  final String? selected;
  final ValueChanged<String?>? onSelected;

  @override
  Widget build(BuildContext context) {
    if (cities.isEmpty) return const SizedBox.shrink();
    final options = <String?>[null, ...cities];
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => ChoiceChip(
          label: Text(options[i] ?? 'All'),
          selected: options[i] == selected,
          onSelected:
              onSelected == null ? null : (_) => onSelected!(options[i]),
        ),
      ),
    );
  }
}
