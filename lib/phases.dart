part of 'engine.dart';

enum Phase { vapour, bead, falling }

enum _Surface { air, cold, hot, outlet }

typedef AirCell = ({int column, int row});

/// A parcel owns its mass once. This is its distribution across open air,
/// so a cell dries automatically when its last vapour condenses or vents.
extension Humidity on HeatEngine {
  bool openAir(int column, int row) =>
      row >= 0 &&
      row < walls.length &&
      column >= 0 &&
      column < walls[row].length &&
      !walls[row][column] &&
      !bodies.any(
        (b) =>
            b.row == row &&
            column >= b.column &&
            column < b.column + b.width &&
            (b.solid || b.property == Property.liquid && b.gap == 0),
      );

  Map<AirCell, double> get wetAir {
    final mass = <AirCell, double>{};
    void add(int col, int row, double amount) {
      final cell = (column: col, row: row);
      mass[cell] = (mass[cell] ?? 0) + amount;
    }

    for (final p in mist) {
      if (p.phase != Phase.vapour) continue;
      // A final parcel can start exactly at the bottom of an empty pool.
      final col = p.x.floor(), row = math.min(p.parent.row, p.y.floor());
      var local = p.mass;
      final share = local * p.spread(sceneStep) / 6;
      if (share > 0) {
        final lip = p.evaporation!.y.floor();
        for (final (dx, dy) in const [(-1, 0), (1, 0), (0, 1)]) {
          if (!openAir(col + dx, lip + dy)) continue;
          add(col + dx, lip + dy, share);
          local -= share;
        }
      }
      add(col, row, local);
    }
    return mass;
  }

  // Wet can coexist with any material property. All amounts are views of
  // existing water, never a second store or a flag that can go stale.
  double moistureOf(Object item) => switch (item) {
    AirCell cell => wetAir[cell] ?? 0,
    Body b =>
      b.boundWater +
          (b.property == Property.liquid ? b.width * (1 - b.gap) : 0.0) +
          mist
              .where((p) => p.onSurface(b))
              .fold<double>(0, (sum, p) => sum + p.mass),
    _ => 0,
  };

  bool hasProperty(Object item, Property property) => property == Property.wet
      ? moistureOf(item) > 0
      : property == Property.hot
      ? item is ThermalCell && item.inPlace && item.heat > 0
      : item is Body && item.property == property;
}

/// Recent contacts with a free surface. Only condensate restores volume.
class SurfaceImpact {
  const SurfaceImpact(this.pool, this.x, this.step, this.returned);
  final Body pool;
  final double x;
  final int step, returned;
  double get volume => pool.volumeFor(returned);
}

/// A fixed mass in flight, measured in the heat units needed to vaporise it.
/// Condensation stores latent heat at the surface until the bead falls or
/// evaporates again.
class Condensate {
  Condensate(this.parent, this.x, this.y, this.rise, this.latent, this.hold)
    : originalLatent = latent,
      vy = rise;
  final Body parent;
  final int originalLatent;
  int latent;
  final double x, rise;
  double y, vy;
  late double previousY = y;
  int hold;
  Phase phase = Phase.vapour;
  int? condensedAt;
  // The painter can replay the release even after the parcel moves on.
  ({int step, double y})? evaporation;
  bool onSurface(Body b) =>
      phase == Phase.bead &&
      (y - .08).floor() == b.row &&
      x >= b.column &&
      x < b.column + b.width;
  double spread(int step) => spreadAt(step.toDouble(), y);
  double spreadAt(double step, double height) {
    final start = evaporation;
    if (start == null) return 0;
    // Mix into neighbouring cells over half a second. Gather into the
    // rising column as soon as the opening starts to draw vapour out.
    // The leading edge can clear the lip while the tail is still below it.
    final clearance = math.max(.42, start.y % 1);
    return ((step - start.step) / (HeatEngine.hz / 2)).clamp(0.0, 1.0) *
        (1 - (start.y - height) / clearance).clamp(0.0, 1.0);
  }

  double get mass => parent.volumeFor(latent);
}

