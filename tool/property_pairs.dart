// Run with bin/flutter test tool/property_pairs.dart -r expanded.
// Spatial candidates only. No reach, occlusion or action eligibility checks.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;

void main() {
  test('inspect nearby material combinations on reference routes', () {
    const pairs = [
      (Property.heavy, Property.loose),
      (Property.loose, Property.electrical),
      (Property.flammable, Property.wet),
      (Property.flammable, Property.porous),
      (Property.porous, Property.wet),
      (Property.porous, Property.soluble),
      (Property.loose, Property.wet),
      (Property.flammable, Property.hot),
      (Property.loose, Property.meltable),
      (Property.loose, Property.porous),
      (Property.porous, Property.saturated),
      (Property.heavy, Property.electrical),
    ];
    final both = [for (final _ in pairs) <int>{}];
    final split = [for (final _ in pairs) <int>{}];
    final three = [for (final _ in pairs) <int>{}];
    var runs = 0;
    for (final l in Level.values) {
      for (final program in programs[l]!) {
        runs++;
        final a = Attempt.diagnostic(l, program);
        void sample() {
          final x = a.x.floor(), y = a.y.floor();
          bool near(int c, int r) => (c - x).abs() <= 1 && (r - y).abs() <= 1;
          final objects = <Object>[
            for (final b in a.bodies)
              if (b.inPlace && near(b.column, b.row)) b,
            for (final s in a.sources)
              if (near(s.column, s.row)) s,
            for (var c = x - 1; c <= x + 1; c++)
              for (var r = y - 1; r <= y + 1; r++)
                if (a.hasProperty((c, r), Property.heavy) ||
                    a.hasProperty((c, r), Property.electrical))
                  (c, r),
          ];
          for (final (i, (p, q)) in pairs.indexed) {
            var first = false, second = false, match = false;
            for (final o in objects) {
              final left = a.hasProperty(o, p), right = a.hasProperty(o, q);
              if (left && right) match = true;
              if (left && !right) first = true;
              if (right && !left) second = true;
            }
            if (!match) continue;
            both[i].add(l.index + 1);
            if (first || second) split[i].add(l.index + 1);
            if (first && second) three[i].add(l.index + 1);
          }
        }

        sample();
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
          if (a.step % HeatEngine.beat == 0) sample();
        }
        expect(a.outcome, Outcome.escaped, reason: l.title);
      }
    }
    stdout.writeln('$runs routes in ${Level.values.length} rooms');
    for (final (i, (p, q)) in pairs.indexed) {
      stdout.writeln(
        '${p.name} + ${q.name} | ${both[i].length} | ${split[i].length} | ${three[i].length} | ${three[i]} | ${split[i].take(10)}',
      );
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
