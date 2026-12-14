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

List<_Leg> _plan(HeatEngine world, {Set<Body> impassable = const {}}) {
  final walls = world.walls;
  final height = walls.length, width = walls.first.length;
  final occupied = <_Cell, Body>{
    for (final b in world.bodies)
      if (!b.passable)
        for (int i = 0; i < b.width; i++) (b.column + i, b.row): b,
  };
  final start = (world.x.floor(), world.y.floor().clamp(0, height - 1));
  final distance = {start: 0};
  final previous = <_Cell, _Cell>{};
  final frontier = {start};
  while (frontier.isNotEmpty) {
    final cell = frontier.reduce(
      (a, b) => distance[a]! <= distance[b]! ? a : b,
    );
    frontier.remove(cell);
    final (x, y) = cell;
    if (y == 0 && x >= world.exitLeft && x < world.exitRight) {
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
      return legs;
    }
    for (final (dx, dy) in const [(0, -1), (-1, 0), (1, 0), (0, 1)]) {
      final next = (x + dx, y + dy);
      final (nx, ny) = next;
      if (nx < 0 || nx >= width || ny < 0 || ny >= height || walls[ny][nx]) {
        continue;
      }
      if (impassable.contains(occupied[next])) continue;
      // A new obstruction costs more than the longest simple open route.
      final enters = occupied[next] != null && occupied[next] != occupied[cell];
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
    final gravity = Flow.gravity * (1 - velocity / Flow.terminalSpeed);
    final falling = velocity + gravity / HeatEngine.hz;
    return (unladen + load * falling) / (1 + load);
  }

  void _replan() {
    _legs = _plan(this);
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
    face(-1, -1, 0, height);
    face(width, -1, width + 1, height);
    face(0, height, width, height + 1);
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
        if (walls[row][col]) {
          face(col.toDouble(), row.toDouble(), col + 1.0, row + 1.0);
        }
      }
    }
    for (final b in bodies) {
      if (b.solid || (b.property == Property.liquid && b.inPlace)) {
        face(
          b.column.toDouble(),
          b.row + b.gap,
          b.column + b.width.toDouble(),
          b.bottom,
        );
      }
    }
  }

  void _move() {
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
            : (sign > 0 ? barrier.row.toDouble() : barrier.bottom);
        // Stop in the last open cell when crossing a flooded row.
        final standOff =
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
      final delta = goal - (horizontal ? x : y);
      if (barrier == null && delta.abs() < 1e-9) {
        _leg++;
        continue;
      }
      // Brake before contact. An impulse pointing away from a face is
      // opposed by thrust, even if it arrives exactly at the stopping point.
      final speed = horizontal ? vx : velocity;
      final next = barrier != null && sign * speed < 0
          ? speed + sign * HeatEngine.acceleration / HeatEngine.hz
          : _approach(delta, speed);
      vx = horizontal ? next : 0;
      velocity = horizontal ? 0 : _climb(next);
      x += vx / HeatEngine.hz;
      y += velocity / HeatEngine.hz;
      return;
    }
    if (x - HeatEngine.radius >= exitLeft &&
        x + HeatEngine.radius <= exitRight &&
        y < 1) {
      velocity = _climb(_approach(-1 - y, velocity));
      y += velocity / HeatEngine.hz;
    } else {
      velocity = vx = 0;
    }
  }
}
