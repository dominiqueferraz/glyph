part of 'engine.dart';

typedef _Cell = (int, int);

/// A straight corridor up to the next turn. The solver produces these from
/// geometry alone. No rule, heat budget or authored route enters the search.
class _Leg {
  _Leg(this.dx, this.dy, this.end, this.barrier);
  final int dx, dy;
  final _Cell end;
  final Body? barrier;
}

List<_Leg> _plan(
  HeatEngine world, {
  Set<Body> impassable = const {},
  _Cell? from,
}) {
  final walls = world.walls;
  final height = walls.length, width = walls.first.length;
  final occupied = <_Cell, Body>{
    for (final b in world.bodies)
      if (!world.canPass(b))
        for (int i = 0; i < b.width; i++) (b.column + i, b.row): b,
  };
  final shelves = <_Cell>{
    if (world.frost)
      for (final b in world.bodies)
        if (b.iceDepth > 0 && world.canPass(b)) (b.column, b.row),
  };
  final braids = {
    for (final b in world.bodies)
      if (b.swelling > 0 && b.solid) (b.column, b.row),
  };
  // A connected pool is one obstruction however many squares it covers.
  Object? section(_Cell cell) {
    final body = occupied[cell];
    return body != null && body.property == Property.liquid
        ? body._basin
        : body;
  }

  final start =
      from ??
      (
        world.x.floor().clamp(0, width - 1),
        world.y.floor().clamp(0, height - 1),
      );
  final distance = {start: 0};
  final previous = <_Cell, _Cell>{};
  final frontier = {start};
  while (frontier.isNotEmpty) {
    final cell = frontier.reduce(
      (a, b) => distance[a]! <= distance[b]! ? a : b,
    );
    frontier.remove(cell);
    final (x, y) = cell;
    final port = world.outlets
        .where((p) => p.x == x && p.y == y && world.aimsAt(p))
        .firstOrNull;
    if (port != null || world.outlets.isEmpty && y == 0 && world.isOutlet(x)) {
      final path = [cell];
      while (path.last != start) {
        path.add(previous[path.last]!);
      }
      final legs = <_Leg>[];
      for (var i = path.length - 1; i > 0;) {
        final dx = path[i - 1].$1 - path[i].$1,
            dy = path[i - 1].$2 - path[i].$2;
        Body? barrier;
        do {
          i--;
          barrier ??= occupied[path[i]];
        } while (i > 0 &&
            path[i - 1].$1 - path[i].$1 == dx &&
            path[i - 1].$2 - path[i].$2 == dy);
        legs.add(_Leg(dx, dy, path[i], barrier));
      }
      if (port != null) {
        legs.add(_Leg(port.dx, port.dy, (x + port.dx, y + port.dy), null));
      }
      return legs;
    }
    // A fixed search order settles equal routes the same way every time.
    for (final (dx, dy) in const [(0, -1), (-1, 0), (1, 0), (0, 1)]) {
      final next = (x + dx, y + dy);
      final (nx, ny) = next;
      if (nx < 0 || nx >= width || ny < 0 || ny >= height || walls[ny][nx]) {
        continue;
      }
      if (impassable.contains(occupied[next])) continue;
      if (dx != 0 && world.banks.isNotEmpty) {
        final bank = world.banks[(math.max(x, nx), y)];
        if (bank != null && 1 - bank < HeatEngine.minimumGap) continue;
      }
      // A thin shelf leaves horizontal room above it, but no opening
      // through its underside. Do not steer a dive through the shelf.
      if (dy != 0 && shelves.contains(dy > 0 ? cell : next)) continue;
      // An open side gap allows vertical travel alongside the braid.
      // Its anchored edge still prevents crossing through it from the left.
      if (dx != 0 && braids.contains(dx > 0 ? next : cell)) continue;
      // A new obstruction costs more than the longest simple open route.
      final enters = occupied[next] != null && section(next) != section(cell);
      final cost = distance[cell]! + 1 + (enters ? width * height : 0);
      if (distance.containsKey(next) && distance[next]! <= cost) continue;
      distance[next] = cost;
      previous[next] = cell;
      frontier.add(next);
    }
  }
  return const [];
}