/// A softened body loses support before the interior has finished melting.
/// It remains in the scene through falling, contact, drainage and settling.
class Flow {
  Flow(this.parent, {this.releasedAt = 0})
    : x = parent.column + .5,
      y = parent.row + .5;
  static const gravity = 4.0, terminalSpeed = 3.0;
  final Body parent;
  final double x;
  double y, speed = 0, liquid = .4, drain = 0;
  late double previousY = y;
  final int releasedAt;
  int? caughtAt, settledAt;
  double impactOffset = 0, previousDrain = 0;
  final rivulets = <Runoff>[];
  bool get caught => caughtAt != null;
  bool get settled => settledAt != null;
  int returned = 0;
  bool get coating => caught && drain < 1;
  double get carriedMass => coating ? parent.mass * (1 - drain) : 0.0;
  int get heat => parent.received - returned;
}

/// Samples of the draining surface. The original body owns the total mass
/// and energy, so these trajectories add neither mass nor heat.
class Runoff {
  Runoff(this.x, this.y, this.vy, this.radius, {this.releasedAt = 0});
  final int releasedAt;
  final double x, radius;
  double y, vy;
  late double previousY = y;
  int? submergedAt;
}

extension _Phases on HeatEngine {
  double _aboveFloor(double x, double y, double radius) {
    final row = (y + radius).floor();
    if (row >= walls.length) return walls.length - radius;
    if (row >= 0 && walls[row][x.floor()]) return row - radius;
    return y;
  }

  // Heat falls off with distance. Use the exposed surface for a film,
  // and the actual droplet position after it leaves the surface.
  double _radiance(Condensate water, Body? face) {
    final tx = face == null
        ? water.x
        : x.clamp(face.column, face.column + face.width).toDouble();
    final ty = face?.bottom ?? water.y;
    final dx = tx - x, dy = ty - y;
    final distance = dx * dx + dy * dy;
    const reach2 = HeatEngine.reach * HeatEngine.reach;
    if (distance >= reach2 || !_visible(tx, ty, face)) return 0;
    return (1 - distance / reach2) * heat / capacity;
  }

  void _warmCondensate() {
    if (mist.isEmpty) return;
    // Plan the whole exposure first so every parcel sees the same Pip.
    // A warm support can release its stored condensation heat directly.
    final portions = <(Condensate, int, int)>[];
    var requested = 0;
    for (final p in mist) {
      if (p.phase == Phase.vapour) continue;
      final face = bodies.where(p.onSurface).firstOrNull;
      final warmth = face == null ? 0.0 : face.received / face.heatLimit;
      final fromSurface = math.min(
        p.latent,
        (p.originalLatent * warmth).round(),
      );
      final fromPip = math.min(
        p.latent - fromSurface,
        (2 * p.originalLatent * _radiance(p, face)).round(),
      );
      if (fromSurface + fromPip == 0) continue;
      portions.add((p, fromSurface, fromPip));
      requested += (fromPip + 7) ~/ 8;
    }
    final available = remaining;
    for (final (p, surface, share) in portions) {
      final paid = requested > available
          ? share * available ~/ (8 * requested)
          : (share + 7) ~/ 8;
      final amount = surface + math.min<int>(share, paid * 8);
      if (amount == 0) continue;
      _releaseWater(p, amount, paid);
    }
  }

  void _releaseWater(Condensate p, int amount, int paid) {
    remaining -= paid;
    evaporationHeat += paid;
    wallHeat -= amount - paid;
    final film = p.phase == Phase.bead;
    final steam = amount == p.latent
        ? p
        : Condensate(p.parent, p.x, p.y, p.rise, amount, p.hold);
    if (steam != p) {
      p.latent -= amount;
      mist.add(steam);
    }
    steam.condensedAt = film ? p.condensedAt : null;
    steam.evaporation = (step: step, y: p.y);
    steam.phase = Phase.vapour;
    steam.vy = 0;
  }

