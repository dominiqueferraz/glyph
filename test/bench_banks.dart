import 'package:glyph/engine.dart';

// Close exposed ends on small thermal benches that have no authored
// terrain. Leave every seam between specimens open, including thawed beds.
Map<(int, int), double> benchBanks(Iterable<ThermalCell> cells, {int? row}) {
  final occupied = {
    for (final cell in cells)
      for (var x = cell.column; x < cell.column + cell.width; x++)
        (x, row ?? cell.row),
  };
  return {
    for (final (x, y) in occupied) ...{
      if (!occupied.contains((x - 1, y))) (x, y): 1,
      if (!occupied.contains((x + 1, y))) (x + 1, y): 1,
    },
  };
}
