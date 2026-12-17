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
  testWidgets('a donor behind its own barrier fails before the first step', (
    tester,
  ) async {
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
    await tester.tap(find.byTooltip('Release Nib'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(run.outcome, isNull);
    expect(find.text('Path blocked'), findsNothing);
    await tester.pumpAndSettle();
    expect(run.outcome, Outcome.stalled);
    expect(run.step, 0);
    expect(find.textContaining('No matching source'), findsOneWidget);
    if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
      await tester.pump(const Duration(milliseconds: 200));
      final bytes = await binding.takeScreenshot('release');
      await File('${Directory.systemTemp.path}/glyph-siphon-release.png')
          .writeAsBytes(bytes);
    }
  });

  testWidgets(
    'A futile exchange names the blocked gate and preserves both glyphs',
    (tester) async {
      final run = Attempt(Level.siphon, const [
        Inscription.assembled((
          action: HeatAction.give,
          source: null,
          target: Property.liquid,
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

      await tester.tap(find.byTooltip('Release Nib'));
      for (var i = 0; i < 1200 && run.outcome == null; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();
      expect(run.outcome, Outcome.stalled);
      expect(run.step, lessThan(10 * HeatEngine.hz));
      expect(find.text('Path blocked'), findsOneWidget);
      expect(
        find.textContaining('No glyph can heat the glass'),
        findsOneWidget,
      );
      await capture('blocked');

      await tester.tap(find.text('Edit glyph'));
      await tester.pumpAndSettle();
      expect(retry!.marks, run.marks);
      expect(retry!.step, 0);
      final editor = find.byType(Editor);
      await tester.tap(
        find.descendant(of: editor, matching: find.text('Nearby')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Next barrier · adjacent'), findsOneWidget);
      await capture('reach');
    },
  );
}
