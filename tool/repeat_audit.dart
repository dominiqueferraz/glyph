// bin/flutter test --no-pub -r expanded tool/repeat_audit.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;
import '../test/lesson_order.dart' show solutionStepLimit;

import 'package:glyph/exit_progress.dart';

import 'glyph_choices.dart' show key;
import 'solution_changes.dart' show revisedPrograms;
import 'solution_variety.dart' show Strip, eligible;

final _revised = revisedPrograms();

// A strip can appear in both trees or in several earlier rooms. Count it
// only once per destination, even when the two trees diverge later.
Map<String, Strip> earlierSolutions(Level level) {
  final seen = <String, Strip>{};
  for (final room in Level.campaign.take(level.number - 1)) {
    if (room.form != level.form) continue;
    for (final strip in [...programs[room]!, ..._revised[room]!]) {
      if (eligible(level, strip)) seen[key(strip)] = strip;
    }
  }
  return seen;
}

void main() {
  for (final level in Level.campaign.where((l) => l.frost || l.lodestone)) {
    test('earlier solutions in ${level.number} ${level.title}', () {
      final earlier = earlierSolutions(level);
      final wins = <String>[];
      var open = 0, warned = 0;
      for (final entry in earlier.entries) {
        final a = Attempt.diagnostic(level, entry.value);
        final progress = ExitProgress(a);
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
          if (a.step <= solutionStepLimit &&
              a.step % HeatEngine.beat == 0 &&
              a.outcome == null) {
            progress.sample(a);
          }
        }
        if (a.outcome == null) {
          open++;
          if (progress.firstWarningStep != null) warned++;
        }
        if (a.outcome == Outcome.escaped) wins.add(entry.key);
      }
      if (open > 0) {
        stdout.writeln('PROGRESS|${level.number}|${level.title}|$warned|$open');
      }
      stdout.writeln(
        'REPLAY|${level.number}|${level.title}|${earlier.length}|${wins.length}|$open|${wins.join('/')}',
      );
    }, timeout: const Timeout(Duration(minutes: 12)));
  }
}
