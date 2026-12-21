import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

void main() {
  // Exercise the real inscription compiler, including blank slots, equal
  // slots and both slot orders. Durations are regression bounds for the
  // authored rooms, never a timeout in the game.
  // Wet is taught later and tested against wet material in combined_targets_test.dart.
  final openingTargets = Property.heatTargets.where((p) => p != Property.wet);
  final choices = [
    const Inscription.empty(),
    for (final action in HeatAction.values)
      for (final reach in [Spell.ahead, Spell.nearby])
        for (final target in openingTargets)
          for (final source
              in action == HeatAction.transfer
                  ? openingTargets.cast<Property?>()
                  : <Property?>[null])
            Inscription.assembled((
              action: action,
              reach: reach,
              target: target,
              source: source,
            )),
  ];

  for (final level in [
    Level.kindling,
    Level.thinGlass,
    Level.firstLight,
    Level.siphon,
  ]) {
    test('opening programs in ${level.title} preserve the escape routes', () {
      int escapes = 0, extinguished = 0;
      for (final first in choices) {
        for (final second
            in level == Level.siphon ? choices : choices.take(1)) {
          final marks = [first, if (level == Level.siphon) second];
          final run = Attempt(level, marks);
          final description = marks.map((m) => m.label).join(' / ');
          var everCast = false;
          while (run.outcome == null && run.step < 70 * HeatEngine.hz) {
            run.advance();
            everCast |= run.casts.isNotEmpty;
          }
          final give = run.program
              .where((r) => r.action == HeatAction.give)
              .firstOrNull;
          final move = run.program
              .where((r) => r.action == HeatAction.transfer)
              .firstOrNull;
          final expected = switch (level) {
            Level.kindling => give?.target == Property.flammable,
            Level.thinGlass => give?.target == Property.meltable,
            Level.firstLight =>
              (move?.source == Property.hot ||
                      move?.source == Property.liquid) &&
                  move?.target == Property.flammable &&
                  move?.reach == Spell.nearby,
            Level.siphon =>
              (move?.source == Property.hot ||
                      move?.source == Property.liquid) &&
                  move?.target == Property.liquid &&
                  move?.reach == Spell.nearby &&
                  give?.target == Property.meltable,
            _ => throw StateError(level.name),
          };
          expect(run.outcome == Outcome.escaped, expected, reason: description);
          switch (run.outcome) {
            case Outcome.escaped:
              escapes++;
            case Outcome.extinguished:
              extinguished++;
            case Outcome.stalled:
              if (!everCast &&
                  !run.program.any((rule) => rule.aimedTransfer) &&
                  run.stallReason != StallReason.outOfReach) {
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
      expect(
        (escapes, extinguished),
        switch (level) {
          Level.kindling || Level.thinGlass => (2, 0),
          Level.firstLight => (2, 2),
          Level.siphon => (8, 36),
          _ => throw StateError(level.name),
        },
      );
    }, timeout: const Timeout(Duration(minutes: 2)));
  }
}