extension _Steering on HeatEngine {
  // The core supplies the same thrust while the coating adds weight and
  // inertia. Mix both momenta before integrating the shared displacement.
  double _climb(double unladen) {
    final load = carriedMass;
    if (load == 0) return unladen;
    return (unladen + load * (velocity + Gravity.weight(velocity))) /
        (1 + load);
  }

  void _replan() {
    if (kinetic) {
      _plannedX = x.floor();
      _plannedY = y.floor();
    }
    _legs = _plan(this);
    // A change anywhere in the room can replan a turn mid-step. Finish
    // lining up on the perpendicular axis if the core still spans two cells.
    if (!kinetic && _legs.isNotEmpty) {
      final horizontal = _legs.first.dx != 0;
      final offset = (horizontal ? y : x) % 1 - .5;
      if (offset.abs() > .5 - HeatEngine.radius) {
        final direction = offset < 0 ? 1 : -1;
        final cell = (x.floor(), y.floor());
        _legs.insert(
          0,
          horizontal
              ? _Leg(0, direction, cell, null)
              : _Leg(direction, 0, cell, null),
        );
      }
    }
    _leg = 0;
  }

  // Steering proposes a displacement. Sweep the core along each axis
  // against the actual faces, including the fluid surface at this step.
  void _resolveMotion() {
    const r = HeatEngine.radius;
    const restitution = .65;
    double bounce(double speed) => speed.abs() < .05 ? 0 : -restitution * speed;

    void face(double left, double top, double right, double bottom) {
      if (previousY + r > top && previousY - r < bottom) {
        if (previousX + r <= left && x + r > left) {
          x = left - r;
          vx = bounce(vx);
        } else if (previousX - r >= right && x - r < right) {
          x = right + r;
          vx = bounce(vx);
        }
      }
      if (x + r <= left || x - r >= right) return;
      if (previousY + r <= top && y + r > top) {
        y = top - r;
        velocity = bounce(velocity);
      } else if (previousY - r >= bottom && y - r < bottom) {
        y = bottom + r;
        velocity = bounce(velocity);
      }
    }

    final width = walls.first.length.toDouble(),
        height = walls.length.toDouble();
    if (outlets.isNotEmpty) {
      for (int col = 0; col < width; col++) {
        if (!outlets.any((p) => p.x == col && p.dy < 0 && outletOpen(p))) {
          face(col.toDouble(), -1, col + 1.0, 0);
        }
        if (!outlets.any((p) => p.x == col && p.dy > 0 && outletOpen(p))) {
          face(col.toDouble(), height, col + 1.0, height + 1);
        }
      }
      for (int row = 0; row < height; row++) {
        if (!outlets.any((p) => p.y == row && p.dx < 0 && outletOpen(p))) {
          face(-1, row.toDouble(), 0, row + 1.0);
        }
        if (!outlets.any((p) => p.y == row && p.dx > 0 && outletOpen(p))) {
          face(width, row.toDouble(), width + 1, row + 1.0);
        }
      }
    } else {
      face(-1, -1, 0, height);
      face(width, -1, width + 1, height);
      face(0, height, width, height + 1);
    }
    for (
      int row = math.max(0, (math.min(y, previousY) - r).floor());
      row <= math.min(height - 1, (math.max(y, previousY) + r).floor());
      row++
    ) {
      for (
        int col = math.max(0, (math.min(x, previousX) - r).floor());
        col <= math.min(width - 1, (math.max(x, previousX) + r).floor());
        col++
      ) {
        if (_fixedWall(col, row)) {
          face(col.toDouble(), row.toDouble(), col + 1.0, row + 1.0);
        }
      }
    }
    for (final bank in banks.entries) {
      final (col, row) = bank.key;
      face(col.toDouble(), row + 1 - bank.value, col.toDouble(), row + 1.0);
    }
    for (final cell in _movingSources) {
      face(cell.column.toDouble(), cell.top, cell.column + 1.0, cell.bottom);
    }
    for (final b in bodies) {
      if (frost && b.property == Property.liquid) {
        if (b.iceDepth > 0) {
          face(b.left, b.bottom - b.iceDepth, b.left + b.width, b.bottom);
        }
      } else if (b.solid || b.property == Property.liquid) {
        final gap = b.gap;
        if (gap >= 1 || b.faceBottom <= b.faceTop) continue;
        face(b.left, b.faceTop, b.left + b.faceWidth, b.faceBottom);
      }
    }
  }

