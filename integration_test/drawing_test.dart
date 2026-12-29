import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/drawing_pad.dart';
import 'package:glyph/recognizer.dart';
import 'package:glyph/glyph.dart' show GlyphPulse, Mark;
import 'package:glyph/settings.dart';
import 'package:glyph/main.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';

import '../test/freehand.dart';

Future<void> drawStroke(WidgetTester tester, List<Offset> path) async {
  final centre = tester.getCenter(find.byType(DrawingPad));
  final pen = await tester.startGesture(centre + path.first);
  for (final point in path.skip(1)) {
    await pen.moveTo(centre + point);
    await tester.pump(const Duration(milliseconds: 12));
  }
  await pen.up();
  await tester.pumpAndSettle();
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Thin Glass explains the drawn transfer', (tester) async {
    await tester.pumpWidget(const GlyphApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(LevelBook.group(Level.thinGlass)));
    await tester.tap(find.text(LevelBook.group(Level.thinGlass)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Level.thinGlass.title));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    await tester.pumpAndSettle();
    expect(find.text('Draw a vertical wave'), findsOneWidget);
    for (final stroke in [
      GlyphStroke.hot,
      GlyphStroke.liquid,
      GlyphStroke.ahead,
      GlyphStroke.transfer,
    ]) {
      await drawStroke(tester, transferAhead[stroke]!);
      if (stroke == GlyphStroke.liquid || stroke == GlyphStroke.ahead) {
        expect(find.text('Draw a horizontal wave'), findsOneWidget);
      }
    }
    expect(find.text('Move heat from Hot to Liquid'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Confirm spell'));
    await tester.pumpAndSettle();
    final run = tester.widget<Chamber>(find.byType(Chamber)).attempt;
    expect(run.program.single.action, HeatAction.transfer);
    final original = run.marks.first.ink!;
    final slot = find.byType(GlyphPulse).first;
    expect(
      find.descendant(of: slot, matching: find.byType(Mark)),
      findsNothing,
    );
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show drawings as assembled glyphs'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: slot, matching: find.byType(Mark)),
      findsOneWidget,
    );
    await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    await tester.pumpAndSettle();
    expect(tester.widget<DrawingPad>(find.byType(DrawingPad)).lines, original);
  });

  for (final level in [Level.firstLight, Level.siphon]) {
    testWidgets('draw and escape ${level.title} with Nearby', (tester) async {
      await tester.pumpWidget(GlyphApp(settings: GameSettings()));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(LevelBook.group(level)));
      await tester.tap(find.text(LevelBook.group(level)));
      await tester.pumpAndSettle();
      Future<void> tap(Finder target) async {
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      Future<void> capture(String stage) async {
        if (!const bool.fromEnvironment('GLYPH_CAPTURE')) return;
        final name = '${level.name}-$stage';
        final bytes = await binding.takeScreenshot(name);
        await File('${Directory.systemTemp.path}/glyph-$name.png')
            .writeAsBytes(bytes);
      }

      final water = level == Level.siphon;
      await tap(find.text(level.title));
      await tap(find.bySemanticsLabel(RegExp('Edit glyph 2')));
      await drawStroke(tester, transferAhead[GlyphStroke.transfer]!);
      if (water) {
        // Draw the triangle first but place it to the right of the drop.
        await drawStroke(tester, [
          for (final p in transferAhead[GlyphStroke.hot]!)
            p + const Offset(138, 0),
        ]);
        await drawStroke(tester, [
          for (final p in transferAhead[GlyphStroke.liquid]!)
            p - const Offset(55, 0),
        ]);
        expect(find.text('Liquid → Hot'), findsOneWidget);
        await drawStroke(tester, nearbyCircle);
        await tap(find.bySemanticsLabel('Confirm spell'));
        expect(find.text('Move heat from Liquid to Hot'), findsOneWidget);
        await tap(find.bySemanticsLabel('Release Nib'));
        expect(find.text('Nib can’t get through.'), findsOneWidget);
        await tap(find.text('Edit glyph'));
        expect(find.text('Liquid → Hot'), findsOneWidget);
        await capture('reversed');
        final pad = find.byType(DrawingPad);
        final saved = tester.widget<DrawingPad>(pad).lines;
        await tester.longPressAt(tester.getCenter(pad) + const Offset(79, 75));
        await tester.pumpAndSettle();
        expect(tester.widget<DrawingPad>(pad).lines, [
          saved.first,
          ...saved.skip(2),
        ]);
        // Keep the corrected triangle outside the drop's 20-unit join radius.
        final shift = tester.getSize(pad).longestSide * .12;
        await drawStroke(tester, [
          for (final p in transferAhead[GlyphStroke.hot]!) p - Offset(shift, 0),
        ]);
      } else {
        for (final symbol in [
          GlyphStroke.hot,
          GlyphStroke.flammable,
          GlyphStroke.nearby,
        ]) {
          final points = symbol == GlyphStroke.nearby
              ? nearbyCircle
              : bumpy(transferAhead[symbol]!);
          await drawStroke(tester, points);
          final line = tester
              .widget<DrawingPad>(find.byType(DrawingPad))
              .lines
              .last;
          expect(line.symbol, symbol);
          expect(line.points, hasLength(points.length + 1)); // Includes lift.
        }
      }
      expect(find.text('Save'), findsNothing);
      await capture('drawing');
      await tap(find.bySemanticsLabel('Confirm spell'));
      if (water) {
        expect(find.text('Move heat from Hot to Liquid'), findsOneWidget);
        await tap(find.bySemanticsLabel(RegExp('Edit glyph 3')));
        await drawStroke(tester, liquidAhead[GlyphStroke.give]!);
        expect(find.text('Draw a diamond'), findsOneWidget);
        // Cross the first edge a little above the diamond's top corner.
        await drawStroke(tester, const [
          Offset(-14, -77),
          Offset(66, 3),
          Offset(0, 70),
          Offset(-66, 3),
          Offset(14, -77),
        ]);
        expect(
          tester.widget<DrawingPad>(find.byType(DrawingPad)).lines.last.symbol,
          GlyphStroke.meltable,
        );
        await capture('crossed-diamond');
        await drawStroke(tester, liquidAhead[GlyphStroke.ahead]!);
        await tap(find.bySemanticsLabel('Confirm spell'));
        expect(
          find.text('Nib tries glyphs from left to right'),
          findsOneWidget,
        );
        await capture('ready');
      }
      final run = tester.widget<Chamber>(find.byType(Chamber)).attempt;
      await tester.tap(find.bySemanticsLabel('Release Nib'));
      for (
        var i = 0;
        i < 400 && run.casts.isEmpty && run.outcome == null;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 30));
      }
      expect(run.casts.single.donor, isIn(run.sources));
      expect(
        run.casts.single.rule.target,
        water ? Property.liquid : Property.flammable,
      );
      await tester.pump(const Duration(milliseconds: 55));
      await capture('pulse');
      await tester.pumpAndSettle(const Duration(milliseconds: 45));
      expect(run.outcome, Outcome.escaped);
      await capture('won');
    });
  }

  testWidgets(
    'a horizontal wave transfers heat from Hot on the left to Liquid on the right',
    (tester) async {
      await tester.pumpWidget(GlyphApp(settings: GameSettings()));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(LevelBook.group(Level.siphon)));
      await tester.tap(find.text(LevelBook.group(Level.siphon)));
      await tester.pumpAndSettle();
      Future<void> tap(Finder target) async {
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap(find.text(Level.siphon.title));
      await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
      final pad = find.byType(DrawingPad);
      final centre = tester.getCenter(pad);
      final canvas = find.descendant(
        of: pad,
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is Handwriting,
        ),
      );
      final transfer = {
        // A wide freehand wave starting with a trough.
        GlyphStroke.transfer: const [
          Offset(-70, -43),
          Offset(-58, -33),
          Offset(-48, -28),
          Offset(-37, -27),
          Offset(-24, -31),
          Offset(9, -54),
          Offset(24, -61),
          Offset(36, -63),
          Offset(47, -61),
          Offset(59, -55),
          Offset(70, -46),
        ],
        GlyphStroke.hot: const [
          Offset(-83, 58),
          Offset(-46, -8),
          Offset(-9, 58),
          // Lift a little early along the base of the triangle.
          Offset(-57, 58),
        ],
        GlyphStroke.liquid: [
          for (final p in liquidAhead[GlyphStroke.liquid]!)
            p * .6 + const Offset(45, 30),
        ],
        GlyphStroke.nearby: nearbyCircle,
      };
      for (final entry in transfer.entries) {
        final gesture = await tester.startGesture(centre + entry.value.first);
        for (final p in entry.value.skip(1)) {
          await gesture.moveTo(centre + p);
          await tester.pump(const Duration(milliseconds: 10));
        }
        await gesture.up();
        await tester.pumpAndSettle();
        final ink = tester.widget<CustomPaint>(canvas).painter! as Handwriting;
        expect(ink.lines.last.symbol, entry.key);
        expect(ink.strokeColor(ink.lines.first), heatInk);
        if (entry.key == GlyphStroke.transfer) {
          expect(find.text('Transfer moves heat'), findsOneWidget);
        }
        if (entry.key == GlyphStroke.liquid) {
          expect(ink.strokeColor(ink.lines.last), teal);
        }
        if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
          final name = entry.key.name;
          final bytes = await binding.takeScreenshot(name);
          await File('${Directory.systemTemp.path}/glyph-draw-$name.png')
              .writeAsBytes(bytes);
        }
      }
      await tap(find.bySemanticsLabel('Confirm spell'));
      Attempt room() => tester.widget<Chamber>(find.byType(Chamber)).attempt;
      final rule = room().program.single;
      expect(rule.action, HeatAction.transfer);
      expect(rule.source, Property.hot);
      expect(rule.target, Property.liquid);
      expect(rule.reach, Spell.nearby);
      // Without a way to open the glass the forecast stops playback
      // before the first water transfer. Keep the handwritten slot intact.
      await tap(find.bySemanticsLabel(RegExp('Edit glyph 2')));
      for (final label in ['Assemble', 'Give', 'Meltable', 'Ahead']) {
        await tap(find.text(label));
      }
      await tap(find.bySemanticsLabel('Confirm spell'));
      final run = room();
      expect(run.marks.first.ink, isNotNull);
      await tester.tap(find.bySemanticsLabel('Release Nib'));
      for (
        var i = 0;
        i < 400 && run.outcome == null && run.waters.first.received == 0;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 30));
      }
      expect(run.waters.first.received, greaterThan(0));
      // Nearby reaches the right well at the pool.
      expect(run.casts.single.donor, same(run.sources.last));
      expect(run.sources.first.supplied, 0);
      expect(run.sources.last.supplied, 4 * quanta);
      await tap(find.bySemanticsLabel('Pause'));
    },
  );

  testWidgets('draw and revise a free glyph, then pulse on each transfer', (
    tester,
  ) async {
    await tester.pumpWidget(GlyphApp(settings: GameSettings(lines: false)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(LevelBook.group(Level.firstLight)));
    await tester.tap(find.text(LevelBook.group(Level.firstLight)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> capture(String name) async {
      if (!const bool.fromEnvironment('GLYPH_CAPTURE')) return;
      if (name != 'match' && name != 'holding') {
        await tester.pump(const Duration(milliseconds: 350));
      }
      final bytes = await binding.takeScreenshot(name);
      await File('${Directory.systemTemp.path}/glyph-draw-$name.png')
          .writeAsBytes(bytes);
    }

    await tap(find.text(Level.firstLight.title));
    final timbers = [
      for (final side in ['Left', 'Middle', 'Right'])
        tester.getRect(find.bySemanticsLabel('$side timber')),
    ];
    for (final timber in timbers) {
      expect(timber.top, closeTo(timbers.first.top, .01));
      expect(timber.bottom, closeTo(timbers.first.bottom, .01));
    }
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    final pad = tester.getRect(find.byType(DrawingPad));
    final centre = pad.center;
    Future<void> draw(List<Offset> path) async {
      final gesture = await tester.startGesture(centre + path.first);
      for (final p in path.skip(1)) {
        await gesture.moveTo(centre + p);
        await tester.pump(const Duration(milliseconds: 10));
      }
      await gesture.up();
      await tester.pumpAndSettle();
    }

    Chamber room() => tester.widget<Chamber>(find.byType(Chamber));
    final slot = find.bySemanticsLabel(RegExp('Edit glyph 1'));
    Handwriting ink(Finder parent) {
      final canvas = find.descendant(
        of: parent,
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is Handwriting,
        ),
      );
      return tester.widget<CustomPaint>(canvas).painter! as Handwriting;
    }

    double glow() => tester
        .widget<GlyphPulse>(
          find.descendant(of: slot, matching: find.byType(GlyphPulse)),
        )
        .strength;
    expect(find.text('Reach'), findsNothing);
    const wave = [
      Offset(0, 4),
      Offset(10, -6),
      Offset(15, -15),
      Offset(12, -24),
      Offset(-11, -43),
      Offset(-15, -52),
      Offset(-11, -61),
      Offset(0, -73),
    ];
    await draw(wave);
    await draw(const [
      Offset(-68, 62),
      Offset(-44, 26),
      Offset(-22, 60),
      Offset(1, 24),
      Offset(24, 63),
      Offset(46, 26),
      Offset(68, 61),
    ]);
    final circle = [
      for (var i = 0; i <= 48; i++)
        Offset.fromDirection(
          math.pi * i / 24,
          pad.shortestSide * .38 + math.sin(i / 3) * 2,
        ),
    ];
    await draw(const [Offset(-51, 87), Offset(1, 86), Offset(52, 87)]);
    await draw(circle);
    await tester.pump(const Duration(seconds: 2));
    final drawing = ink(find.byType(DrawingPad));
    expect(drawing.strokeColor(drawing.lines.first), heatInk);
    expect(drawing.strokeColor(drawing.lines[2]), basalt);
    await capture('editing');
    await tester.tap(find.bySemanticsLabel('Confirm spell'));
    await tester.pump();
    expect(room().attempt.program, isEmpty);
    expect(glow(), 0);
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(glow(), 0);
    expect(room().attempt.casts, isEmpty);
    await tester.pumpAndSettle();
    expect(find.textContaining('couldn’t read'), findsOneWidget);
    await tap(find.text('Edit glyph'));
    // Erase the stray horizontal stroke without disturbing the later ring.
    final padFinder = find.byType(DrawingPad);
    final before = ink(padFinder).lines;
    final hold = await tester.startGesture(centre + const Offset(0, 87));
    await tester.pump(const Duration(milliseconds: 140));
    expect(ink(padFinder).candidate, same(before[2]));
    await capture('holding');
    await tester.pump(const Duration(milliseconds: 550));
    await hold.up();
    await tester.pumpAndSettle();
    expect(ink(padFinder).lines, [before[0], before[1], before[3]]);
    await capture('recognised');
    await tap(find.text('Assemble'));
    expect(find.byType(DrawingPad), findsNothing);
    expect(find.text('Target'), findsOneWidget);
    await tap(find.text('Action'));
    await tap(find.text('Give'));
    await tap(find.text('Target'));
    await capture('assembled');
    await tap(find.text('Draw'));
    await tap(find.bySemanticsLabel('Confirm spell'));
    expect(room().attempt.spell, Spell.nearby);
    await tap(slot);
    await tap(find.bySemanticsLabel('Erase glyph'));
    // Draw the outer arch first and the heat wave last.
    await draw(circle.skip(24).toList());
    await draw(const [
      Offset(68, 57),
      Offset(53, 43),
      Offset(49, 42),
      Offset(34, 51),
      Offset(15, 33),
      Offset(9, 34),
      Offset(-9, 60),
      Offset(-35, 37),
      Offset(-40, 38),
      Offset(-59, 67),
    ]);
    await draw(wave.reversed.toList());
    await capture('reordered');
    await tap(find.bySemanticsLabel('Confirm spell'));
    expect(room().attempt.spell, Spell.ahead);
    expect(glow(), 0);
    // Three Take slots draw up to 2.4 heat per beat from the right well.
    for (var index = 2; index <= 4; index++) {
      await tap(find.bySemanticsLabel(RegExp('Edit glyph $index')));
      await tap(find.text('Assemble'));
      await tap(find.text('Take'));
      await tap(find.text('Hot'));
      await tap(find.bySemanticsLabel('Down right'));
      await tap(find.bySemanticsLabel('Confirm spell'));
    }
    for (final speed in ['1×', '2×', '4×', '¼×']) {
      await tap(find.text(speed));
    }
    expect(find.text('½×'), findsOneWidget);
    await capture('idle');
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(glow(), 0);
    // Observe the fade between consecutive hits on the very same block.
    for (var hit = 1; hit <= 2; hit++) {
      for (var i = 0; i < 600 && room().highlight == 0; i++) {
        await tester.pump(const Duration(milliseconds: 24));
      }
      expect(room().showLines, isFalse);
      expect(room().highlight, greaterThan(0));
      expect(glow(), room().highlight);
      final saved = ink(slot);
      expect(saved.lines.map(saved.strokeColor), everyElement(paper));
      final run = room().attempt;
      expect(run.casts.first.transfers.keys, [run.fuel[1]]);
      final middle = run.fuel[1];
      expect(run.casts.first.transfers[middle], 4 * quanta);
      expect(middle.received - middle.conducted, hit * 4 * quanta);
      expect(
        run.fuel.fold<int>(0, (sum, b) => sum + b.received),
        hit * 4 * quanta,
      );
      if (hit == 2) {
        await tester.pump(const Duration(milliseconds: 48));
        await capture('match');
      } else {
        for (var i = 0; i < 30 && room().highlight > 0; i++) {
          await tester.pump(const Duration(milliseconds: 18));
        }
        expect(glow(), 0);
      }
    }
    await tester.tap(find.bySemanticsLabel('Pause'));
    await tester.pumpAndSettle();
    expect(room().highlight, 0);
    expect(glow(), 0);
    await tester.tap(find.bySemanticsLabel('Resume'));
    await tester.pumpAndSettle();
    expect(room().attempt.outcome, Outcome.escaped);
    expect(room().attempt.sources.last.supplied, greaterThan(0));
  });
}
