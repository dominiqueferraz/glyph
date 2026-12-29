import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/glyph.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('a locked route keeps moving during the delay', (tester) async {
    final run = Attempt(Level.siphon, const [
      Inscription.assembled((
        action: HeatAction.give,
        source: null,
        target: Property.meltable,
        reach: Spell.nearby,
      )),
      Inscription.assembled((
        action: HeatAction.transfer,
        source: Property.meltable,
        target: Property.liquid,
        reach: Spell.ahead,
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
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('After 1s'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('After 5s'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(run.outcome, isNull);
    final moving = run.step;
    expect(moving, greaterThan(0));
    expect(find.text('Path blocked'), findsNothing);

    await tester.pumpAndSettle();
    expect(run.outcome, Outcome.stalled);
    expect(run.step, greaterThan(moving));
    expect(find.text('Nib can’t get through.'), findsOneWidget);
    if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
      await tester.pump(const Duration(milliseconds: 200));
      final bytes = await binding.takeScreenshot('release');
      await File('${Directory.systemTemp.path}/glyph-siphon-release.png')
          .writeAsBytes(bytes);
    }
  });

  testWidgets(
    'An unmatched Give reports a blocked path and preserves both glyphs',
    (tester) async {
      final run = Attempt(Level.siphon, const [
        Inscription.assembled((
          action: HeatAction.give,
          source: null,
          target: Property.flammable,
          reach: Spell.nearby,
        )),
        Inscription.assembled((
          action: HeatAction.take,
          source: null,
          target: Property.hot,
          reach: Spell.nearby,
        )),
      ]);
      Attempt? retry;
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Room(
            initial: run,
            settings: GameSettings(),
            onAttempt: (a) => retry = a,
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> capture(String name) async {
        if (!const bool.fromEnvironment('GLYPH_CAPTURE')) return;
        await tester.pump(const Duration(milliseconds: 200));
        final bytes = await binding.takeScreenshot(name);
        await File('${Directory.systemTemp.path}/glyph-siphon-$name.png')
            .writeAsBytes(bytes);
      }

      await tester.tap(find.bySemanticsLabel('Release Nib'));
      for (var i = 0; i < 1200 && run.outcome == null; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();
      expect(run.outcome, Outcome.stalled);
      expect(run.step, lessThan(10 * HeatEngine.hz));
      expect(find.text('Path blocked'), findsOneWidget);
      expect(find.text('Nib can’t get through.'), findsOneWidget);
      await capture('blocked');

      await tester.tap(find.text('Edit glyph'));
      await tester.pumpAndSettle();
      expect(retry!.marks, run.marks);
      expect(retry!.step, 0);
      // Repair opens the next blank slot. Reopen the original Give.
      await tester.tap(find.bySemanticsLabel('Cancel changes').last);
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
      await tester.pumpAndSettle();
      final editor = find.byType(Editor);
      await tester.tap(
        find.descendant(of: editor, matching: find.text('Nearby')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ahead'), findsOneWidget);
      await capture('reach');
    },
  );
}
