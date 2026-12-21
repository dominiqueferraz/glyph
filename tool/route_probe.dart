// Plays every campaign reference route for 60 simulated seconds, then each
// short strip in CASES for 300 seconds, and prints outcome and step.
// CASES="11:p0.3 20:s5" bin/test --no-pub -r expanded tool/route_probe.dart
// A case is room number, then s<i> for one glyph or p<i>.<j> for a pair.
// Glyph indices count distinct glyphs across that room's routes in order.
// Compare two runs line by line to see which routes and cases change.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;

void main() {
  final cases = (Platform.environment['CASES'] ?? '').trim().split(
    RegExp(r'\s+'),
  )..removeWhere((c) => c.isEmpty);
  test('route probe', () {
    String play(Attempt run, int seconds) {
      run.lookahead = true;
      while (run.outcome == null && run.step < seconds * HeatEngine.hz) {
        run.advance();
      }
      return '${run.outcome?.name}|${run.step}';
    }

    for (final level in Level.campaign) {
      for (final (i, route) in programs[level]!.indexed) {
        stdout.writeln(
          'PROBE|route|${level.number}|${level.title}|r$i|'
          '${play(Attempt(level, route), 60)}',
        );
      }
    }
    final byNumber = {for (final l in Level.campaign) l.number: l};
    for (final c in cases) {
      final [n, name] = c.split(':');
      final level = byNumber[int.parse(n)]!;
      final glyphs = <Inscription>[];
      for (final route in programs[level]!) {
        for (final g in route) {
          if (!glyphs.contains(g)) glyphs.add(g);
        }
      }
      final ids = name.substring(1).split('.').map(int.parse);
      final strip = [for (final i in ids) glyphs[i]];
      stdout.writeln(
        'PROBE|case|$n|${level.title}|$name|'
        '${play(Attempt(level, strip), 300)}',
      );
    }
  }, timeout: const Timeout(Duration(minutes: 30)));
}
