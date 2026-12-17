import 'package:flutter/foundation.dart';

import 'deal.dart';

/// The numbers at the top of the Deals screen (R16: derived, testable).
@immutable
class DealsSummary {
  const DealsSummary(this.deals);

  final List<Deal> deals;

  /// Wishes whose price already reached the target.
  int get readyCount => deals.where((d) => d.reached).length;

  /// Money the price drops have saved since the wishes were added.
  double get savedSoFar => _cents(deals.fold(
      0.0, (sum, d) => sum + (d.dropSinceSaved > 0 ? d.dropSinceSaved : 0)));

  /// How much all the prices must still fall to reach every target.
  double get stillToGo => _cents(deals.fold(0.0, (sum, d) => sum + d.gap));

  static double _cents(double v) => (v * 100).roundToDouble() / 100;
}
