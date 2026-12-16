import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'connected_test.dart' show tank, water;
import 'deepworks_test.dart' show marks;
import 'thaw_test.dart' show give, totals;

void main() {
  test(
    'bubbles share one remaining space and keep excess heat until refill',
    () {
      final bed = water(1, 0, missing: 3 * quanta ~/ 2);
      final run = tank([bed]);
      for (final x in [1.3, 1.7]) {
        run.mist.add(Condensate(bed, x, .08, -1, quanta, 0));
      }
      run.advance();
      expect(run.mist.single.latent, quanta ~/ 2);
      expect(run.wallHeat, 3 * quanta ~/ 2);
      expect(bed.liquidDepth, 1);
      run.advance();
      expect(run.wallHeat, 3 * quanta ~/ 2);
      bed.missing += quanta ~/ 2;
      run.advance();
      expect(run.mist, isEmpty);
      expect(run.wallHeat, 2 * quanta);
      expect(bed.liquidDepth, 1);
    },
  );

  for (final level in [Level.firstRime, Level.coldSpark, Level.tradingPlaces]) {
    test(
      '${level.title} conserves water when bubbles condense under new ice',
      () {
        final run = Attempt(level, [
          give(Property.liquid, Spell.down),
          ...marks('Kr'),
        ]);
        final (energy, mass) = totals(run);
        while (run.outcome == null && run.step < 1200) {
          run.advance();
          final now = totals(run);
          expect(now.$1, closeTo(energy, 1e-7));
          expect(now.$2, closeTo(mass, 1e-7), reason: 'Step ${run.step}');
        }
        expect(run.stallReason, StallReason.frozen);
      },
    );
  }

  test('transported warmth melts a shelf before the next Take Hot', () {
    final run = Attempt(Level.firstRime, [
      ...marks('Kx Kx'),
      give(Property.liquid, Spell.down),
      give(Property.liquid, Spell.down),
      ...marks('KHx'),
    ]);
    for (var i = 0; i < HeatEngine.beat; i++) {
      run.advance();
    }
    final mixed = run.bodies.singleWhere((b) => b.column == 4 && b.row == 6);
    final last = run.instructions[4]!;
    final extracted = run.casts
        .where((c) => c.rule == last)
        .fold<int>(0, (sum, c) => sum - c.delta(mixed));
    expect(mixed.iceDepth, greaterThan(0));
    expect(mixed.conducted, greaterThan(0));
    expect(mixed.heat, 0);
    expect(extracted, 0);
  });

  for (final (level, program, outcome) in [
    (Level.cathedral, 'Bl Cl 2 D', Outcome.escaped),
    (Level.conservatory, 'Bl Ll Cl D', Outcome.escaped),
    (Level.hopper, 'Cl Cz 2 D', Outcome.escaped),
    (Level.drip, 'Cd Pr 1 D', Outcome.escaped),
    (Level.drip, 'Cd 2 D', Outcome.escaped),
    (Level.drip, 'Cd 1 D', Outcome.escaped),
    (Level.conservatory, 'Cx 1 D', Outcome.loop),
  ]) {
    test('${level.title} keeps solid material outside Pip with $program', () {
      final run = Attempt(level, marks(program));
      final (energy, mass) = totals(run);
      const r = HeatEngine.radius;
      while (run.outcome == null && run.step < 4800) {
        run.advance();
        for (final body in run.bodies.where((b) => b.solid)) {
          final dx =
              math.min(run.x + r, body.left + body.faceWidth) -
              math.max(run.x - r, body.left);
          final dy =
              math.min(run.y + r, body.faceBottom) -
              math.max(run.y - r, body.faceTop);
          if (dx > 1e-6 && dy > 1e-6) {
            fail(
              'Step ${run.step}, ${run.appearance(body)} overlap $dx by $dy',
            );
          }
        }
      }
      expect(run.outcome, outcome);
      final finalTotals = totals(run);
      expect(finalTotals.$1, closeTo(energy, 1e-7));
      expect(finalTotals.$2, closeTo(mass, 1e-7));
    });
  }

  test('route and impulse respect the same bank face in both directions', () {
    for (final direction in [-1, 1]) {
      for (final height in [.4, .6]) {
        final run = HeatEngine(
          x: 1 + direction * -.26,
          y: 1.5,
          startingHeat: 4,
          capacity: 4,
          walls: [List.filled(2, true), List.filled(2, false)],
          exitLeft: 0,
          exitRight: 0,
          outlets: [(x: direction == 1 ? 1 : 0, y: 1, dx: direction, dy: 0)],
          banks: {(1, 1): height},
          bodies: [],
          program: [],
        )..vx = direction * 2.0;
        run.advance();
        expect((run.x - 1).abs(), greaterThanOrEqualTo(HeatEngine.radius));
        expect(run.clear, height < .5);
        for (var i = 0; i < 600 && run.outcome == null; i++) {
          run.advance();
          if ((run.x - 1).abs() < HeatEngine.radius) {
            expect(run.y + HeatEngine.radius, lessThanOrEqualTo(2 - height));
          }
        }
        expect(run.outcome == Outcome.escaped, height < .5);
      }
    }
  });

  for (final (level, program) in [
    (Level.drySpan, 'Lr 2 Mx'),
    (Level.copperTree, 'Mc'),
  ]) {
    test('${level.title} clears retaining banks', () {
      final run = Attempt(level, marks(program));
      const r = HeatEngine.radius;
      while (run.outcome == null && run.step < 4800) {
        run.advance();
        for (final bank in run.banks.entries) {
          final (x, y) = bank.key;
          if ((run.x - x).abs() < r - 1e-6 &&
              run.y + r > y + 1 - bank.value + 1e-6 &&
              run.y - r < y + 1 - 1e-6) {
            fail('Step ${run.step}, $bank, Pip at ${run.x}, ${run.y}');
          }
        }
      }
      expect(run.outcome, Outcome.escaped);
    });
  }
}
