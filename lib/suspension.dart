part of 'engine.dart';

extension Suspension on HeatEngine {
  bool _fixedWall(int col, int row) =>
      walls[row][col] && !_lava.any((s) => s.column == col && s.row == row);

  // Ropes need an overhead fixing. Rigid pieces can span an opening
  // from either bank. Only intact, original joints carry a load.
  List<ThermalCell> _unsupported() {
    final loose = _movable.where((b) => b.solid).toSet();
    bool fixed(Body b) {
      final col = b.column, row = b.row;
      if (b._drop != 0) return false;
      if (row > 0 && _fixedWall(col, row - 1)) return true;
      if (b.hangs) return false;
      return col == 0 ||
          _fixedWall(col - 1, row) ||
          col + b.width == walls[row].length ||
          _fixedWall(col + b.width, row) ||
          row + 1 == walls.length ||
          _fixedWall(col, row + 1);
    }

    final pending = loose.where(fixed).toList();
    while (pending.isNotEmpty) {
      final b = pending.removeLast();
      if (!loose.remove(b)) continue;
      for (final next in loose) {
        if (next.hangs == b.hangs &&
            next._drop == 0 &&
            (next.column - b.column).abs() + (next.row - b.row).abs() == 1) {
          pending.add(next);
        }
      }
    }
    // A liquid has no joints. Even lava against a side wall needs a bed.
    return <ThermalCell>[...loose, ..._lava]
      ..sort((a, b) => b.top.compareTo(a.top));
  }

  bool attached(Body b) => b.solid && !_loose.contains(b);

  double _clearance(ThermalCell b) {
    var limit = walls.length.toDouble();
    for (var row = b.bottom.floor(); row < walls.length; row++) {
      if (_fixedWall(b.column, row)) {
        limit = row.toDouble();
        break;
      }
    }
    for (final other in _cells) {
      if (other.column > b.column ||
          other.column + other.width <= b.column ||
          other.top < b.bottom - 1e-9) {
        continue;
      }
      switch (other) {
        case HeatSource(isLava: true):
        case Body(solid: true):
          limit = math.min(limit, other.top);
        case Body(property: Property.liquid, inPlace: true):
          limit = math.min(limit, other.top + other.gap);
        default:
          break;
      }
    }
    if (outcome == null &&
        b.spans(x) &&
        y - HeatEngine.radius >= b.bottom - 1e-9) {
      limit = math.min(limit, y - HeatEngine.radius);
    }
    return math.max(0, limit - b.bottom);
  }

  void _moveLooseBodies() {
    if (_loose.isEmpty) return;
    var moved = false, changedRow = false;
    // Lower cells move first. A ledge can catch one end of a loose bend
    // without keeping the rest of it suspended over empty air.
    for (final b in _loose) {
      final room = _clearance(b);
      final speed = math.min(
        Flow.terminalSpeed,
        b._fallSpeed + Flow.gravity / HeatEngine.hz,
      );
      final distance = speed / HeatEngine.hz;
      b._fallSpeed = room <= distance ? 0 : speed;
      if (room <= 0) continue;
      final row = b.row;
      b._drop += math.min(distance, room);
      if (row != b.row) {
        changedRow = true;
        if (b is HeatSource) {
          walls[row][b.column] = false;
          walls[b.row][b.column] = true;
        }
      }
      moved = true;
    }
    if (moved) _contacts = _thermalContacts(_cells);
    if (changedRow && outcome == null) _replan();
  }
}
