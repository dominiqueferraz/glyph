import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../tool/glyph_choices.dart' show choices;
import '../tool/room_scores.dart' show Walk;
import 'deepworks_test.dart' show marks, run;

void main() {
  for (final level in [
    Level.kickoff,
    Level.leak,
    Level.drySpan,
    Level.plug,
    Level.rainRoom,
    Level.skatingHall,
    Level.thawLine,
    Level.drip,
    Level.copperTree,
    Level.wrongBank,
    Level.narrowLanding,
  ]) {
    test(
      '${level.title} requires more than one glyph',
      () {
        for (final glyph in choices(level)) {
          final attempt = Attempt(level, [glyph]);
          while (attempt.outcome == null && attempt.step < forecastSteps) {
            attempt.advance();
          }
          expect(attempt.outcome, isNot(Outcome.escaped), reason: glyph.label);
        }
      },
      tags: 'exhaustive',
      timeout: const Timeout(Duration(minutes: 2)),
    );
  }

  test('the rain room has a direct and a circling route to the same exit', () {
    for (final code in ['Br Cr', 'Br PAx Cr LA']) {
      final a = Attempt(Level.rainRoom, marks(code));
      final walk = Walk()..sample(a);
      while (a.outcome == null && a.step < forecastSteps) {
        a.advance();
        walk.sample(a);
      }
      expect(a.mouth, Mouth.right);
      expect(walk.size >= 4, code == 'Br PAx Cr LA');
    }
  });

  test('wet fuel avoids the dry timber in The Leak', () {
    final a = Attempt(Level.leak, marks('GWx Cd'));
    while (a.step < HeatEngine.beat) {
      a.advance();
    }
    final hit = a.casts.first.transfers.keys;
    expect(
      hit.single,
      a.art.entries
          .singleWhere(
            (e) => e.value == Appearance.braid && e.key.boundWater > 0,
          )
          .key,
    );
    expect(run(Level.leak, 'GWx Cd').outcome, Outcome.escaped);
    expect(run(Level.leak, 'Bx Cd').outcome, isNot(Outcome.escaped));
  });

  test('the first circuit rewards a detour, with a direct way out too', () {
    final direct = run(Level.undercroft, 'Mx');
    final loop = run(Level.undercroft, 'Mx PAx');
    expect(direct.mouth, Mouth.left);
    expect(loop.mouth, Mouth.left);
    expect(direct.score(null)!.record.ingenuity, isFalse);
    expect(loop.score(null)!.record.ingenuity, isTrue);
  });
}
