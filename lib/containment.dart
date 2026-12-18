import 'dart:math' as math;

// Tiles with a fitted rock socket. Use the same list to draw the tabs
// and to trace supporting joints. A wick is laid on a surface, never pinned.
const socketTiles = 'GBIiHFKTAmEQYyOVa↑←→↓';

/// Exposed vertical faces of a reservoir, keyed by the seam between
/// (x - 1, y) and (x, y). Share the layout between physics and artwork.
Map<(int, int), double> containerWalls(List<String> grid) {
  final banks = <(int, int), double>{};
  final pools = RegExp(r'L+|[WIs_bhw]+');
  for (var y = grid.length - 1; y >= 0; y--) {
    final row = grid[y];
    for (final pool in pools.allMatches(row)) {
      final left = pool.start, right = pool.end;
      for (final (edge, outside, direction) in [
        (left, left - 1, 1),
        (right, right, -1),
      ]) {
        // Existing rock, rigid neighbours and the outside of the cave
        // already close the well. Air, rope and low moss cannot.
        if (outside < 0 ||
            outside == row.length ||
            !'.PRMDCXAmQNSYyJ<>v^'.contains(row[outside])) {
          continue;
        }
        // Only build on a solid bed or the next section of wall below.
        if (y + 1 < grid.length &&
            !'#HFKZ'.contains(grid[y + 1][edge - 1]) &&
            !'#HFKZ'.contains(grid[y + 1][edge]) &&
            banks[(edge, y + 1)] != 1) {
          continue;
        }

        // Size a sill for the highest possible surface at this end as
        // each ice plug joins the connected bed. Leave shallow crossings open.
        var volume = 0.0, peak = 0.0;
        for (var i = 0; i < right - left; i++) {
          final x = direction == 1 ? left + i : right - 1 - i;
          volume += switch (row[x]) {
            '_' => 0.0,
            's' => 1 / 3,
            'h' || 'w' => .5,
            _ => 1.0,
          };
          if (i + 1 == right - left || row[x + direction] == 'I') {
            peak = math.max(peak, volume / (i + 1));
          }
        }
        // A scoop can remove the sand beside an empty catch basin.
        // A low lip retains a half-load after the sand is gone.
        if (peak == 0 && row[outside] == 'S') peak = .5;
        if (peak > 0) banks[(edge, y)] = math.min(1.0, peak + .04);
      }
    }
  }
  return banks;
}
