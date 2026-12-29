import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/glyph.dart';
import 'package:glyph/drawing_pad.dart';
import 'package:glyph/recognizer.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/main.dart' as glyph;
import 'package:integration_test/integration_test.dart';

import '../test/freehand.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('First Light stall, shared loss, Nearby escape and ash recoil', (
    tester,
  ) async {
    await glyph.main();
    // The static cover has no scheduled animation while its assets decode.
    // Wait for Home itself before reading settings or tapping a level.
    for (
      var i = 0;
      i < 100 && find.byType(glyph.GlyphApp).evaluate().isEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    expect(find.byType(glyph.LaunchScreen), findsNothing);
    expect(find.bySemanticsLabel(glyph.gameTitle), findsOneWidget);
    Future<void> capture(String name) async {
      if (!const bool.fromEnvironment('GLYPH_CAPTURE')) return;
      // Let the native surface present a settled widget frame. Capture
      // moving transfers immediately so they stay on this beat.
      if (!const {
        'heat',
        'shower',
        'drag',
        'casting',
        'flight',
      }.contains(name)) {
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
      }
      final bytes = await binding.takeScreenshot(name);
      await File('${Directory.systemTemp.path}/glyph-$name.png')
          .writeAsBytes(bytes);
    }

    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Attempt room() => tester.widget<Chamber>(find.byType(Chamber)).attempt;
    Future<void> until(int step) async {
      for (
        int i = 0;
        i < 500 && room().step < step && room().outcome == null;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 35));
      }
      expect(room().step >= step || room().outcome != null, isTrue);
    }

    // A simulator can have preferences from a previous playthrough.
    final settings = tester
        .widget<glyph.GlyphApp>(find.byType(glyph.GlyphApp))
        .settings!;
    final debug = settings.debug, lines = settings.lines;
    if (debug || !lines) {
      await tap(find.bySemanticsLabel('Settings'));
      if (debug) await tap(find.text('Debug mode'));
      if (!lines) await tap(find.text('Glyph lines'));
      await tap(find.bySemanticsLabel('Back'));
    }
    await capture('home');
    await tap(find.text(LevelBook.group(Level.firstLight)));
    await tap(find.text(Level.firstLight.title));
    final frame = tester.getRect(find.byType(Chamber));
    final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
    final split = frame.width < width - 1;
    if (split) {
      expect(frame.width, greaterThan(260));
      final controls = tester.getRect(find.byType(ControlBand).last);
      expect(controls.overlaps(frame), isFalse);
    } else {
      expect(frame.left, 0);
      expect(frame.right, closeTo(width, .01));
    }
    await capture('ready');
    final band = tester.getRect(find.byType(ControlBand).last);
    expect(band.width, split ? greaterThanOrEqualTo(320) : closeTo(width, .01));
    final flame = find.descendant(
      of: find.byType(Chamber),
      matching: find.image(const AssetImage(nibArt)),
    );
    final fullSize = tester.getSize(flame);
    final slot = find.bySemanticsLabel(RegExp('Edit glyph 1'));
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    expect(room().step, 0);
    await tester.pumpAndSettle();
    expect(room().outcome, Outcome.stalled);
    expect(room().heat, 10);
    expect(find.text('Edit glyph'), findsOneWidget);
    await capture('stalled');
    await tap(find.bySemanticsLabel('Close'));
    expect(room().y, 7.5);
    expect(tester.getRect(find.byType(Chamber)), frame);
    await capture('stopped');
    await tester.longPress(find.bySemanticsLabel('Play again'));
    await tester.pumpAndSettle();
    final toggle = tester.getCenter(slot);
    await tap(slot);
    await tester.tapAt(split ? frame.center : toggle);
    await tester.pumpAndSettle();
    expect(find.byType(Editor), findsNothing);
    await tap(slot);
    final designer = tester.getRect(find.byType(Editor));
    expect(designer.width, closeTo(band.width, .01));
    void checkEditor() {
      // Assemble can use less paper than Draw. The controls stay anchored.
      final panel = tester.getRect(find.byType(Editor));
      expect(panel.width, designer.width);
      expect(panel.bottom, designer.bottom);
      expect(panel.height, lessThanOrEqualTo(designer.height));
      expect(tester.getRect(find.byType(ControlBand).last), band);
    }

    checkEditor();
    expect(room().spell, Spell.empty);
    await capture('empty');
    await tap(find.text('Assemble'));
    await tap(find.text('Give'));
    await capture('strokes');
    await tap(find.text('Flammable'));
    checkEditor();
    await capture('choice');
    await tap(find.text('Nearby'));
    checkEditor();
    await capture('shared');
    await tap(find.bySemanticsLabel('Confirm spell'));
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    await tester.pumpAndSettle();
    expect(room().stoppedAtForecast, isTrue);
    expect(room().step, lessThan(31 * HeatEngine.beat));
    expect(room().heat, greaterThan(0));
    expect(room().outcome, Outcome.extinguished);
    expect(tester.getRect(find.byType(Chamber)), frame);
    await tester.pumpAndSettle();
    expect(find.text('Level failed'), findsOneWidget);
    expect(find.textContaining('would run out of heat'), findsOneWidget);
    await capture('loss');
    await tap(find.bySemanticsLabel('Close'));
    await capture('spent');
    await tester.longPress(find.bySemanticsLabel('Play again'));
    await tester.pumpAndSettle();
    await tap(slot);
    for (final label in ['Give', 'Transfer', 'Hot']) {
      await tap(find.text(label));
    }
    await tap(find.bySemanticsLabel('Confirm spell'));
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    await until(700);
    expect(room().casts.single.donor, same(room().sources.first));
    expect(room().heat, 10);
    await capture('heat');
    await until(760);
    expect(tester.getSize(flame), fullSize);
    expect(
      tester.getTopLeft(flame).dy,
      greaterThan(
        tester.getBottomLeft(find.bySemanticsLabel('Middle timber')).dy,
      ),
    );
    await until(1020);
    await capture('shower');
    await until(1090);
    expect(room().velocity, greaterThan(0));
    await capture('drag');
    await until(16 * HeatEngine.hz);
    expect(room().outcome, Outcome.escaped);
    expect(tester.getRect(find.byType(Chamber)), frame);
    // Present the approach and fade at display cadence, including when
    // recording a frame partway through the turn towards the light.
    final flight = tester.widget<Chamber>(find.byType(Chamber)).ending;
    while (flight.value < .3) {
      await tester.pump();
    }
    await capture('flight');
    while (flight.isAnimating) {
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Level complete!'), findsOneWidget);
    expect(flame, findsNothing);
    // Reload from the platform before any dialog action can reset the attempt.
    expect((await GameSettings.load()).isComplete(Level.firstLight), isTrue);
    await capture('complete');
    await tap(find.bySemanticsLabel('Close'));
    await capture('escape');
    await tester.tapAt(
      tester.getCenter(find.bySemanticsLabel('Heat reserve 10')),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Close'), findsNothing);
    final ash = find.bySemanticsLabel(RegExp('^Ash pile'));
    expect(ash, findsNWidgets(3));
    void checkAshCells() {
      final bounds = tester.getRect(find.byType(Chamber));
      final view = tester
          .widget<Chamber>(find.byType(Chamber))
          .view(bounds.size, EdgeInsets.zero);
      for (final (column, row) in room().deposits.keys) {
        final tile = tester.getRect(
          find.descendant(
            of: find.byType(Chamber),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Semantics &&
                  w.properties.label == 'Ash pile ($column, $row)',
            ),
          ),
        );
        final cell = bounds.topLeft + view.position(column + .5, row + .5);
        expect((tile.center - cell).distance, lessThan(.01));
        expect(tile.width, closeTo(view.cell, .01));
        expect(tile.height, closeTo(view.cell, .01));
      }
    }

    checkAshCells();
    await tester.tapAt(tester.getCenter(ash.first));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Close'), findsNothing);
    await tester.longPress(find.bySemanticsLabel('Play again'));
    await tester.pumpAndSettle();
    await tap(find.text('1×'));
    expect(find.text('2×'), findsOneWidget);
    await capture('speeds');
    await tap(find.bySemanticsLabel('Settings'));
    await capture('settings');
    await tap(find.text('Glyph lines'));
    await tap(find.text('Debug mode'));
    await capture('override');
    await tap(find.bySemanticsLabel('Back'));
    expect(tester.widget<Chamber>(find.byType(Chamber)).showLines, isTrue);
    await tap(find.bySemanticsLabel('Middle timber'));
    for (int i = 0; i < 29; i++) {
      await tester.tap(find.text('Next tick'));
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(room().heat, 10);
    await tester.pumpAndSettle();
    expect(room().casts.single.amount, 4 * quanta);
    await capture('debug');
    await tap(find.bySemanticsLabel('Heat reserve 10'));
    expect(find.textContaining('Give spends heat'), findsOneWidget);
    await capture('debug-heat');
    await tap(find.bySemanticsLabel('Close'));
    await tap(find.text('Step'));
    expect(room().step, 697);
    await tap(find.text('2×'));
    expect(find.text('4×'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Resume'));
    await until(16 * HeatEngine.hz);
    expect(room().outcome, Outcome.escaped);
    await tester.pumpAndSettle();
    await tap(find.bySemanticsLabel('Close'));
    await tap(ash.first);
    checkAshCells();
    await capture('deposited');
    await tap(find.bySemanticsLabel('Close debug mode'));
    expect(tester.widget<Chamber>(find.byType(Chamber)).showLines, isFalse);
    await tap(find.bySemanticsLabel('Settings'));
    if (lines) await tap(find.text('Glyph lines'));
    if (debug) await tap(find.text('Debug mode'));
    await tap(find.bySemanticsLabel('Back'));
  });

  testWidgets('Nearby draws from both local lava wells in turn', (
    tester,
  ) async {
    await tester.pumpWidget(const glyph.GlyphApp());
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> capture(String name) async {
      if (!const bool.fromEnvironment('GLYPH_CAPTURE')) return;
      final bytes = await binding.takeScreenshot(name);
      await File('${Directory.systemTemp.path}/glyph-$name.png')
          .writeAsBytes(bytes);
    }

    await tap(find.text(LevelBook.group(Level.firstLight)));
    await tap(find.text(Level.firstLight.title));
    await tester.pump(const Duration(milliseconds: 400));
    await capture('wells');
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    for (final label in [
      'Assemble',
      'Transfer',
      'Hot',
      'Flammable',
      'Nearby',
    ]) {
      await tap(find.text(label));
    }
    await tap(find.bySemanticsLabel('Confirm spell'));
    final run = tester.widget<Chamber>(find.byType(Chamber)).attempt;
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    for (var i = 0; i < 500 && run.step < 750 && run.outcome == null; i++) {
      await tester.pump(const Duration(milliseconds: 25));
    }
    expect(run.nearbyCentre, (2, 1));
    expect(run.casts.single.donor, same(run.sources.first));
    expect(run.casts.single.transfers.keys, run.fuel);
    await capture('local-split');
    await tester.pumpAndSettle();
    expect(run.outcome, Outcome.escaped);
    expect(run.heat, 10);
    expect(run.sources.map((s) => s.supplied / quanta), [30, 6]);
    expect(run.fuel.every((b) => b.passable), isTrue);
  });

  testWidgets('Up ignores both off-axis lava cells', (tester) async {
    await tester.pumpWidget(const glyph.GlyphApp());
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> capture(String name) async {
      if (!const bool.fromEnvironment('GLYPH_CAPTURE')) return;
      final bytes = await binding.takeScreenshot(name);
      await File('${Directory.systemTemp.path}/glyph-$name.png')
          .writeAsBytes(bytes);
    }

    await tap(find.text(LevelBook.group(Level.firstLight)));
    await tap(find.text(Level.firstLight.title));
    await tester.pump(const Duration(milliseconds: 400));
    final slot = find.bySemanticsLabel(RegExp('Edit glyph 1'));
    await tap(slot);
    final centre = tester.getCenter(find.byType(DrawingPad));
    for (final path in [
      transferAhead[GlyphStroke.transfer]!,
      transferAhead[GlyphStroke.hot]!,
      transferAhead[GlyphStroke.flammable]!,
      const [
        Offset(68, -48),
        Offset(120, -99),
        Offset(90, -99),
        Offset(119, -98),
        Offset(119, -68),
      ],
    ]) {
      final pen = await tester.startGesture(centre + path.first);
      for (final p in path.skip(1)) {
        await pen.moveTo(centre + p);
        await tester.pump(const Duration(milliseconds: 12));
      }
      await pen.up();
      await tester.pumpAndSettle();
    }
    await capture('draw-arrow');
    await tap(find.bySemanticsLabel('Confirm spell'));
    expect(
      tester.widget<Chamber>(find.byType(Chamber)).attempt.program.single.reach,
      Spell.upRight,
    );
    await tap(slot);
    await tap(find.text('Assemble'));
    await capture('assemble-actions');
    await tap(find.text('Transfer'));
    await capture('assemble-source');
    await tap(find.text('Hot'));
    await capture('assemble-target');
    await tap(find.text('Flammable'));
    await capture('assemble-reach');

    for (final reach in Spell.directions) {
      expect(find.bySemanticsLabel(reach.reachLabel), findsOneWidget);
    }
    await tap(find.bySemanticsLabel('Up right'));
    await tap(find.text('Up right'));
    expect(find.text('Back'), findsNothing);
    await capture('arrows');
    await tap(find.bySemanticsLabel('Down right'));
    await tap(find.text('Down right'));
    await tap(find.bySemanticsLabel('Up'));
    await capture('assemble-ready');
    await tap(find.bySemanticsLabel('Confirm spell'));
    final run = tester.widget<Chamber>(find.byType(Chamber)).attempt;
    expect(run.program.single.reach, Spell.up);
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    for (var i = 0; i < 400 && run.casts.isEmpty && run.outcome == null; i++) {
      await tester.pump(const Duration(milliseconds: 25));
    }
    // The wells flank the shaft. Neither is on the upward ray.
    await tester.pumpAndSettle();
    expect(run.outcome, Outcome.stalled);
    expect(run.sources.every((s) => s.supplied == 0), isTrue);
    expect(find.textContaining(transferArrowHint), findsOneWidget);
    await capture('up-blocked');
  });
}
