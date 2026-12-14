import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

void main() {
  // Exercise the real inscription compiler, including blank slots, equal
  // slots and both cursor orders. Durations are regression bounds for the
  // two authored rooms, never a timeout in the game.
  final choices = [
    const Inscription.empty(),
    for (final action in HeatAction.values)
      for (final reach in [Spell.ahead, Spell.nearby])
        for (final target in Property.heatTargets)
          for (final source
              in action == HeatAction.transfer ? Property.heatTargets : [null])
            Inscription.assembled((
              action: action,
              reach: reach,
              target: target,
              source: source,
            )),
  ];

  for (final level in Level.values) {
    test('all programs in ${level.title} preserve the escape routes', () {
      int escapes = 0, extinguished = 0;
      for (final first in choices) {
        for (final second in level.slotCount == 1 ? choices.take(1) : choices) {
          final marks = [first, if (level.slotCount == 2) second];
          final run = Attempt(level, marks);
          final description = marks.map((m) => m.label).join(' / ');
          var everCast = false;
          while (run.outcome == null && run.step < 70 * HeatEngine.hz) {
            run.advance();
            everCast |= run.active != null;
          }
          final give = run.program
              .where((r) => r.action == HeatAction.give)
              .firstOrNull;
          final move = run.program
              .where((r) => r.action == HeatAction.transfer)
              .firstOrNull;
          final expected = level == Level.firstLight
              ? give?.target == Property.flammable && give?.reach == Spell.ahead
              : move?.source == Property.hot &&
                    {
                      give?.target,
                      move?.target,
                    }.containsAll([Property.liquid, Property.meltable]);
          expect(run.outcome == Outcome.escaped, expected, reason: description);
          switch (run.outcome) {
            case Outcome.escaped:
              escapes++;
            case Outcome.extinguished:
              extinguished++;
            case Outcome.stalled:
              if (!everCast) {
                expect(run.step, 0, reason: description);
              }
              expect(
                run.step,
                lessThan(20 * HeatEngine.hz),
                reason: description,
              );
              expect(run.stallReason, isNotNull, reason: description);
            default:
              fail('Unexpected result ${run.outcome} for $description');
          }
        }
      }
      expect((
        escapes,
        extinguished,
      ), level == Level.firstLight ? (1, 1) : (16, 8));
    }, timeout: const Timeout(Duration(minutes: 2)));
  }
}
