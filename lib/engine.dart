import 'dart:math' as math;

import 'progress.dart';

part 'conduction.dart';
part 'navigation.dart';
part 'phases.dart';

enum Property {
  flammable,
  liquid,
  meltable,
  hot,
  wet;

  static const heatTargets = [flammable, liquid, meltable, hot];
}

enum Spell { ahead, nearby, empty }

enum Outcome { escaped, extinguished, stalled, loop }

/// Exact heat accounting across recovery steps and split transfers.
const quanta = 1800;

/// Physical state only. The same coefficients have the same effects for
/// every placement, regardless of the catalogue entry used to draw it.
class Body extends ThermalCell {
  Body(
    this.column,
    this.row, {
    required this.property,
    required int heatLimit,
    int warmup = 0,
    this.width = 1,
    this.mass = 0,
    this.boundWater = 0,
    this.chemicalHeat = 0,
    this.batches = 0,
    this.residue = 0,
  }) : assert(heatLimit > warmup && warmup >= 0),
       assert(
         boundWater >= 0 &&
             property != Property.wet &&
             property != Property.hot,
       ),
       assert(property != Property.flammable || batches > 0 && mass > 0),
       heatLimit = heatLimit * quanta,
       warmup = warmup * quanta;

  final Property property;
  @override
  final int column, row, width;
  final int heatLimit, warmup, batches;
  final double mass, chemicalHeat, residue;
  // Water retained in the material itself, separate from a surface film.
  double boundWater;
  int _received = 0, reacted = 0, returned = 0;
  int _vaporised = 0;
  int get vaporised => _vaporised;
  int get received => _received;
  int? _previousReceived, _previousVaporised;
  double receivedAt(double phase) =>
      received - (received - (_previousReceived ?? received)) * (1 - phase);

  double softnessAt(double phase) =>
      ((receivedAt(phase) - warmup) / (heatLimit - warmup)).clamp(0.0, 1.0);

  set received(int value) {
    _received = value;
    // A cold neighbour can draw sensible heat, never the latent heat
    // already carried away by steam.
    if (property == Property.liquid) {
      _vaporised = math.max(_vaporised, value - warmup);
    }
  }

  @override
  int get heat => received - vaporised;
  @override
  int get headroom => heatLimit + returned - received;
  @override
  bool get inPlace => property == Property.liquid ? gap < 1 : solid && !lit;
  bool get boiled =>
      property == Property.liquid && vaporised - returned >= heatLimit - warmup;

  double get bottom => row + 1.0;
  bool get full => received == heatLimit + returned;
  bool get lit => property == Property.flammable && full;
  bool get solid => switch (property) {
    Property.flammable => reacted < batches,
    Property.meltable => !full,
    Property.liquid || Property.hot || Property.wet => false,
  };
  double get fraction => batches == 0 ? 1 : 1 - reacted / batches;
  double get energy => fraction * (chemicalHeat + received / quanta);

  // Adjacent cells exchange water across their open sides. Keep the heat
  // ledger local, but spread the missing volume over the entire flat bed.
  late List<Body> _basin = [this];
  Iterable<Body> get basin => _basin;
  int get basinWidth => _basin.fold(0, (n, cell) => n + cell.width);
  double volumeFor(num latent) => width * latent / (heatLimit - warmup);
  // Use the change of phase itself for animation. Conducted heat can
  // evaporate water without a glyph, or warm it without changing depth.
  double surfaceGap({double phase = 1}) {
    var volume = 0.0;
    for (final cell in _basin) {
      final before = cell._previousVaporised ?? cell.vaporised;
      final latent = before + (cell.vaporised - before) * phase;
      volume += cell.volumeFor(latent - cell.returned);
    }
    return (volume / basinWidth).clamp(0.0, 1.0);
  }

  bool get evaporating => vaporised > (_previousVaporised ?? vaporised);
  double get gap => property == Property.liquid ? surfaceGap() : 0;
  bool get passable => property == Property.liquid
      ? gap >= 2 * (HeatEngine.radius + .03)
      : !solid;
  bool spans(double x) =>
      column < x + HeatEngine.radius && column + width > x - HeatEngine.radius;
}

