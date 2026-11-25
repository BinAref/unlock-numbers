import 'model.dart';

typedef MatchTest = bool Function(Level level, List<int> ids);

class MatchRule {
  final int length;
  final MatchTest test;
  const MatchRule(this.length, this.test);
}

final rules = [
  MatchRule(2, (l, ids) => l.digit(ids.first) == l.digit(ids.last)),
  MatchRule(2, (l, ids) => l.digit(ids.first) + l.digit(ids.last) == 10),
];
typedef Resolution = ({List<int> tray, List<List<int>> pairs});
Resolution resolve(Level l, List<int> input) {
  final tray = [...input], pairs = <List<int>>[];
  int i = 0;
  while (i < tray.length) {
    bool matched = false;
    for (final rule in rules) {
      if (i + rule.length > tray.length) continue;
      final group = tray.sublist(i, i + rule.length);
      if (!rule.test(l, group)) continue;
      pairs.add(group);
      tray.removeRange(i, i + rule.length);
      matched = true;
      break;
    }
    i = matched ? 0 : i + 1;
  }
  return (tray: tray, pairs: pairs);
}
