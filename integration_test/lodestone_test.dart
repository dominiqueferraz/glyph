import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_test/flutter_test.dart';

import 'package:glyph/chamber.dart';
import 'package:glyph/main.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';

import '../test/gale_routes.dart';
import '../test/lodestone_routes.dart';
import 'playback.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  for (final route in lodestoneRoutes.entries.where(
    (e) => [Level.graft, Level.throughStone].contains(e.key),
  )) {
    final level = route.key;
    testWidgets('Program and escape ${level.title}', (tester) async {
      final settings = GameSettings(lastLevel: level.name);
      await tester.pumpWidget(GlyphApp(settings: settings));
      await tester.pumpAndSettle();
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target.first);
        await tester.pumpAndSettle();
        await tester.tap(target.first);
        await tester.pumpAndSettle();
      }

      await tap(find.text(LevelBook.group(level)));
      await tap(find.text(level.title));
      if (level.number % 50 == 1) await tap(find.text("Continue"));
      final marks = airStrip(route.value.first);
      for (final (i, mark) in marks.indexed) {
        await tap(find.bySemanticsLabel(RegExp('Edit glyph ${i + 1}')));
        await tap(find.text('Assemble'));
        await tap(find.text(mark.parts!.action!.label));
        for (final property in [
          mark.parts!.source,
          mark.parts!.target,
        ].whereType<Property>()) {
          await tap(find.text(property.label));
        }
        if (mark.reach != Spell.empty) {
          await tap(
            mark.reach == Spell.nearby
                ? find.text('Nearby')
                : find.bySemanticsLabel(mark.reach.reachLabel),
          );
        }
        await tap(find.bySemanticsLabel('Confirm spell'));
      }
      final run = tester.widget<Chamber>(find.byType(Chamber)).attempt;
      expect(run.level, level);
      expect(
        run.marks.take(marks.length).map((m) => m.parts),
        marks.map((m) => m.parts),
      );
      await tester.tap(find.bySemanticsLabel('Release Nib'));
      for (var i = 0; i < 120 && run.outcome == null; i++) {
        await pumpPlayback(tester, run, 300);
        if (const bool.fromEnvironment('LODESTONE_CAPTURE') &&
            level == Level.throughStone &&
            i == 6) {
          await tester.tap(find.bySemanticsLabel('Pause'));
          await tester.pumpAndSettle();
          debugPrint('Lodestone paused for capture');
          await Future<void>.delayed(const Duration(seconds: 8));
          await tester.tap(find.bySemanticsLabel('Resume'));
        }
      }
      expect(run.outcome, Outcome.escaped);
      await tester.pumpAndSettle();
    });
  }
}
