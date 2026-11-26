import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'model.dart';
import 'directions.dart';

import 'solver.dart';

class LevelRepository {
  final Future<String> Function(String) read;
  LevelRepository({Future<String> Function(String)? reader})
    : read = reader ?? rootBundle.loadString;
  int? _chapter;
  List<dynamic> _levels = [];
  Future<Level> campaign(int number) async {
    RangeError.checkValueInInterval(number, 1, Level.total);
    final chapter = (number - 1) ~/ 50 + 1;
    if (chapter != _chapter) {
      _levels = jsonDecode(await read('assets/levels/chapter_$chapter.json'));
      _chapter = chapter;
    }
    return Level.fromJson(_levels[(number - 1) % 50]);
  }

  Future<Level> challenge(int rank, int seed) async {
    final random = Random(seed);
    // Certified domains are permuted by symmetries preserving adjacency, the bottom
    // frontier and the five complementary digit classes. Every route is replayed.
    final bounds = [
      (1, 12),
      (13, 42),
      (43, 104),
      (105, 204),
      (205, 340),
      (341, 516),
      (517, 712),
      (713, 940),
      (941, Level.total),
    ];
    final range = bounds[min(rank - 1, bounds.length - 1)];
    var id = range.$1 + random.nextInt(range.$2 - range.$1 + 1);
    if (rank >= 4) id = (id ~/ 4 * 4).clamp(range.$1, range.$2);
    final base = await campaign(id), n = base.size, mirror = random.nextBool();
    final classes = [1, 2, 3, 4, 5]..shuffle(random);
    int reflect(int pos) => mirror ? (pos ~/ n) * n + n - 1 - pos % n : pos;
    final pieces = List.filled(n * n, 0);
    final arrows = List.filled(n * n, 0);
    for (int i = 0; i < pieces.length; i++) {
      if (base.tiles[i] == 0) continue;
      final v = base.digit(i), k = classes[min(v, 10 - v) - 1];
      pieces[reflect(i)] =
          10 * random.nextInt(6) + (random.nextBool() ? k : 10 - k);
      arrows[reflect(i)] = mirror
          ? TileDirection.mirror(base.arrows![i])
          : base.arrows![i];
    }
    final stage = Level(
      rank,
      n,
      pieces,
      base.route.map(reflect).toList(),
      challenge: true,
      seed: seed,
      minimum: base.minimum,
      arrows: arrows,
    );
    if (verify(stage, BoardState.start(stage), stage.route) == null)
      throw StateError('invalidLevel');
    return stage;
  }
}
