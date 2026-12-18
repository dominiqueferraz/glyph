// Bounded search for successful detours around reference solutions.
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/deepworks_test.dart' show marks;
import 'room_scores.dart' show Walk;

void main() {
  test('search detours', () {
    final rng = Random(120);
    final seeds = <Level, List<String>>{
      Level.rainRoom: ['Cd Bd', 'Br Cr', 'Br PHx Cr Pl'],
      Level.shuttle: ['Bq Cl', 'Cz D', 'Cz Pl D Pr'],
      Level.roundAgain: ['Pl Pr Qx', 'Pl Pr Qx', 'Pr Pl Qx'],
      Level.crossCurrent: ['GLu AM', 'GLx AM'],
      Level.breakwater: ['GLu AM', 'GLl AM'],
      Level.undertow: ['GLu AMd', 'GLx AMr'],
      Level.pump: ['Cz Pr 3 D', 'Cz 3 D Pr'],
      Level.pendulum: ['Mx Cz 1 D Pr THMx'],
      Level.theKeel: ['GLd AMu', 'GLu AMr'],
    };
    final options = [
      for (final op in ['P', 'L', 'PH', 'LH'])
        for (final d in ['x', 'r', 'l', 'u', 'd', 'e', 'q', 'z', 'c']) '$op$d',
      '1',
      '2',
      '3',
    ];
    final tried = {for (final l in seeds.keys) l: <String>{}};
    final hits = <Level, int>{};
    for (var i = 0; i < 350; i++) {
      for (final l in seeds.keys) {
        if ((hits[l] ?? 0) >= 3) continue;
        final seed = seeds[l]!;
        final words = seed[rng.nextInt(seed.length)].split(' ');
        for (var j = 0; j < (i < 50 ? 1 : 2); j++) {
          words.insert(
            rng.nextInt(words.length + 1),
            options[rng.nextInt(options.length)],
          );
        }
        final code = words.join(' ');
        if (words.length > l.slotCount || !tried[l]!.add(code)) continue;
        final a = Attempt(l, marks(code));
        final w = Walk()..sample(a);
        while (a.outcome == null && a.step < 15 * HeatEngine.hz) {
          a.advance();
          w.sample(a);
        }
        if (a.outcome == Outcome.escaped && w.size >= 4) {
          stdout.writeln('WIN ${l.name} $code / ${w.size} at ${a.step}');
          hits[l] = (hits[l] ?? 0) + 1;
        }
      }
    }
  }, timeout: const Timeout(Duration(minutes: 15)));
}
