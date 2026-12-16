import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/main.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('earn the two Siphon bonuses on separate escapes', (
    tester,
  ) async {
    final settings = GameSettings();
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> capture(String name) async {
      if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 400));
        final bytes = await binding.takeScreenshot(name);
        await File('${Directory.systemTemp.path}/glyph-stars-$name.png')
            .writeAsBytes(bytes, flush: true);
      }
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
      await tester.tap(find.byTooltip('Release Pip'));
      for (var i = 0; i < 250 && run.outcome == null; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
      expect(run.outcome, Outcome.escaped);
      await tester.pumpAndSettle();
      expect(find.text('Keep 20 heat'), findsOneWidget);
      expect(find.text('Melt both panes'), findsOneWidget);
      expect(
        settings.record(Level.siphon)!.count,
        reach == Spell.ahead ? 2 : 3,
      );
      if (reach == Spell.nearby) {
        expect(find.textContaining('Earned earlier'), findsOneWidget);
      }
      await capture(reach.name);
      await tap(find.text('Retry'));
      if (reach == Spell.ahead) {
        await capture('replay');
      }
      await tap(find.byTooltip('Star goals'));
      expect(find.text('Personal bests'), findsOneWidget);
      await tap(find.text('Close'));
    }
    await tester.pumpWidget(GlyphApp(settings: settings));
    await tester.pumpAndSettle();
    await capture('home');
    expect(find.text('3 / 8'), findsOneWidget);
    expect(find.text('0 / 30'), findsNWidgets(2));
    expect(find.text('0 / 38'), findsOneWidget);
    await tap(find.text('Tutorials'));
    expect(find.text('3 / 8'), findsOneWidget);
    await capture('tutorials');
    await tap(find.text('The Siphon'));
    await tap(find.byTooltip('Star goals'));
    expect(find.text('Melt both panes'), findsOneWidget);
    await capture('goals');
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
    await capture('rain');
    await tester.pump(const Duration(seconds: 1));
  });
}
