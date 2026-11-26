import 'model.dart';
import 'rules.dart';
import 'directions.dart';

bool canRescueBySwap(Level level, BoardState state) {
  if (state.swapped) return false;
  for (var i = 0; i < state.tray.length; i++) {
    for (var j = i + 1; j < state.tray.length; j++) {
      final move = swapTiles(level, state, i, j);
      if (move != null && outcome(move.board) != Outcome.lost) return true;
    }
  }
  return false;
}

Iterable<int> neighbors(int id, int n) sync* {
  if (id >= n) yield id - n;
  if (id < n * (n - 1)) yield id + n;
  if (id % n > 0) yield id - 1;
  if (id % n < n - 1) yield id + 1;
}

Iterable<int> unlockTargets(Level level, int id) sync* {
  final arrows = level.arrows;
  if (arrows == null) {
    yield* neighbors(id, level.size);
    return;
  }
  for (final direction in TileDirection.read(arrows[id])) {
    final next = direction.target(id, level.size);
    if (next != null) yield next;
  }
}

Outcome outcome(BoardState s) {
  if (!s.cells.any((v) => v > 0))
    return s.tray.isEmpty ? Outcome.won : Outcome.lost;
  return s.tray.length >= s.capacity ? Outcome.lost : Outcome.playing;
}

typedef Move = ({BoardState board, List<List<int>> pairs, List<int> opened});
Move? extract(Level l, BoardState s, int id) {
  if (id < 0 ||
      id >= s.cells.length ||
      s.cells[id] != 2 ||
      s.tray.length >= s.capacity)
    return null;
  final cells = [...s.cells], opened = <int>[];
  cells[id] = 0;
  for (final j in unlockTargets(l, id)) {
    if (cells[j] == 1) {
      cells[j] = 2;
      opened.add(j);
    }
  }
  final result = resolve(l, [...s.tray, id]);
  return (
    board: s.copy(cells: cells, tray: result.tray),
    pairs: result.pairs,
    opened: opened,
  );
}

Move? swapTiles(Level l, BoardState s, int a, int b) {
  if (a == b ||
      a < 0 ||
      b < 0 ||
      a >= s.tray.length ||
      b >= s.tray.length ||
      s.swapped)
    return null;
  final tray = [...s.tray];
  tray[a] = s.tray[b];
  tray[b] = s.tray[a];
  final result = resolve(l, tray);
  return (
    board: s.copy(tray: result.tray, swapped: true, assists: s.assists + 1),
    pairs: result.pairs,
    opened: <int>[],
  );
}

BoardState? extraSlot(BoardState s) =>
    s.capacity == 5 && s.cells.any((v) => v > 0)
    ? s.copy(capacity: 6, assists: s.assists + 1)
    : null;
