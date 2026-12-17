import 'package:flutter/foundation.dart';

import '../../../core/json_read.dart';
import '../../wishlist/models/wish.dart';

/// A board groups wishes: "Birthday", "Dorm", "Gifts". Stored on MockAPI
/// (resource `boards`, full CRUD); a wish points to it with `boardId`.
@immutable
class Board {
  const Board({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    this.description,
  });

  /// A new, unsaved board — the server gives the id (POST → 201).
  factory Board.draft({
    required String name,
    required String emoji,
    required DateTime now,
    String? description,
  }) =>
      Board(
        id: '',
        name: name,
        emoji: emoji,
        createdAt: now,
        description: description,
      );

  factory Board.fromJson(Map<String, dynamic> json) => Board(
        id: _id(json['id']),
        name: json.read<String>('name'),
        emoji: json.read<String?>('emoji') ?? defaultEmoji,
        createdAt: DateTime.parse(json.read<String>('createdAt')),
        description: json.read<String?>('description'),
      );

  static const defaultEmoji = '📌';

  /// The emoji a user can pick for a board (the form's dropdown).
  static const emojis = [
    '📌', '🎂', '🎁', '🎄', '🎉', '💝', // occasions
    '🏠', '🛏️', '🍳', '🪴', '🛋️', '🧺', // home and dorm
    '💻', '📱', '🎧', '🎮', '📷', '⌚', // tech
    '👗', '👟', '👜', '💄', '💍', '🕶️', // style
    '📚', '✏️', '🎒', '🏋️', '⚽', '🎸', // study and hobbies
    '✈️', '🚗', '🧳', '🏖️', '⭐', '❤️', // travel and favourites
  ];

  /// MockAPI sends ids as strings; accept a number too.
  static String _id(Object? raw) => switch (raw) {
        final String s => s,
        final num n => '${n.toInt()}',
        _ => throw FieldTypeError('id', String, raw),
      };

  final String id;
  final String name;
  final String emoji;
  final DateTime createdAt;
  final String? description;

  String get label => '$emoji $name';

  /// A JOIN done in the model: how many wishes each board holds
  /// (board id → count). Wishes without a board are not counted.
  static Map<String, int> countWishes(List<Wish> wishes) {
    final counts = <String, int>{};
    for (final w in wishes) {
      final id = w.boardId;
      if (id != null) counts[id] = (counts[id] ?? 0) + 1;
    }
    return counts;
  }

  /// The pictures of the first [max] wishes on each board (board id →
  /// urls), for the small preview row in the list. Wishes without a
  /// picture are skipped.
  static Map<String, List<String>> previews(List<Wish> wishes, {int max = 3}) {
    final result = <String, List<String>>{};
    for (final w in wishes) {
      final id = w.boardId;
      final url = w.thumbnail;
      if (id == null || url == null || url.isEmpty) continue;
      final list = result.putIfAbsent(id, () => []);
      if (list.length < max) list.add(url);
    }
    return result;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'createdAt': createdAt.toIso8601String(),
        'description': description,
      };

  Board copyWith(
          {String? id, String? name, String? emoji, String? description}) =>
      Board(
        id: id ?? this.id,
        name: name ?? this.name,
        emoji: emoji ?? this.emoji,
        createdAt: createdAt,
        description: description ?? this.description,
      );

  @override
  bool operator ==(Object other) =>
      other is Board &&
      other.id == id &&
      other.name == name &&
      other.emoji == emoji &&
      other.createdAt == createdAt &&
      other.description == description;

  @override
  int get hashCode => Object.hash(id, name, emoji, createdAt, description);

  @override
  String toString() => 'Board($id, $name)';
}
