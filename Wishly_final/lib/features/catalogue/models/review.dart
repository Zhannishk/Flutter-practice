import 'package:flutter/foundation.dart';

import '../../../core/json_read.dart';

/// One review inside a product — a nested object in a list.
@immutable
class Review {
  const Review({
    required this.rating,
    required this.comment,
    required this.date,
    required this.reviewerName,
    this.reviewerEmail,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        rating: json.read<num>('rating').toInt(),
        comment: json.read<String>('comment'),
        // R14: a date is DateTime.parse'd, never kept as a String.
        date: DateTime.parse(json.read<String>('date')),
        reviewerName: json.read<String>('reviewerName'),
        reviewerEmail: json.read<String?>('reviewerEmail'),
      );

  final int rating;
  final String comment;
  final DateTime date;
  final String reviewerName;

  /// Nullable in JSON → nullable in Dart. Opened with mailto: (R27).
  final String? reviewerEmail;

  String get stars {
    final full = rating.clamp(0, 5).toInt();
    return '★' * full + '☆' * (5 - full);
  }

  Map<String, dynamic> toJson() => {
        'rating': rating,
        'comment': comment,
        'date': date.toIso8601String(),
        'reviewerName': reviewerName,
        'reviewerEmail': reviewerEmail,
      };

  Review copyWith({int? rating, String? comment}) => Review(
        rating: rating ?? this.rating,
        comment: comment ?? this.comment,
        date: date,
        reviewerName: reviewerName,
        reviewerEmail: reviewerEmail,
      );

  @override
  bool operator ==(Object other) =>
      other is Review &&
      other.rating == rating &&
      other.comment == comment &&
      other.date == date &&
      other.reviewerName == reviewerName &&
      other.reviewerEmail == reviewerEmail;

  @override
  int get hashCode =>
      Object.hash(rating, comment, date, reviewerName, reviewerEmail);
}
