part of 'engine.dart';

enum Phase { vapour, bead, falling }

enum _Surface { air, solid, outlet }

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
    Load(property: Property.liquid, :final volume) => volume,
    Body b =>
      b.boundWater +
          b.liquidDepth +
          mist
              .where((p) => p.onSurface(b))
              .fold<double>(0, (sum, p) => sum + p.mass),
    _ => 0,
  };
}

/// Recent contacts with a free surface. Only condensate restores volume.
class SurfaceImpact {
  const SurfaceImpact(
    this.pool,
    this.x,
    this.step,
    this.returned, {
    this.speed = 1,
    this.radius = 0,
  });
  final double speed, radius;
  double get amplitude {
    final size = returned == 0 ? radius * radius / .01 : volume * 16;
    return (returned == 0 ? .084 : .042) *
        math.sqrt((size * speed / 3).clamp(0.0, 1.5));
  }

  final Body pool;
  final double x;
  final int step, returned;
  double get volume => pool.volumeFor(returned);
}

/// A fixed mass in flight, measured in the heat units needed to vaporise it.
/// Condensation stores latent heat at the surface until the bead falls or
/// evaporates again.
class Condensate {
  Condensate(this._parent, this.x, this.y, this.rise, this.latent, this.hold)
    : originalLatent = latent,
      vy = rise;
  final Body _parent;
  Body get parent => _parent._vacated ?? _parent;
  final int originalLatent;
  int latent;
  final double x, rise;
  double y, vy;
  late double previousY = y;
  int hold;
  int contactSteps = 0;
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
    : x = parent.left + .5,
      y = parent.top + .5,
      speed = parent._fallSpeed;
  final Body parent;
  double x;
  double y, speed, liquid = .4, drain = 0;
  late double previousY = y;
  final int releasedAt;
  int? caughtAt, settledAt, submergedAt;
  double impactOffset = 0, previousDrain = 0;
  final rivulets = <Runoff>[];
  bool get caught => caughtAt != null;
  bool get settled => settledAt != null;
  int returned = 0, toIce = 0, toWater = 0;
  int get conducted => toIce + toWater;
  int _previousConducted = 0;
  double warmthAt(double phase) =>
      (heat + (conducted - _previousConducted) * (1 - phase)) /
      parent.heatLimit;
  double get halfHeight => .5 - .35 * liquid;
  bool get mobile => heat > 0 && heat >= parent.warmup;
  bool get coating => caught && drain < 1 && mobile;
  bool get shed => caught && drain < 1 && !mobile;
  double get carriedMass => coating ? parent.mass * (1 - drain) : 0.0;
  int get heat => parent.received - returned - conducted;

  // Recheck the actual surface each beat. The splash timestamp alone
  // cannot tell whether there is still water around the glass.
  bool touchesWater(Body pool) =>
      (!caught || shed) && pool._immerses(x, y, halfHeight) ||
      rivulets.any((d) => pool._immerses(d.x, d.y, d.radius));

  // Drops sample the same pane. Count one thermal contact per face even
  // when several rivulets touch it, and ignore the drained coating.
  bool restsOn(Body support) {
    bool touches(double x, double base) =>
        x >= support.column &&
        x < support.column + support.width &&
        (base - support.top).abs() < 1e-9;
    return (!caught || shed) && settled && touches(x, y + halfHeight) ||
        rivulets.any((d) => touches(d.x, d.y + d.radius));
  }
}

/// Samples of the draining surface. The original body owns the total mass
/// and energy, so these trajectories add neither mass nor heat.
class Runoff {
  Runoff(this.x, this.y, this.vy, this.radius, {this.releasedAt = 0});
  final int releasedAt;
  double x;
  final double radius;
  double y, vy;
  late double previousY = y;
  int? submergedAt, landedAt;
}

extension on Body {
  bool _immerses(double x, double y, double radius) {
    if (property != Property.liquid ||
        x < column ||
        x >= column + width ||
        y - radius >= bottom - iceDepth ||
        y + radius < top) {
      return false;
    }
    final surface = gap;
    return surface < 1 && y + radius >= top + surface;
  }
}