  bool _crossedExit() {
    for (final p in outlets) {
      if (!outletOpen(p)) continue;
      final normal = (x - p.x - .5) * p.dx + (y - p.y - .5) * p.dy;
      final side = (x - p.x - .5) * p.dy - (y - p.y - .5) * p.dx;
      if (normal >= .5 + HeatEngine.radius &&
          side.abs() <= .5 - HeatEngine.radius + 1e-8) {
        escapedThrough = p;
        return true;
      }
    }
    return false;
  }

  // Keep the trailing edge above the rim even after Nib's centre has
  // reached the dry side of the seam.
  bool _crossesBank(int row, double target) {
    if (banks.isEmpty) return false;
    final left = math.min(x, target) - HeatEngine.radius;
    final right = math.max(x, target) + HeatEngine.radius;
    for (final (col, y) in banks.keys) {
      if (row == y && left < col && col < right) return true;
    }
    return false;
  }

  // Thrust can oppose an impulse only at the available acceleration.
  // Recompute the next turn after a displacement across a cell boundary.
  void _steer() {
    if (x.floor() != _plannedX || y.floor() != _plannedY) {
      _replan();
    }
    double tx = x, ty = y;
    if (_legs.isNotEmpty) {
      final leg = _legs.first;
      final b = leg.barrier;
      final (col, row) = leg.end;
      tx = col + .5;
      ty = row + .5;
      if (outlets.isEmpty && row == 0 && leg.dy < 0 && isOutlet(col)) ty = -1;
      if (b != null) {
        if (leg.dx != 0) tx = b.left + .5 - leg.dx * 1.12;
        if (leg.dy != 0) ty = b.top + .5 - leg.dy * 1.12;
      }
      // Centre on the next opening before rounding a tight corner.
      final cx = x.floor(), cy = y.floor();
      if (leg.dx != 0) {
        final line = bodies.where(
          (e) =>
              e.row == row &&
              e.column >= math.min(cx, col) &&
              e.column <= math.max(cx, col) &&
              canPass(e),
        );
        if (_crossesBank(row, tx) ||
            line.any(
              (e) =>
                  e.floorFill &&
                  (!frost || e.property != Property.liquid || e.iceDepth > 0),
            )) {
          ty = row + HeatEngine.crossingDepth;
        }
        if (line.any((e) => e.contraction > 0)) {
          ty = row + 1 - HeatEngine.crossingDepth;
        }
        if ((ty - y).abs() > .21 && (x - cx - .5).abs() > .2) tx = cx + .5;
      } else {
        if (bodies.any(
          (e) =>
              e.swelling > 0 &&
              e.passable &&
              e.column == col &&
              e.row >= math.min(cy, row) &&
              e.row <= math.max(cy, row),
        )) {
          tx = col + 1 - HeatEngine.crossingDepth;
        }
        if ((tx - x).abs() > .21) ty = cy + .5;
      }
    }
    if (outlets.isEmpty && _legs.isEmpty && y < 1 && _fitsOutlet) ty = -1;
    final dt = 1 / HeatEngine.hz;
    final accel = HeatEngine.acceleration / (1 + carriedMass);
    double thrust(double d, double speed, double brake) {
      final desired = d.sign * math.min(1, math.sqrt(2 * accel * d.abs()));
      final limit = accel * dt * ((desired - speed) * speed < 0 ? brake : 1);
      final next = speed + (desired - speed).clamp(-limit, limit);
      if (d.abs() < 1e-7 && next.abs() < limit) return 0;
      if (next.abs() <= 2 * limit && d.abs() <= next.abs() * dt) return d / dt;
      return next;
    }

    final cx = x.floor(), cy = y.floor();
    final floor = y + HeatEngine.radius >= cy + .5
        ? slip[(cx, cy + 1)] ?? 1
        : 1.0;
    vx = thrust(tx - x, vx, floor);
    // The flame supports its own weight. Steering can compensate for
    // a load only up to the remaining thrust, including while braking.
    final weight = Gravity.weight(velocity) * carriedMass / (1 + carriedMass);
    velocity = thrust(ty - y, velocity + weight, 1);
    x += vx * dt;
    y += velocity * dt;
  }

