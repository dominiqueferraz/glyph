import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/cavern.dart' show paper;
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/glyph.dart';
import 'package:glyph/main.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/deepworks_test.dart' show marks;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  Future<void> capture(WidgetTester tester, String name) async {
    if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
      final bytes = await binding.takeScreenshot(name);
      await File('${Directory.systemTemp.path}/glyph-$name.png')
          .writeAsBytes(bytes, flush: true);
      await tester.pump(const Duration(seconds: 2));
    }
  }

  testWidgets('Push and Pick up share a beat in The Conservatory', (
    tester,
  ) async {
    final run = Attempt(Level.conservatory, marks('Cu PAl 2 D Md'));
    final settings = GameSettings();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: Room(settings: settings, initial: run, onAttempt: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    for (var n = 0; n < 3; n++) {
      await tester.tap(find.bySemanticsLabel(RegExp('Playback speed')));
      await tester.pumpAndSettle();
    }
    expect(find.text('¼×'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    for (var n = 0; n < 120 && run.step < HeatEngine.beat + 4; n++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    final cues = find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.painter is InteractionLines,
    );
    final lines = tester.widget<CustomPaint>(cues).painter! as InteractionLines;
    expect(
      lines.targets.values.expand((v) => v),
      unorderedEquals([PhysicalAction.pickUp, PhysicalAction.push]),
    );
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Glyph lines'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Resume'));
    for (var n = 0; n < 120 && run.step < 3 * HeatEngine.beat + 2; n++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(
      run.interactions.keys.map((r) => r.action),
      contains(PhysicalAction.drop),
    );
    expect(cues, findsNothing);
    final drop = find.descendant(
      of: find.bySemanticsLabel(RegExp('Edit glyph 4')),
      matching: find.byType(GlyphPulse),
    );
    expect(tester.widget<GlyphPulse>(drop).strength, greaterThan(0));
    expect(
      tester
          .widget<Mark>(find.descendant(of: drop, matching: find.byType(Mark)))
          .ink,
      paper,
    );
    await tester.tap(find.bySemanticsLabel('Pause'));
    await tester.pumpAndSettle();
  });

  testWidgets('deliver water and complete The Spillway', (tester) async {
    const level = Level.spillway;
    final settings = GameSettings(lastLevel: level.name);
    await tester.pumpWidget(GlyphApp(settings: settings));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(LevelBook.group(level)));
    await tester.tap(find.text(LevelBook.group(level)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tester.ensureVisible(find.text(level.title));
    await tester.pumpAndSettle();
    await tap(find.text(level.title));
    for (final (i, op) in ['Pick up', 'Wait 2', 'Drop'].indexed) {
      await tap(find.bySemanticsLabel(RegExp('Edit glyph ${i + 1}')));
      if (i == 0) await capture(tester, 'lesson');
      if (i == 2) await capture(tester, 'drop');
      await tap(find.text('Assemble'));
      final choice = find.descendant(
        of: find.byType(Editor),
        matching: find.text(op),
      );
      await tester.ensureVisible(choice);
      await tester.pumpAndSettle();
      await tap(choice);
      if (i == 0) {
        await tap(find.text('Loose'));
        await capture(tester, 'assemble');
        final direction = find.bySemanticsLabel('Down left');
        await tester.ensureVisible(direction);
        await tester.pumpAndSettle();
        await tap(direction);
      }
      await tap(find.bySemanticsLabel('Confirm spell'));
    }
    final run = tester.widget<Chamber>(find.byType(Chamber)).attempt;
    expect(run.program, hasLength(3));
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    for (var n = 0; n < 80 && run.cargo == null; n++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(run.cargo, isNotNull);
    await tap(find.bySemanticsLabel('Pause'));
    await capture(tester, 'spillway');
    await tester.tap(find.bySemanticsLabel('Resume'));
    for (var n = 0; n < 220 && run.outcome == null; n++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(run.outcome, Outcome.escaped);
    expect(run.marks, hasLength(4));
    expect(settings.completed, {level});
    await tester.pumpAndSettle();
    await tap(find.text('Levels'));
    await capture(tester, 'sequence');
  });

  testWidgets('assemble a six-slot delivery and follow the countdown', (
    tester,
  ) async {
    final settings = GameSettings(lastLevel: Level.counterweight.name);
    var run = Attempt(Level.counterweight);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: Room(settings: settings, initial: run, onAttempt: (a) => run = a),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder.first);
      await tester.pumpAndSettle();
      await tester.tap(finder.first);
      await tester.pumpAndSettle();
    }

    for (final (i, (op, direction)) in const [
      ('Pick up', 'Right'),
      ('Push', 'Left'),
      ('Wait 2', ''),
      ('Pull', 'Left'),
      ('Drop', ''),
      ('Give', 'Down right'),
    ].indexed) {
      await tap(find.bySemanticsLabel(RegExp('Edit glyph ${i + 1}\\.')));
      await tap(find.text('Assemble'));
      await tap(find.text(op));
      if (op == 'Pick up') await tap(find.text('Loose'));
      if (op == 'Push' || op == 'Pull') await tap(find.text('Loose or Heavy'));
      if (op == 'Give') await tap(find.text('Flammable'));
      if (direction.isNotEmpty) await tap(find.bySemanticsLabel(direction));
      await tap(find.bySemanticsLabel('Confirm spell'));
    }
    expect(run.program, hasLength(6));
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    for (var n = 0; n < 100 && run.cargo == null; n++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(run.cargo, isNotNull);
    await tester.tap(find.bySemanticsLabel('Pause'));
    await tester.pumpAndSettle();
    expect(run.beatsLeft, greaterThan(0));
    await capture(tester, 'delivery');
    await tester.tap(find.bySemanticsLabel('Resume'));
    for (var n = 0; n < 400 && run.outcome == null; n++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(run.outcome, Outcome.escaped);
    await tester.pumpWidget(const SizedBox.shrink());
    final vault = Attempt(Level.cathedral, [
      const Inscription.assembled((
        action: PhysicalAction.pickUp,
        reach: Spell.downLeft,
        target: null,
        source: null,
      )),
      const Inscription.assembled((
        action: PhysicalAction.wait2,
        reach: null,
        target: null,
        source: null,
      )),
      const Inscription.assembled((
        action: PhysicalAction.drop,
        reach: null,
        target: null,
        source: null,
      )),
    ]);
    for (int i = 0; i < 47; i++) {
      vault.advance();
    }
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: Room(initial: vault, settings: GameSettings(), onAttempt: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    await capture(tester, 'cathedral');
  });
}
