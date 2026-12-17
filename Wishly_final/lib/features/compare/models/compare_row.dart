import 'package:flutter/foundation.dart';

/// One line of the comparison: a label, one value per product, and the
/// index of the best value (null = nothing to highlight).
@immutable
class CompareRow {
  const CompareRow(this.label, this.values, this.best);

  final String label;
  final List<String> values;
  final int? best;
}
