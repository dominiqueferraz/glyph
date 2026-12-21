// bin/flutter test --no-pub tool/campaign_shortcuts.dart -r expanded
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;
import 'glyph_choices.dart' show key;
import 'room_scores.dart' show Route;
import 'solution_variety.dart' as variety;

void main() {
  // The deeper audit adds order, necessity and physical outcomes to reuse.
  if (const bool.fromEnvironment('VARIETY')) {
    variety.main();
    return;
  }
  for (final form in NibForm.values) {
    test('try earlier strips and single deletions in ${form.name}', () {
      final earlier = <String, List<Inscription>>{};
      for (final level in Level.campaign.where((l) => l.form == form)) {
        final probes = <String, List<Inscription>>{'': []};
        for (final strip in programs[level]!) {
          for (var i = 0; i < strip.length; i++) {
            final shorter = [...strip]..removeAt(i);
            probes[key(shorter)] = shorter;
          }
        }
        for (final entry in earlier.entries) {
          if (entry.value.length <= level.slotCount) {
            probes[entry.key] = entry.value;
          }
        }
        var wins = 0, limits = 0, best = level.complexity;
        for (final strip in probes.values) {
          final route = Route(Attempt.diagnostic(level, strip))..play();
          if (route.a.outcome == null) limits++;
          if (route.a.outcome != Outcome.escaped) continue;
          expect(strip, isNotEmpty, reason: level.title);
          wins++;
          if (route.complexity < best) {
            best = route.complexity;
            stdout.writeln(
              'CUT ${level.number} ${level.title} ${level.complexity} → $best ${key(strip)}',
            );
          }
        }
        stdout.writeln('PROBE ${level.number} ${probes.length} $limits $wins');
        for (final strip in programs[level]!) {
          earlier[key(strip)] = strip;
        }
      }
    }, timeout: const Timeout(Duration(minutes: 10)));
  }
}
