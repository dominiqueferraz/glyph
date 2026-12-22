part of 'engine.dart';

/// Moving quantity, measured in units of mass, cell volume and heat quanta.
/// Once released it remains a physical part of the room.
class Load with Solution {
  Load(
    this.property,
    this.mass,
    this.volume,
    this.heat, {
    bool divisible = false,
  }) : divisible = divisible || property == Property.liquid;
  @override
  int get waterUnits =>
      property == Property.liquid ? (volume * Body.waterLatent).round() : 0;
  final bool divisible;
  final Property property;
  double mass, volume;
  int heat;
  double x = 0, y = 0, vx = 0, vy = 0;
  double? _previousX, _previousY;
  double xAt(double blend) => x + ((_previousX ?? x) - x) * (1 - blend);
  double yAt(double blend) => y + ((_previousY ?? y) - y) * (1 - blend);
  bool settled = false;
  int _restTicks = 0;
  double get radius => math.sqrt(volume) * .38;
  Object get state => (
    property,
    divisible,
    mass,
    volume,
    heat,
    soluteUnits,
    x,
    y,
    vx,
    vy,
    settled,
  );
}

/// Matter shares a single weight and volume budget. Keep the constituents
/// separate so releasing a mixed load preserves both matter and heat.
class Cargo {
  final _parts = <Load>[];
  Iterable<Load> get loads => _parts;
  double get mass => loads.fold(0.0, (sum, l) => sum + l.mass);
  double get volume => loads.fold(0.0, (sum, l) => sum + l.volume);
  void _add(
    Property kind,
    double m,
    double v,
    int heat,
    bool divisible,
    int solute,
  ) {
    // Merge scoops, but keep each whole solid intact through Drop.
    final load = divisible
        ? _parts.where((l) => l.divisible && l.property == kind).firstOrNull
        : null;
    if (load == null) {
      _parts.add(
        Load(kind, m, v, heat, divisible: divisible)..soluteUnits = solute,
      );
      return;
    }
    load.mass += m;
    load.volume += v;
    load.heat += heat;
    load.soluteUnits += solute;
  }
}

extension Mechanics on HeatEngine {
  static const double defaultMomentum = 1;
  static const double capacityVolume = .5;
  static const double portion = .25;
  static const int _restLimit = 10 * HeatEngine.hz;
  static const double _waterSkidLimit = .07; // cells per physics tick

  Iterable<_Cell> _faces(Spell reach) sync* {
    final col = x.floor(), row = y.floor();
    if (reach == Spell.nearby) {
      for (final s in Spell.directions) {
        final (dx, dy) = s.direction!;
        yield (col + dx, row + dy);
      }
      yield (col, row);
    } else if (reach == Spell.ahead) {
      if (_leg < _legs.length) {
        final l = _legs[_leg];
        yield (col + l.dx, row + l.dy);
      }
    } else if (reach.direction case final d?) {
      yield (col + d.$1, row + d.$2);
    }
  }

