import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:unlock_numbers/game/model.dart';
import 'package:unlock_numbers/game/engine.dart';
import 'package:unlock_numbers/game/rules.dart';
import 'package:unlock_numbers/game/solver.dart';
import 'package:unlock_numbers/game/levels.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final board = Level(1, 3, [1, 2, 3, 4, 5, 6, 7, 8, 9], []);
  test('only extraction unlocks direct neighbors, positions stay fixed', () {
    final s = BoardState.start(board);
    expect(s.cells, [1, 1, 1, 1, 1, 1, 2, 2, 2]);
    expect(extract(board, s, 4), null);
    final a = extract(board, s, 7)!;
    expect(a.opened, [4]);
    expect(a.board.cells, [1, 1, 1, 1, 2, 1, 2, 0, 2]);
    expect(extract(board, a.board, 4)!.opened, [1, 3, 5]);
    expect(extract(board, a.board, 7), null);
  });
  test(
    'only neighboring values match regardless of pigment; cascades compact the tray',
    () {
      const l = Level(1, 3, [2, 14, 28, 36, 41, 51, 0, 0, 0], []);
      expect(resolve(l, [0, 1, 2]).tray, [0, 1, 2]);
      expect(resolve(l, [0, 1, 3, 2]).pairs, [
        [1, 3],
        [0, 2],
      ]);
      expect(resolve(l, [4, 5]).tray, isEmpty);
    },
  );
  test('capacity, swaps, full and empty board outcomes', () {
    const l = Level(1, 3, [2, 4, 8, 7, 1, 3, 2, 2, 3], []);
    const s = BoardState([0, 0, 0, 0, 0, 2, 1, 1, 1], [0, 1, 2, 3, 4]);
    expect(outcome(s), Outcome.lost);
    expect(extract(l, s, 5), null);
    expect(extraSlot(s)!.capacity, 6);
    expect(extraSlot(extraSlot(s)!), null);
    final swapped = swapTiles(l, s, 1, 2)!.board;
    expect(swapped.tray, [1, 3, 4]);
    expect(swapTiles(l, swapped, 0, 1), null);
    expect(outcome(s.copy(cells: List.filled(9, 0))), Outcome.lost);
    expect(outcome(s.copy(cells: List.filled(9, 0), tray: [])), Outcome.won);
  });
  test(
    'every shipped level solves without assists; certified tray depth is necessary',
    () {
      final sizes = <int>{};
      int n = 0;
      for (int chapter = 1; chapter <= 24; chapter++) {
        final pack =
            jsonDecode(
                  File(
                    'assets/levels/chapter_$chapter.json',
                  ).readAsStringSync(),
                )
                as List;
        for (final raw in pack) {
          final l = Level.fromJson(raw), s = BoardState.start(l);
          sizes.add(l.size);
          expect(l.number, ++n);
          expect(l.route.length.isEven, true);
          expect(l.tiles.where((v) => v > 0).length, l.route.length);
          final analysis = verify(l, s, l.route);
          expect(analysis, isNotNull);
          expect(analysis!.peak, lessThanOrEqualTo(5));
          if (l.minimum >= 4) {
            expect(analysis.peak, l.minimum);
            expect(
              solve(l, s.copy(capacity: l.minimum - 1)).status,
              SearchStatus.impossible,
            );
          }
        }
      }
      expect(n, 1200);
      expect(sizes, {2, 3, 4, 5, 6, 7});
    },
  );
  test(
    'challenge permutations preserve a winning path and change with seed',
    () async {
      final repo = LevelRepository();
      final a = await repo.challenge(6, 43), b = await repo.challenge(6, 44);
      expect(a.tiles, isNot(equals(b.tiles)));
      for (int rank = 1; rank < 25; rank++) {
        final l = await repo.challenge(rank, rank * 83);
        expect(verify(l, BoardState.start(l), l.route), isNotNull);
      }
    },
  );
}
