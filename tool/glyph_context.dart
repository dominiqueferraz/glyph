// bin/flutter test --no-pub tool/glyph_context.dart -r expanded
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial.dart';

import '../test/campaign_test.dart' show programs;
import 'glyph_choices.dart' show choices, key, tag;
import 'room_scores.dart' show Route;

String compare(Level level) {
  Route play(List<Inscription> strip) =>
      Route(Attempt.diagnostic(level, strip))..play();
  final base = programs[level]!
      .map((s) => s.where((m) => !m.isEmpty).toList())
      .reduce((a, b) => a.length <= b.length ? a : b);
  final original = play(base);
  final physical = !level.hasPhysicalGlyphs;
  // In the counterfactual pass only, borrow the later Flame menu.
  final menu = choices(physical ? Level.corkLift : level);
  final changes = <String, List<String>>{};
  void record(String kind, String strip) =>
      changes.putIfAbsent(kind, () => []).add(strip);
  for (final m in menu) {
    if (physical && m.parts!.action is! PhysicalAction) continue;
    if (physical) {
      final solo = play([m]);
      record('hidden.${solo.a.outcome?.name ?? "limit"}', tag(m));
    }
    if (base.length >= level.slotCount ||
        m.reach != Spell.nearby && m.reach != Spell.empty) {
      continue;
    }
    for (final before in [true, false]) {
      final strip = before ? [m, ...base] : [...base, m];
      final run = play(strip);
      final outcome = run.a.outcome;
      final changed = run.signature != original.signature;
      final result = outcome != Outcome.escaped
          ? outcome?.name ?? 'limit'
          : run.exit != original.exit
          ? 'outlet'
          : (run.walk.size > 0) != (original.walk.size > 0)
          ? 'loopChange'
          : changed
          ? 'contact'
          : run.a.step != original.a.step
          ? 'timing'
          : 'same';
      record('${before ? "first" : "last"}.$result', tag(m));
    }
  }
  if (level.spark) {
    for (final (i, m) in base.indexed) {
      final p = m.parts!;
      if (p.target != Property.loose ||
          p.action != PhysicalAction.push && p.action != PhysicalAction.pull) {
        continue;
      }
      final mark = Inscription.assembled((
        action: p.action,
        source: null,
        target: Property.heavy,
        reach: p.reach,
      ));
      final strip = [...base]..[i] = mark;
      final alt = play(strip);
      if (alt.a.outcome != Outcome.escaped) continue;
      final old = original.destinations[original.a.instructions[i]];
      final next = alt.destinations[alt.a.instructions[i]];
      record(
        'heavy',
        '${key(strip)} | $old => $next | ${original.a.step} => ${alt.a.step} | ${original.signature == alt.signature}',
      );
    }
  }
  return jsonEncode({
    'n': level.number,
    'base': key(base),
    'hidden': physical,
    'changes': changes,
  });
}

void main() {
  test('contrast an extra glyph before and after a solution', () async {
    final levels = Level.campaign;
    var next = 0;
    Future<void> worker() async {
      while (next < levels.length) {
        final l = levels[next++];
        final line = await Isolate.run(() => compare(l));
        stdout.writeln('CONTEXT|$line');
      }
    }

    await Future.wait(List.generate(4, (_) => worker()));
  }, timeout: const Timeout(Duration(hours: 1)));
}
