import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/engine.dart';

HeatEngine basin({Body? water, HeatSource? lava, bool ledge = false}) =>
    HeatEngine(
      x: 4.5,
      y: 1.5,
      startingHeat: 10,
      capacity: 10,
      walls: [
        for (final row in [
          '#####',
          '#....',
          '#...#',
          ledge ? '###.#' : '#####',
          '#####',
        ])
          [for (final tile in row.split('')) tile == '#'],
      ],
      exitLeft: 0,
      exitRight: 0,
      bodies: [?water],
      sources: [?lava],
      program: const [],
    )..outcome = Outcome.escaped;

void main() {
  test('a newly opened side admits water on the next beat of play', () {
    final water = Body(
      2,
      2,
      property: Property.liquid,
      heatLimit: 20,
      warmup: 4,
    );
    final a = basin(water: water)..outcome = null;
    a.walls[2][1] = a.walls[2][3] = true;
    for (var i = 0; i < HeatEngine.beat; i++) {
      a.advance();
    }
    expect(water.liquidDepth, 1);
    a.walls[2][3] = false;
    for (var i = 0; i < HeatEngine.beat; i++) {
      a.advance();
    }
    expect(a.bodies.map((b) => b.column), [2, 3]);
    expect(a.bodies.map((b) => b.liquidDepth), [.5, .5]);
  });

  test('molten lava splits evenly and carries its heat over a lip', () {
    final lava = HeatSource.lava(2, 2, supply: 30);
    final a = basin(lava: lava, ledge: true);
    a.advanceFlightTo(HeatEngine.beat);
    expect(a.sources.map((s) => s.depth), everyElement(closeTo(1 / 3, 1e-9)));
    expect(a.sources.map((s) => s.heat), everyElement(10 * quanta));
    a.advanceFlightTo(HeatEngine.hz);
    expect(
      a.sources.singleWhere((s) => s.column == 3 && s.row == 3).falling,
      isFalse,
    );
    expect(a.sources.fold<int>(0, (sum, s) => sum + s.supply), 30 * quanta);
    expect(a.sources.fold<int>(0, (sum, s) => sum + s.remaining), 30 * quanta);
  });

  test('warm rock is solid at the cutoff and flows again when reheated', () {
    final lava = HeatSource.lava(2, 2, supply: 20)..supplied = 17 * quanta;
    final a = basin(lava: lava);
    a.advanceFlightTo(HeatEngine.beat);
    expect(a.hasProperty(lava, Property.hot), isTrue);
    expect(a.hasProperty(lava, Property.liquid), isFalse);
    expect(a.hasProperty(lava, Property.spillable), isFalse);
    expect(a.sources, hasLength(1));
    lava.conducted += 5 * quanta;
    a.advanceFlightTo(2 * HeatEngine.beat);
    expect(a.sources, hasLength(3));
    expect(a.sources.last.depth, lessThan(1 / 3));
    expect(a.sources.last.molten, isTrue);
  });

  test('brine drains through the open side into the lower pocket', () {
    final water = Body(
      2,
      2,
      property: Property.liquid,
      heatLimit: 20,
      warmup: 4,
      solute: .25,
    )..received = 2 * quanta;
    final a = basin(water: water, ledge: true);
    a.advanceFlightTo(HeatEngine.hz);
    final low = a.bodies.singleWhere((b) => b.row == 3);
    expect(low.liquidDepth, 1);
    expect(low.solute, .25);
    expect(low.heat, 2 * quanta);
    expect(a.bodies.where((b) => b.inPlace), [low]);
  });

  test('only hot glass creeps off a ledge', () {
    for (final heat in [23, 32]) {
      final a = basin(ledge: true);
      final pane = Body(
        2,
        0,
        property: Property.meltable,
        heatLimit: 32,
        warmup: 24,
        mass: 3,
      )..received = 32 * quanta;
      final sheet = Flow(pane)
        ..toWater = (32 - heat) * quanta
        ..liquid = 1
        ..y = 2.85
        ..settledAt = 0;
      a.flows.add(sheet);
      a.advanceFlightTo(6 * HeatEngine.hz);
      expect(sheet.y + sheet.halfHeight, closeTo(heat == 23 ? 3 : 4, 1e-8));
      expect(a.hasProperty(sheet, Property.liquid), heat == 32);
    }
  });
}
