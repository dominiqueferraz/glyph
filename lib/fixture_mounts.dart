part of 'shaft.dart';

/// Anchor the stores to a rock face, then to already secured neighbours.
/// A pickup occupies a traversable shaft, so it can only use a side support.
Map<(int, int), (int, int)> _fixtureMounts(Level level, Grid grid) {
  if (!level.form.usesStores) {
    if (!level.spark && !grid.any((row) => row.contains('Z'))) return const {};
    // Walk inward through fixed faces only. Steel and rock are structure.
    // Every fitted panel gets a joint pointing back toward the frame.
    final fixed = <(int, int)>{
      for (final (y, row) in grid.indexed)
        for (final (x, tile) in row.split('').indexed)
          if (level.spark
              ? SparkMaterial.byTile[tile]?.fixed == true
              : '#Z'.contains(tile))
            (x, y),
    };
    final faces = <(int, int), (int, int)>{};
    final queue = <(int, int)>[];
    void anchor((int, int) cell, (int, int) support) {
      if (!fixed.remove(cell)) return;
      queue.add(cell);
      if (grid[cell.$2][cell.$1] != '#') faces[cell] = support;
    }

    for (final (x, y) in fixed.toList()) {
      if (y == grid.length - 1) {
        anchor((x, y), (x, y + 1));
      } else if (y == 0) {
        anchor((x, y), (x, -1));
      } else if (x == 0) {
        anchor((x, y), (-1, y));
      } else if (x == grid.first.length - 1) {
        anchor((x, y), (x + 1, y));
      }
    }
    for (var i = 0; i < queue.length; i++) {
      final (x, y) = queue[i];
      for (final next in [(x - 1, y), (x + 1, y), (x, y + 1), (x, y - 1)]) {
        anchor(next, queue[i]);
      }
    }
    if (fixed.isNotEmpty) {
      throw StateError('${level.title}: unsupported fixture at ${fixed.first}');
    }
    return Map.unmodifiable(faces);
  }
  final result = <(int, int), (int, int)>{};
  final tiles = level.lodestone ? Lodestone.tiles : Gale.tiles;
  final devices = <(int, int)>[];
  final rings = <(int, int)>[];
  for (final (y, row) in grid.indexed) {
    for (var x = 0; x < row.length; x++) {
      if (tiles.contains(row[x]) || 'VYy'.contains(row[x])) {
        devices.add((x, y));
      }
      if (level.lodestone && ':;'.contains(row[x])) rings.add((x, y));
    }
  }
  bool stone((int, int) p) {
    final (x, y) = p;
    return y >= 0 &&
        y < grid.length &&
        x >= 0 &&
        x < grid[y].length &&
        grid[y][x] == '#';
  }

  for (final group in [devices, rings]) {
    while (group.isNotEmpty) {
      final before = group.length;
      group.removeWhere((cell) {
        final (x, y) = cell;
        final faces = [
          if (group == devices) ...[(x, y + 1), (x, y - 1)],
          (x - 1, y),
          (x + 1, y),
        ];
        final support =
            faces.where(stone).firstOrNull ??
            faces
                .where(
                  (p) =>
                      result.containsKey(p) && tiles.contains(grid[p.$2][p.$1]),
                )
                .firstOrNull;
        if (support == null) return false;
        result[cell] = support;
        return true;
      });
      if (before == group.length) {
        throw StateError(
          '${level.title}: missing fixture mount at ${group.first}',
        );
      }
    }
  }
  return Map.unmodifiable(result);
}