/// One solid source cell with an independent heat reserve.
class HeatSource extends ThermalCell {
  HeatSource(this.column, this.row, {required int supply})
    : supply = supply * quanta;
  @override
  final int column, row;
  final int supply;
  int supplied = 0;
  int get remaining => supply - supplied + conducted;
  int? _previousRemaining;
  double remainingAt(double phase) =>
      remaining - (remaining - (_previousRemaining ?? remaining)) * (1 - phase);
  @override
  int get heat => remaining;
  @override
  int get headroom => supply - remaining;
  @override
  bool get inPlace => true;
  @override
  int get width => 1;
}

enum HeatAction { give, take, transfer }

class Rule {
  const Rule(
    this.target,
    this.reach, {
    this.action = HeatAction.give,
    this.source,
  }) : assert((action == HeatAction.transfer) == (source != null)),
       assert(source != Property.wet);
  final Property? source;
  final Property target;
  final Spell reach;
  final HeatAction action;
}

class Parcel {
  Parcel(
    this.id,
    this.x,
    this.y,
    this.vx,
    this.vy, {
    required this.buoyant,
    required this.mass,
    this.energy = 0,
  });

  double x, y, vx, vy;
  late double previousX = x, previousY = y;
  final int id;
  final bool buoyant;
  bool touched = false;
  Deposit? deposit;
  final double mass;
  final double energy;
}

/// All grains landing on the same supporting face become a single element.
class Deposit {
  Deposit(this.column, this.row);
  final int column, row;
  int grains = 0;
  double mass = 0, energy = 0;

  void absorb(Parcel grain) {
    grains++;
    mass += grain.mass;
    energy += grain.energy;
    grain.deposit = this;
  }
}

class HeatEngine {
  HeatEngine({
    required this.x,
    required this.y,
    required this.startingHeat,
    required this.capacity,
    required this.walls,
    required this.exitLeft,
    required this.exitRight,
    required this.bodies,
    required this.program,
    this.sources = const [],
  }) {
    final water = bodies.where((b) => b.property == Property.liquid).toList()
      ..sort(
        (a, b) => a.row == b.row
            ? a.column.compareTo(b.column)
            : a.row.compareTo(b.row),
      );
    Body? previous;
    for (final cell in water) {
      if (previous != null &&
          previous.row == cell.row &&
          previous.column + previous.width == cell.column) {
        cell._basin = previous._basin..add(cell);
      } else {
        cell._basin = [cell];
      }
      previous = cell;
    }
  }

  static const radius = .25, reach = 1.5, acceleration = 2.25;
  static const hz = 120, beat = 24, _burnPeriod = 6;
  static const waitingY = 1.5, castingDistance = .82;
  static const crossingDepth = radius + .04;
  static const recoveryHeat = 3, recoverySeconds = 5;
  static const _recovery = recoveryHeat * quanta ~/ (recoverySeconds * hz);

  final int startingHeat, capacity, exitLeft, exitRight;
  final List<List<bool>> walls;
  final List<Body> bodies;
  final List<Rule> program;
  final List<HeatSource> sources;
  late final _cells = <ThermalCell>[...bodies, ...sources];
  late final _contacts = _thermalContacts(_cells);
  late List<_Leg> _legs = _plan(this);
  int _leg = 0;
  int cursor = 0;
  Rule? active;
  // Keep the display aligned with the cast even if Pip changes cells mid-beat.
  (int, int)? nearbyCentre;
  ThermalCell? donor;
  int glyphDelta(ThermalCell cell) =>
      cell == donor ? -pulseCost : transfers[cell] ?? 0;
  final particles = <Parcel>[];
  final mist = <Condensate>[];
  final impacts = <SurfaceImpact>[];
  final flows = <Flow>[];
  double get carriedMass => flows.fold(0.0, (sum, f) => sum + f.carriedMass);
  int wallHeat = 0;
  int evaporationHeat = 0;
  int get contactHeat => flows.fold(0, (sum, f) => sum + f.returned);
  final deposits = <(int, int), Deposit>{};
  // Signed from the selected cell’s perspective. The remote donor is separate.
  final transfers = <ThermalCell, int>{};
  int taken = 0;
  var _progress = ProgressMonitor();
  double x, y, vx = 0, velocity = 0;
  late double previousX = x, previousY = y;
  double exportedMass = 0, exportedEnergy = 0;
  int step = 0, recovered = 0;
  int _flightSteps = 0;
  int get sceneStep => step + _flightSteps;
  late int remaining = startingHeat * quanta;
  Outcome? outcome;

