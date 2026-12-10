/// One planned trip, stored on the team's CRUD backend. Immutable (R13).
final class Trip {
  const Trip({
    this.id,
    required this.country,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.rating,
    this.notes = '',
  });

  factory Trip.fromJson(Map<String, Object?> json) => Trip(
        id: json['id']?.toString(),
        country: json['country'] as String,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        budget: (json['budget'] as num).toDouble(),
        rating: (json['rating'] as num).toInt(),
        notes: json['notes'] as String? ?? '',
      );

  /// Null until the server has assigned one.
  final String? id;
  final String country;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final int rating;
  final String notes;

  /// Derived here, not in build (R16).
  int get nights => endDate.difference(startDate).inDays;

  /// False when the end is before the start.
  bool get datesAreValid => !endDate.isBefore(startDate);

  Trip copyWith({
    String? id,
    String? country,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    int? rating,
    String? notes,
  }) {
    return Trip(
      id: id ?? this.id,
      country: country ?? this.country,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      budget: budget ?? this.budget,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
    );
  }

  Map<String, Object?> toJson() => {
        if (id != null) 'id': id,
        'country': country,
        'startDate': _dateOnly(startDate),
        'endDate': _dateOnly(endDate),
        'budget': budget,
        'rating': rating,
        'notes': notes,
      };

  static String _dateOnly(DateTime date) => date.toIso8601String().substring(0, 10);
}
