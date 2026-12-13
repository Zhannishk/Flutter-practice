/// R24: the form's rules as plain functions — testable without a widget.
abstract final class WishValidators {
  /// "12,5" and "12.5" both mean 12.5.
  static double? parseMoney(String? text) =>
      double.tryParse((text ?? '').trim().replaceAll(',', '.'));

  static String? title(String? value) {
    final t = (value ?? '').trim();
    if (t.isEmpty) return 'Enter a title';
    if (t.length > 60) return 'At most 60 characters';
    return null;
  }

  static String? price(String? value) {
    final n = parseMoney(value);
    if (n == null) return 'Enter a number';
    if (n <= 0) return 'Must be more than 0';
    return null;
  }

  /// A rule that depends on another field: the target price cannot be
  /// higher than the current price (otherwise just buy it now).
  static String? targetPrice(String? value, String? priceText) {
    final error = price(value);
    if (error != null) return error;
    final target = parseMoney(value);
    final current = parseMoney(priceText);
    if (target != null && current != null && target > current) {
      return 'Must not be above the price';
    }
    return null;
  }

  /// A new wish cannot have a deadline in the past.
  static String? deadline(DateTime? value, DateTime now,
      {required bool isNew}) {
    if (value == null) return 'Pick a date';
    final today = DateTime(now.year, now.month, now.day);
    if (isNew && value.isBefore(today)) return 'The date is in the past';
    return null;
  }
}