  double get speed => math.sqrt(vx * vx + velocity * velocity);
  double get recoveredHeat => recovered / quanta;
  double get heat => remaining / quanta;
  double get spentHeat =>
      (startingHeat * quanta + recovered + contactHeat + taken - remaining) /
      quanta;
  int get pulseCost => transfers.values.fold(0, (sum, n) => sum + n.abs());
  int get coreCost => switch (active?.action) {
    HeatAction.give => pulseCost,
    HeatAction.take => -pulseCost,
    _ => 0,
  };
  int tickCost = 0;
  Body? get obstacle =>
      _legs.skip(_leg).map((l) => l.barrier).whereType<Body>().firstOrNull;
  bool get clear => obstacle == null && (_legs.isNotEmpty || y < 1);

  // A contact uses the nearest exposed point. Sampling the open segment
  // excludes the recipient face itself, including points on a wall edge.
  bool _visible(double tx, double ty, [ThermalCell? endpoint]) {
    // A diagonal contact at a shared corner needs at least one open side.
    if (endpoint != null &&
        y >= 0 &&
        (endpoint.column - x.floor()).abs() == 1 &&
        (endpoint.row - y.floor()).abs() == 1) {
      bool blocked(int col, int row) =>
          walls[row][col] ||
          bodies.any(
            (b) =>
                b.solid &&
                b.row == row &&
                col >= b.column &&
                col < b.column + b.width,
          );
      if (blocked(endpoint.column, y.floor()) &&
          blocked(x.floor(), endpoint.row)) {
        return false;
      }
    }
    final dx = tx - x, dy = ty - y;
    for (int i = 1; i < 32; i++) {
      final px = x + dx * i / 32, py = y + dy * i / 32;
      if (py >= 0 &&
          py < walls.length &&
          px >= 0 &&
          px < walls.first.length &&
          walls[py.floor()][px.floor()]) {
        return false;
      }
      for (final b in bodies) {
        if (b != endpoint &&
            b.solid &&
            px > b.column &&
            px < b.column + b.width &&
            py > b.row &&
            py < b.bottom) {
          return false;
        }
      }
    }
    return true;
  }

  bool _inRange(Spell spell, int column, int row, double tx, double ty) {
    if (spell == Spell.nearby) {
      return (column - x.floor()).abs() <= 1 && (row - y.floor()).abs() <= 1;
    }
    final dx = tx - x, dy = ty - y;
    return dx * dx + dy * dy <= reach * reach;
  }

  (double, double) _face(ThermalCell cell) => (
    x.clamp(cell.column, cell.column + cell.width).toDouble(),
    y
        .clamp(cell.row + (cell is Body ? cell.gap : 0.0), cell.row + 1)
        .toDouble(),
  );

  ThermalCell? _nearestSource(Rule rule, List<ThermalCell> targets) {
    ThermalCell? best;
    var distance = double.infinity;
    var overlap = true;
    for (final cell in _cells) {
      if (!cell.inPlace || cell.heat <= 0 || !hasProperty(cell, rule.source!)) {
        continue;
      }
      if (targets.length == 1 && targets.first == cell) continue;
      // Prefer a separate supply so a warming pool doesn't immediately
      // displace its own donor. Matching both roles is still legal.
      final alsoTarget = hasProperty(cell, rule.target);
      if (!overlap && alsoTarget) continue;
      final (tx, ty) = _face(cell);
      final d = (tx - x) * (tx - x) + (ty - y) * (ty - y);
      if (alsoTarget != overlap || d < distance) {
        best = cell;
        overlap = alsoTarget;
        distance = d;
      }
    }
    return best;
  }

