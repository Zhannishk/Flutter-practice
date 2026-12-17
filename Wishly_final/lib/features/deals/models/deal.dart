import 'package:flutter/foundation.dart';

import '../../catalogue/models/product.dart';
import '../../wishlist/models/wish.dart';

/// F5: one wish JOINED with the product it points to — data from both
/// resources (MockAPI wishes + dummyjson products) in one model.
/// Every number the Deals screen shows is derived here (R16), never in build.
@immutable
class Deal {
  const Deal({required this.wish, this.product});

  final Wish wish;

  /// The product as the catalogue sells it NOW; null when it is gone.
  final Product? product;

  bool get hasPrice => product != null;

  /// The picture: today's product photo, else the one saved with the wish,
  /// else '' (ProductThumb draws a placeholder).
  String get thumbnail => product?.thumbnail ?? wish.thumbnail ?? '';

  /// Today's price after the discount; the saved price when unknown.
  double get currentPrice => product?.finalPrice ?? wish.price;

  /// The price has reached my target → buy now.
  bool get reached => hasPrice && currentPrice <= wish.targetPrice;

  /// How much the price must still fall (0 when reached).
  double get gap {
    if (reached) return 0;
    final g = _cents(currentPrice - wish.targetPrice);
    return g < 0 ? 0 : g;
  }

  /// Cheaper now than when I added it (negative = it got more expensive).
  double get dropSinceSaved => _cents(wish.price - currentPrice);

  /// 0…1 for the progress bar: how close today's price is to the target.
  double get progress {
    if (currentPrice <= 0) return 1;
    final ratio = wish.targetPrice / currentPrice;
    return ratio > 1 ? 1 : ratio;
  }

  static double _cents(double v) => (v * 100).roundToDouble() / 100;

  /// THE join. Bought wishes are skipped; a wish whose product is missing
  /// from [products] gets product == null ("price unavailable").
  /// Order: ready to buy first, then the smallest gap, then by title.
  /// Returns a NEW list — neither input is changed.
  static List<Deal> join(List<Wish> wishes, List<Product> products) {
    final byId = {for (final p in products) p.id: p};
    final deals = [
      for (final w in wishes)
        if (!w.bought) Deal(wish: w, product: byId[w.productId]),
    ];
    deals.sort((a, b) {
      if (a.reached != b.reached) return a.reached ? -1 : 1;
      final byGap = a.gap.compareTo(b.gap);
      if (byGap != 0) return byGap;
      return a.wish.title.toLowerCase().compareTo(b.wish.title.toLowerCase());
    });
    return deals;
  }
}