  void _act(Rule rule, PhysicalAction action) {
    if (action == PhysicalAction.drop) {
      final held = cargo;
      if (held == null) return;
      for (final load in held.loads) {
        load
          ..x = x
          ..y = y
          ..vx = vx
          ..vy = velocity;
        released.add(load);
      }
      cargo = null;
      interactions[rule] = (x, y);
      return;
    }
    final options = _faces(rule.reach).toList()
      ..sort(
        (a, b) => _distanceSquared(
          a.$1 + .5,
          a.$2 + .5,
        ).compareTo(_distanceSquared(b.$1 + .5, b.$2 + .5)),
      );
    for (final (col, row) in options) {
      if (row < 0 ||
          col < 0 ||
          row >= walls.length ||
          col >= walls.first.length) {
        continue;
      }
      // Glyphs reach diagonally even when both intervening faces are solid.
      final at = bodies.where(
        (b) => b.column == col && b.row == row && b.inPlace,
      );
      if (action == PhysicalAction.bind) {
        if (_bind(rule, at, (col, row))) return;
        continue;
      }
      if (action == PhysicalAction.pickUp) {
        if (_pick(col, row, at, rule.target!)) {
          _inertial = true;
          interactions[rule] = (col + .5, row + .5);
          _replan();
          return;
        }
        continue;
      }
      // Push and Pull consider the whole body, never its liquid part.
      final fixed = hasProperty((col, row), rule.target!);
      final piece = at
          .where((b) => b.solid && hasProperty(b, rule.target!))
          .firstOrNull;
      final loose = released
          .where(
            (l) =>
                l.x.floor() == col &&
                l.y.floor() == row &&
                hasProperty(l, rule.target!),
          )
          .firstOrNull;
      if (!fixed && piece == null && loose == null) continue;
      final tx = loose?.x ?? (piece?.left ?? col) + .5,
          ty = loose?.y ?? (piece?.top ?? row) + .5;
      final dx = tx - x, dy = ty - y;
      final length = math.sqrt(dx * dx + dy * dy);
      if (length < 1e-6) continue;
      final k =
          (action == PhysicalAction.pull ? 1 : -1) * defaultMomentum / length;
      final ix = k * dx, iy = k * dy;
      _phases?.hit(
        _cursor - 1,
        loose ?? piece ?? (col, row),
        x,
        y,
        vx,
        velocity,
        ix / (1 + carriedMass),
        iy / (1 + carriedMass),
      );
      vx += ix / (1 + carriedMass);
      velocity += iy / (1 + carriedMass);
      if (loose != null) {
        loose.vx -= ix / loose.mass;
        loose.vy -= iy / loose.mass;
        loose.settled = false;
      } else if (piece != null && !attached(piece)) {
        piece.drift -= ix / piece.movingMass;
        piece._fallSpeed -= iy / piece.movingMass;
      }
      _inertial = true;
      // Remember angled contact even after a long horizontal stretch.
      // Twin Lift can return to the earlier angle minutes later.
      if (_horizontal case final watch?) {
        if (iy != 0) _obliqueContacts.add((col, row));
        if (_obliqueContacts.contains((col, row))) watch.clear();
      }
      if (_wobble != null || _horizontal != null || _still != null) {
        _impulses.add((rule, loose ?? piece ?? (col, row)));
      }
      interactions[rule] = (tx, ty);
      return;
    }
  }

  bool _sealed(int col, int row, [List<Body>? among]) =>
      row < 0 ||
      col < 0 ||
      row >= walls.length ||
      col >= walls.first.length ||
      walls[row][col] ||
      (among ?? bodies).any(
        (b) =>
            b.column == col &&
            b.row == row &&
            (b.solid || frost && b.iceDepth > 0) &&
            !canPass(b),
      );

