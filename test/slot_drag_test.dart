import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:material_ui/material_ui.dart';

import 'deepworks_test.dart' show advance, marks;
import 'widget_test.dart' show screen;

void main() {
  testWidgets('a full wrap restarts with a playable First Light route', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    final original = marks('ALx ALx GF ALx');
    var attempt = Attempt(Level.firstLight, original)..advance();
    expect(attempt.step, greaterThan(0));
    await tester.pumpWidget(
      MaterialApp(
        home: Room(
          initial: attempt,
          settings: GameSettings(),
          onAttempt: (next) => attempt = next,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final source = find.bySemanticsLabel(RegExp('Edit glyph 3[.]'));
    final target = find.bySemanticsLabel(RegExp('Edit glyph 4[.]'));
    await tester.drag(
      source,
      tester.getCenter(target) - tester.getCenter(source),
    );
    await tester.pumpAndSettle();
    expect(attempt.step, 0);
    expect(attempt.marks, [original.last, ...original.take(3)]);
    advance(attempt, 200);
    expect(attempt.outcome, Outcome.escaped);
  });

  for (final size in [const Size(390, 844), const Size(951, 669)]) {
    testWidgets('drag shifts only as far as the next gap at $size', (
      tester,
    ) async {
      screen(tester, size);
      final [first, second] = marks('ALx GF');
      final ink = Inscription.drawn([
        const [Offset(0, 0), Offset(20, 20)],
      ]);
      const gap = Inscription.empty();
      var attempt = Attempt(Level.firstLight, [first, gap, second, ink]);
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            initial: attempt,
            settings: GameSettings(),
            onAttempt: (next) => attempt = next,
          ),
        ),
      );
      await tester.pumpAndSettle();
      Finder slot(int n) => find.bySemanticsLabel(RegExp('Edit glyph $n[.]'));
      Future<void> move(int from, int to) async {
        await tester.drag(
          slot(from),
          tester.getCenter(slot(to)) - tester.getCenter(slot(from)),
        );
        await tester.pumpAndSettle();
      }

      final initial = attempt;
      await move(2, 1);
      expect(attempt, same(initial));
      await move(3, 4);
      expect(attempt.marks, [ink, first, gap, second]);
      expect(attempt, isNot(same(initial)));
      await move(1, 3);
      expect(attempt.marks, [gap, first, ink, second]);
      await move(4, 2);
      expect(attempt.marks, [gap, second, first, ink]);
      final before = attempt;
      await tester.drag(slot(3), const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(attempt, same(before));
    });
  }
}
