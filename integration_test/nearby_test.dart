import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Inspect all five cells during a split and heat exchange', (
    tester,
  ) async {
    final run = Attempt(Level.siphon, [
      const Inscription.assembled((
        action: HeatAction.give,
        source: null,
        target: Property.liquid,
        reach: Spell.nearby,
      )),
      const Inscription.assembled((
        action: HeatAction.give,
        source: null,
        target: Property.meltable,
        reach: Spell.ahead,
      )),
    ]);
    while (run.outcome == null &&
        run.waters.first.gap < .25 &&
        run.step < 1200) {
      run.advance();
    }
    expect(run.casts.single.transfers.keys, run.waters.take(2));
    expect(run.casts.single.donor, isNull);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: basalt),
        home: Room(
          initial: run,
          settings: GameSettings(debug: true),
          onAttempt: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> capture(String name) async {
      if (!const bool.fromEnvironment('GLYPH_CAPTURE')) return;
      await tester.pump(const Duration(milliseconds: 150));
      final bytes = await binding.takeScreenshot(name);
      await File('${Directory.systemTemp.path}/glyph-siphon-nearby-$name.png')
          .writeAsBytes(bytes);
    }

    for (final (name, detail) in [
      ('Left lava', 'Thermal energy 30'),
      ('Right lava', 'Thermal energy 30'),
      ('Right water', 'Thermal energy 2'),
      ('Left water', 'Thermal energy 4'),
      ('Middle water', 'Thermal energy 4'),
    ]) {
      await tester.tap(find.bySemanticsLabel(name));
      await tester.pumpAndSettle();
      expect(find.text(name), findsOneWidget);
      expect(find.bySemanticsLabel(detail), findsOneWidget);
      if (name.endsWith('water')) {
        expect(find.bySemanticsLabel('Water depth 70%'), findsOneWidget);
      }
    }
    await capture('inspection');
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.text('Glyph 1'), findsOneWidget);
    await capture('details');
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Right water'));
    await tester.pumpAndSettle();
    final before = run.waters.last.conducted;
    await tester.tap(find.text('Next tick'));
    await tester.pumpAndSettle();
    expect(run.waters.last.conducted, greaterThan(before));
    expect(run.sources.every((s) => s.supplied == 0), isTrue);
    expect(run.waters.last.received, run.waters.last.conducted);
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.text('Contact with neighbours'), findsOneWidget);
    await capture('conduction');
    final step = run.step;
    await tester.tap(find.text('Step').hitTestable());
    await tester.pumpAndSettle();
    expect(run.step, step + 1);
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Right water'));
    await tester.pumpAndSettle();
    await capture('objects');
    await tester.enterText(find.byType(TextField), 'gly');
    await tester.pumpAndSettle();
    expect(find.text('Left water'), findsNothing);
    await tester.tap(find.text('Glyph'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.text('Glyph 1'), findsOneWidget);
    await capture('glyphs');
    if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
      await tester.pump(const Duration(seconds: 2));
    }
  });
}
