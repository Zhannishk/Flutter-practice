import 'package:flutter/foundation.dart';

import '../../../core/json_read.dart';
import 'priority.dart';
import 'wish_status.dart';

/// One item of MY collection, stored on our MockAPI backend (full CRUD).
/// 10 fields (R: at least six). R13: immutable, const, copyWith, round-trip.
@immutable
class Wish {
  const Wish({
    required this.id,
    required this.productId,
    required this.title,
    required this.price,
    required this.targetPrice,
    required this.priority,
    required this.deadline,
    required this.bought,
    this.note,
    this.thumbnail,
    this.boardId,
  });

  /// A new, not yet saved wish made from a catalogue product.
  /// id is '' until the server gives one (POST → 201).
  factory Wish.draft({
    required int productId,
    required String title,
    required double price,
    required DateTime now,
    String? thumbnail,
  }) =>
      Wish(
        id: '',
        productId: productId,
        title: title,
        price: price,
        targetPrice: price,
        priority: Priority.medium,
        deadline: DateTime(now.year, now.month, now.day + 30),
        bought: false,
        thumbnail: thumbnail,
      );

  factory Wish.fromJson(Map<String, dynamic> json) => Wish(
        id: _id(json['id']),
        productId: json.read<num>('productId').toInt(),
        title: json.read<String>('title'),
        price: json.read<num>('price').toDouble(),
        targetPrice: json.read<num>('targetPrice').toDouble(),
        priority: Priority.fromJson(json.read<String>('priority')),
        deadline: DateTime.parse(json.read<String>('deadline')),
        bought: json.read<bool>('bought'),
        note: json.read<String?>('note'),
        thumbnail: json.read<String?>('thumbnail'),
        // Final: a wish may belong to a board; old records have no field
        boardId: json.read<String?>('boardId'),
      );

  /// MockAPI sends ids as strings ("7"); accept a number too.
  static String _id(Object? raw) => switch (raw) {
        final String s => s,
        final num n => '${n.toInt()}',
        _ => throw FieldTypeError('id', String, raw),
      };

  final String id;
  final int productId;
  final String title;

  /// The current price of the product.
  final double price;

  /// The price I am ready to pay.
  final double targetPrice;
  final Priority priority;

  /// Buy before this day.
  final DateTime deadline;
  final bool bought;
  final String? note;
  final String? thumbnail;

  /// The board (features/boards) this wish is filed under; null = none.
  final String? boardId;

  // ---- R16: derived values ----

  /// Whole days from today to the deadline (negative = overdue).
  /// Computed on UTC dates so a daylight-saving night cannot lose a day.
  int daysLeft(DateTime now) =>
      DateTime.utc(deadline.year, deadline.month, deadline.day)
          .difference(DateTime.utc(now.year, now.month, now.day))
          .inDays;

  WishStatus status(DateTime now) {
    if (bought) return WishStatus.bought;
    final days = daysLeft(now);
    if (days < 0) return WishStatus.overdue;
    if (days <= 7) return WishStatus.dueSoon;
    return WishStatus.planned;
  }

  String statusLabel(DateTime now) => switch (status(now)) {
        WishStatus.bought => 'Bought',
        WishStatus.overdue => 'Overdue by ${-daysLeft(now)} d',
        WishStatus.dueSoon =>
          daysLeft(now) == 0 ? 'Due today' : 'Due in ${daysLeft(now)} d',
        WishStatus.planned => '${daysLeft(now)} days left',
      };

  /// The price already reached my target.
  bool get isGoodDeal => price <= targetPrice;

  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': productId,
        'title': title,
        'price': price,
        'targetPrice': targetPrice,
        'priority': priority.name,
        'deadline': deadline.toIso8601String(),
        'bought': bought,
        'note': note,
        'thumbnail': thumbnail,
        'boardId': boardId,
      };

  Wish copyWith({
    String? id,
    String? title,
    double? price,
    double? targetPrice,
    Priority? priority,
    DateTime? deadline,
    bool? bought,
    String? note,
    String? thumbnail,
    String? boardId,
  }) =>
      Wish(
        id: id ?? this.id,
        productId: productId,
        title: title ?? this.title,
        price: price ?? this.price,
        targetPrice: targetPrice ?? this.targetPrice,
        priority: priority ?? this.priority,
        deadline: deadline ?? this.deadline,
        bought: bought ?? this.bought,
        note: note ?? this.note,
        thumbnail: thumbnail ?? this.thumbnail,
        boardId: boardId ?? this.boardId,
      );

  @override
  bool operator ==(Object other) =>
      other is Wish &&
      other.id == id &&
      other.productId == productId &&
      other.title == title &&
      other.price == price &&
      other.targetPrice == targetPrice &&
      other.priority == priority &&
      other.deadline == deadline &&
      other.bought == bought &&
      other.note == note &&
      other.thumbnail == thumbnail &&
      other.boardId == boardId;

  @override
  int get hashCode => Object.hash(id, productId, title, price, targetPrice,
      priority, deadline, bought, note, thumbnail, boardId);

  @override
  String toString() => 'Wish($id, $title)';
}