  bool _pick(int col, int row, Iterable<Body> at, Property target) {
    if (target != Property.loose) return false;
    final held = cargo;
    final room = math.min(portion, volumeLimit - (held?.volume ?? 0));
    final weight = cargoLimit - (held?.mass ?? 0);
    if (room <= 1e-8 || weight <= 1e-8) return false;
    void store(
      Property kind,
      double m,
      double v,
      int heat,
      double dx,
      double dy, {
      bool divisible = true,
      int solute = 0,
    }) {
      final before = 1 + carriedMass;
      vx = (vx * before + dx * m) / (before + m);
      velocity = (velocity * before + dy * m) / (before + m);
      (cargo ??= Cargo())._add(kind, m, v, heat, divisible, solute);
    }

    final pad = circuit?.pads[(col, row)];
    if (pad != null && containedLiquid(pad) != null) {
      final units = math.min(
        pad.waterUnits,
        (math.min(room, weight) * Body.waterLatent).floor(),
      );
      if (units == 0) return false;
      final amount = units / Body.waterLatent;
      store(Property.liquid, amount, amount, 0, 0, 0, solute: pad.draw(units));
      return true;
    }
    for (final l in released) {
      if (l.x.floor() != col || l.y.floor() != row) {
        continue;
      }
      if (!hasProperty(l, target)) continue;
      final fraction = l.divisible
          ? math.min(1.0, math.min(room / l.volume, weight / l.mass))
          : 1.0;
      if (!l.divisible &&
          (l.mass > weight || l.volume > volumeLimit - (held?.volume ?? 0))) {
        continue;
      }
      final m = l.mass * fraction, v = l.volume * fraction;
      final heat = (l.heat * fraction).round();
      store(
        l.property,
        m,
        v,
        heat,
        l.vx,
        l.vy,
        divisible: l.divisible,
        solute: l._withdraw((v * Body.waterLatent).round()),
      );
      if (fraction == 1) {
        released.remove(l);
      } else {
        l.mass -= m;
        l.volume -= v;
        l.heat -= heat;
      }
      return true;
    }
    for (final b in at) {
      final liquid = b.property == Property.liquid;
      // A wet solid and the liquid in its pores are different targets.
      final contents = b.boundWater > 0 ? containedLiquid(b) : null;
      if (!hasProperty(contents ?? b, target)) continue;
      if (contents == null && bondFor(b) != null) continue;
      final kind = liquid || contents != null ? Property.liquid : b.property;
      if (kind != Property.liquid && b.mass <= 0) continue;
      if (kind == Property.liquid) {
        final amount = math.min(room, weight);
        if (liquid) {
          final available = b.liquidUnits;
          final units = math.min(available, b._unitsWithin(amount));
          if (units <= 0) continue;
          final mass = b.volumeFor(units);
          final heat = (b.heat * units / available).round();
          final solute = b._withdraw((mass * Body.waterLatent).round());
          b.received -= heat;
          b.missing += units;
          _levelPool(b);
          store(kind, mass, mass, heat, b.drift, b._fallSpeed, solute: solute);
        } else {
          final mass = math.min(b.boundWater, amount);
          // A dry rush unfolds downwards. Leave the water in its
          // fibres while Nib is in the space the folds would occupy.
          if (b.contraction > 0 &&
              _overlapsNib(
                b.left,
                b.top,
                b.left + b.faceWidth,
                b.top + b.heightFor(b.boundWater - mass),
              )) {
            continue;
          }
          final solute = b._withdraw((mass * Body.waterLatent).round());
          b.boundWater -= mass;
          store(kind, mass, mass, 0, b.drift, b._fallSpeed, solute: solute);
        }
        return true;
      }
      final v = b.divisible
          ? math.min(b.bulk, math.min(room, weight / b.density))
          : b.bulk;
      final m = b.density * v;
      if (v > volumeLimit - (held?.volume ?? 0) || m > weight || v <= 0) {
        continue;
      }
      final heat = (b.heat * v / b.bulk).round();
      store(kind, m, v, heat, b.drift, b._fallSpeed, divisible: b.divisible);
      b.received -= heat;
      b.mass -= m;
      b.bulk -= v;
      return true;
    }
    return false;
  }

  double _displacement(Body b, Body other) {
    final overlap =
        math.min(other.left + other.width, b.left + b.faceWidth) -
        math.max(other.left, b.left);
    if (overlap > 0) {
      // A fully submerged block may displace every drop in its own
      // square. Only the connected waterline tells us if it is wet.
      var surface = other.faceTop;
      if (!other.inPlace) {
        if (other._occupied == 0) return 0;
        surface = other.bottom;
        for (final neighbour in other.basin) {
          if (!neighbour.inPlace) continue;
          surface = math.min(surface, neighbour.faceTop);
          if (surface <= other.top) break;
        }
        surface = math.max(surface, other.top);
      }
      return overlap *
          (math.min(b.faceBottom, other.bottom - other.iceDepth) -
                  math.max(b.faceTop, surface))
              .clamp(0, 1);
    }
    return 0;
  }

