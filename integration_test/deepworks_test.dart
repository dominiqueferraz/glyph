import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/glyph.dart';
import 'package:glyph/main.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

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

  testWidgets('deliver water and complete The Spillway', (tester) async {
    const level = Level.spillway;
    final settings = GameSettings(lastLevel: level.name);
    await tester.pumpWidget(GlyphApp(settings: settings));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('The Deepworks'));
    await tester.tap(find.text('The Deepworks'));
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
      await tap(
        find.descendant(of: find.byType(Editor), matching: find.text(op)),
      );
      if (i == 0) {
        await capture(tester, 'assemble');
        await tap(find.bySemanticsLabel('Down left'));
      }
      await tap(find.byTooltip('Confirm spell'));
    }
    final run = tester.widget<Chamber>(find.byType(Chamber)).attempt;
    expect(run.program, hasLength(3));
    await tester.tap(find.byTooltip('Release Pip'));
    for (var n = 0; n < 80 && run.cargo == null; n++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(run.cargo, isNotNull);
    await tap(find.byTooltip('Pause'));
    await capture(tester, 'spillway');
    await tester.tap(find.byTooltip('Resume'));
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
      if (op == 'Give') await tap(find.text('Flammable'));
      if (direction.isNotEmpty) await tap(find.bySemanticsLabel(direction));
      await tap(find.byTooltip('Confirm spell'));
    }
    expect(run.program, hasLength(6));
    await tester.tap(find.byTooltip('Release Pip'));
    for (var n = 0; n < 100 && run.cargo == null; n++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(run.cargo, isNotNull);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    expect(run.beatsLeft, greaterThan(0));
    await capture(tester, 'delivery');
    await tester.tap(find.byTooltip('Resume'));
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
