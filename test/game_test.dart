import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:unlock_numbers/game/model.dart';
import 'package:unlock_numbers/game/engine.dart';
import 'package:unlock_numbers/game/rules.dart';
import 'package:unlock_numbers/game/solver.dart';
import 'package:unlock_numbers/game/levels.dart';
import 'package:unlock_numbers/game/directions.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final board = Level(1, 3, [1, 2, 3, 4, 5, 6, 7, 8, 9], []);
  test('unfinished legacy saves retain their original unlock rule', () {
    expect(Level.fromJson(board.toJson()).arrows, isNull);
    final s = BoardState.start(board);
    expect(s.cells, [1, 1, 1, 1, 1, 1, 2, 2, 2]);
    expect(extract(board, s, 4), null);
    final a = extract(board, s, 7)!;
    expect(a.opened, [4]);
    expect(a.board.cells, [1, 1, 1, 1, 2, 1, 2, 0, 2]);
    expect(extract(board, a.board, 4)!.opened, [1, 3, 5]);
    expect(extract(board, a.board, 7), null);
  });
  test('zero, one and two arrows open only their physical targets', () {
    const l = Level(
      1,
      3,
      [1, 2, 3, 4, 5, 6, 7, 8, 9],
      [],
      arrows: [0, 0, 0, 0, 9, 0, 0, 1, 0],
    );
    final s = BoardState.start(Level.fromJson(l.toJson()));
    expect(extract(l, s, 6)!.opened, isEmpty);
    final one = extract(l, s, 7)!;
    expect(one.opened, [4]);
    expect(extract(l, one.board, 4)!.opened, [1, 3]);
    expect(TileDirection.mirror(9), 3);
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
      final degrees = <int>{};
      int previousSize = 2;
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
          expect(l.size, inInclusiveRange(previousSize, previousSize + 1));
          previousSize = l.size;
          expect(l.number, ++n);
          expect(l.arrows!.length, l.tiles.length);
          for (int id = 0; id < l.tiles.length; id++) {
            final mask = l.arrows![id], directions = TileDirection.read(mask);
            if (mask < 0 ||
                mask > 15 ||
                directions.length > 2 ||
                directions.any(
                  (d) =>
                      d.target(id, l.size) == null ||
                      l.tiles[d.target(id, l.size)!] == 0,
                ))
              fail('Invalid arrow in stage $n at $id');
            if (l.tiles[id] != 0) degrees.add(directions.length);
          }
          expect(l.route.length.isEven, true);
          expect(l.tiles.where((v) => v > 0).length, l.route.length);
          final analysis = verify(l, s, l.route);
          expect(analysis, isNotNull);
          expect(analysis!.peak, lessThanOrEqualTo(5));
          if (l.minimum >= 4) {
            expect(analysis.peak, l.minimum);
            // The corridor starts behind the only bottom-row arrow. Its first
            // distinct keys cannot cancel each other or a bottom-row decoy.
            final bottom = l.size * (l.size - 1);
            final door = [
              for (int i = bottom; i < l.tiles.length; i++)
                if (l.arrows![i] != 0) i,
            ].single;
            int kind(int i) => l.digit(i) <= 5 ? l.digit(i) : 10 - l.digit(i);
            final decoy = kind(door == bottom ? bottom + 1 : bottom);
            final keys = <int>{};
            var pos = l.size.isEven ? unlockTargets(l, door).single : door;
            for (int k = 1; k < l.minimum; k++) {
              keys.add(kind(pos));
              pos = unlockTargets(l, pos).single;
            }
            expect(keys, hasLength(l.minimum - 1));
            expect(keys.contains(decoy), isFalse);
            expect(
              [
                for (int i = bottom; i < l.tiles.length; i++)
                  if (i != door) kind(i),
              ].toSet(),
              {decoy},
            );
            if (l.size <= 4) {
              expect(
                solve(l, s.copy(capacity: l.minimum - 1)).status,
                SearchStatus.impossible,
              );
            }
          }
        }
      }
      expect(n, 1200);
      expect(sizes, {2, 3, 4, 5, 6, 7, 8, 9, 10});
      expect(degrees, {0, 1, 2});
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
