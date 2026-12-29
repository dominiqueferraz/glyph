import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart' show SparkNib;
import 'package:glyph/chamber.dart';
import 'package:glyph/main.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';

import '../test/star_programs.dart';
import 'playback.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  for (final route in sparkRoutes.entries) {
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
      if (level == Level.firstContact) {
        final reed = find.bySemanticsLabel(RegExp('Reed base')).hitTestable();
        await tester.tap(reed);
        await tester.pump(const Duration(milliseconds: 950));
        expect(tester.widget<Chamber>(find.byType(Chamber)).attempt.step, 0);
        await tester.pumpAndSettle();
        await tester.longPress(reed);
        await tester.pumpAndSettle();
        expect(find.text('Flexible'), findsOneWidget);
        await tap(find.bySemanticsLabel('Close'));
      }
      final reading = switch (level) {
        Level.oilSlick => ('Oil cap (7, 2)', '2/8 (separate)'),
        Level.highBell => ('Sealed float (6, 3)', '5/8 water'),
        Level.ballastBell => ('Flooding float (5, 4)', '4/8 water'),
        Level.saltPin => ('Salt stop (6, 3)', '3.0/8'),
        Level.turnstile => ('West contact (4, 6)', 'Left only'),
        _ => null,
      };
      if (reading != null) {
        await tester.longPress(find.bySemanticsLabel(reading.$1).hitTestable());
        await tester.pumpAndSettle();
        expect(find.text(reading.$2), findsOneWidget);
        await tap(find.bySemanticsLabel('Close'));
      }
      if (level == Level.saltLace) {
        for (final (name, salt, trait) in [
          ('Fresh braid (2, 4)', '0.0%', 'Insulated'),
          ('Salt braid (6, 4)', '50.0%', 'Electrically conductive'),
        ]) {
          await tester.longPress(find.bySemanticsLabel(name).hitTestable());
          await tester.pumpAndSettle();
          expect(find.text('2/8'), findsOneWidget);
          expect(find.text(salt), findsOneWidget);
          expect(find.text(trait), findsOneWidget);
          expect(find.text('≥ 2/8 water and ≥ 25% salt'), findsOneWidget);
          await tap(find.bySemanticsLabel('Close'));
        }
      }
      if (level == Level.softStop) {
        await tester.longPress(
          find.bySemanticsLabel('Ceramic bridge (3, 5)').hitTestable(),
        );
        await tester.pumpAndSettle();
        expect(find.text('1.5 cells/s'), findsOneWidget);
        await tap(find.bySemanticsLabel('Close'));
      }
      if (level == Level.steelReturn) {
        for (final (name, trait) in [
          ('Steel (2, 4)', 'Electrically conductive'),
          ('Mica (3, 4)', 'Insulated'),
        ]) {
          await tester.longPress(find.bySemanticsLabel(name).hitTestable());
          await tester.pumpAndSettle();
          expect(find.text(name), findsOneWidget);
          expect(find.text(trait), findsOneWidget);
          await tap(find.bySemanticsLabel('Close'));
        }
      }
      final marks = starProgram(route.value);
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
      if (level == Level.breakBeforeMake || level == Level.theRelay) {
        final relay = level == Level.theRelay;
        final beat = relay ? 15 : 6;
        for (
          var i = 0;
          i < 260 && run.step < beat * HeatEngine.beat && run.outcome == null;
          i++
        ) {
          await pumpPlayback(tester, run, 30);
        }
        await tester.tap(find.bySemanticsLabel('Pause'));
        await tester.pumpAndSettle();
        expect(run.circuit!.pulse.last, relay ? (2, 2) : (7, 4));
        if (relay) {
          final spark = tester.getRect(find.byType(SparkNib));
          final gate = tester.getRect(find.bySemanticsLabel('Shutter (4, 4)'));
          expect(spark.width, closeTo(gate.width * .8, .01));
          expect(spark.center.dx, closeTo(gate.center.dx, .1));
          expect(spark.center.dy, closeTo(gate.center.dy + gate.height, .1));
        }
        await tester.tap(find.bySemanticsLabel('Resume'));
      }
      // Allow the full play window plus the initial ticker frame.
      const frameMs = 60;
      final frames = (playStepLimit * 1000 / (HeatEngine.hz * frameMs)).ceil();
      for (var i = 0; i <= frames && run.outcome == null; i++) {
        await pumpPlayback(tester, run, frameMs);
      }
      expect(run.outcome, Outcome.escaped);
      expect(settings.completed, contains(level));
      await tester.pumpAndSettle();
    });
  }
}
