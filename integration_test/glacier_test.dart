import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/main.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, ThemeData;

import '../test/deepworks_test.dart' show marks;
import '../test/glacier_routes.dart';
import 'playback.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  for (final level in routes.keys) {
    testWidgets('Escape ${level.title}', (tester) async {
      final settings = GameSettings(lastLevel: level.name);
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target.first);
        await tester.pumpAndSettle();
        await tester.tap(target.first);
        await tester.pumpAndSettle();
      }

      if (level == Level.firstDrops || level == Level.bankedFire) {
        await tester.pumpWidget(GlyphApp(settings: settings));
        await tester.pumpAndSettle();
        await tap(find.text(LevelBook.group(level)));
        await tap(find.text(level.title));
        final glacier = level == Level.firstDrops;
        final cell = glacier ? 'Dripstone (2, 1)' : 'Charcoal (4, 2)';
        await tester.longPress(find.bySemanticsLabel(cell).hitTestable());
        await tester.pumpAndSettle();
        expect(find.text(cell), findsOneWidget);
        await tap(find.bySemanticsLabel('Close'));
        for (final (i, mark) in marks(routes[level]!.$1).indexed) {
          await tap(find.bySemanticsLabel(RegExp('Edit glyph ${i + 1}')));
          await tap(find.text('Assemble'));
          final parts = mark.parts!;
          await tap(find.text(parts.action!.label));
          for (final property in [
            parts.source,
            parts.target,
          ].whereType<Property>()) {
            await tap(find.text(property.label));
          }
          if (parts.reach case final reach?) {
            await tap(
              reach == Spell.ahead || reach == Spell.nearby
                  ? find.text(reach.reachLabel)
                  : find.bySemanticsLabel(reach.reachLabel),
            );
          }
          await tap(find.bySemanticsLabel('Confirm spell'));
        }
      } else {
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData.dark(),
            home: Room(
              settings: settings,
              initial: Attempt(
                level,
                marks(switch (level) {
                  Level.afterglow => circuit,
                  Level.lastCrossing => fullLoad,
                  _ => routes[level]!.$1,
                }),
              ),
              onAttempt: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
      }
      final run = tester.widget<Chamber>(find.byType(Chamber)).attempt;
      expect(run.level, level);
      final capture =
          const bool.fromEnvironment('GLYPH_GLACIER_SCREEN') &&
          level == Level.lastCrossing;
      if (!capture) {
        await tap(find.text('1×'));
        await tap(find.text('2×'));
      }
      await tester.tap(find.bySemanticsLabel('Release Nib'));
      if (capture) {
        for (
          var i = 0;
          i < 120 && run.step < 3 * HeatEngine.hz && run.outcome == null;
          i++
        ) {
          await pumpPlayback(tester, run, 40);
        }
        await tester.tap(find.bySemanticsLabel('Pause'));
        await tester.pumpAndSettle();
        final bytes = await binding.takeScreenshot(level.name);
        await File('${Directory.systemTemp.path}/frost-finale.png')
            .writeAsBytes(bytes);
        await tester.tap(find.bySemanticsLabel('Resume'));
      }
      for (var i = 0; i < 650 && run.outcome == null; i++) {
        await pumpPlayback(tester, run, 60);
      }
      expect(run.outcome, Outcome.escaped);
      if (level == Level.afterglow || level == Level.lastCrossing) {
        expect(settings.record(level)!.mastery, isTrue);
      }
      expect(settings.completed, contains(level));
      await tester.pumpAndSettle();
    });
  }
}
