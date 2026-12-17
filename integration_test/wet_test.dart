import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Follow a wet film into neighbouring air', (tester) async {
    final run = Attempt(Level.siphon, [
      for (final target in [Property.liquid, Property.meltable])
        Inscription.assembled((
          action: target == Property.liquid
              ? HeatAction.transfer
              : HeatAction.give,
          source: target == Property.liquid ? Property.hot : null,
          target: target,
          reach: target == Property.liquid ? Spell.nearby : Spell.ahead,
        )),
    ]);
    final pane = run.panes.last;
    while (!run.hasProperty(pane, Property.wet) && run.outcome == null) {
      run.advance();
    }
    expect(run.hasProperty(pane, Property.wet), isTrue);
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
      final bytes = await binding.takeScreenshot(name);
      await File('${Directory.systemTemp.path}/glyph-wet-$name.png')
          .writeAsBytes(bytes);
    }

    Future<void> tapCell(int x, int y) async {
      final board = tester.getRect(find.byType(Chamber));
      final view = tester
          .widget<Chamber>(find.byType(Chamber))
          .view(board.size, EdgeInsets.zero);
      await tester.tapAt(board.topLeft + view.position(x + .5, y + .5));
      await tester.pumpAndSettle();
    }

    Future<void> tick() async {
      await tester.tap(find.text('Next tick'));
      await tester.pumpAndSettle();
    }

    await tapCell(pane.column, pane.row);
    expect(find.textContaining('Meltable · Wet'), findsOneWidget);
    for (int i = 0; i < 4; i++) {
      await tick();
    }
    await capture('film');
    while (run.hasProperty(pane, Property.wet) && run.outcome == null) {
      await tick();
    }
    expect(run.evaporationHeat, greaterThan(0));
    final air = (column: pane.column, row: pane.row + 1);
    while (pane.solid &&
        run.outcome == null &&
        !run.hasProperty(air, Property.wet)) {
      await tick();
    }
    expect(pane.solid, isTrue);
    // Nib crosses the centre of this square as the film evaporates.
    // Select the air by name so the tap cannot land on Nib.
    expect(run.hasProperty(air, Property.wet), isTrue);
    final name = 'Air (${air.column}, ${air.row})';
    await tester.tap(find.text('Right glass'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), name);
    await tester.pumpAndSettle();
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
    expect(find.text('Wet'), findsOneWidget);
    expect(find.text('Vapour'), findsOneWidget);
    await capture('air');
    while (run.hasProperty(air, Property.wet) && run.outcome == null) {
      await tick();
    }
    expect(find.text('Dry'), findsOneWidget);
    expect(find.text('Vapour'), findsOneWidget);
    await capture('vent');
  });

  testWidgets('Moss keeps its fuel and pore readings while it absorbs water', (
    tester,
  ) async {
    final run = Attempt(Level.thirstyBanks);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: amber,
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: basalt,
        ),
        home: Room(
          initial: run,
          settings: GameSettings(debug: true),
          onAttempt: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    final board = tester.getRect(find.byType(Chamber));
    final view = tester
        .widget<Chamber>(find.byType(Chamber))
        .view(board.size, EdgeInsets.zero);
    await tester.tapAt(board.topLeft + view.position(.5, 6.5));
    await tester.pumpAndSettle();
    expect(find.textContaining('Flammable · Porous'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    await tester.tap(find.text('Next tick'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Flammable · Porous · Wet'), findsOneWidget);
    expect(find.text('6%'), findsOneWidget);
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.text('1/16 cell'), findsOneWidget);
    await tester.tap(find.text('Next tick').last);
    await tester.pumpAndSettle();
    expect(find.text('13%'), findsWidgets);
    if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
      await tester.pump(const Duration(milliseconds: 500));
      final bytes = await binding.takeScreenshot('pores');
      await File('${Directory.systemTemp.path}/glyph-wet-pores.png')
          .writeAsBytes(bytes);
    }
  });
}
