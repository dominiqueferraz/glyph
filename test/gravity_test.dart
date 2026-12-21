import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'legacy_rooms.dart';

import 'bench_banks.dart';
import 'deepworks_test.dart' show advance, marks;

HeatEngine shaft({
  List<Body> pieces = const [],
  List<HeatSource> sources = const [],
  String program = '',
  double x = 5.5,
  double y = 5.5,
  int floor = 16,
}) => HeatEngine(
  x: x,
  y: y,
  startingHeat: 30,
  capacity: 30,
  walls: List.generate(floor + 1, (row) => List.filled(16, row == floor)),
  exitLeft: 0,
  exitRight: 0,
  banks: benchBanks([...pieces, ...sources], row: floor - 1),
  bodies: pieces,
  sources: sources,
  program: [for (final m in marks(program)) m.compile()!],
);

void main() {
  HeatEngine settlingShaft() {
    final a = shaft(floor: 80);
    // Keep the shaft active while the test drop rests.
    a.released.add(
      Load(Property.loose, .25, .25, 0)
        ..x = 10.5
        ..y = 2,
    );
    return a;
  }

  test('a recent landing or missing floor still allows sideways motion', () {
    for (final removeFloor in [false, true]) {
      final a = settlingShaft();
      final load = Load(Property.liquid, .25, .25, 0);
      load
        ..x = 3.5
        ..y = 80 - load.radius;
      a.released.add(load);
      final ticks = 10 * HeatEngine.hz - (removeFloor ? 0 : 1);
      for (var i = 0; i < ticks; i++) {
        a.advance();
      }
      if (removeFloor) a.walls[80][3] = false;
      load
        ..vx = 4
        ..vy = .4;
      a.advance();
      expect(load.x, greaterThan(3.5));
      expect(load.settled, !removeFloor);
    }
  });

  test('a floor absorbs only short glancing water skids', () {
    for (final (kind, gap, dx, vy, stops) in [
      (Property.liquid, 0.0, .07, .5, true),
      (Property.liquid, 0.0, -.06, .5, true),
      (Property.liquid, 0.0, .06, 1.0, false),
      (Property.liquid, 0.0, .071, .5, false),
      (Property.liquid, 0.0, .06, -1.0, false),
      (Property.liquid, 0.0, .06, 0.0, false),
      (Property.liquid, .1, .06, .5, false),
      (Property.loose, 0.0, .06, .5, false),
    ]) {
      final a = settlingShaft();
      final load = Load(kind, .25, .25, 315);
      load
        ..x = 3.5
        ..y = 80 - load.radius;
      a.released.add(load);
      for (var i = 0; i < 10 * HeatEngine.hz; i++) {
        a.advance();
      }
      load
        ..y -= gap
        ..vx = dx * HeatEngine.hz
        ..vy = vy;
      a.advance();
      expect(a.outcome, isNull, reason: '$kind $gap $dx $vy ${a.step}');
      expect(load.x, closeTo(3.5 + (stops ? 0 : dx), 1e-10));
      expect(load.volume, .25);
      expect(load.heat, 315);
    }
  });

  test('every material falls in air without a fixing, including former wall stores', () {
    final tested = <Appearance>{};
    final stores = <String>{};
    void check(ThermalCell cell, String name) {
      final a = shaft(
        pieces: [if (cell is Body) cell],
        sources: [if (cell is HeatSource) cell],
        x: 14.5,
      );
      final start = cell.top;
      final heat = cell.heat;
      // A wall at the side cannot silently turn into a socket.
      a.walls[cell.row][cell.column + 1] = true;
      a.advance();
      expect(
        cell.top - start,
        closeTo(Gravity.acceleration / (HeatEngine.hz * HeatEngine.hz), 1e-10),
        reason: name,
      );
      expect(cell.falling, isTrue, reason: name);
      advance(a, 40);
      expect(cell.bottom, closeTo(16, 1e-8), reason: name);
      expect(cell.falling, isFalse, reason: name);
      expect(cell.heat, heat, reason: name);
    }

    for (final level in Level.values) {
      final a = Attempt(level);
      for (final b in a.bodies) {
        if (!b.inPlace || !tested.add(a.appearance(b))) continue;
        check(b, a.appearance(b).name);
      }
      for (final s in a.sources) {
        final tile = a.grid[s.initialRow][s.column];
        if (stores.add(tile)) check(s, tile);
      }
    }
    expect(tested, unorderedEquals(Appearance.values));
    expect(stores, unorderedEquals(['K', 'H', 'F', 'L']));
  });

  test('a falling wick makes a new wet seam only on landing', () {
    final a = Attempt(fallingWick);
    final w = a.bodies.singleWhere((b) => b.capillaryRate > 0);
    final rush = a.bodies.singleWhere((b) => b.contraction > 0);
    expect(a.attached(w), isFalse);
    expect(a.attached(rush), isTrue);
    expect(w.top, 6);
    advance(a, 2);
    expect(w.top, inExclusiveRange(6, 7));
    expect(w.falling, isTrue);
    advance(a, 2);
    expect(w.top, 7);
    expect(w.falling, isFalse);
    expect(a.wickConnections(w) & 1, 1);
  });

  test('a lifted load rises, turns, lands, and falls again when its floor is removed', () {
    final a = shaft(floor: 8);
    final load = Load(Property.liquid, .25, .25, 315)
      ..x = 3.5
      ..y = 5
      ..vy = -1;
    a.released.add(load);
    a.walls[6][3] = true;
    advance(a, 1);
    expect(load.y, lessThan(5));
    while (!load.settled && a.step < 180 && a.outcome == null) {
      a.advance();
    }
    expect(a.outcome, isNull);
    expect(load.settled, isTrue);
    expect(load.y + load.radius, closeTo(6, 1e-10));
    a.walls[6][3] = false;
    a.advance();
    expect(load.vy, greaterThan(0));
    advance(a, 6);
    expect(load.y + load.radius, closeTo(8, 1e-10));
    expect(load.heat, 315);
  });

  test('Push and Pull add opposite impulses to an airborne body without resetting its fall', () {
    for (final sign in [1, -1]) {
      final b = Body(
        5,
        6,
        property: Property.porous,
        heatLimit: 12,
        capillaryRate: 1 / 32,
        mass: 1,
      );
      final a = shaft(pieces: [b], program: sign == 1 ? 'Pd' : 'Ld');
      advance(a, 1);
      expect(a.velocity, closeTo(-sign, 1e-9));
      final top = b.top;
      a.advance();
      expect(
        (b.top - top) * HeatEngine.hz,
        closeTo(sign + Gravity.acceleration * 25 / HeatEngine.hz, 1e-8),
      );
    }
  });

  test('pickup takes the falling portion’s momentum, Drop keeps it, then gravity resumes', () {
    final sand = Body(
      6,
      5,
      property: Property.loose,
      heatLimit: 12,
      divisible: true,
      bulk: .5,
      mass: .5,
    );
    final a = shaft(pieces: [sand], program: 'Cr D');
    advance(a, 1);
    final bead = a.released.single;
    expect(bead.mass, .25);
    expect(sand.mass, .25);
    expect(bead.vy, closeTo(.8 * .25 / 1.25, 1e-8));
    expect(bead.vy, a.velocity);
    final vy = bead.vy;
    a.advance();
    expect(bead.vy, closeTo(vy + Gravity.acceleration / HeatEngine.hz, 1e-9));
  });

  test(
    'Push and Pull change the flight of released material for the next step',
    () {
      for (final sign in [1, -1]) {
        final a = shaft(program: sign == 1 ? 'Pd' : 'Ld');
        final bead = Load(Property.liquid, .5, .5, 120)
          ..x = 5.5
          ..y = 6.2;
        a.released.add(bead);
        advance(a, 1);
        expect(bead.vy, closeTo(.8 + sign * 2, 1e-8));
        expect(a.velocity + bead.vy * .5, closeTo(.4, 1e-8));
        final start = bead.y;
        a.advance();
        expect(
          bead.y,
          closeTo(
            start +
                (.8 + sign * 2 + Gravity.acceleration / HeatEngine.hz) /
                    HeatEngine.hz,
            1e-8,
          ),
        );
      }
    },
  );

  test('removing support by pickup starts a fall on the next step', () {
    final lower = Body(
      6,
      5,
      property: Property.loose,
      heatLimit: 8,
      free: true,
      mass: .25,
      bulk: .25,
    );
    final upper = Body(
      6,
      4,
      property: Property.porous,
      heatLimit: 8,
      capillaryRate: 1 / 32,
    );
    final a = shaft(pieces: [upper, lower], floor: 6, program: 'Cr 2 D');
    advance(a, 1);
    expect(upper.top, 4);
    expect(lower.solid, isFalse);
    a.advance();
    expect(upper.falling, isTrue);
    advance(a, 5);
    expect(upper.bottom, 6);
  });

  test('equal-size blocks displace water according to their mass', () {
    for (final mass in [.38, 2.0]) {
      final water = Body(
        3,
        7,
        property: Property.liquid,
        heatLimit: 20,
        warmup: 4,
      );
      final b = Body(
        3,
        6,
        property: Property.loose,
        mass: mass,
        free: true,
        heatLimit: 12,
      );
      final a = shaft(pieces: [water, b], floor: 8);
      advance(a, 40);
      expect(b.bottom - water.faceTop, closeTo(mass < 1 ? mass : 1, .005));
    }
  });
}
