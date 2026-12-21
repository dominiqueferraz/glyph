// bin/test --no-pub -r expanded tool/forecast_audit.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;

void main() {
  test(
    'forecast every reference and each single omission from the first route',
    () async {
      var escaped = 0, failed = 0, caught = 0, open = 0;
      for (final level in Level.campaign) {
        final routes = programs[level]!;
        final first = routes.first;
        for (final (name, strip) in [
          for (final (i, route) in routes.indexed) ('reference${i + 1}', route),
          for (var i = 0; i < first.length; i++)
            ('omit${i + 1}', [...first]..removeAt(i)),
        ]) {
          final run = Attempt(level, strip);
          final clock = Stopwatch()..start();
          final prediction = await run.forecast;
          clock.stop();
          while (run.outcome == null && run.step < playStepLimit) {
            run.advance();
          }
          final outcome = run.outcome;
          stdout.writeln(
            'CHECK|${level.number}|${level.form.name}|$name|'
            '${prediction?.outcome.name}|${outcome?.name}|'
            '${clock.elapsedMilliseconds}|${run.step}',
          );
          final label = '${level.title} $name';
          expect(outcome, isNotNull, reason: label);
          if (name.startsWith('reference')) {
            expect(outcome, Outcome.escaped, reason: label);
          }
          if (prediction != null) {
            expect(outcome, prediction.outcome, reason: label);
            expect(outcome, isNot(Outcome.escaped), reason: label);
            caught++;
          }
          if (outcome == null) {
            open++;
          } else if (outcome == Outcome.escaped) {
            escaped++;
          } else {
            failed++;
          }
        }
      }
      stdout.writeln(
        '$escaped escapes, $caught of $failed failures forecast, '
        '$open still active at 30s',
      );
    },
    timeout: const Timeout(Duration(minutes: 15)),
  );
}
