/// Directions use the board's physical coordinates, including in RTL layouts.
enum TileDirection {
  up(-1, 0, 1),
  right(0, 1, 2),
  down(1, 0, 4),
  left(0, -1, 8);

  final int row, col, bit;
  const TileDirection(this.row, this.col, this.bit);

  int? target(int id, int size) {
    final y = id ~/ size + row, x = id % size + col;
    return y < 0 || x < 0 || y >= size || x >= size ? null : y * size + x;
  }

  static Iterable<TileDirection> read(int mask) =>
      values.where((direction) => mask & direction.bit != 0);

  static int mirror(int mask) =>
      (mask & (up.bit | down.bit)) |
      (mask & left.bit != 0 ? right.bit : 0) |
      (mask & right.bit != 0 ? left.bit : 0);
}
