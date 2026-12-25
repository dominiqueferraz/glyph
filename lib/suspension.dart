part of 'engine.dart';

extension Suspension on HeatEngine {
  bool _mountedSource(HeatSource s) => _sourceFace(s) != null;

  _Cell? _sourceFace(HeatSource s) {
    if (!hasProperty(s, Property.needsAttachment)) return null;
    final x = s.column, y = s.initialRow;
    for (final (col, row) in [(x, y + 1), (x - 1, y), (x + 1, y), (x, y - 1)]) {
      if (row >= 0 &&
          row < walls.length &&
          col >= 0 &&
          col < walls[row].length &&
          walls[row][col] &&
          !sources.any(
            (other) => other.column == col && other.initialRow == row,
          )) {
        return (col, row);
      }
    }
    if (y == walls.length - 1) return (x, y + 1);
    if (x == 0) return (-1, y);
    if (x == walls.first.length - 1) return (x + 1, y);
    return null;
  }

  bool _fixedWall(int col, int row) =>
      walls[row][col] &&
      !_movingSources.any((s) => s.column == col && s.row == row);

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
    for (final cell in _unsupported().whereType<Body>()) {
      if (!hasProperty(cell, Property.needsAttachment)) continue;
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
  // Neither Nib nor a dangling rope can act as a retaining wall.
  Iterable<({int column, int row, String face})> get spillRisks sync* {
    for (final cell in _cells) {
      if (!hasProperty(cell, Property.spillable)) continue;
      final x = cell.column, y = cell.row;
      bool sealed(int col, int row) {
        if (col < 0 || row >= walls.length || col >= walls[row].length) {
          return true;
        }
        if (walls[row][col]) return true;
        if (cell is Body &&
            cell.sea &&
            (outlets.any((p) => p.x == col && p.y == row) ||
                bodies.any((b) => b.column == col && b.row == row && b.sea))) {
          return true;
        }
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
        final depth = cell is Body ? 1 - cell.gap : (cell as HeatSource).depth;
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
  _Cell? _fixedFace(Body b) {
    if (b.detached || b._drop != 0 || b.offset != 0) return null;
    final x = b.column, y = b.row;
    if (y > 0 && _fixedWall(x, y - 1)) return (x, y - 1);
    if (hasProperty(b, Property.needsCeiling)) return null;
    if (x > 0 && _fixedWall(x - 1, y)) return (x - 1, y);
    if (x + b.width < walls[y].length && _fixedWall(x + b.width, y)) {
      return (x + b.width, y);
    }
    if (y + 1 < walls.length && _fixedWall(x, y + 1)) return (x, y + 1);
    if (y == 0 && b.sea) return (x, -1);
    if (x == 0) return (-1, y);
    if (x + b.width == walls[y].length) return (x + b.width, y);
    if (y + 1 == walls.length) return (x, y + 1);
    return null;
  }

  // Burnt links disappear from the same face graph used for heat.
  // Solid joints and hanging strands transmit support separately.
  Iterable<(Body, Body)> get _supportJoints =>
      _contacts.whereType<(Body, Body)>().where((pair) {
        final (a, b) = pair;
        if (a.detached || b.detached) return false;
        // A low shelf cannot hold the piece across the gap above it.
        if (a.row < b.row && b.frozenBed && b.iceDepth < 1) return false;
        return a._drop == 0 &&
            b._drop == 0 &&
            a.offset == 0 &&
            b.offset == 0 &&
            hasProperty(a, Property.needsCeiling) ==
                hasProperty(b, Property.needsCeiling);
      });

  // Follow the same live face graph as gravity. Start at actual fixings
  // so a chain cannot appear to support itself after a link burns away.
  Map<(int, int), (int, int)> get thermalMounts {
    if (_thermalMounts != null) return _thermalMounts!;
    final attachedBodies = bodies
        .where((b) => hasProperty(b, Property.needsAttachment) && attached(b))
        .toList();
    final faces = <_Cell, _Cell>{
      for (final source in sources)
        (source.column, source.row): ?_sourceFace(source),
    };
    final links = {for (final b in attachedBodies) b: <Body>[]};
    for (final (a, b) in _supportJoints) {
      if (!links.containsKey(a) || !links.containsKey(b)) continue;
      links[a]!.add(b);
      links[b]!.add(a);
    }
    final queue = <Body>[];
    for (final b in attachedBodies) {
      if (_fixedFace(b) case final face?) {
        faces[(b.column, b.row)] = face;
        queue.add(b);
      }
    }
    for (var i = 0; i < queue.length; i++) {
      final b = queue[i];
      for (final next in links[b]!) {
        final cell = (next.column, next.row);
        if (faces.containsKey(cell)) continue;
        faces[cell] = (b.column, b.row);
        queue.add(next);
      }
    }
    return _thermalMounts = Map.unmodifiable(faces);
  }

  List<ThermalCell> _unsupported() {
    _thermalMounts = null;
    final loose = bodies
        .where((b) => hasProperty(b, Property.needsAttachment))
        .toSet();
    final anchored = <Body>{
      for (final piece in _components(loose, _supportJoints))
        if (piece.any((b) => _fixedFace(b) != null)) ...piece,
    };
    loose.removeAll(anchored);
    // A floor is a collision, not a permanent bond. Recheck it every
    // step, even when the material has been at rest for many beats.
    return <ThermalCell>[
      for (final b in bodies)
        if (!(b.sea && b.property == Property.liquid) &&
            (!hasProperty(b, Property.needsAttachment) || loose.contains(b)))
          b,
      ..._movingSources,
    ];
  }

  bool attached(Body b) =>
      b.solid &&
      (!_loose.contains(b) || circuit?.desert?.fused.contains(b) == true);

  double _clearance(ThermalCell b) {
    if (b is Body &&
        !b.solid &&
        (b.property != Property.liquid || !b.inPlace)) {
      return 0;
    }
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
        case HeatSource():
          limit = math.min(limit, other.top);
        case Body(solid: true):
          if (other.faceTop < other.faceBottom) {
            limit = math.min(limit, other.faceTop);
          }
        case Body(property: Property.liquid, inPlace: true):
          // A falling parcel joins a displacement basin at its top face.
          // Let the vertical water link distribute it before the two
          // bodies can occupy the same square.
          final joins = other.sea && b is Body && b.property == Property.liquid;
          limit = math.min(limit, other.top + (joins ? 0 : other.gap));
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

  void _moveMatter() {
    // Do this between simulation steps. A cast may have just cut the
    // last joint while iterating through the cells receiving heat.
    if (frost) _releaseSeaBlocks();
    var moved = false, changedRow = false, movingWater = false;
    // Integrate once, bottom to top, including when the support is itself
    // a movable block. Never use the original grid as a resting place.
    if (_loose.length > 1) _loose.sort((a, b) => b.top.compareTo(a.top));
    final movedPairs = _bonds.isEmpty ? null : <Bond>{};
    if (movedPairs != null) {
      for (final b in _loose.whereType<Body>()) {
        b._previousTop = b.top;
        b._previousLeft = b.left;
      }
    }
    for (final b in _loose) {
      final row = b.row, col = b.column;
      final top = movedPairs != null && b is Body ? b._previousTop! : b.top;
      b._previousTop = top;
      if (b is Body && b.property != Property.liquid) {
        if (movedPairs == null) b._previousLeft = b.left;
        if (!b.solid) continue;
        final bond = movedPairs == null ? null : bondFor(b);
        if (bond == null) {
          _translate(b);
        } else if (movedPairs!.add(bond)) {
          _moveBond(bond);
          if (bond.first.top != bond.first._previousTop ||
              bond.first.left != bond.first._previousLeft) {
            changedRow = true;
          }
        }
      } else {
        final room = _clearance(b);
        final speed = Gravity.fall(b._fallSpeed);
        final distance = speed / HeatEngine.hz;
        b._fallSpeed = room <= distance ? 0 : speed;
        if (room <= 0) continue;
        b._drop += math.min(distance, room);
        movingWater |= b is Body;
      }
      if (top == b.top && (b is! Body || b.left == b._previousLeft)) continue;
      if (hasProperty(b, Property.supportsDeposits)) _releaseAsh(b);
      if (row != b.row || col != b.column) {
        changedRow = true;
        if (b is HeatSource) walls[row][col] = false;
      }
      moved = true;
    }
    if (changedRow) {
      for (final s in _movingSources) {
        walls[s.row][s.column] = true;
      }
    }
    if (movingWater) _linkBasins();
    if (moved && !movingWater) _refreshDisplacement();
    if (moved) _contacts = _thermalContacts(_cells);
    if (changedRow && outcome == null) _replan();
    _transport();
  }
}