  // Integrate loose squares against the same solid faces used by Nib.
  void _translate(Body b, {Body? partner}) {
    if (circuit?.desert?.fused.contains(b) == true) return;
    final dt = 1 / HeatEngine.hz;
    final width = b.faceWidth, height = b.heightFor(b.boundWater);
    double buoyancy = 0;
    final proposedX = b.left + b.drift * dt;
    // The body is fixed while its surroundings are scanned. Read its faces
    // once instead of on every comparison.
    final faces = _Clearance(
      left: b.left,
      width: width,
      top: b.faceTop,
      bottom: b.faceBottom,
      gap: b.gap,
      proposedX: proposedX,
      floor: walls.length.toDouble(),
      right: walls.first.length.toDouble(),
    );
    final limit = faces.limit;

    for (
      int r = math.max(0, b.row - 2);
      r <= math.min(walls.length - 1, b.row + 2);
      r++
    ) {
      for (
        int c = math.max(0, b.column - 2);
        c <= math.min(walls.first.length - 1, b.column + 2);
        c++
      ) {
        if (walls[r][c]) limit(c.toDouble(), r.toDouble(), c + 1.0, r + 1.0);
      }
    }
    final top = b.top, near = b.left;
    for (final other in bodies) {
      if (b == other || other == partner) continue;
      // As with walls, only nearby faces can stop or float it in one step.
      if (other.top > top + 3 ||
          other.top < top - 3 ||
          other.left > near + 3 ||
          other.left + other.width < near - 3) {
        continue;
      }
      if (other.solid && other.faceBottom > other.faceTop) {
        limit(
          other.left,
          other.faceTop,
          other.left + other.faceWidth,
          other.faceBottom,
        );
      }
      if (other.property == Property.liquid) {
        // A sunken load can displace the last drop over a shelf. Its
        // underside still collides with the ice even when the bed is dry.
        if (other.iceDepth > 0) {
          limit(
            other.left,
            other.bottom - other.iceDepth,
            other.left + other.width,
            other.bottom,
          );
        }
        buoyancy += _displacement(b, other);
      }
    }
    if (outcome == null) {
      limit(
        x - HeatEngine.radius,
        y - HeatEngine.radius,
        x + HeatEngine.radius,
        y + HeatEngine.radius,
      );
    }
    // Gravity and buoyancy accelerate a joined pair as one load.
    if (partner != null) {
      for (final water in bodies) {
        if (water.property == Property.liquid) {
          buoyancy += _displacement(partner, water);
        }
      }
      buoyancy *= b.movingMass / (b.movingMass + partner.movingMass);
    }
    b._fallSpeed = Gravity.fall(
      b._fallSpeed,
      displaced: buoyancy,
      mass: b.movingMass,
    );
    if (buoyancy > 0) {
      b._fallSpeed *= 1 - 6 * dt;
      if ((buoyancy - b.movingMass).abs() < 1e-6 && b._fallSpeed.abs() < 1e-6) {
        b._fallSpeed = 0;
      }
    }
    final floor = faces.floor, roof = faces.roof;
    final ny = (b.top + b._fallSpeed * dt).clamp(
      roof,
      math.max(roof, floor - height),
    );
    if (ny == floor - height || ny == roof) b._fallSpeed = 0;
    faces.clearCorners(ny.toDouble(), height);
    final left = faces.leftLimit, right = faces.right;
    final nx = proposedX.clamp(left, math.max(left, right - width));
    if (nx == left || nx == right - width) {
      circuit?.desert?.impact(b);
      b.drift = 0;
    }
    final floorCell = (b.column, b.row + 1);
    final friction = switch (circuit?.fixed[floorCell]) {
      SparkMaterial.pitchFilm => 2.5,
      SparkMaterial.waterFilm => .25,
      _ => slip[floorCell] ?? 1.0,
    };
    final loss =
        dt *
        (buoyancy > 0
            ? .7
            : ny == floor - height
            ? friction * .24
            : 0.0);
    b.drift = b.drift.sign * math.max(0, b.drift.abs() - loss);
    b.offset = nx.toDouble() - b.initialColumn;
    b._drop = ny.toDouble() - b.initialRow;
  }

  void _drainPores() {
    for (final b in bodies) {
      if (!b.solid ||
          b.seep <= 0 ||
          b.boundWater <= 0 ||
          _sealed(b.column, b.row + 1)) {
        continue;
      }
      final amount = math.min(b.boundWater, b.seep);
      _drip(b, amount, b.bottom + math.sqrt(amount) * .38);
    }
  }

  void _drip(Body b, double amount, double y) {
    final solute = b._withdraw((amount * Body.waterLatent).round());
    b.boundWater -= amount;
    released.add(
      Load(Property.liquid, amount, amount, 0)
        ..soluteUnits = solute
        ..x = b.left + .5
        ..vx = b.drift
        ..vy = b._fallSpeed
        ..y = y,
    );
  }

