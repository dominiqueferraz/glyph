import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/engine.dart';

import 'engine_test.dart' show beat, fixture;

// Close the exit so the attempt can settle without a glyph or moving Pip.
HeatEngine sealedRoom(List<Body> bodies, List<HeatSource> sources) {
  final run = fixture(bodies, [], sources: sources);
  run.walls.first[1] = true;
  return run;
}

void main() {
  test('uneven lava reserves converge without crossing or cycling', () {
    for (final odd in [0, 1]) {
      final left = HeatSource(0, 3, supply: 30);
      final right = HeatSource(1, 3, supply: 30)..supplied = 20 * quanta + odd;
      final isolated = HeatSource(2, 2, supply: 30);
      final run = sealedRoom([], [right, isolated, left]);
      var gap = left.remaining - right.remaining;
      for (var tick = 0; tick < 80 && run.outcome == null; tick++) {
        beat(run);
        final next = left.remaining - right.remaining;
        expect(next, inInclusiveRange(0, gap));
        if (gap > 1) expect(next, lessThan(gap));
        gap = next;
        expect(left.remaining + right.remaining, 40 * quanta - odd);
        expect(isolated.conducted, 0);
        expect(run.pulseCost, 0);
      }
      expect(gap, odd);
      expect(run.outcome, Outcome.stalled);
    }
  });

  test('a closed ring of contacts settles and conserves every quantum', () {
    final cells = [
      for (final (x, y, spent) in [
        (0, 2, 0),
        (1, 2, 21),
        (1, 3, 5),
        (0, 3, 26),
      ])
        HeatSource(x, y, supply: 30)..supplied = spent * quanta,
    ];
    final run = sealedRoom([], cells);
    int variation() => cells.fold(0, (n, c) => n + c.heat * c.heat);
    var previous = variation();
    for (int i = 0; i < 100 && run.outcome == null; i++) {
      beat(run);
      expect(cells.fold<int>(0, (n, c) => n + c.heat), 68 * quanta);
      final current = variation();
      expect(current, lessThanOrEqualTo(previous));
      previous = current;
    }
    expect(run.outcome, Outcome.stalled);
    expect(cells.map((c) => c.heat), everyElement(closeTo(17 * quanta, 1)));
  });

  test('heat crosses unlike materials and only through shared edges', () {
    for (final reverse in [false, true]) {
      final lava = HeatSource(0, 3, supply: 12);
      final wood = Body(
        1,
        3,
        property: Property.flammable,
        heatLimit: 12,
        mass: 1,
        batches: 1,
      );
      final glass = Body(1, 2, property: Property.meltable, heatLimit: 32);
      final run = sealedRoom(reverse ? [glass, wood] : [wood, glass], [lava]);
      beat(run);
      expect(wood.heat, 3 * quanta ~/ 2);
      expect(glass.heat, 0);
      var spread = lava.heat;
      for (int i = 0; i < 150 && run.outcome == null; i++) {
        beat(run);
        expect(lava.heat + wood.heat + glass.heat, 12 * quanta);
        expect(lava.heat, greaterThanOrEqualTo(wood.heat));
        expect(wood.heat, greaterThanOrEqualTo(glass.heat));
        expect(lava.heat - glass.heat, lessThanOrEqualTo(spread));
        spread = lava.heat - glass.heat;
      }
      expect(run.outcome, Outcome.stalled);
      expect(spread, lessThanOrEqualTo(2));
      expect(lava.supplied, 0);
    }
  });

  test('contact alone can boil water and lower the shared surface', () {
    final lava = HeatSource(0, 3, supply: 32);
    Body water(int x) =>
        Body(x, 3, property: Property.liquid, warmup: 2, heatLimit: 18);
    final left = water(1), right = water(2);
    final run = sealedRoom([left, right], [lava]);
    beat(run);
    expect(run.transfers, isEmpty);
    expect(lava.supplied, 0);
    expect(lava.remaining, 28 * quanta);
    expect(left.heat, 2 * quanta);
    expect(right.received, 0);
    expect(left.vaporised, 2 * quanta);
    expect(run.mist.fold<int>(0, (sum, p) => sum + p.latent), 2 * quanta);
    expect(left.evaporating, isTrue);
    expect(right.surfaceGap(phase: .5), 1 / 32);
    expect(left.gap, 1 / 16);
    expect(right.gap, left.gap);
  });

  test('sharing warmth cannot reclaim latent heat from steam', () {
    final hot = Body(0, 3, property: Property.liquid, warmup: 4, heatLimit: 20)
      ..received = 12 * quanta;
    final cold = Body(
      1,
      3,
      property: Property.liquid,
      warmup: 4,
      heatLimit: 20,
    );
    final run = sealedRoom([cold, hot], []);
    for (int i = 0; i < 80 && run.outcome == null; i++) {
      beat(run);
      expect(hot.gap, .25);
      expect(cold.gap, .25);
      expect(hot.vaporised, 8 * quanta);
      expect(hot.heat + cold.heat, 4 * quanta);
    }
    expect(hot.heat, cold.heat);
    expect(run.outcome, Outcome.stalled);
  });
}