extension _Phases on HeatEngine {
  int? _splash(double x, double y, double radius, double speed) {
    for (final pool in bodies) {
      if (!pool._immerses(x, y, radius)) continue;
      final hit = SurfaceImpact(
        pool,
        x,
        sceneStep + 1,
        0,
        speed: speed,
        radius: radius,
      );
      impacts.add(hit);
      return hit.step;
    }
    return null;
  }

  double _aboveFloor(double x, double y, double radius) {
    final row = (y + radius).floor();
    if (row >= walls.length) return walls.length - radius;
    if (_supportsDeposits(x.floor(), row)) return row - radius;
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
    const reach2 = HeatEngine.radiantReach * HeatEngine.radiantReach;
    if (distance >= reach2 || !_visible(tx, ty, face)) return 0;
    return (1 - distance / reach2) * heat / capacity;
  }

  // Round cumulative shares only at their boundaries. Splitting an
  // exposure into more parcels cannot multiply the price or lose a tail.
  List<int> _shares(List<double> weights, {int? limit}) {
    final requested = weights.fold(0.0, (sum, w) => sum + w);
    final total = math.min(requested.round(), limit ?? requested.round());
    if (total == 0) return List.filled(weights.length, 0);
    final scale = limit != null && requested > limit ? limit / requested : 1.0;
    var sum = 0.0, assigned = 0;
    final portions = <int>[];
    for (final weight in weights) {
      sum += weight;
      final next = (sum * scale).round();
      final part = next - assigned;
      assigned = next;
      portions.add(part);
    }
    return portions;
  }