  List<ThermalCell> _matches(Rule rule) {
    if (rule.reach == Spell.empty) return [];
    final matches = <ThermalCell>[];
    final taking = rule.action == HeatAction.take;
    if (rule.target == Property.hot) {
      // A temperature property can match a face beside the route.
      var nearest = double.infinity;
      for (final cell in _cells) {
        if (!hasProperty(cell, rule.target)) continue;
        if (!taking && (cell.headroom <= 0 || cell is Body && cell.boiled)) {
          continue;
        }
        final (tx, ty) = _face(cell);
        if (!_inRange(rule.reach, cell.column, cell.row, tx, ty) ||
            !_visible(tx, ty, cell)) {
          continue;
        }
        if (rule.reach == Spell.ahead) {
          final distance = (tx - x) * (tx - x) + (ty - y) * (ty - y);
          if (distance >= nearest) continue;
          nearest = distance;
          matches.clear();
        }
        matches.add(cell);
      }
      return matches;
    }
    Iterable<Body> candidates = bodies;
    if (rule.reach == Spell.ahead) {
      final first = obstacle;
      if (first == null) return [];
      // A cell can exhaust its share while the passage is still flooded.
      candidates = first.boiled && !taking
          ? (first.basin.toList()..sort(
              (a, b) => (a.column - first.column).abs().compareTo(
                (b.column - first.column).abs(),
              ),
            ))
          : [first];
    }
    for (final b in candidates) {
      if (!hasProperty(b, rule.target) || !b.inPlace) continue;
      if (taking ? b.heat <= 0 : b.full || b.boiled) continue;
      final (tx, ty) = _face(b);
      if (_inRange(rule.reach, b.column, b.row, tx, ty) &&
          _visible(tx, ty, b)) {
        matches.add(b);
        if (rule.reach == Spell.ahead) break;
      }
    }
    return matches;
  }

  // As Pip crosses a released pane, only the edge of its old opening
  // faces any remaining glass. The lateral pulse shares half the normal
  // power, attenuated by distance to each visible edge.
  Map<Body, int> _passingHeat(Rule rule) {
    if (rule.reach != Spell.ahead ||
        rule.target != Property.meltable ||
        rule.action != HeatAction.give ||
        speed == 0) {
      return const {};
    }
    final column = x.floor(), row = y.floor();
    if (!flows.any(
      (f) =>
          f.parent.row == row &&
          column >= f.parent.column &&
          column < f.parent.column + f.parent.width,
    )) {
      return const {};
    }
    final edges = <Body, double>{};
    for (final b in bodies) {
      if (b.row != row || !b.solid || !hasProperty(b, rule.target)) continue;
      final tx = x.clamp(b.column, b.column + b.width).toDouble();
      final distance = (tx - x).abs();
      if (distance >= reach || !_visible(tx, y, b)) continue;
      edges[b] = 1 - distance / reach;
    }
    final power = math.min(remaining, 2 * quanta);
    return {
      for (final entry in edges.entries)
        entry.key: math.min(
          entry.key.headroom,
          (power * entry.value / edges.length).round(),
        ),
    };
  }

