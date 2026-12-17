/// R14 / R15: reading JSON fields with the field name in every error.
///
/// `json.read<num>('price')` returns the value if it has the right type,
/// otherwise throws [FieldTypeError] — a TypeError that names the field.
/// The repository turns it into BadResponseException('products[3]: field
/// "price" expected num, got String'), so the message says WHAT broke.
///
/// Nullable fields: `json.read<String?>('brand')` → null is allowed.
/// No `!` anywhere: a missing required field is a FieldTypeError too.
extension JsonRead on Map<String, dynamic> {
  T read<T>(String key) {
    final value = this[key];
    if (value is T) return value;
    throw FieldTypeError(key, T, value);
  }
}

/// A wrong type (or a missing value) in one JSON field.
class FieldTypeError extends TypeError {
  FieldTypeError(this.field, this.expected, this.actual);

  final String field;
  final Type expected;
  final Object? actual;

  @override
  String toString() =>
      'field "$field" expected $expected, got ${actual.runtimeType}';
}
