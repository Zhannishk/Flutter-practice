import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist_app/features/boards/models/board.dart';
import 'package:wishlist_app/features/wishlist/models/wish.dart';

import '../../../fixtures/wish_builder.dart';

Map<String, dynamic> _json() => {
      'id': '3',
      'name': 'Gifts',
      'emoji': '🎁',
      'createdAt': '2026-12-10T00:00:00.000Z',
      'description': null,
    };

void main() {
  test('fromJson: a valid MockAPI object', () {
    final b = Board.fromJson(_json());
    expect(b.id, '3');
    expect(b.label, '🎁 Gifts');
    expect(b.createdAt, DateTime.utc(2026, 12, 10));
    expect(b.description, isNull);
  });

  test('a wrong type → TypeError that names the field', () {
    expect(
      () => Board.fromJson(_json()..['name'] = 42),
      throwsA(isA<TypeError>()
          .having((e) => e.toString(), 'message', contains('name'))),
    );
  });

  test('toJson → fromJson round-trips', () {
    final b = Board.fromJson(_json());
    expect(Board.fromJson(b.toJson()), b);
  });

  test('join in the model: wishes counted per board', () {
    final counts = Board.countWishes([
      wish('1', boardId: '3'),
      wish('2', boardId: '3'),
      wish('3', boardId: '7'),
      wish('4'), // no board → not counted
    ]);
    expect(counts, {'3': 2, '7': 1});
  });

  test('previews: up to three pictures per board, empty urls skipped', () {
    Wish pic(String id, String board, String? url) =>
        wish(id, boardId: board).copyWith(thumbnail: url);
    final previews = Board.previews([
      pic('1', 'a', 'u1'),
      pic('2', 'a', ''),
      pic('3', 'a', 'u3'),
      pic('4', 'a', 'u4'),
      pic('5', 'a', 'u5'),
      pic('6', 'b', 'u6'),
    ]);
    expect(previews, {
      'a': ['u1', 'u3', 'u4'],
      'b': ['u6'],
    });
  });
}