  void _cast() {
    transfers.clear();
    active = null;
    nearbyCentre = null;
    donor = null;
    for (var i = 0; i < program.length; i++) {
      final index = (cursor + i) % program.length;
      final rule = program[index];
      final targets = _matches(rule);
      final edge = targets.isEmpty ? _passingHeat(rule) : null;
      if (edge != null) {
        targets.addAll(edge.keys.where((b) => edge[b]! > 0));
      }
      if (targets.isEmpty) continue;
      final source = rule.action == HeatAction.transfer
          ? _nearestSource(rule, targets)
          : null;
      if (source != null) targets.remove(source);
      final budget = switch (rule.action) {
        HeatAction.give => remaining,
        HeatAction.take => capacity * quanta - remaining,
        HeatAction.transfer => source?.heat ?? 0,
      };
      final pulse = math.min(4 * quanta, budget);
      if (pulse <= 0) continue;
      // Allocate indivisible quanta in cell order. Leaving one behind
      // every beat would let a depleted Pip survive on rounding alone.
      final base = pulse ~/ targets.length;
      final extra = pulse % targets.length;
      final bodyDeltas = <Body, int>{};
      for (final (index, cell) in targets.indexed) {
        final share = base + (index < extra ? 1 : 0);
        if (share == 0) break;
        final delta = rule.action == HeatAction.take
            ? -math.min(share, cell.heat)
            : math.min(share, edge?[cell] ?? cell.headroom);
        transfers[cell] = delta;
        switch (cell) {
          case Body():
            bodyDeltas[cell] = delta;
          case HeatSource():
            cell.supplied -= delta;
        }
      }
      final amount = pulseCost;
      switch (rule.action) {
        case HeatAction.give:
          remaining -= amount;
        case HeatAction.take:
          remaining += amount;
          taken += amount;
        case HeatAction.transfer:
          switch (source!) {
            case Body body:
              bodyDeltas[body] = -amount;
            case HeatSource store:
              store.supplied += amount;
          }
      }
      _applyHeat(bodyDeltas);
      donor = source;
      active = rule;
      if (rule.reach == Spell.nearby) nearbyCentre = (x.floor(), y.floor());
      cursor = (index + 1) % program.length;
      return;
    }
  }

  Outcome? _checkProgress() {
    // Alternating Give and Take can boil a pool in many small pulses.
    // The cumulative vaporised amount only increases, so no snapshot
    // from before this change can match again, even if a drop returns.
    if (step % beat == 0 && bodies.any((b) => b.evaporating)) {
      _progress = ProgressMonitor();
    }
    final failure = _progress.observe(
      phase: (step % beat, step % _burnPeriod, cursor),
      state: [
        (x, y, vx, velocity, remaining, _leg),
        for (final source in sources) source.remaining,
        for (final b in bodies)
          (b.received, b.vaporised, b.reacted, b.returned, b.boundWater),
        for (final p in mist)
          (
            p.x,
            p.y,
            p.vy,
            p.rise,
            p.hold,
            p.phase,
            p.latent,
            p.originalLatent,
            p.evaporation?.y,
            p.spread(step),
          ),
        for (final f in flows)
          (
            f.x,
            f.y,
            f.speed,
            f.liquid,
            f.drain,
            f.caught,
            f.settled,
            f.returned,
          ),
        for (final p in particles)
          (p.id, p.buoyant, p.x, p.y, p.vx, p.vy, p.touched),
        for (final pile in deposits.values)
          (pile.column, pile.row, pile.grains, pile.mass, pile.energy),
        (exportedMass, exportedEnergy),
      ],
    );
    return switch (failure) {
      ProgressFailure.stalled => Outcome.stalled,
      ProgressFailure.loop => Outcome.loop,
      null => null,
    };
  }

  // The exit locks the puzzle clock. Existing material keeps moving under
  // the same fixed-step rules, without another cast, recovery or Pip contact.
  void advanceFlightTo(int elapsedSteps) {
    if (outcome != Outcome.escaped) return;
    while (_flightSteps < elapsedSteps) {
      _moveParcels();
      _moveFluids();
      _flightSteps++;
      _burnFuel();
    }
  }

  void _burnFuel() {
    if (sceneStep % _burnPeriod != 0) return;
    var opened = false;
    for (final b in bodies) {
      if (b.lit && b.solid) {
        _burn(b);
        opened |= b.passable;
      }
    }
    if (opened && outcome == null) _replan();
  }

