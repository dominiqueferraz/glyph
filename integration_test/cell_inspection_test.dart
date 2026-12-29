import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/inspection.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('ice and water show the same thermal scale', (tester) async {
    final run = Attempt(Level.firstRime);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: basalt),
        home: Room(initial: run, settings: GameSettings(), onAttempt: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    for (final (name, energy) in [
      ('Water (3, 4)', '0'),
      ('Ice (5, 4)', '−8'),
    ]) {
      await tester.longPress(find.bySemanticsLabel(name));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Thermal energy $energy'), findsOneWidget);
      if (energy == '−8') {
        expect(find.bySemanticsLabel('Melts at 0'), findsOneWidget);
        expect(find.bySemanticsLabel('Heat needed 8'), findsOneWidget);
        if (Platform.isIOS &&
            const bool.fromEnvironment('GLYPH_ENERGY_PROOF')) {
          await tester.pump(const Duration(milliseconds: 450));
          final bytes = await binding.takeScreenshot('energy');
          await File('${Directory.systemTemp.path}/glyph-energy.png')
              .writeAsBytes(bytes);
        }
      }
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
    }
    expect(run.step, 0);
  });

  testWidgets('Liquid transfer freezes the donor and warms the ice', (
    tester,
  ) async {
    final run = Attempt(Level.firstRime, const [
      Inscription.assembled((
        action: HeatAction.transfer,
        source: Property.liquid,
        target: Property.meltable,
        reach: Spell.right,
      )),
    ]);
    for (var i = 0; i < 2 * HeatEngine.beat - 1; i++) {
      run.advance();
    }
    expect(run.casts.single.amount, 4 * quanta);
    final cast = run.casts.single;
    final from = cast.donor! as Body;
    final to = cast.transfers.keys.single;
    expect(from.thermalEnergy, -4 * quanta);
    expect(to.thermalEnergy, -4 * quanta);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: basalt),
        home: Room(initial: run, settings: GameSettings(), onAttempt: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    for (final target in [from, to]) {
      await tester.longPress(find.bySemanticsLabel(nameOf(run, target)));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Thermal energy −4'), findsOneWidget);
      expect(find.bySemanticsLabel('Available heat 4'), findsOneWidget);
      expect(find.text('Hot'), findsNothing);
      if (target == from) {
        expect(find.bySemanticsLabel('Ice depth 50%'), findsOneWidget);
        if (Platform.isIOS &&
            const bool.fromEnvironment('GLYPH_TRANSFER_PROOF')) {
          await tester.pump(const Duration(milliseconds: 450));
          final bytes = await binding.takeScreenshot('transfer');
          await File('${Directory.systemTemp.path}/glyph-transfer.png')
              .writeAsBytes(bytes);
        }
      }
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('saturated sponge has the same mass in both tabs', (
    tester,
  ) async {
    final run = Attempt(Level.buoyancy);
    for (var i = 0; i < 12 * HeatEngine.beat; i++) {
      run.advance();
    }
    final sponge = run.bodies.singleWhere((b) => b.free);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: basalt),
        home: Room(initial: run, settings: GameSettings(), onAttempt: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    await tester.longPress(find.bySemanticsLabel(nameOf(run, sponge)));
    await tester.pumpAndSettle();
    expect(find.text('1.25'), findsOneWidget);
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Pore capacity'), const Offset(0, -325));
    await tester.pumpAndSettle();
    expect(find.text('1.25'), findsOneWidget);
    if (Platform.isIOS && const bool.fromEnvironment('GLYPH_TRANSFER_PROOF')) {
      final bytes = await binding.takeScreenshot('sponge');
      await File('${Directory.systemTemp.path}/glyph-sponge.png')
          .writeAsBytes(bytes);
    }
  });

  testWidgets('Spark explains Loose and Heavy in How to Play', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: basalt),
        home: Room(
          initial: Attempt(Level.openCircuit),
          settings: GameSettings(),
          onAttempt: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assemble'));
    await tester.pumpAndSettle();
    final hint = find.text(PhysicalAction.pull.explanationFor(NibForm.spark));
    expect(hint, findsNothing);
    await tester.tap(find.bySemanticsLabel('How to Play'));
    await tester.pumpAndSettle();
    expect(find.text('How to Play'), findsOneWidget);
    if (Platform.isIOS && const bool.fromEnvironment('GLYPH_GUIDE_PROOF')) {
      final bytes = await binding.takeScreenshot('guide');
      await File('${Directory.systemTemp.path}/glyph-guide.png')
          .writeAsBytes(bytes);
    }
    final physical = find.text('Physical actions');
    await tester.ensureVisible(physical);
    await tester.pumpAndSettle();
    await tester.tap(physical);
    await tester.pumpAndSettle();
    await tester.ensureVisible(hint);
    await tester.pumpAndSettle();
    expect(hint.hitTestable(), findsOneWidget);
    if (Platform.isIOS && const bool.fromEnvironment('GLYPH_TRANSFER_PROOF')) {
      final bytes = await binding.takeScreenshot('spark');
      await File('${Directory.systemTemp.path}/glyph-spark.png')
          .writeAsBytes(bytes);
    }
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Assemble'), findsOneWidget);
  });

  testWidgets('hold a cell during playback without enabling debug mode', (
    tester,
  ) async {
    final run = Attempt(Level.firstLight, const [
      Inscription.assembled((
        action: HeatAction.transfer,
        source: Property.hot,
        target: Property.flammable,
        reach: Spell.nearby,
      )),
    ]);
    while (run.step < 696 && run.outcome == null) {
      run.advance();
    }
    final settings = GameSettings();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: basalt),
        home: Room(initial: run, settings: settings, onAttempt: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Resume'));
    await tester.pump();
    final target = find.bySemanticsLabel('Middle timber');
    final point = tester.getCenter(target);
    final touched = run.step;
    final before = inspectItem(run, run.fuel[1]);
    final finger = await tester.startGesture(point);
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();
    final stopped = run.step;
    expect(stopped, greaterThan(touched));
    expect(find.text('Middle timber'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        "Thermal energy ${before.metrics['Thermal energy']}",
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Ignites at 12'), findsOneWidget);
    expect(find.bySemanticsLabel('Fuel left 100%'), findsOneWidget);
    expect(
      find.textContaining('${(touched * 1000 / HeatEngine.hz).round()} ms'),
      findsOneWidget,
    );
    await finger.up();
    if (const bool.fromEnvironment('GLYPH_CELL_SCREENSHOT')) {
      debugPrint('Cell properties ready');
      await tester.pump(const Duration(seconds: 5));
    }
    await tester.tap(find.widgetWithText(Tab, 'Details'));
    await tester.pumpAndSettle();
    expect(find.text('Connected squares'), findsOneWidget);
    await tester.tap(find.widgetWithText(Tab, 'Heat'));
    await tester.pumpAndSettle();
    expect(find.text('Glyphs this beat'), findsOneWidget);
    expect(find.text('Heat added'), findsOneWidget);
    expect(find.text('Heat removed'), findsOneWidget);
    expect(find.text('Contact with neighbours'), findsOneWidget);
    expect(run.step, stopped);
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(settings.debug, isFalse);
    expect(find.byType(Inspector), findsNothing);
    expect(run.step, stopped);
    await tester.tap(find.bySemanticsLabel('Resume'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.bySemanticsLabel('Pause'));
    await tester.pumpAndSettle();
    expect(run.step, greaterThan(stopped));
  });
}
