import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist_app/core/api/api_exception.dart';
import 'package:wishlist_app/features/boards/data/fake_board_repository.dart';
import 'package:wishlist_app/features/boards/models/board.dart';
import 'package:wishlist_app/features/boards/state/boards_notifier.dart';

Board _draft(String name) =>
    Board.draft(name: name, emoji: '🎁', now: DateTime.utc(2026, 12, 13));

void main() {
  test('load → data, sorted by name', () async {
    final model = BoardsNotifier(FakeBoardRepository());

    await model.load();

    expect(model.items.map((b) => b.name), ['Birthday', 'Dorm']);
    expect(model.error, isNull);
  });

  test('F9: offline after a good load → the list stays, the error is kept',
      () async {
    final repo = FakeBoardRepository();
    final model = BoardsNotifier(repo);
    await model.load();

    repo.failWith = const NoConnectionException();
    await model.load();

    expect(model.count, 2);
    expect(model.error, isA<NoConnectionException>());
  });

  test('create puts the SERVER board (with its id) into the list', () async {
    final model = BoardsNotifier(FakeBoardRepository(seed: const []));

    final saved = await model.create(_draft('Gifts'));

    expect(saved.id, isNotEmpty);
    expect(model.items.single.id, saved.id);
  });

  test('rule: two boards cannot share a name (case ignored)', () async {
    final repo = FakeBoardRepository();
    final model = BoardsNotifier(repo);
    await model.load();

    await expectLater(model.create(_draft('birthday')),
        throwsA(isA<RequestException>().having((e) => e.status, 's', 409)));
    expect(repo.createCalls, 0);
  });

  test('delete removes the board only after the server said OK', () async {
    final repo = FakeBoardRepository();
    final model = BoardsNotifier(repo);
    await model.load();

    repo.failWith = const ServerException(500);
    await expectLater(model.delete('1'), throwsA(isA<ServerException>()));
    expect(model.count, 2);

    repo.failWith = null;
    await model.delete('1');
    expect(model.count, 1);
  });
}