  void advance() {
    if (outcome != null) return;
    previousX = x;
    previousY = y;
    _move();
    _moveParcels();
    _moveFluids();
    step++;
    final gain = math.min(_recovery, capacity * quanta - remaining);
    remaining += gain;
    recovered += gain;
    _burnFuel();
    if (step % beat == 0) {
      // A surface can lose heat by conduction and receive a glyph on
      // the same tick. Interpolate their net effect from one snapshot.
      for (final body in bodies) {
        body._previousReceived = body.received;
        body._previousVaporised = body.vaporised;
      }
      for (final source in sources) {
        source._previousRemaining = source.remaining;
      }
      final before = remaining;
      _conduct();
      _warmCondensate();
      _cast();
      tickCost = before - remaining;
    }
    if (remaining == 0) {
      outcome = Outcome.extinguished;
    } else if (y + radius <= 0 &&
        clear &&
        x - radius >= exitLeft &&
        x + radius <= exitRight) {
      outcome = Outcome.escaped;
    } else {
      outcome = _checkProgress();
    }
  }

  // Brake before the next corner without crossing the waypoint.
  double _approach(double distance, double speed) {
    if (distance * speed < 0 &&
        distance.abs() > 1e-9 &&
        speed.abs() > acceleration / hz) {
      return speed - speed.sign * acceleration / hz;
    }
    if (distance.abs() < 1e-9) return distance * hz;
    final limit = math.min(1.0, math.sqrt(2 * acceleration * distance.abs()));
    final next = math.min(limit, speed * distance.sign + acceleration / hz);
    return distance.sign * math.min(distance.abs() * hz, next);
  }

  // Each 50 ms of combustion converts a fraction of stored and chemical
  // energy into a buoyant plume and loose residue with the same specific heat.
  void _burn(Body body) {
    final i = body.reacted++;
    final id = i + 1;
    final mass = body.mass / body.batches;
    final energy = (body.chemicalHeat + body.received / quanta) / body.batches;
    final side = i.isEven ? -1.0 : 1.0;
    final centre = body.column + .5;
    particles.add(
      Parcel(
        id,
        centre + .15 * math.sin(i * 2.4),
        body.row.toDouble(),
        side * .12,
        -1.2 - .22 * math.cos(i * .76),
        buoyant: true,
        mass: mass * (1 - body.residue),
        energy: energy * (1 - body.residue),
      ),
    );
    particles.add(
      Parcel(
        id,
        centre + side * (.024 + .028 * ((i ~/ 2) % 5)),
        body.bottom,
        side * .055,
        .3,
        buoyant: false,
        mass: mass * body.residue,
        energy: energy * body.residue,
      ),
    );
  }

  void _moveParcels() {
    particles.removeWhere((p) {
      p.previousX = p.x;
      p.previousY = p.y;
      if (!p.buoyant) p.vy = math.min(2.1, p.vy + 4 / hz);
      p.x += p.vx / hz;
      p.y += p.vy / hz;
      if (p.buoyant) {
        if (p.y > -1) return false;
        exportedMass += p.mass;
        exportedEnergy += p.energy;
        return true;
      }
      final dx = p.x - x, dy = p.y - y;
      final d = math.sqrt(dx * dx + dy * dy);
      if (outcome == null && d < radius + .03) {
        p.touched = true;
        final nx = dx / d, ny = dy / d;
        p.x = x + nx * (radius + .03);
        p.y = y + ny * (radius + .03);
        final approach = p.vx * nx + (p.vy - velocity) * ny;
        if (approach < 0) {
          final impulse = -1.04 * approach / (1 + p.mass);
          p.vx += impulse * nx;
          p.vy += impulse * ny;
          velocity -= impulse * ny * p.mass;
        }
      }
      // Fall onto the first ledge under the grain. Never move a grain
      // sideways through a step in the wall when it enters the next row.
      final row = walls[p.y.floor().clamp(1, walls.length - 1)];
      final left = p.y < 1 ? x.floor() : row.indexOf(false);
      final right = p.y < 1 ? x.ceil() : row.lastIndexOf(false) + 1;
      if (p.x < left + .03 || p.x > right - .03) {
        p.x = p.x.clamp(left + .03, right - .03);
        p.vx *= -.35;
      }
      final below = (p.y + .03).floor();
      if (below >= walls.length || (below >= 1 && walls[below][p.x.floor()])) {
        final column = p.x.floor();
        deposits
            .putIfAbsent((column, below - 1), () => Deposit(column, below - 1))
            .absorb(p);
        return true;
      }
      return false;
    });
  }
}
