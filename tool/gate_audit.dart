// bin/flutter test --no-pub -r expanded tool/gate_audit.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;
import '../test/lesson_order.dart' show solutionStepLimit;
import 'glyph_choices.dart';
import 'repeat_audit.dart' show earlierSolutions;
import 'solution_variety.dart' show Strip;

Iterable<Strip> withoutAction(Level level) sync* {
  if (level == Level.rainSeed) {
    final menu = choices(level)
        .where((m) => m.parts!.action != HeatAction.transfer)
        .toList();
    if (level.slotCount != 2) {
      throw StateError('Update the two-slot enumeration');
    }
    for (final first in menu) {
      yield [first];
      for (final second in menu) {
        yield [first, second];
      }
    }
    return;
  }
  // Frost has eight slots. Probe individual substitutions in each route
  // without treating that sample as an exhaustive search.
  for (final strip in programs[level]!) {
    final slot = strip.indexWhere(
      (m) => m.parts!.action == PhysicalAction.bind,
    );
    for (final m in choices(level)) {
      if (m.parts!.action == PhysicalAction.bind) continue;
      yield [...strip]..[slot] = m;
    }
  }
}

void main() {
  // Hold the approach fixed and try every other final glyph, including
  // other reaches for the same action. This is a local necessity check.
  for (final level in [
    Level.buoyancy,
    Level.saltLine,
    Level.twoTeeth,
    Level.redEnds,
    Level.ironBallast,
    Level.fallingStar,
    Level.backstroke,
  ]) {
    test('${level.title} requires its final glyph within 30 seconds', () {
      for (final strip in programs[level]!) {
        for (final replacement in choices(level)) {
          if (tag(replacement) == tag(strip.last)) continue;
          final candidate = [...strip]..last = replacement;
          final a = Attempt.diagnostic(level, candidate);
          while (a.outcome == null && a.step < solutionStepLimit) {
            a.advance();
          }
          expect(a.outcome, isNot(Outcome.escaped), reason: key(candidate));
        }
      }
    }, timeout: const Timeout(Duration(minutes: 10)));
  }

  for (final level in [Level.hotCoals, Level.rainSeed, Level.rainShadow]) {
    test('audit ${level.title}', () {
      void audit(String title, Iterable<Strip> strips) {
        const steps = 1800 * HeatEngine.hz;
        var tried = 0, open = 0;
        final wins = <String>[];
        for (final s in strips) {
          tried++;
          final a = Attempt.diagnostic(level, s);
          while (a.outcome == null && a.step < steps) {
            a.advance();
          }
          if (a.outcome == null) {
            open++;
            if (title == 'earlier') stdout.writeln('Open ${key(s)}');
          }
          if (a.outcome == Outcome.escaped) wins.add(key(s));
        }
        stdout.writeln(
          '${level.title} $title: $tried trials, $open open, ${wins.length} escapes',
        );
        expect(wins, isEmpty);
        if (level == Level.rainSeed) expect(open, isZero);
      }

      audit('earlier', earlierSolutions(level).values);
      if (level != Level.rainShadow) {
        audit('alternatives', withoutAction(level));
      }
    }, timeout: const Timeout(Duration(minutes: 30)));
  }
}
