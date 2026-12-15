import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/main.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial_bubble.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('choose the third chimney with a single nearby transfer', (
    tester,
  ) async {
    await tester.pumpWidget(const GlyphApp());
    await tester.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Future<void> capture(String name) async {
      if (!const bool.fromEnvironment('GLYPH_CAPTURE')) return;
      if (name != 'transfer' && name != 'thaw') {
        await tester.pump(const Duration(milliseconds: 450));
      }
      final bytes = await binding.takeScreenshot(name);
      await File('${Directory.systemTemp.path}/glyph-thaw-$name.png')
          .writeAsBytes(bytes);
    }

    for (int i = 0; i < 3; i++) {
      await tap(find.byTooltip('Next levels'));
      await capture('page-$i');
    }
    await tap(find.text('Three Chimneys'));
    await capture('start');
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    for (final label in [
      'Assemble',
      'Action',
      'Transfer heat',
      'Source',
      'Hot',
      'Target',
      'Meltable',
      'Reach',
      'Nearby',
    ]) {
      await tap(find.text(label));
    }
    await tap(find.byTooltip('Confirm spell'));
    final run = tester.widget<Chamber>(find.byType(Chamber)).attempt;
    await capture('ready');
    await tester.tap(find.byTooltip('Release Pip'));
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 55));
    }
    await capture('transfer');
    for (int i = 0; i < 18; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await capture('thaw');
    for (int frame = 0; frame < 400 && run.outcome == null; frame++) {
      await tester.pump(const Duration(milliseconds: 75));
    }
    expect(run.outcome, Outcome.escaped);
    expect(run.x.floor(), 4);
    expect(run.panes.single.full, isFalse);
    expect(run.fuel.single.solid, isTrue);
    expect(run.waters, hasLength(3));
  });

  for (final (name, target, reach, column) in [
    ('blocked', null, Spell.empty, null),
    ('left', Property.flammable, Spell.nearby, 0),
    ('middle', Property.meltable, Spell.ahead, 2),
  ]) {
    testWidgets('Three Chimneys · $name', (tester) async {
      final run = Attempt(Level.threeChimneys, [
        if (target == null)
          const Inscription.empty()
        else
          Inscription.assembled((
            action: HeatAction.give,
            source: null,
            target: target,
            reach: reach,
          )),
      ]);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Room(initial: run, settings: GameSettings(), onAttempt: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Release Pip'));
      if (column == null) {
        await tester.pumpAndSettle();
        expect(find.text('Path blocked'), findsOneWidget);
        expect(run.outcome, Outcome.stalled);
        expect(run.step, 0);
      } else {
        for (int i = 0; i < 250 && run.y > 3.5 && run.outcome == null; i++) {
          await tester.pump(const Duration(milliseconds: 75));
        }
        expect(run.x.floor(), column);
      }
      if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
        final bytes = await binding.takeScreenshot(name);
        await File('${Directory.systemTemp.path}/glyph-thaw-$name.png')
            .writeAsBytes(bytes);
      }
      if (column == null) return;
      for (int i = 0; i < 180 && run.outcome == null; i++) {
        await tester.pump(const Duration(milliseconds: 75));
      }
      expect(run.outcome, Outcome.escaped);
      expect(run.x.floor(), column);
      expect(run.panes.single.solid, column != 2);
      expect(run.fuel.single.solid, column != 0);
    });
  }

  testWidgets('Check each starting chamber with its material sprites', (
    tester,
  ) async {
    for (final level in Level.values) {
      final run = Attempt(level);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Room(
            key: ValueKey(level),
            initial: run,
            settings: GameSettings(),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<Chamber>(find.byType(Chamber)).attempt, same(run));
      expect(run.bodies.where((b) => b.solid).every(run.attached), isTrue);
      final board = tester.getRect(find.byType(Chamber));
      final view = ChamberView(board.size, level.grid.first.length);
      final floor = view.position(0, level.grid.length.toDouble());
      final prompt = tester.getRect(find.byType(TutorialBubble));
      expect(
        prompt.bottom <= board.top + view.position(0, 0).dy ||
            prompt.top >= board.top + floor.dy,
        isTrue,
        reason: level.title,
      );
      if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
        await tester.pump(const Duration(milliseconds: 250));
        final name = 'room-${level.index + 1}';
        final bytes = await binding.takeScreenshot(name);
        await File('${Directory.systemTemp.path}/glyph-thaw-$name.png')
            .writeAsBytes(bytes);
      }
    }
  });
}