  void _move() {
    if (kinetic) {
      _steer();
      return;
    }
    while (_leg < _legs.length) {
      final leg = _legs[_leg];
      final barrier = leg.barrier;
      final (column, row) = leg.end;
      final horizontal = leg.dx != 0;
      final sign = horizontal ? leg.dx : leg.dy;
      double goal;
      if (barrier != null) {
        final face = horizontal
            ? (sign > 0
                  ? barrier.column.toDouble()
                  : barrier.column + barrier.width.toDouble())
            : (sign > 0 ? barrier.top : barrier.bottom);
        // A full casting gap can push the flame into the backing wall
        // of a one-cell pocket. Hover in the middle of that pocket.
        final backX = horizontal ? barrier.column - 2 * leg.dx : column;
        final backY = horizontal ? row : barrier.row - 2 * leg.dy;
        final backed =
            backY >= walls.length ||
            backX < 0 ||
            backX >= walls.first.length ||
            backY >= 0 && walls[backY][backX];
        final standOff =
            backed ||
                horizontal && barrier.property == Property.liquid ||
                program.every((r) => r.reach == Spell.empty)
            ? .5
            : HeatEngine.castingDistance;
        goal = face - sign * standOff;
      } else if (horizontal) {
        goal = column + .5;
      } else if (row == 0) {
        goal = -1;
      } else {
        // Use the top of a newly clear gap, allowing the core to round
        // both corners without dipping back into the remaining material.
        final surface = bodies.any(
          (b) =>
              b.row == row &&
              b.spans(column + .5) &&
              b.property == Property.liquid,
        );
        goal = row + (surface ? HeatEngine.crossingDepth : .5);
      }
      // A side passage can open while Nib is hovering below a different
      // gate. Line up with the new corridor before crossing its corner.
      if (horizontal && barrier == null) {
        final water =
            _crossesBank(row, goal) ||
            bodies.any(
              (b) =>
                  b.row == row &&
                  b.property == Property.liquid &&
                  b.inPlace &&
                  b.column >= math.min(x.floor(), column) &&
                  b.column <= math.max(x.floor(), column),
            );
        final centre = row + (water ? HeatEngine.crossingDepth : .5);
        if (water && y > centre + 1e-8) {
          vx = 0;
          velocity = _climb(_approach(centre - y, velocity));
          y += velocity / HeatEngine.hz;
          return;
        }
      }
      final delta = goal - (horizontal ? x : y);
      if (barrier == null && delta.abs() < 1e-9) {
        _leg++;
        continue;
      }
      // Brake before contact. An impulse pointing away from a face is
      // opposed by thrust, even if it arrives exactly at the stopping point.
      final speed = horizontal ? vx : velocity;
      final next =
          barrier != null &&
              sign * speed < -HeatEngine.acceleration / HeatEngine.hz &&
              sign * delta >= 0
          ? speed + sign * HeatEngine.acceleration / HeatEngine.hz
          : _approach(delta, speed);
      vx = horizontal ? next : 0;
      velocity = horizontal ? 0 : _climb(next);
      x += vx / HeatEngine.hz;
      y += velocity / HeatEngine.hz;
      return;
    }
    if (_fitsOutlet && y < 1) {
      velocity = _climb(_approach(-1 - y, velocity));
      y += velocity / HeatEngine.hz;
    } else {
      velocity = vx = 0;
    }
  }
}
