part of 'engine.dart';

extension Suspension on HeatEngine {
  bool _fixedWall(int col, int row) =>
      walls[row][col] && !_lava.any((s) => s.column == col && s.row == row);

  /// Check authored geometry before the first tick. Runtime detachments
  /// go through the fall solver instead of invalidating the authored room.
  void validateLayout(String name) {
    Never fail(String problem) => throw StateError('$name: $problem');
    final width = walls.first.length, height = walls.length;
    final occupied = {for (final s in sources) (s.column, s.row)};
    final rock = <_Cell>{
      for (final (y, row) in walls.indexed)
        for (final (x, solid) in row.indexed)
          if (solid && !occupied.contains((x, y))) (x, y),
    };
    bool boundary(_Cell c) =>
        c.$1 == 0 || c.$2 == 0 || c.$1 == width - 1 || c.$2 == height - 1;
    Iterable<_Cell> neighbours(int x, int y) => [
      (x - 1, y),
      (x + 1, y),
      (x, y - 1),
      (x, y + 1),
    ];
    final unanchored = {...rock};
    final pending = rock.where(boundary).toList();
    while (pending.isNotEmpty) {
      final point = pending.removeLast();
      if (unanchored.remove(point)) {
        pending.addAll(neighbours(point.$1, point.$2));
      }
    }
    if (unanchored.isNotEmpty) fail('floating rock at ${unanchored.first}');
    for (final s in sources) {
      if (!hasProperty(s, Property.needsAttachment)) continue;
      if (s.column != 0 &&
          s.column != width - 1 &&
          s.row != height - 1 &&
          !neighbours(s.column, s.row).any(rock.contains)) {
        fail('missing fixed attachment at (${s.column}, ${s.row})');
      }
    }
    for (final cell in _unsupported(all: true).whereType<Body>()) {
      final need = hasProperty(cell, Property.needsCeiling)
          ? 'ceiling'
          : 'solid';
      fail('missing $need attachment at (${cell.column}, ${cell.row})');
    }
    for (final entry in banks.entries) {
      final (x, y) = entry.key;
      if (x <= 0 ||
          x >= width ||
          y < 0 ||
          y >= height ||
          !(entry.value > 0 && entry.value <= 1)) {
        fail('invalid bank at ($x, $y)');
      }
      if (y + 1 < height &&
          banks[(x, y + 1)] != 1 &&
          !_fixedWall(x - 1, y + 1) &&
          !_fixedWall(x, y + 1)) {
        fail('unanchored bank at ($x, $y)');
      }
    }
    for (final risk in spillRisks) {
      fail('open ${risk.face} at (${risk.column}, ${risk.row})');
    }
  }

  // Check every exposed face, even for a full well on a solid floor.
  // A connected water bed accepts more water, including into a dry square.
  // Neither Pip nor a dangling rope can act as a retaining wall.
  Iterable<({int column, int row, String face})> get spillRisks sync* {
    for (final cell in _cells) {
      if (!hasProperty(cell, Property.spillable)) continue;
      final x = cell.column, y = cell.row;
      bool sealed(int col, int row) {
        if (col < 0 || row >= walls.length || col >= walls[row].length) {
          return true;
        }
        if (walls[row][col]) return true;
        return bodies.any(
          (b) =>
              b.row == row &&
              col >= b.column &&
              col < b.column + b.width &&
              (hasProperty(b, Property.retainsLiquid) ||
                  row == y && cell is Body && b.property == Property.liquid),
        );
      }

      for (final (edge, neighbour, face) in [
        (x, x - 1, 'left'),
        (x + cell.width, x + cell.width, 'right'),
      ]) {
        final depth = cell is Body ? 1 - cell.gap : 1.0;
        if ((banks[(edge, y)] ?? 0) + 1e-9 < depth && !sealed(neighbour, y)) {
          yield (column: x, row: y, face: face);
        }
      }
      for (var col = x; col < x + cell.width; col++) {
        if (!sealed(col, y + 1)) yield (column: col, row: y, face: 'bottom');
      }
    }
  }

  // Ropes need an overhead fixing. Rigid pieces can span an opening
  // from either bank. Only intact, original joints carry a load.
  List<ThermalCell> _unsupported({bool all = false}) {
    final loose = (all ? bodies : _movable)
        .where((b) => hasProperty(b, Property.needsAttachment))
        .toSet();
    bool fixed(Body b) {
      final col = b.column, row = b.row;
      if (b._drop != 0) return false;
      if (row > 0 && _fixedWall(col, row - 1)) return true;
      if (hasProperty(b, Property.needsCeiling)) return false;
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
        if (hasProperty(next, Property.needsCeiling) ==
                hasProperty(b, Property.needsCeiling) &&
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

  bool attached(Body b) =>
      b.solid && !b.free && !b.divisible && !_loose.contains(b);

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
      if (hasProperty(b, Property.supportsDeposits)) _releaseAsh(b);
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
