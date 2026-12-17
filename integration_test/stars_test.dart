import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/completion_mark.dart';
import 'package:glyph/main.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/star_programs.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  var converted = false;
  Future<void> capture(WidgetTester tester, String name) async {
    if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));
      if (Platform.isAndroid && !converted) {
        await binding.convertFlutterSurfaceToImage();
        converted = true;
        await tester.pump();
      }
      final bytes = await binding.takeScreenshot(name);
      await File('${Directory.systemTemp.path}/glyph-stars-$name.png')
          .writeAsBytes(bytes, flush: true);
    }
  }

  Future<void> escape(WidgetTester tester, Attempt run) async {
    await tester.tap(find.byTooltip('Release Pip'));
    for (var i = 0; i < 250 && run.outcome == null; i++) {
      final step = run.step;
      await tester.pump(const Duration(milliseconds: 80));
      // A frame gap over a second pauses the room on a busy simulator.
      // Continue the same attempt without retrying a failed escape.
      if (run.outcome == null && run.step == step) {
        final resume = find.byTooltip(step == 0 ? 'Release Pip' : 'Resume');
        if (resume.evaluate().isNotEmpty) await tester.tap(resume);
      }
    }
    expect(
      run.outcome,
      Outcome.escaped,
      reason: '${run.level.title}, step ${run.step}',
    );
    await tester.pumpAndSettle();
  }

  testWidgets('show the previous best for each record beaten', (tester) async {
    final settings = GameSettings();
    for (final code in ['Md TFMx', '3 M', 'Bx']) {
      final run = Attempt(Level.elbow, starProgram(code));
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(code),
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Room(settings: settings, initial: run, onAttempt: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      for (final speed in ['1×', '2×']) {
        await tester.tap(find.text(speed));
        await tester.pumpAndSettle();
      }
      await escape(tester, run);
      switch (code) {
        case 'Md TFMx':
          expect(find.textContaining('New personal best'), findsNothing);
        case '3 M':
          expect(find.text('New personal best'), findsOneWidget);
          expect(find.textContaining('Glyphs '), findsNothing);
          expect(find.text('Heat 12 → 16'), findsOneWidget);
          await capture(tester, 'heat-record');
        case 'Bx':
          expect(find.text('New personal bests'), findsOneWidget);
          expect(find.text('Glyphs 2 → 1'), findsOneWidget);
          expect(find.text('Heat 16 → 30'), findsOneWidget);
          await capture(tester, 'both-records');
          await tester.tap(find.text('Retry'));
          await tester.pumpAndSettle();
          final retry = tester.widget<Chamber>(find.byType(Chamber)).attempt;
          await escape(tester, retry);
          expect(find.text('Level complete!'), findsOneWidget);
          expect(find.textContaining('New personal best'), findsNothing);
      }
    }
  });

  for (final entry in variations.entries) {
    final level = entry.key;
    testWidgets('${level.title} earns the variation on the first escape', (
      tester,
    ) async {
      final settings = GameSettings();
      final run = Attempt(level, starProgram(entry.value));
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Room(settings: settings, initial: run, onAttempt: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Star goals'), findsNothing);
      for (final speed in ['1×', '2×']) {
        await tester.tap(find.text(speed));
        await tester.pumpAndSettle();
      }
      await escape(tester, run);
      final record = settings.record(level)!;
      expect(record.mastery, isTrue);
      final title = run.starGoals(record).last.title;
      expect(find.text(title), findsOneWidget);
      await capture(tester, level.name);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Star goals, ${record.count} of 4 stars'),
        findsOneWidget,
      );
      if (level == Level.conservatory) {
        await capture(tester, 'sand-target');
      }
      await tester.tap(find.byTooltip('Star goals'));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      await capture(tester, '${level.name}-goals');
    });
  }

  testWidgets('earn the two Siphon bonuses on separate escapes', (
    tester,
  ) async {
    final settings = GameSettings();
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    for (final reach in [Spell.ahead, Spell.nearby]) {
      final run = Attempt(Level.siphon, [
        const Inscription.assembled((
          action: HeatAction.transfer,
          source: Property.hot,
          target: Property.liquid,
          reach: Spell.ahead,
        )),
        Inscription.assembled((
          action: HeatAction.give,
          source: null,
          target: Property.meltable,
          reach: reach,
        )),
      ]);
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(reach),
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Room(settings: settings, initial: run, onAttempt: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      await tap(find.text('1×'));
      await tap(find.text('2×'));
      await escape(tester, run);
      expect(find.textContaining('glyphs ·'), findsNothing);
      expect(find.text('Pip escaped'), findsOneWidget);
      expect(find.textContaining('of 2 melted'), findsNothing);
      expect(find.text('Keep 20 heat'), findsOneWidget);
      expect(find.text('Melt both panes'), findsOneWidget);
      expect(
        settings.record(Level.siphon)!.count,
        reach == Spell.ahead ? 2 : 3,
      );
      if (reach == Spell.nearby) {
        final filled = find.descendant(
          of: find.byType(StarList),
          matching: find.byIcon(Icons.star_rounded),
        );
        expect(filled, findsNWidgets(3));
        expect(
          tester.widgetList<Icon>(filled).map((icon) => icon.color).toSet(),
          hasLength(1),
        );
        expect(find.textContaining('Earned earlier'), findsNothing);
      }
      await capture(tester, reach.name);
      await tap(find.text('Retry'));
      if (reach == Spell.ahead) {
        await capture(tester, 'replay');
      }
      await tap(find.byTooltip('Star goals'));
      expect(find.text('Personal bests'), findsOneWidget);
      await tap(find.text('Close'));
    }
    await tester.pumpWidget(GlyphApp(settings: settings));
    await tester.pumpAndSettle();
    await capture(tester, 'home');
    expect(find.text('3 / 8'), findsOneWidget);
    expect(find.text('0 / 32'), findsNWidgets(2));
    expect(find.text('0 / 44'), findsOneWidget);
    expect(find.text('0 / 31'), findsNWidgets(4));
    expect(find.text('0 / 39'), findsOneWidget);
    await tap(find.text('Tutorials'));
    expect(find.text('3 / 8'), findsOneWidget);
    await capture(tester, 'tutorials');
    await tap(find.text('The Siphon'));
    await tap(find.byTooltip('Star goals'));
    expect(find.text('Melt both panes'), findsOneWidget);
    await capture(tester, 'goals');
    await tap(find.text('Close'));
    await tap(find.text(Level.siphon.title));
    await tester.pumpAndSettle();
    final rain = GameSettings(
      lastLevel: Level.rainRoom.name,
      completed: [Level.rainRoom],
    );
    await tester.pumpWidget(GlyphApp(key: UniqueKey(), settings: rain));
    await tester.pumpAndSettle();
    await tap(find.text('The Deepworks'));
    await tap(find.text(Level.rainRoom.title));
    await capture(tester, 'rain');
    await tester.pump(const Duration(seconds: 1));
  });
}
