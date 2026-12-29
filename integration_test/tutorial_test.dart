import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/glyph.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/completion_mark.dart';
import 'package:glyph/drawing_pad.dart';
import 'package:glyph/main.dart';
import 'package:glyph/recognizer.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial_bubble.dart';
import 'package:glyph/tutorial.dart';
import 'package:integration_test/integration_test.dart';

import '../test/freehand.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('build two glyphs from scratch and watch them fire', (
    tester,
  ) async {
    await tester.pumpWidget(const GlyphApp());
    await tester.pumpAndSettle();

    Future<void> capture(String name) async {
      if (!const bool.fromEnvironment('GLYPH_CAPTURE')) return;
      await tester.pump(const Duration(milliseconds: 350));
      final bytes = await binding.takeScreenshot(name);
      await File('${Directory.systemTemp.path}/glyph-$name.png')
          .writeAsBytes(bytes);
    }

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Mark example() => tester.widget<Mark>(
      find.descendant(
        of: find.byType(TutorialBubble),
        matching: find.byType(Mark),
      ),
    );
    final pad = find.byType(DrawingPad);
    Future<void> draw(List<Offset> points) async {
      final centre = tester.getCenter(pad);
      final gesture = await tester.startGesture(centre + points.first);
      for (final point in points.skip(1)) {
        await gesture.moveTo(centre + point);
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
    }

    await tap(find.text(LevelBook.group(Level.kindling)));
    await capture('levels');
    for (final level in [Level.kindling, Level.thinGlass, Level.firstLight]) {
      await tap(find.text(level.title));
      if (level == Level.kindling) await tap(find.text('Continue'));
      if (level != Level.firstLight) {
        expect(find.text(level.introduction.title), findsOneWidget);
      }
      await capture(level.name);
      await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
      final lines = tester.widget<DrawingPad>(pad).lines;
      expect(lines, isEmpty);
      if (level == Level.firstLight) {
        expect(find.text('Draw a horizontal wave'), findsOneWidget);
        break;
      }
      if (level == Level.thinGlass) {
        await tap(find.text('Assemble'));
        await capture('assemble');
        await tap(find.text('Action'));
        await capture('choose');
        await tap(find.text('Give'));
        await tap(find.text('Target'));
        await capture('target');
        await tap(find.text('Draw'));
      }
      expect(find.text('Draw a vertical wave'), findsOneWidget);
      expect(example().parts!.action, HeatAction.give);
      await capture('${level.name}-editor');
      await draw([
        for (final point in liquidAhead[GlyphStroke.give]!)
          point * .8 + Offset(0, level == Level.kindling ? -14 : 20),
      ]);
      if (level == Level.thinGlass) {
        expect(find.text('Draw a diamond'), findsOneWidget);
        expect(example().slot, Property.meltable);
        await capture('diamond');
        await draw(const [
          Offset(0, -43),
          Offset(66, 22),
          Offset(0, 87),
          Offset(-66, 22),
          Offset(0, -43),
        ]);
      } else {
        expect(find.text('Draw three joined peaks'), findsOneWidget);
        expect(example().slot, Property.flammable);
        await capture('peaks');
        await draw(const [
          Offset(-72, 60),
          Offset(-48, 26),
          Offset(-24, 60),
          Offset(0, 26),
          Offset(24, 60),
          Offset(48, 26),
          Offset(72, 60),
        ]);
      }
      expect(find.text('Draw an arch'), findsOneWidget);
      expect(example().layer, 2);
      expect(example().spell, Spell.ahead);
      await capture('${level.name}-arch');
      await draw(liquidAhead[GlyphStroke.ahead]!);
      expect(find.text('Save'), findsNothing);
      await capture('${level.name}-complete');
      await tap(find.bySemanticsLabel('Confirm spell'));
      final run = tester.widget<Chamber>(find.byType(Chamber)).attempt;
      expect(run.spell, Spell.ahead);
      expect(find.byType(TutorialBubble), findsOneWidget);
      await capture('${level.name}-ready');
      await tester.tap(find.bySemanticsLabel('Release Nib'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(TutorialBubble), findsOneWidget);
      await capture('${level.name}-climb');
      for (int i = 0; i < 300 && run.casts.isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 40));
      }
      expect(run.casts, isNotEmpty);
      expect(find.textContaining('Nib gives heat'), findsOneWidget);
      if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
        await tester.pump(const Duration(milliseconds: 80));
        final name = '${level.name}-pulse';
        final bytes = await binding.takeScreenshot(name);
        await File('${Directory.systemTemp.path}/glyph-$name.png')
            .writeAsBytes(bytes);
      }
      while (run.casts.isNotEmpty && run.outcome == null) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await capture('${level.name}-reaction');
      for (var i = 0; i < 250 && run.outcome == null; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      expect(run.outcome, Outcome.escaped);
      await capture('won-${level.name}');
      await tap(find.text('Levels'));
      expect(
        find.bySemanticsLabel(
          'Level ${level.number}, ${level.title}, ${LevelBook.location(level)}, complete',
        ),
        findsOneWidget,
      );
      if (level == Level.thinGlass) {
        await capture('completed-group');
        expect(find.text('2 / 26'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) => w is CompletionMark && w.record != null,
          ),
          findsNWidgets(2),
        );
        await tap(find.text(level.title));
        expect(find.byType(CompletionMark), findsOneWidget);
        await capture('completed-room');
        expect(find.bySemanticsLabel('Retry'), findsNothing);
        await tester.longPress(find.bySemanticsLabel('Release Nib'));
        await tester.pumpAndSettle();
        expect(find.byType(CompletionMark), findsOneWidget);
        await tap(find.text(level.title));
      }
    }
  });
}
