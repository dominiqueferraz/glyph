import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

void main() {
  for (final level in Level.values.skip(4)) {
    test("Every single glyph settles in ${level.title}", () {
      for (final action in HeatAction.values) {
        for (final source
            in action == HeatAction.transfer ? Property.heatTargets : [null]) {
          for (final target in Property.heatTargets) {
            for (final reach in Spell.reaches) {
              final a = Attempt(level, [
                Inscription.assembled((
                  action: action,
                  source: source,
                  target: target,
                  reach: reach,
                )),
              ]);
              while (a.outcome == null && a.step < forecastSteps) {
                a.advance();
                if (a.step % HeatEngine.beat == 0) {
                  expect(
                    a.spillRisks,
                    isEmpty,
                    reason: '${a.marks.first.label} at ${a.step}',
                  );
                }
              }
              expect(a.outcome, isNotNull, reason: a.marks.first.label);
              final throughWater =
                  level == Level.frozenSill &&
                  source == Property.hot &&
                  target == Property.liquid &&
                  (reach == Spell.downRight || reach == Spell.nearby);
              expect(
                a.outcome,
                throughWater ? Outcome.escaped : isNot(Outcome.escaped),
                reason: a.marks.first.label,
              );
            }
          }
        }
      }
    });
  }
}
