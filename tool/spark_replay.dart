// bin/flutter test --no-pub tool/spark_replay.dart -r expanded
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;
import 'glyph_choices.dart' show tag;
import 'spark_audit.dart' show sparkCodes;
import '../test/deepworks_test.dart' show marks;
import '../test/star_programs.dart' show sparkRoutes;
import 'room_scores.dart' show Route;

void main() {
  test('cross-play Spark reference strips', () {
    final names = {for (final m in sparkCodes) tag(marks(m).single): m};
    final references = {
      for (final l in sparkRoutes.keys)
        l: {
          for (final strip in programs[l]!)
            strip.map((m) => names[tag(m)]!).join(' '),
        },
    };
    final pool = references.values.expand((s) => s).toSet();
    stdout.writeln('POOL ${pool.length}');
    for (final l in Level.campaign.where((l) => l.spark)) {
      final local = references[l]!;
      stdout.writeln(
        'ROOM|${l.number}|${l.title}|${l.complexity}|${sparkRoutes[l]}',
      );
      for (final code in pool) {
        final strip = marks(code);
        if (strip.length > l.slots) continue;
        final r = Route(Attempt.diagnostic(l, strip))..play();
        if (local.contains(code)) {
          expect(r.a.outcome, Outcome.escaped, reason: '${l.title} $code');
        }
        if (r.a.outcome == Outcome.escaped) {
          stdout.writeln(
            'WIN|${l.number}|$code|${r.complexity}|${r.signature}|${r.a.step}',
          );
        } else if (r.a.outcome == null) {
          stdout.writeln('LIMIT|${l.number}|$code');
        }
      }
    }
  }, timeout: const Timeout(Duration(minutes: 10)));
}
