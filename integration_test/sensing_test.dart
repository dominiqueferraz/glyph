import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> open(WidgetTester tester, Attempt run) async {
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: Room(initial: run, settings: GameSettings(), onAttempt: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> capture(String name) async {
    if (!const bool.fromEnvironment('GLYPH_CAPTURE')) return;
    final bytes = await binding.takeScreenshot(name);
    await File('${Directory.systemTemp.path}/glyph-$name.png')
        .writeAsBytes(bytes);
  }

  testWidgets('Each action has a one-word label', (tester) async {
    await open(tester, Attempt(Level.frozenSill));
    await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assemble'));
    await tester.pumpAndSettle();
    for (final action in ['Give', 'Take', 'Transfer']) {
      expect(find.text(action), findsOneWidget);
    }
    await capture('actions');
  });

  testWidgets(
    'Down-right transfers along the first three cells from Nib in The Siphon',
    (tester) async {
      final run = Attempt(Level.siphon, const [
        Inscription.assembled((
          action: HeatAction.transfer,
          source: Property.hot,
          target: Property.liquid,
          reach: Spell.downRight,
        )),
        Inscription.assembled((
          action: HeatAction.give,
          source: null,
          target: Property.meltable,
          reach: Spell.ahead,
        )),
      ]);
      await open(tester, run);
      await tester.tap(find.byTooltip('Release Nib'));
      for (var i = 0; i < 90 && run.step < 30 && run.outcome == null; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect((run.x.floor(), run.y.floor()), (0, 4));
      expect(run.casts.single.donor, run.sources.last);
      expect(run.casts.single.transfers.keys.single, run.waters.first);
      await capture('sensing');
      await tester.tap(find.text('1×'));
      await tester.pump();
      await tester.tap(find.text('2×'));
      for (var i = 0; i < 300 && run.outcome == null; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(run.outcome, Outcome.escaped);
      expect(run.heat, closeTo(23.17, .01));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('An impending stall stops playback and keeps the glyph', (
    tester,
  ) async {
    final run = Attempt(Level.heatThief, const [
      Inscription.assembled((
        action: HeatAction.transfer,
        source: Property.hot,
        target: Property.meltable,
        reach: Spell.upLeft,
      )),
    ]);
    await open(tester, run);
    final watch = Stopwatch()..start();
    await tester.tap(find.byTooltip('Release Nib'));
    for (var i = 0; i < 150 && run.outcome == null; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    debugPrint(
      'Stall forecast in ${watch.elapsedMilliseconds} ms at step ${run.step}',
    );
    expect(run.outcome, Outcome.stalled);
    expect(watch.elapsed, greaterThanOrEqualTo(const Duration(seconds: 1)));
    expect(run.step, lessThan(3 * HeatEngine.hz));
    await tester.pumpAndSettle();
    expect(find.text('Path blocked'), findsOneWidget);
    expect(find.text('Nib can’t get through.'), findsOneWidget);
    await capture('forecast');
    await tester.tap(find.text('Edit glyph'));
    await tester.pumpAndSettle();
    expect(find.text('Path blocked'), findsNothing);
  });

  testWidgets('The Heat Thief plays every pulse before reporting the stall', (
    tester,
  ) async {
    final run = Attempt(Level.heatThief, const [
      Inscription.assembled((
        action: HeatAction.give,
        source: null,
        target: Property.meltable,
        reach: Spell.ahead,
      )),
    ]);
    await open(tester, run);
    await tester.tap(find.byTooltip('Release Nib'));
    await tester.pumpAndSettle();
    expect(run.outcome, Outcome.stalled);
    expect(run.panes.single.solid, isFalse);
    expect(run.spentHeat, 32);
    expect(run.step, greaterThanOrEqualTo(9 * HeatEngine.beat));
    expect(run.step, lessThan(3 * HeatEngine.hz));
    expect(find.text('Path blocked'), findsOneWidget);
  });

  for (final loop in [true, false]) {
    testWidgets('Forecast explains ${loop ? 'a loop' : 'heat exhaustion'}', (
      tester,
    ) async {
      final run = Attempt(Level.firstLight, [
        const Inscription.assembled((
          action: HeatAction.give,
          source: null,
          target: Property.flammable,
          reach: Spell.ahead,
        )),
        if (loop)
          const Inscription.assembled((
            action: HeatAction.take,
            source: null,
            target: Property.flammable,
            reach: Spell.ahead,
          )),
      ]);
      await open(tester, run);
      await tester.tap(find.byTooltip('Release Nib'));
      for (
        var i = 0;
        i < 500 && run.casts.isEmpty && run.outcome == null;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(run.outcome, isNull);
      expect(run.casts.first.rule.action, HeatAction.give);
      expect(find.text('Level failed'), findsNothing);
      if (!loop) {
        expect(run.heat, lessThan(10));
        // Let the native surface present the transfer before taking the shot.
        await tester.pump(const Duration(milliseconds: 55));
        await capture('first-pulse');
      }
      await tester.pumpAndSettle();
      expect(run.outcome, loop ? Outcome.loop : Outcome.extinguished);
      expect(run.heat, loop ? 10 : 0);
      expect(find.text('Level failed'), findsOneWidget);
      expect(
        find.text(
          loop ? 'Nib would get stuck in a loop.' : 'Nib ran out of heat.',
        ),
        findsOneWidget,
      );
      await capture(loop ? 'loop' : 'exhaustion');
    });
  }

  testWidgets('A paused attempt ignores its forecast until resumed', (
    tester,
  ) async {
    final run = Attempt(Level.firstLight, const [
      Inscription.assembled((
        action: HeatAction.give,
        source: null,
        target: Property.flammable,
        reach: Spell.ahead,
      )),
    ]);
    await open(tester, run);
    final toggle = tester
        .widget<IconButton>(
          find.ancestor(
            of: find.byTooltip('Release Nib'),
            matching: find.byType(IconButton),
          ),
        )
        .onPressed!;
    // Pause synchronously before the worker can answer.
    toggle();
    toggle();
    expect((await run.forecast)?.outcome, Outcome.extinguished);
    await tester.pumpAndSettle();
    expect(run.outcome, isNull);
    expect(find.text('Level failed'), findsNothing);
    toggle();
    await tester.pumpAndSettle();
    expect(find.text('Level failed'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Release Nib'), findsOneWidget);
    expect(find.text('Level failed'), findsNothing);
  });
}
