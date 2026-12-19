import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;
import 'glyph_choices.dart' show key;

void main() {
  test('record campaign execution', () {
    const baseline = String.fromEnvironment('BASELINE');
    const output = String.fromEnvironment('SNAPSHOT');
    final routes = <String, Object>{};
    for (final level in Level.campaign) {
      for (final (i, strip) in programs[level]!.indexed) {
        final a = Attempt(level, strip);
        final beats = <Object>[];
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
          if (a.step % HeatEngine.beat == 0 || a.outcome != null) {
            beats.add([a.step, a.x, a.y, a.remaining]);
          }
        }
        expect(a.outcome, Outcome.escaped, reason: level.title);
        routes['${level.name}/$i'] = [
          key(strip),
          a.outcome!.name,
          a.escapedThrough.toString(),
          beats,
        ];
      }
    }
    if (baseline.isNotEmpty) {
      final before = jsonDecode(File(baseline).readAsStringSync()) as Map;
      final changed = {
        ...before.keys,
        ...routes.keys,
      }.where((k) => jsonEncode(before[k]) != jsonEncode(routes[k]));
      expect(changed, isEmpty, reason: 'Changed routes');
    }
    if (output.isNotEmpty) {
      File(output)
        ..createSync(exclusive: true)
        ..writeAsStringSync(jsonEncode(routes));
    }
    stdout.writeln('${Level.campaign.length} rooms, ${routes.length} routes');
  }, timeout: const Timeout(Duration(minutes: 4)));
}
