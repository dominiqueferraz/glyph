import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial.dart';

// At normal speed, count from release through the escape tick.
const solutionStepLimit = playStepLimit;

void expectSolution(Attempt run, {String? reason}) {
  expect(run.outcome, Outcome.escaped, reason: reason);
  final seconds = (run.step / HeatEngine.hz).toStringAsFixed(3);
  expect(
    run.step,
    lessThanOrEqualTo(solutionStepLimit),
    reason: '${run.level.title} took ${seconds}s at 1×. ${reason ?? ''}',
  );
}

// Check the actual route, including every property sign. A successful engine
// replay alone cannot tell whether the player could assemble it at this point.
void expectTaught(Level level, Iterable<Inscription> strip) {
  for (final mark in strip) {
    if (mark.isEmpty) continue;
    final parts = mark.parts!;
    final action = parts.action!;
    final reason = '${level.numberLabel} ${level.title} · ${mark.label}';
    expect(level.introducesAction(action), isTrue, reason: reason);
    if (action is! PhysicalAction || action.needsReach) {
      expect(parts.target, isNotNull, reason: reason);
      expect(
        level.form.targets(action),
        contains(parts.target),
        reason: reason,
      );
    }
    if (action is PhysicalAction) {
      expect(level.hasPhysicalGlyphs, isTrue, reason: reason);
    } else {
      expect(level.form.actions, contains(action), reason: reason);
    }
    for (final target in [parts.source, parts.target].whereType<Property>()) {
      expect(level.introducesTarget(target), isTrue, reason: reason);
    }
    if (parts.reach != null && parts.reach != Spell.ahead) {
      expect(level.reached(Level.firstLight), isTrue, reason: reason);
    }
  }
}