  void _applyHeat(Map<Body, int> changes) {
    final blocked = changes.keys.where((b) => !b.passable).toList();
    final released = <Body, int>{};
    changes.forEach((body, change) {
      final before = body.vaporised;
      body.received += change;
      if (change > 0) released[body] = body.vaporised - before;
    });
    // Resolve the film on the newly heated face before support is lost.
    // Its condensation heat is still in the wall. A pulse can free up to
    // eight times its own energy from that store, shared across the film.
    for (final body in released.keys) {
      if (body.property != Property.meltable || mist.isEmpty) continue;
      final film = mist.where((p) => p.onSurface(body)).toList();
      final held = film.fold<int>(0, (total, p) => total + p.latent);
      if (held == 0) continue;
      final unlocked = math.min(held, 8 * changes[body]!);
      for (final p in film) {
        final amount = p.latent * unlocked ~/ held;
        if (amount > 0) _releaseWater(p, amount, 0);
      }
    }
    released.forEach(_phaseChange);
    if (blocked.any((b) => b.passable)) _replan();
  }

  void _phaseChange(Body body, int latent) {
    if (body.property == Property.meltable) {
      if (body.full && body.mass > 0) flows.add(Flow(body, releasedAt: step));
      return;
    }
    if (body.property != Property.liquid) return;
    if (latent <= 0) return;
    final openings = [
      for (int c = body.column; c < body.column + body.width; c++)
        if (body.row == 0 || !walls[body.row - 1][c]) c,
    ];
    if (openings.isEmpty) {
      // Under a low roof some steam beads on the stone, and the rest
      // escapes through the open shafts along the same free surface.
      openings.add(body.column);
      for (final cell in body.basin) {
        for (var c = cell.column; c < cell.column + cell.width; c++) {
          if (!walls[body.row - 1][c]) openings.add(c);
        }
      }
    }
    while (latent > 0) {
      final share = math.min(quanta, latent);
      final i = (body.received - latent) ~/ quanta;
      final column = openings[i % openings.length];
      final px = column + .14 + .72 * ((i * 37) % 53) / 53;
      final py = body.row + body.gap;
      mist.add(
        Condensate(
          body,
          px,
          py,
          -.96 - .018 * (i % 5),
          share,
          // Beads collect on cold surfaces before draining into the basin.
          HeatEngine.hz * 9 ~/ 2 + 11 * (i % 7),
        ),
      );
      latent -= share;
    }
  }

  _Surface _overhead(double y, int col) {
    if (y <= 0) {
      return col >= exitLeft && col < exitRight
          ? _Surface.outlet
          : _Surface.cold;
    }
    final row = y.floor();
    if (walls[row][col]) return _Surface.cold;
    for (final b in bodies) {
      if (b.solid &&
          b.row == row &&
          col >= b.column &&
          col < b.column + b.width) {
        return b.property == Property.meltable && b.received > 0
            ? _Surface.hot
            : _Surface.cold;
      }
    }
    return _Surface.air;
  }

