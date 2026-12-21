import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../tool/repeat_audit.dart' show earlierSolutions;
import '../tool/solution_variety.dart' show eligible;
import 'campaign_test.dart' show programs;
import 'deepworks_test.dart' show marks;
import 'gale_routes.dart' show airStrip;
import 'lesson_order.dart' show expectSolution;
import 'room_support.dart';

Attempt replay(Level level, List<Inscription> strip) {
  final run = Attempt(level, strip);
  while (run.outcome == null && run.step < forecastSteps) {
    run.advance();
  }
  return run;
}

void main() {
  for (final (level, action, old) in <(Level, GlyphAction, List<String>)>[
    (Level.buoyancy, HeatAction.take, ['GLl AM', 'GLu AM AMr']),
    (Level.saltLine, HeatAction.take, ['GLl AM', 'GLq AM']),
    (
      Level.rainShadow,
      HeatAction.take,
      ['GLr AM TLFl', 'AM TLFl TLM', 'AMl GLr', 'GLr AMl', 'GLl AM Cx AF'],
    ),
    (Level.twoTeeth, HeatAction.give, ['Al Gc', 'Au Gc', 'Tx']),
    (Level.redEnds, HeatAction.transfer, ['Al Gc']),
    (Level.ironBallast, HeatAction.transfer, ['Cl Gz', 'Cr Gc']),
    (Level.fallingStar, HeatAction.transfer, ['Cl Gz', 'Cr Gc']),
    (Level.backstroke, HeatAction.transfer, ['Al Gc']),
    (
      Level.hotCoals,
      PhysicalAction.bind,
      ['GLl AFl GLx AM AL', 'Jx AM', 'Jz AM', 'Jx AMr', 'Jz AMr'],
    ),
    (
      Level.rainSeed,
      HeatAction.transfer,
      ['Cl Gz', 'Cr Gc', 'JHl Gz', 'Jr Gc', 'Pl Lx'],
    ),
  ]) {
    test(
      '${level.title} blocks the old solutions and needs ${action.label} in each reference strip',
      () {
        checkRoomSupport(level);
        for (final code in old) {
          final run = replay(level, level.frost ? marks(code) : airStrip(code));
          expect(run.outcome, isNotNull, reason: code);
          expect(run.outcome, isNot(Outcome.escaped), reason: code);
        }
        for (final strip in programs[level]!) {
          final run = replay(level, strip);
          expectSolution(run);
          if (level == Level.hotCoals) {
            expect(run.boundCost, greaterThan(0));
          } else if (level == Level.rainSeed) {
            expect(run.magnet!.fired, hasLength(1));
            expect(run.magnet!.launched, isTrue);
          }
          expect(strip.any((m) => m.parts!.action == action), isTrue);
          for (var slot = 0; slot < strip.length; slot++) {
            // Hot Coals has an optional burn for the charcoal star.
            if (level == Level.hotCoals &&
                strip[slot].parts!.action != action) {
              continue;
            }
            final short = replay(level, [...strip]..removeAt(slot));
            expect(short.outcome, isNotNull, reason: 'without slot $slot');
            expect(
              short.outcome,
              isNot(Outcome.escaped),
              reason: 'without slot $slot',
            );
          }
        }
      },
    );
    test('${level.title} has no observed repeat in either direction', () {
      final earlier = earlierSolutions(level);
      expect(earlier, isNotEmpty);
      for (final entry in earlier.entries) {
        expect(
          replay(level, entry.value).outcome,
          isNot(Outcome.escaped),
          reason: entry.key,
        );
      }
      for (final later
          in Level.campaign
              .skip(level.number)
              .takeWhile((l) => l.form == level.form)) {
        for (final strip in programs[level]!) {
          if (!eligible(later, strip)) continue;
          final run = replay(later, strip);
          expect(run.outcome, isNotNull, reason: later.title);
          expect(run.outcome, isNot(Outcome.escaped), reason: later.title);
        }
      }
    }, timeout: const Timeout(Duration(minutes: 3)));
  }
}
