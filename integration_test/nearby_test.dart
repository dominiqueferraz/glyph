import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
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
        theme: ThemeData.dark(),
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
      ('Left lava', '30 heat left'),
      ('Right lava', '30 heat left'),
      ('Right water', 'Heat in 2/20'),
      ('Left water', 'Heat in 12/20'),
      ('Middle water', 'Heat in 10/20'),
    ]) {
      await tester.tap(find.bySemanticsLabel(name));
      await tester.pumpAndSettle();
      expect(find.text(name), findsOneWidget);
      expect(find.textContaining(detail), findsOneWidget);
      if (name.endsWith('water')) {
        expect(find.textContaining('Pool 70% full'), findsOneWidget);
      }
    }
    await capture('inspection');
    await tester.tap(find.bySemanticsLabel('Right water'));
    await tester.pumpAndSettle();
    final before = run.waters.last.conducted;
    await tester.tap(find.text('Next tick'));
    await tester.pumpAndSettle();
    expect(run.waters.last.conducted, greaterThan(before));
    expect(run.sources.every((s) => s.supplied == 0), isTrue);
    expect(run.waters.last.received, run.waters.last.conducted);
    expect(find.textContaining('from neighbours'), findsOneWidget);
    await capture('conduction');
  });
}
