// bin/flutter test --no-pub tool/campaign_progression.dart -r expanded
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;

String inventory(Level l) {
  final grid = l.grid.join();
  final a = Attempt.diagnostic(l);
  final names = <String>{
    if (l.spark) ...{
      for (final m in SparkMaterial.values)
        if (grid.contains(m.tile)) m.label.toLowerCase(),
    } else ...{
      for (final b in a.bodies)
        if (b.inPlace) a.art[b]!.name,
      if (grid.contains(RegExp('[HF]'))) 'iron',
      if (grid.contains('L')) 'lava',
      if (grid.contains('K')) 'copper',
      if (grid.contains(RegExp('[bh]'))) 'brine',
    },
  };
  return (names.toList()..sort()).join(', ');
}

void main() {
  test('trace cell returns and programmed actions', () {
    for (final l in Level.values) {
      final verbs = <String>{};
      final paths = <String>[];
      for (final p in programs[l]!) {
        final a = Attempt.diagnostic(l, p);
        for (final r in a.program) {
          final action = r.action;
          if (action is HeatAction) verbs.add(action.name);
          if (action is PhysicalAction) {
            verbs.add(action.beats > 0 ? 'wait' : action.name);
          }
        }
        final stack = <(int, int)>[];
        int circuit = 0;
        final seen = <(int, int)>{};
        bool returned = false;
        void visit() {
          final cell = (a.x.floor(), a.y.floor());
          if (stack.isNotEmpty && stack.last == cell) return;
          if (!seen.add(cell)) returned = true;
          // Retain the longest suffix of distinct cells after every turn.
          final index = stack.indexOf(cell);
          if (index < 0) {
            stack.add(cell);
            return;
          }
          final size = stack.length - index;
          if (size >= 4 && size > circuit) circuit = size;
          stack.removeRange(0, index + 1);
          stack.add(cell);
        }

        visit();
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
          visit();
        }
        expect(a.outcome, Outcome.escaped, reason: l.title);
        if (l == Level.ballast && paths.isEmpty) {
          expect(circuit, greaterThanOrEqualTo(4));
        }
        paths.add(
          circuit > 0
              ? 'C$circuit'
              : returned
              ? 'R'
              : '–',
        );
      }
      stdout.writeln(
        'ROW|${l.index + 1} ${l.title}|${inventory(l)}|${verbs.join(", ")}|${paths.join(" ")}',
      );
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
