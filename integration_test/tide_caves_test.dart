import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/main.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

import '../test/deepworks_test.dart' show marks;
import '../test/tide_routes.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  for (final level in routes.keys) {
    testWidgets('Escape ${level.title}', (tester) async {
      final settings = GameSettings(lastLevel: level.name);
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target.first);
        await tester.pumpAndSettle();
        await tester.tap(target.first);
        await tester.pumpAndSettle();
      }

      if (level == Level.undertow) {
        await tester.pumpWidget(GlyphApp(settings: settings));
        await tester.pumpAndSettle();
        await tap(find.text(LevelBook.group(level)));
        await tap(find.text(level.title));
        for (var i = 0; i < 2; i++) {
          await tap(find.bySemanticsLabel(RegExp('Edit glyph ${i + 1}')));
          await tap(find.text('Assemble'));
          await tap(find.text(i == 0 ? 'Give' : 'Take'));
          await tap(find.text(i == 0 ? 'Liquid' : 'Meltable'));
          await tap(find.bySemanticsLabel(i == 0 ? 'Down' : 'Up'));
          await tap(find.bySemanticsLabel('Confirm spell'));
        }
      } else {
        await tester.pumpWidget(
          MaterialApp(
            home: Room(
              settings: settings,
              initial: Attempt(level, marks(routes[level]!.$1)),
              onAttempt: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
      }
      final run = tester.widget<Chamber>(find.byType(Chamber)).attempt;
      expect(run.level, level);
      if (level != Level.undertow) {
        await tap(find.text('1×'));
        await tap(find.text('2×'));
      }
      await tester.tap(find.bySemanticsLabel('Release Nib'));
      if (level == Level.undertow) {
        for (
          var i = 0;
          i < 150 && run.step < 2 * HeatEngine.hz && run.outcome == null;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 40));
        }
        expect(run.step, greaterThanOrEqualTo(2 * HeatEngine.hz));
        await tester.tap(find.bySemanticsLabel('Pause'));
        await tester.pumpAndSettle();
        await tester.tap(find.bySemanticsLabel('Resume'));
      }
      for (var i = 0; i < 500 && run.outcome == null; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(run.outcome, Outcome.escaped);
      if (level == Level.undertow) expect(run.escapedThrough!.dy, -1);
      expect(settings.completed, contains(level));
      await tester.pumpAndSettle();
    });
  }
}
