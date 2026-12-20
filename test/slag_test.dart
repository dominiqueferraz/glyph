import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

void main() {
  test('a clinging pane pulls Nib farther down than the ash shower', () {
    double descent(Level level) {
      final run = Attempt(level, [
        for (final target
            in level == Level.firstLight
                ? [Property.flammable]
                : [Property.liquid, Property.meltable])
          Inscription.assembled((
            action: target != Property.meltable
                ? HeatAction.transfer
                : HeatAction.give,
            source: target != Property.meltable ? Property.hot : null,
            target: target,
            reach: switch (target) {
              Property.flammable => Spell.nearby,
              Property.liquid => Spell.downRight,
              _ => Spell.ahead,
            },
          )),
      ]);
      double? contact;
      var fall = 0.0, previousLoad = double.infinity;
      while (run.outcome == null && run.step < 30 * HeatEngine.hz) {
        run.advance();
        if (run.particles.any((p) => p.touched) || run.carriedMass > 0) {
          contact ??= run.y;
        }
        if (contact == null) continue;
        fall = math.max(fall, run.y - contact);
        expect(run.carriedMass, lessThanOrEqualTo(previousLoad));
        previousLoad = run.carriedMass;
      }
      expect(run.outcome, Outcome.escaped);
      expect(contact, isNotNull);
      expect(run.carriedMass, 0);
      return fall;
    }

    final ash = descent(Level.firstLight);
    final slag = descent(Level.siphon);
    expect(slag, greaterThan(2));
    expect(ash, inInclusiveRange(.35, .55));
    expect(slag, greaterThan(4 * ash));
  });
}
