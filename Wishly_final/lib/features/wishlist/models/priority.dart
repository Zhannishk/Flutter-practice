import '../../../core/json_read.dart';

/// The dropdown in the form (R24). Stored on the server by name.
enum Priority {
  low('Low'),
  medium('Medium'),
  high('High');

  const Priority(this.label);

  final String label;

  static Priority fromJson(String name) => values.firstWhere(
        (p) => p.name == name,
        orElse: () => throw FieldTypeError('priority', Priority, name),
      );
}
