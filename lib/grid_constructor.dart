/// Assemble fixed cells only. No gameplay, route search or random retries.
typedef Grid = List<String>;

Grid buildGrid(Iterable<String> rows) {
  final grid = List<String>.unmodifiable(rows);
  if (grid.isEmpty ||
      grid.first.isEmpty ||
      grid.any((row) => row.length != grid.first.length)) {
    throw ArgumentError('A grid must be a nonempty rectangle');
  }
  return grid;
}

/// Cut horizontal passages into a solid rock rectangle, in cell coordinates.
Grid rockChannels(int width, int height, List<(int, int, String)> cuts) {
  final rows = List.generate(height, (_) => '#' * width);
  for (final (x, y, cells) in cuts) {
    final end = x + cells.length;
    if (rows[y].substring(x, end) != '#' * cells.length) {
      throw ArgumentError('Overlapping passages at ($x, $y)');
    }
    rows[y] = rows[y].replaceRange(x, end, cells);
  }
  return buildGrid(rows);
}