  bool _overlapsNib(double left, double top, double right, double bottom) {
    const r = HeatEngine.radius;
    return outcome == null &&
        x + r > left &&
        x - r < right &&
        y + r > top &&
        y - r < bottom;
  }

  void _transport() {
    if (released.isEmpty) return;
    // Many drops can rest at once. Scan only the bodies in each one's column.
    // Bodies keep their columns here, but can melt, fill or swell.
    final columns = <int, List<Body>>{};
    for (final b in bodies) {
      (columns[b.column] ??= []).add(b);
    }
    bool sealed(int col, int row) =>
        _sealed(col, row, columns[col] ?? const []);
    for (final l in released.toList()) {
      l._previousX = l.x;
      l._previousY = l.y;
      // Recheck the support even for a resting load. Its floor can move,
      // retract or melt between steps.
      l.settled = false;
      final r = l.radius;
      // Resolve the combined impulse of the whole beat. A glancing hit
      // against a flat floor otherwise creates a one-tick sideways skid.
      final rest = l._restTicks;
      l._restTicks = 0;
      if (l.property == Property.liquid &&
          l.vy > 0 &&
          l.vy <= .1 * l.vx.abs() &&
          l.vx.abs() / HeatEngine.hz <= _waterSkidLimit &&
          (l.y + r - (l.y + r).round()).abs() < 1e-8 &&
          sealed(l.x.floor(), (l.y + r).round())) {
        _trackWaterRest = true;
        if (rest == _restLimit) l.vx = 0;
      }
      l.vy = Gravity.fall(l.vy);
      final next = l.x + l.vx / HeatEngine.hz;
      if (sealed((next + r * l.vx.sign).floor(), l.y.floor())) {
        l.vx = 0;
      } else {
        l.x = next;
      }
      final ny = l.y + l.vy / HeatEngine.hz;
      final col = l.x.floor(), row = (ny + r * l.vy.sign).floor();
      // A dry bed has its surface exactly on the floor seam. Sweep
      // across that seam before testing the solid in the next square.
      final contact = (columns[col] ?? const <Body>[])
          .where(
            (b) =>
                b.column == col &&
                (b.row == row && (b.solid || b.property == Property.liquid) ||
                    b.row == row - 1 &&
                        b.property == Property.liquid &&
                        l.y + r <= b.faceTop &&
                        ny + r >= b.faceTop),
          )
          .firstOrNull;
      if (contact != null && l.vy >= 0 && l.property == Property.liquid) {
        if (contact.frozenBed &&
            !contact.detached &&
            contact.iceDepth < 1 &&
            l.volume * Body.waterLatent >= 1 &&
            ny + r >= contact.faceTop) {
          _unsealBed(contact);
        }
        if (contact.property == Property.liquid && ny + r >= contact.faceTop) {
          final units = math.min(
            contact._unitsWithin(l.volume),
            contact._region
                ? contact.basin.fold<int>(
                    0,
                    (n, b) =>
                        n + b.missing + b.vaporised - b.returned - b._occupied,
                  )
                : math.max(
                    0,
                    contact.missing + contact.vaporised - contact.returned,
                  ),
          );
          if (units > 0) {
            final v = contact.volumeFor(units);
            final h = (l.heat * v / l.volume).round();
            contact.soluteUnits += l._withdraw((v * Body.waterLatent).round());
            contact.missing -= units;
            if (contact.iceDepth > 0) {
              _linkBasins();
            } else {
              _levelPool(contact);
            }
            _restoreBedHeat(contact.basin);
            if (h > 0) _applyHeat({contact: h});
            l.mass -= v;
            l.volume -= v;
            l.heat -= h;
            _replan();
          }
        } else if (contact.porous && contact.inPlace && !contact.saturated) {
          final v = math.min(
            l.volume,
            contact.poreCapacity - contact.boundWater,
          );
          if (_wouldSwellIntoNib(contact, v)) {
            // Keep the scoop intact and retry once Nib clears the gap.
            l.y = math.max(l.y, contact.faceTop - r);
            l.vy = 0;
            l.vx = contact.drift;
            l.settled = true;
            continue;
          }
          final h = (l.heat * v / l.volume).round();
          contact.soluteUnits += l._withdraw((v * Body.waterLatent).round());
          _soak(contact, v, h);
          l.mass -= v;
          l.volume -= v;
          l.heat -= h;
          _replan();
        }
        if (l.volume < 1e-8) {
          released.remove(l);
          continue;
        }
      }
      if (contact != null &&
          l.vy >= 0 &&
          contact.divisible &&
          l.divisible &&
          contact.property == l.property &&
          ny + r >= contact.faceTop) {
        var v = math.min(l.volume, 1 - contact.bulk);
        // A pile stores no more heat than its limit. Only the part of a
        // warm scoop whose heat fits can merge. The rest waits on top.
        final room = math.max(0, contact.heatLimit - contact.received);
        final hot = v > 0 && l.heat > room;
        if (hot) v = math.min(v, l.volume * room / l.heat);
        if (hot && v <= 1e-8 ||
            v > 0 &&
                _overlapsNib(
                  contact.left,
                  contact.faceTop - v,
                  contact.left + contact.faceWidth,
                  contact.faceTop,
                )) {
          // Keep a falling scoop separate until it can settle without
          // raising the surface through Nib or overfilling its heat.
          l.y = contact.faceTop - r;
          l.vy = 0;
          l.vx = contact.drift;
          l.settled = true;
          continue;
        }
        if (v > 0) {
          final m = l.mass * v / l.volume;
          final h = math.min(room, (l.heat * v / l.volume).round());
          contact
            ..bulk += v
            ..mass += m
            ..received += h;
          l.volume -= v;
          l.mass -= m;
          l.heat -= h;
          _replan();
          if (l.volume < 1e-8) {
            released.remove(l);
            continue;
          }
        }
      }
      if (sealed(col, row) &&
          (contact == null ||
              (l.vy >= 0
                  ? ny + r >= contact.faceTop
                  : ny - r <= contact.faceBottom))) {
        if (l.vy > 0) {
          l.y = (contact?.faceTop ?? row.toDouble()) - r;
          l.settled = true;
          l.vx = 0;
          if (l.property == Property.liquid &&
              contact == null &&
              l.x == l._previousX &&
              l.y == l._previousY) {
            l._restTicks = math.min(rest + 1, _restLimit);
          }
        } else if (l.vy < 0) {
          l.y = (contact?.faceBottom ?? row + 1.0) + r;
        }
        l.vy = 0;
      } else {
        l.y = ny;
      }
    }
  }
}

