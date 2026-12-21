part of 'engine.dart';

typedef _Face = ({double left, double top, double right, double bottom});

_Face _face(Object end) {
  if (end is Body) {
    return (
      left: end.left,
      top: end.faceTop,
      right: end.left + end.faceWidth,
      bottom: end.faceBottom,
    );
  }
  final (x, y) = end as _Cell;
  return (
    left: x.toDouble(),
    top: y.toDouble(),
    right: x + 1.0,
    bottom: y + 1.0,
  );
}

// A point contact (including two diagonal corners) cannot support a joint.
bool _touching(Object a, Object b) {
  final p = _face(a), q = _face(b);
  final w = math.min(p.right, q.right) - math.max(p.left, q.left);
  final h = math.min(p.bottom, q.bottom) - math.max(p.top, q.top);
  return w.abs() < 1e-6 && h > 1e-6 || h.abs() < 1e-6 && w > 1e-6;
}

class Bond {
  Bond._(this.first, this.second);
  final Body first;
  final Object second;
  double _wear = 0;
  double get strain => _wear.clamp(0, 1);
  Object get state => (first, second, _wear);
  bool joins(Object end) => first == end || second == end;
  (double, double) get joint {
    final p = _face(first), q = _face(second);
    return (
      (math.max(p.left, q.left) + math.min(p.right, q.right)) / 2,
      (math.max(p.top, q.top) + math.min(p.bottom, q.bottom)) / 2,
    );
  }
}

extension Binding on HeatEngine {
  static const slots = 3;
  static const cost = 1;
  double get cargoLimit =>
      HeatEngine.payloadLimit * (slots - _bonds.length) / slots;
  double get volumeLimit =>
      Mechanics.capacityVolume * (slots - _bonds.length) / slots;
  Bond? bondFor(Body b) => _bonds.where((j) => j.joins(b)).firstOrNull;
  bool _available(Body b) =>
      b.solid &&
      b.inPlace &&
      b.faceBottom > b.faceTop &&
      b.faceWidth > 0 &&
      bondFor(b) == null;

  bool _canJoin(Object a, Object b) =>
      _touching(a, b) &&
      !(a is Body && _snapped.contains((a, b))) &&
      !(b is Body && _snapped.contains((b, a)));

  bool _bind(Rule rule, Iterable<Body> at, _Cell cell) {
    final space = (slots - _bonds.length - 1) / slots;
    if ((cargo?.mass ?? 0) > HeatEngine.payloadLimit * space + 1e-9 ||
        (cargo?.volume ?? 0) > Mechanics.capacityVolume * space + 1e-9) {
      return false;
    }
    final solids = bodies.where(_available).toList();
    for (final target in <Object>[
      ...at.where(_available),
      if (_anchor(cell)) cell,
    ]) {
      if (!hasProperty(target, rule.target!)) continue;
      final fixed = target is! Body || attached(target);
      final face = _face(target);
      // Prefer the touching piece over the surrounding masonry. For ties,
      // the contact nearest the wisp wins.
      final choices = <Object>[
        for (final b in solids)
          if (b != target && (!fixed || !attached(b)) && _canJoin(target, b)) b,
        if (!fixed)
          for (int y = face.top.floor() - 1; y <= face.bottom.ceil(); y++)
            for (int x = face.left.floor() - 1; x <= face.right.ceil(); x++)
              if (_anchor((x, y)) && _canJoin(target, (x, y))) (x, y),
      ];
      double distance(Object other) {
        final q = _face(other);
        return _distanceSquared((q.left + q.right) / 2, (q.top + q.bottom) / 2);
      }

      choices.sort(
        (a, b) => (a is Body) == (b is Body)
            ? distance(a).compareTo(distance(b))
            : a is Body
            ? -1
            : 1,
      );
      if (choices.isEmpty) continue;
      final other = choices.first;
      final bond = fixed
          ? Bond._(other as Body, target)
          : Bond._(target, other);
      _bonds.add(bond);
      _shareMomentum(bond);
      interactions[rule] = bond.joint;
      final n = math.min(reserveUnits, cost * quanta);
      boundCost += n;
      remaining += frost ? n : -n;
      return true;
    }
    return false;
  }

  bool _anchor(_Cell c) {
    final (x, y) = c;
    return y >= 0 &&
        y < walls.length &&
        x >= 0 &&
        x < walls[y].length &&
        _fixedWall(x, y) &&
        !sources.any((s) => s.row == y && s.column == x && s.molten);
  }

  Body? _partner(Bond j) => switch (j.second) {
    Body b when !attached(b) => b,
    _ => null,
  };

  void _shareMomentum(Bond j) {
    final a = j.first, b = _partner(j);
    if (b == null || attached(a)) {
      a.drift = a._fallSpeed = 0;
      if (b != null) b.drift = b._fallSpeed = 0;
      return;
    }
    final m = a.movingMass, n = b.movingMass;
    a.drift = b.drift = (a.drift * m + b.drift * n) / (m + n);
    a._fallSpeed = b._fallSpeed =
        (a._fallSpeed * m + b._fallSpeed * n) / (m + n);
  }

  void _strainBonds({bool advance = true}) {
    if (_snapped.isNotEmpty) {
      _snapped.removeWhere(
        (pair) =>
            !pair.$1.solid ||
            pair.$2 is Body && !(pair.$2 as Body).solid ||
            !_touching(pair.$1, pair.$2),
      );
    }
    _bonds.removeWhere((j) {
      final a = j.first, other = j.second;
      if (!a.solid ||
          !bodies.contains(a) ||
          (other is Body
              ? !other.solid || !bodies.contains(other)
              : !_anchor(other as _Cell)) ||
          !_touching(a, other)) {
        return true;
      }
      if (!advance) return false;
      final b = _partner(j);
      final face = _face(other);
      final vertical =
          (face.top - a.faceBottom).abs() < 1e-6 ||
          (face.bottom - a.faceTop).abs() < 1e-6;
      // One unit of hanging mass holds for three seconds. Free pairs
      // move together, with less stress across a horizontal seam.
      final load = a.movingMass + (b?.movingMass ?? 0);
      j._wear += load / (HeatEngine.hz * (vertical ? 3 : 5));
      if (j._wear < 1 - 1e-10) return false;
      // A repeating glyph cannot renew a broken joint in place.
      _snapped.add((a, other));
      return true;
    });
  }

  void _moveBond(Bond j) {
    _shareMomentum(j);
    final a = j.first, b = _partner(j);
    if (b == null || attached(a)) return;
    final ax = a.offset, ay = a._drop, bx = b.offset, by = b._drop;
    // Sweep both faces against the world, excluding only each other.
    // Respect the nearer collision on each axis and conserve momentum.
    _translate(a, partner: b);
    _translate(b, partner: a);
    double common(double u, double v) => u * v <= 0
        ? 0
        : u.abs() < v.abs()
        ? u
        : v;
    final dx = common(a.offset - ax, b.offset - bx);
    final dy = common(a._drop - ay, b._drop - by);
    a.offset = ax + dx;
    b.offset = bx + dx;
    a._drop = ay + dy;
    b._drop = by + dy;
    if (dx == 0) a.drift = b.drift = 0;
    if (dy == 0) a._fallSpeed = b._fallSpeed = 0;
    _shareMomentum(j);
  }
}
