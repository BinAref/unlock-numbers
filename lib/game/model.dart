typedef Json = Map<String, dynamic>;

class Level {
  static const total = 1200;
  final int number, size, seed, minimum;
  final bool challenge;
  // Zero is an empty square. Other values encode pigment * 10 + digit.
  final List<int> tiles, route;
  // Saves from the original four-neighbor campaign have no direction map.
  final List<int>? arrows;
  const Level(
    this.number,
    this.size,
    this.tiles,
    this.route, {
    this.seed = 0,
    this.minimum = 0,
    this.challenge = false,
    this.arrows,
  });
  int digit(int id) => tiles[id] % 10;
  int pigment(int id) => tiles[id] ~/ 10;
  Json toJson() => {
    'n': number,
    's': size,
    't': tiles,
    'p': route,
    'm': minimum,
    'seed': seed,
    'challenge': challenge,
    if (arrows != null) 'a': arrows,
    'version': arrows == null ? 1 : 2,
  };
  factory Level.fromJson(Json j) => Level(
    j['n'],
    j['s'],
    List<int>.from(j['t']),
    List<int>.from(j['p']),
    minimum: j['m'] ?? 0,
    seed: j['seed'] ?? j['n'],
    challenge: j['challenge'] ?? false,
    arrows: j['a'] == null ? null : List<int>.from(j['a']),
  );
}

class BoardState {
  final List<int> cells, tray;
  final int capacity, adHints, assists;
  final bool swapped;
  const BoardState(
    this.cells,
    this.tray, {
    this.capacity = 5,
    this.adHints = 0,
    this.assists = 0,
    this.swapped = false,
  });
  factory BoardState.start(Level l) => BoardState(
    List.generate(
      l.tiles.length,
      (i) => l.tiles[i] == 0
          ? 0
          : i >= l.size * (l.size - 1)
          ? 2
          : 1,
    ),
    [],
  );
  BoardState copy({
    List<int>? cells,
    List<int>? tray,
    int? capacity,
    int? adHints,
    int? assists,
    bool? swapped,
  }) => BoardState(
    cells ?? this.cells,
    tray ?? this.tray,
    capacity: capacity ?? this.capacity,
    adHints: adHints ?? this.adHints,
    assists: assists ?? this.assists,
    swapped: swapped ?? this.swapped,
  );
  Json toJson() => {
    'cells': cells,
    'tray': tray,
    'capacity': capacity,
    'adHints': adHints,
    'assists': assists,
    'swapped': swapped,
  };
  factory BoardState.fromJson(Json j) => BoardState(
    List<int>.from(j['cells']),
    List<int>.from(j['tray']),
    capacity: j['capacity'],
    adHints: j['adHints'],
    assists: j['assists'],
    swapped: j['swapped'],
  );
}

enum Outcome { playing, won, lost }

class Attempt {
  final Level level;
  BoardState board;
  bool settled;
  int stars, reward;
  Attempt(
    this.level,
    this.board, {
    this.settled = false,
    this.stars = 0,
    this.reward = 0,
  });
  Json toJson() => {
    'level': level.toJson(),
    'board': board.toJson(),
    'settled': settled,
    'stars': stars,
    'reward': reward,
  };
  factory Attempt.fromJson(Json j) => Attempt(
    Level.fromJson(j['level']),
    BoardState.fromJson(j['board']),
    settled: j['settled'],
    stars: j['stars'],
    reward: j['reward'],
  );
}