// The faces that bound one loose body during a single integration step.
// When a loose block moves diagonally, the vertical step can put a
// previously clear corner in the way of the horizontal step.
class _Clearance {
  _Clearance({
    required this.left,
    required this.width,
    required this.top,
    required this.bottom,
    required this.gap,
    required this.proposedX,
    required this.floor,
    required this.right,
  });
  static const eps = 1e-7;
  final double left, width, top, bottom, gap, proposedX;
  double floor, right, roof = 0, leftLimit = 0;
  List<double>? _corners;

  void limit(double x0, double y0, double x1, double y1) {
    if (left + width > x0 + eps && left < x1 - eps) {
      if (bottom <= y0 + eps) floor = math.min(floor, y0);
      if (top >= y1 - eps) roof = math.max(roof, y1 - gap);
    }
    if (bottom > y0 + eps && top < y1 - eps) {
      if (left + width <= x0 + eps) right = math.min(right, x0);
      if (left >= x1 - eps) leftLimit = math.max(leftLimit, x1);
    } else if ((left + width <= x0 + eps && proposedX + width > x0) ||
        (left >= x1 - eps && proposedX < x1)) {
      (_corners ??= [])
        ..add(x0)
        ..add(y0)
        ..add(x1)
        ..add(y1);
    }
  }

  void clearCorners(double ny, double height) {
    final corners = _corners;
    if (corners == null) return;
    for (var i = 0; i < corners.length; i += 4) {
      final x0 = corners[i], y0 = corners[i + 1];
      final x1 = corners[i + 2], y1 = corners[i + 3];
      if (ny + height <= y0 + eps || ny + gap >= y1 - eps) continue;
      if (left + width <= x0 + eps) right = math.min(right, x0);
      if (left >= x1 - eps) leftLimit = math.max(leftLimit, x1);
    }
  }
}