  void _moveFluids() {
    const dt = 1 / HeatEngine.hz;
    final now = sceneStep;
    final nextStep = now + 1;
    final pipPresent = outcome == null;
    impacts.removeWhere((hit) => now - hit.step >= HeatEngine.hz);
    final returns = <Body, int>{};
    mist.removeWhere((p) {
      p.previousY = p.y;
      final col = p.x.floor();
      switch (p.phase) {
        case Phase.vapour:
          final next = p.y + p.rise * dt;
          switch (_overhead(next - .08, col)) {
            case _Surface.air:
              p.vy = p.rise;
              p.y = next;
            case _Surface.hot:
              // Vapour stays gaseous until the passage opens.
              p.vy = 0;
            case _Surface.cold:
              // A nearby flame keeps the exposed face warm. A cold rock
              // can collect the same water again once Pip moves away.
              if (p.evaporation != null &&
                  ((pipPresent && _radiance(p, null) > 0) ||
                      now - p.evaporation!.step < HeatEngine.beat)) {
                p.vy = 0;
                break;
              }
              p.y = next;
              p.evaporation = null;
              p.phase = Phase.bead;
              p.condensedAt = nextStep;
              if (p.hold <= 0) p.hold = HeatEngine.beat;
              p.vy = 0;
              wallHeat += p.latent;
            case _Surface.outlet:
              exportedMass += p.mass;
              exportedEnergy += p.latent / quanta;
              return true;
          }
        case Phase.bead:
          final surface = _overhead(p.y - .08, col);
          if (surface == _Surface.air ||
              surface == _Surface.outlet ||
              (surface == _Surface.cold && --p.hold <= 0)) {
            p.phase = Phase.falling;
          }
        case Phase.falling:
          p.vy += 4 * dt;
          p.y += p.vy * dt;
          final body = p.parent;
          if (p.y >= body.row + body.gap) {
            impacts.add(SurfaceImpact(body, p.x, nextStep, p.latent));
            returns[body] = (returns[body] ?? 0) + p.latent;
            return true;
          }
      }
      return false;
    });

    // Resolve contacts against one snapshot. A second hit sees Pip's
    // incoming velocity and the same free surface as the first hit.
    final movingMass = 1 + carriedMass;
    double addedMass = 0, momentum = 0;
    for (final f in flows) {
      f.previousY = f.y;
      f.previousDrain = f.drain;
      for (final drop in f.rivulets) {
        drop.previousY = drop.y;
        drop.vy = math.min(3.6, drop.vy + 5 * dt);
        final next = drop.y + drop.vy * dt;
        if (drop.submergedAt == null) {
          for (final pool in bodies) {
            if (pool.property == Property.liquid &&
                pool.gap < 1 &&
                drop.x >= pool.column &&
                drop.x < pool.column + pool.width &&
                next + drop.radius >= pool.row + pool.gap &&
                drop.y < pool.bottom) {
              drop.submergedAt = nextStep;
              impacts.add(SurfaceImpact(pool, drop.x, nextStep, 0));
              break;
            }
          }
        }
        drop.y = _aboveFloor(drop.x, next, drop.radius);
        if (drop.y < next) drop.vy = 0;
      }
      if (f.settled) continue;
      // Retained heat diffuses inward. More fluid material drains faster.
      if (f.heat >= f.parent.warmup) {
        f.liquid = math.min(1, f.liquid + .38 * dt);
      }
      if (f.coating) {
        final gain = math.min(
          3 * quanta ~/ HeatEngine.hz,
          math.min(f.heat - f.parent.warmup, capacity * quanta - remaining),
        );
        if (pipPresent && gain > 0) {
          remaining += gain;
          f.returned += gain;
        }
        f.drain = math.min(1, f.drain + dt * f.liquid * .95);
        final index = f.rivulets.length;
        if (index < 4 && f.drain >= const [.24, .48, .68, .88][index]) {
          final side = index.isEven ? 1 : -1;
          final dx = f.x + side * (.32 - .042 * index);
          final radius = const [.11, .085, .14, .105][index];
          f.rivulets.add(
            Runoff(
              dx,
              _aboveFloor(dx, y + .21 + .45 * f.drain, radius),
              math.max(.35, velocity + .4),
              radius,
              releasedAt: nextStep,
            ),
          );
        }
        final wrap = (f.drain / .22).clamp(0.0, 1.0);
        final centre =
            y + f.impactOffset * (1 - wrap) + (-.18 + .55 * f.drain) * wrap;
        f.y = _aboveFloor(f.x, centre, .15);
        f.speed = velocity + .6;
        continue;
      }
      f.speed = math.min(Flow.terminalSpeed, f.speed + Flow.gravity * dt);
      f.y += f.speed * dt;
      final base = f.y + .5 - .35 * f.liquid;
      if (pipPresent &&
          !f.caught &&
          (x - f.x).abs() < .56 &&
          base >= y - HeatEngine.radius &&
          f.y <= y) {
        addedMass += f.parent.mass;
        momentum += f.parent.mass * f.speed;
        f.impactOffset = f.y - y;
        f.caughtAt = nextStep;
        continue;
      }
      final floor = base.floor();
      if (floor >= walls.length || walls[floor][f.x.floor()]) {
        // Stop the leading edge at the support. The renderer flattens
        // the rest of the mass over time from this exact contact pose.
        f.y = floor - .5 + .35 * f.liquid;
        f.speed = 0;
        f.settledAt = nextStep;
      }
    }
    if (addedMass > 0) {
      velocity = (movingMass * velocity + momentum) / (movingMass + addedMass);
    }
    if (returns.isNotEmpty) {
      final open = returns.keys.where((b) => b.passable).toList();
      returns.forEach((body, heat) => body.returned += heat);
      if (pipPresent && open.any((b) => !b.passable)) _replan();
    }
  }
}