  void _warmCondensate() {
    final drops = mist.where((p) => p.phase != Phase.vapour).toList();
    if (drops.isEmpty) return;
    final surfaces = <double>[], radiation = <double>[];
    for (final p in drops) {
      final face = bodies.where(p.onSurface).firstOrNull;
      // Latent heat spent melting ice or a sea seal does not warm its surface.
      final warmth =
          face == null || face.atMeltingPoint || face.sea && face.meltsToWater
          ? 0.0
          : face.heat / face.heatLimit;
      surfaces.add(math.min(p.latent.toDouble(), p.originalLatent * warmth));
      radiation.add(2 * p.originalLatent * _radiance(p, face));
    }
    final released = _shares(surfaces);
    final fromNib = _shares([
      for (final (i, p) in drops.indexed)
        math.min(radiation[i], (p.latent - released[i]).toDouble()),
    ], limit: remaining * 8);
    var supplied = 0;
    for (final (i, p) in drops.indexed) {
      final amount = released[i] + fromNib[i];
      if (amount == 0) continue;
      final previous = (supplied + 7) ~/ 8;
      supplied += fromNib[i];
      _releaseWater(p, amount, (supplied + 7) ~/ 8 - previous);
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
    steam.contactSteps = 0;
  }

  // Only the heat bill is rounded. A hot draw can exhaust the water
  // before it exhausts the heat. The plume carries the surplus away.
  void _dry(Body body, int heat) {
    final cost = body.dryingCost;
    final water = heat >= cost
        ? body.boundWater
        : body.boundWater * (heat / cost);
    body.boundWater -= water;
    _emitSmoke(
      body,
      Parcel(
        ++_burnBatch,
        body.column + .5,
        body.top,
        0,
        -1.2,
        buoyant: true,
        mass: water,
        energy: heat / quanta,
      ),
    );
  }

  void _applyHeat(Map<Body, int> changes) {
    // Drying can close a rush as easily as melting opens a pane.
    final open = {for (final b in changes.keys) b: canPass(b)};
    final released = <Body, int>{}, delivered = <Body, int>{};
    var shifted = false, reroute = false;
    changes.forEach((body, change) {
      if (body.property == Property.liquid &&
          (change < 0 || body._iceHeat > 0)) {
        final frozen = body._iceHeat > 0;
        final clear = canPass(body);
        final rest = _exchangeIce(body, change);
        shifted |= rest != change;
        reroute |= frozen != (body._iceHeat > 0) || clear != canPass(body);
        change = rest;
        if (change == 0) return;
      }
      final before = body.vaporised;
      final drying = math.min(math.max(0, change), body.dryingCost);
      if (drying > 0) _dry(body, drying);
      body.received += change - drying;
      if (change > 0) {
        released[body] = body.vaporised - before;
        delivered[body] = change - drying;
      }
    });
    // Resolve the film on the newly heated face before support is lost.
    // Its condensation heat is still in the wall. A pulse can free up to
    // eight times the energy that reached the face, after any thaw or
    // drying, shared across the film.
    for (final body in released.keys) {
      if (mist.isEmpty) continue;
      final film = mist.where((p) => p.onSurface(body)).toList();
      final portions = _shares([
        for (final p in film) p.latent.toDouble(),
      ], limit: 8 * delivered[body]!);
      for (final (i, p) in film.indexed) {
        if (portions[i] > 0) _releaseWater(p, portions[i], 0);
      }
    }
    for (final entry in released.entries) {
      if (entry.value > 0) _levelPool(entry.key);
    }
    // Once the entire connected bed dries there is no water to own
    // sensible heat. Keep that energy in the rock, outside glyph reach.
    bodies.forEach(_storeBedHeat);
    // A full pool still blocks movement, but cannot support a joint.
    final melted = released.keys.any(
      (b) => b.property == Property.meltable && !b.solid,
    );
    released.forEach(_phaseChange);
    if (released.entries.any((e) => e.key.sea && e.value > 0)) {
      _refreshDisplacement();
    }
    if (shifted) _linkBasins();
    if (melted) _loose = _unsupported();
    if (outcome == null &&
        (reroute ||
            melted ||
            open.entries.any((e) => e.value != canPass(e.key)))) {
      _replan();
    }
  }

  void _phaseChange(Body body, int latent) {
    if (body.property == Property.meltable) {
      if (body.full) _releaseAsh(body);
      if (body.full && body.meltsToWater) {
        if (body.detached) {
          _meltLooseIce(body);
          return;
        }
        // A shelf thaws in place at its measured height. Its old ice
        // depth already animates the transition over the new water.
        if (body.frozenBed) {
          body.fusionHeat += body.received;
          _fillBed(body, empty: false);
          return;
        }
        // Joining beds redistributes volume immediately. Preserve the
        // old waterlines so a dry trough fills and a full pool stays full.
        final warmth = body.receivedAt(0) / body.heatLimit;
        final depths = {
          for (final b in bodies)
            if (b.row == body.row && b.property == Property.liquid)
              b: 1 - b.gap,
        };
        body.fusionHeat += body.received;
        _fillBed(body, empty: false);
        // Behind the shrinking ice, start at the old level of the bed.
        final width = body.basinWidth - body.width;
        final volume = body.basin.fold(
          0.0,
          (sum, b) => sum + (depths[b] ?? 0) * b.width,
        );
        depths[body] = width == 0 ? 0 : volume / width;
        body.thaw = (step: sceneStep, warmth: warmth, depths: depths);
      } else if (body.full && body.mass > 0) {
        flows.add(Flow(body, releasedAt: step));
      }
      return;
    }
    if (body.property != Property.liquid) return;
    if (latent <= 0) return;
    final openings = [
      for (int c = body.column; c < body.column + body.width; c++)
        if (body.row == 0 || !walls[body.row - 1][c]) c,
    ];
    if (body.sea) {
      openings.clear();
      openings.add(body.column);
    } else if (openings.isEmpty) {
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
      final py = body.sea
          ? (body.faceTop + body.bottom - body.iceDepth) / 2
          : body.faceTop;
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
      return isOutlet(col) ? _Surface.outlet : _Surface.solid;
    }
    final row = y.floor();
    if (walls[row][col] ||
        bodies.any(
          (b) =>
              b.solid &&
              b.row == row &&
              col >= b.column &&
              col < b.column + b.width,
        )) {
      return _Surface.solid;
    }
    return _Surface.air;
  }

  // Below equilibrium a warmer support slows cooling. Once heat input
  // balances losses the parcel stays gaseous until the support cools.
  bool _keepsVapour(Condensate p, int row, bool nibPresent) {
    final face = bodies
        .where(
          (b) =>
              b.solid &&
              b.row == row &&
              p.x >= b.column &&
              p.x < b.column + b.width,
        )
        .firstOrNull;
    // Latent heat spent melting ice or a sea seal does not warm its surface.
    final warmth =
        face == null || face.atMeltingPoint || face.sea && face.meltsToWater
        ? 0.0
        : face.heat / face.heatLimit;
    final radiant = p.evaporation != null && nibPresent
        ? _radiance(p, null)
        : 0.0;
    final support = 16 * (warmth + radiant);
    if (support >= 1) return true;
    final delay = (support * HeatEngine.hz).round();
    if (p.contactSteps >= delay) return false;
    p.contactSteps++;
    return true;
  }

  bool _immersed(double x, double y, double radius) =>
      bodies.any((pool) => pool._immerses(x, y, radius));

  // Reserve space for all bubbles sharing a surface on this step.
  // Ice can isolate a bubble from the space it left when it boiled.
  bool _condense(Condensate p, Body here, Map<Body, int> returns) {
    var left = p.latent;
    void fill(Body target, int space) {
      final amount = math.min(left, space - (returns[target] ?? 0));
      if (amount <= 0) return;
      returns[target] = (returns[target] ?? 0) + amount;
      wallHeat += amount;
      left -= amount;
    }

    var room = 0;
    for (final bed in here.basin) {
      room += bed.missing + bed.vaporised - bed.returned;
      if (bed != here) room -= returns[bed] ?? 0;
    }
    fill(here, room);
    if (left > 0) {
      for (final shelf in _reachableShelves(here._basin)) {
        fill(shelf, Body.waterLatent - 2 * shelf._iceHeat);
        if (left == 0) break;
      }
    }
    // Unaccepted mass keeps its latent heat and can condense later.
    if (left == 0) return true;
    p.latent = left;
    p.vy = 0;
    return false;
  }

  Map<Body, int> _moveMist() {
    if (mist.isEmpty) return const {};
    const dt = 1 / HeatEngine.hz;
    final now = sceneStep;
    final nextStep = now + 1;
    final nibPresent = outcome == null;
    final returns = <Body, int>{};
    final landings = <(Body, double), (int, double)>{};
    mist.removeWhere((p) {
      p.previousY = p.y;
      final col = p.x.floor();
      switch (p.phase) {
        case Phase.vapour:
          final next = p.y + p.rise * dt;
          final blocked =
              p.parent.sea &&
              _seaCells.any(
                (b) =>
                    b.column == col &&
                    b.iceDepth > 0 &&
                    next - .08 < b.bottom &&
                    p.y >= b.bottom - .08,
              );
          switch (blocked ? _Surface.solid : _overhead(next - .08, col)) {
            case _Surface.air:
              p.vy = p.rise;
              p.y = next;
              p.contactSteps = 0;
            case _Surface.solid:
              if (_keepsVapour(p, (next - .08).floor(), nibPresent) ||
                  p.evaporation != null &&
                      now - p.evaporation!.step < HeatEngine.beat) {
                p.vy = 0;
                break;
              }
              if (p.parent.sea) {
                final here = _seaCells
                    .where(
                      (b) =>
                          b.column == col &&
                          b.row == p.y.floor() &&
                          b.property == Property.liquid,
                    )
                    .firstOrNull;
                if (here != null) return _condense(p, here, returns);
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
              (surface == _Surface.solid && --p.hold <= 0)) {
            p.phase = Phase.falling;
          }
        case Phase.falling:
          p.vy = Gravity.fall(p.vy);
          p.y += p.vy * dt;
          final body = p.parent;
          if (p.y >= body.faceTop) {
            final key = (body, p.x);
            final (mass, momentum) = landings[key] ?? (0, 0.0);
            landings[key] = (mass + p.latent, momentum + p.latent * p.vy);
            returns[body] = (returns[body] ?? 0) + p.latent;
            return true;
          }
      }
      return false;
    });

    // Simultaneous pieces of one drop produce a single wave.
    landings.forEach((key, value) {
      final (mass, momentum) = value;
      impacts.add(
        SurfaceImpact(key.$1, key.$2, nextStep, mass, speed: momentum / mass),
      );
    });

    return returns;
  }

  void _moveFluids() {
    final now = sceneStep;
    if (impacts.isNotEmpty) {
      impacts.removeWhere((hit) => now - hit.step >= HeatEngine.hz);
    }
    if (mist.isEmpty && flows.isEmpty) return;
    const dt = 1 / HeatEngine.hz;
    final nextStep = now + 1;
    final nibPresent = outcome == null;
    final returns = _moveMist();
    if (returns.isEmpty) _refreshDisplacement();

    // Resolve contacts against one snapshot. A second hit sees Nib's
    // incoming velocity and the same free surface as the first hit.
    final movingMass = 1 + carriedMass;
    double addedMass = 0, momentum = 0;
    for (final f in flows) {
      f.previousY = f.y;
      f.previousDrain = f.drain;
      for (final drop in f.rivulets) {
        drop.previousY = drop.y;
        if (f.mobile && drop.landedAt != null) {
          drop.x = _downhill(
            drop.x,
            (drop.y + drop.radius).round() - 1,
            f.liquid,
          );
        }
        final wet = _immersed(drop.x, drop.y, drop.radius);
        drop.vy = Gravity.fall(drop.vy, limit: wet ? 1.65 : 3.6);
        final next = drop.y + drop.vy * dt;
        drop.y = _aboveFloor(drop.x, next, drop.radius);
        drop.submergedAt ??= _splash(drop.x, drop.y, drop.radius, drop.vy);
        if (drop.y < next) {
          drop.vy = 0;
          drop.landedAt ??= nextStep;
        } else {
          drop.landedAt = null;
        }
      }
      if (f.settled) {
        final base = (f.y + f.halfHeight).round();
        if (f.mobile && !f.caught && _supportsDeposits(f.x.floor(), base)) {
          f.x = _downhill(f.x, base - 1, f.liquid);
        }
        if (_supportsDeposits(f.x.floor(), base)) continue;
        f.settledAt = null;
      }
      // Retained heat diffuses inward. More fluid material drains faster.
      if (f.mobile) {
        f.liquid = math.min(1, f.liquid + .38 * dt);
      }
      if (f.coating) {
        final gain = math.min(
          3 * quanta ~/ HeatEngine.hz,
          math.min(f.heat - f.parent.warmup, capacity * quanta - remaining),
        );
        if (nibPresent && gain > 0) {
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
      final limit = (!f.caught || f.shed) && _immersed(f.x, f.y, f.halfHeight)
          ? 1.45
          : Gravity.terminalSpeed;
      f.speed = Gravity.fall(f.speed, limit: limit);
      f.y += f.speed * dt;
      final base = f.y + f.halfHeight;
      if (nibPresent &&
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
      if (!f.caught || f.shed) {
        f.submergedAt ??= _splash(f.x, f.y, f.halfHeight, f.speed);
      }
      final floor = base.floor();
      if (_supportsDeposits(f.x.floor(), floor)) {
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
      final open = {for (final b in returns.keys) b: canPass(b)};
      returns.forEach((body, heat) {
        if (body.frozenBed) _unsealBed(body);
        body.returned += heat;
      });
      if (frost) {
        _linkBasins();
      } else {
        returns.keys.forEach(_levelPool);
      }
      _restoreBedHeat(bodies);
      if (nibPresent && open.entries.any((e) => e.value != canPass(e.key))) {
        _replan();
      }
    }
  }
}
