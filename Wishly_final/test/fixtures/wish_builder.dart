import 'package:wishlist_app/features/wishlist/models/priority.dart';
import 'package:wishlist_app/features/wishlist/models/wish.dart';

/// A wish with only the fields a test cares about.
Wish wish(
  String id, {
  int productId = 1,
  String? title,
  double price = 10,
  double target = 10,
  bool bought = false,
  String? boardId,
  DateTime? deadline,
}) =>
    Wish(
      id: id,
      productId: productId,
      title: title ?? 'Wish $id',
      price: price,
      targetPrice: target,
      priority: Priority.medium,
      deadline: deadline ?? DateTime(2027, 6, 1),
      bought: bought,
      boardId: boardId,
    );
