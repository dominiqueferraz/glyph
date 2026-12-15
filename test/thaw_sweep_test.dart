import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

void main() {
  for (final level in Level.values.skip(4)) {
    test("Every single glyph settles in ${level.title}", () {
      for (final action in HeatAction.values) {
        for (final source
            in action == HeatAction.transfer ? Property.heatTargets : [null]) {
          for (final target in Property.heatTargets) {
            for (final reach in [Spell.ahead, Spell.nearby]) {
              final a = Attempt(level, [
                Inscription.assembled((
                  action: action,
                  source: source,
                  target: target,
                  reach: reach,
                )),
                if (level.slotCount == 2) const Inscription.empty(),
              ]);
              while (a.outcome == null && a.step < HeatEngine.hz * 90) {
                a.advance();
              }
              expect(a.outcome, isNotNull, reason: a.marks.first.label);
            }
          }
        }
      }
    });
  }
}
