part of 'engine.dart';

extension _Spreading on HeatEngine {
  // A dry water bed still owns its steam ledger. It can receive water
  // through the basin solver, but cannot be overwritten by another fluid.
  bool _vacant(int col, int row) =>
      openAir(col, row) &&
      !bodies.any(
        (b) =>
            b.property == Property.liquid &&
            b.row == row &&
            col >= b.column &&
            col < b.column + b.width,
      );

  Iterable<int> _openSides(int col, int row, int width) sync* {
    for (final (edge, next) in [(col, col - 1), (col + width, col + width)]) {
      if (!banks.containsKey((edge, row)) && _vacant(next, row)) yield next;
    }
  }

  // A small drop stays on a level face. At a lip, gravity can draw hot
  // glass downhill. Once stiff it can still fall if the floor gives way.
  double _downhill(double x, int row, double speed) {
    final col = x.floor();
    if (row < 0 || row + 1 >= walls.length) return x;
    final sides = _openSides(col, row, 1).where((c) => _vacant(c, row + 1));
    if (sides.isEmpty) return x;
    final next = x > col + .5 ? sides.last : sides.first;
    return x + (next - col) * speed * .12 / HeatEngine.hz;
  }

  void _spreadLiquids() {
    var changed = false;
    var water = false;
    // New fronts advance on the next beat. Unsupported parcels already
    // move vertically in _moveMatter and cannot spread while airborne.
    final count = _cells.length;
    for (var i = 0; i < count; i++) {
      final cell = _cells[i];
      if (cell.falling ||
          cell.top != cell.row ||
          !hasProperty(cell, Property.spillable)) {
        continue;
      }
      final row = cell.row;
      if (cell is Body &&
          (cell.sea ||
              cell.liquidUnits < 2 ||
              cell.heatLimit - cell.warmup != Body.waterLatent * cell.width)) {
        continue;
      }
      final sides = _openSides(cell.column, row, cell.width).toList();
      if (sides.isEmpty || _clearance(cell) > 0) continue;
      final amount = cell is HeatSource
          ? (cell.supply * cell.mobility / (sides.length + 1)).floor()
          : 0;
      for (final col in sides) {
        if (cell is HeatSource) {
          // Keep enough volume for a visible lobe. Share the available
          // material between both faces before advancing either one.
          if (outcome == null && x.floor() == col && y.floor() == row) continue;
          if (amount * 16 < cell.fullCapacity) continue;
          final lobe = HeatSource._spill(cell, col, row, amount);
          _movingSources.add(lobe);
          sources.add(lobe);
          _cells.add(lobe);
          walls[row][col] = true;
        } else {
          // Include the shaft below a breach in the same volume solve.
          // This prevents repeated pours stacking overlapping falling beds.
          for (var y = row; _vacant(col, y); y++) {
            final bed = Body(
              col,
              y,
              property: Property.liquid,
              heatLimit: Body.waterLimit,
              warmup: Body.waterWarmup,
              missing: Body.waterLatent,
            );
            bodies.add(bed);
            _cells.add(bed);
          }
          water = true;
        }
        changed = true;
      }
    }
    if (!changed) return;
    if (water) _linkBasins();
    _contacts = _thermalContacts(_cells);
    _loose = _unsupported();
    if (outcome == null) _replan();
  }
}
