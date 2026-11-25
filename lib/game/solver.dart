import 'engine.dart';
import 'model.dart';

class Analysis {
  final int peak;
  final List<int> visits;
  const Analysis(this.peak, this.visits);
}

Analysis? verify(Level l, BoardState s, List<int> route) {
  var peak = 0;
  final visits = List.filled(s.capacity + 1, 0);
  for (final id in route) {
    final step = extract(l, s, id);
    if (step == null) return null;
    final count = s.tray.length + 1;
    visits[count]++;
    if (count > peak) peak = count;
    s = step.board;
  }
  return outcome(s) == Outcome.won ? Analysis(peak, visits) : null;
}

enum SearchStatus { found, impossible, limit }

typedef Solution = ({SearchStatus status, List<int> route});
Solution solve(Level l, BoardState initial, {int budget = 90000}) {
  final memo = <String>{}, path = <int>[];
  var visited = 0, limited = false;
  List<int>? visit(BoardState s) {
    if (++visited > budget) {
      limited = true;
      return null;
    }
    final status = outcome(s);
    if (status == Outcome.won) return [...path];
    if (status == Outcome.lost) return null;
    final suffix = l.route.where((id) => s.cells[id] != 0).toList();
    if (verify(l, s, suffix) != null) return [...path, ...suffix];
    final key = '${s.cells.join()}|${s.tray.map(l.digit).join()}';
    if (!memo.add(key)) return null;
    final moves = <({int id, BoardState board})>[];
    for (final id in suffix) {
      if (s.cells[id] == 2)
        moves.add((id: id, board: extract(l, s, id)!.board));
    }
    moves.sort((a, b) => a.board.tray.length.compareTo(b.board.tray.length));
    for (final m in moves) {
      path.add(m.id);
      final route = visit(m.board);
      path.removeLast();
      if (route != null || limited) return route;
    }
    return null;
  }

  final result = visit(initial);
  return (
    status: result != null
        ? SearchStatus.found
        : limited
        ? SearchStatus.limit
        : SearchStatus.impossible,
    route: result ?? [],
  );
}

Solution solveAttempt(Attempt attempt) => solve(attempt.level, attempt.board);
