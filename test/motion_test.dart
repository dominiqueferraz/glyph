import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart'
    show CargoBead, Cavern, ChamberView, SparkNib, Specimen, paper, nibArt;
import 'package:glyph/chamber.dart';
import 'package:glyph/drawing_pad.dart';
import 'package:glyph/glyph.dart';
import 'package:glyph/how_to_play.dart' show HelpAndSettings;
import 'package:glyph/inspection.dart';
import 'package:glyph/phase_painter.dart' show PoolPainter;
import 'package:glyph/recognizer.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';

import 'legacy_rooms.dart';

import 'package:material_ui/material_ui.dart' show MaterialApp;

import 'campaign_test.dart' show programs;
import 'deepworks_test.dart' show advance, marks, run;
import 'freehand.dart';
import 'gale_routes.dart' show airStrip;
import 'star_programs.dart' show sparkRoutes;
import 'widget_test.dart' show cycleTo, screen;

Future<ByteData> raster(
  WidgetTester tester,
  ui.PictureRecorder recorder,
  int width,
  int height,
) async {
  final picture = recorder.endRecording();
  final data = await tester.runAsync(() async {
    final image = await picture.toImage(width, height);
    final bytes = await image.toByteData();
    image.dispose();
    return bytes;
  });
  picture.dispose();
  return data!;
}

// Count separate ink shapes on a transparent canvas. Diagonal contacts
// count as touching, even when the signs are different colours.
Future<int> shapes(WidgetTester tester, CustomPainter painter, int side) async {
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), Size.square(side.toDouble()));
  final pixels = await raster(tester, recorder, side, side);
  final ink = <int>{
    for (var i = 0; i < side * side; i++)
      if (pixels.getUint8(4 * i + 3) >= 128) i,
  };
  var count = 0;
  while (ink.isNotEmpty) {
    count++;
    final pending = [ink.first];
    ink.remove(pending.first);
    while (pending.isNotEmpty) {
      final pixel = pending.removeLast();
      for (var dx = -1; dx <= 1; dx++) {
        final x = pixel % side + dx;
        if (x < 0 || x >= side) continue;
        for (var dy = -1; dy <= 1; dy++) {
          final next = pixel + dx + dy * side;
          if (ink.remove(next)) pending.add(next);
        }
      }
    }
  }
  return count;
}

void main() {
  testWidgets('only the wet fuel pair touches in assembled marks', (
    tester,
  ) async {
    final failures = <String>[];
    for (final action in <GlyphAction>[
      ...HeatAction.values,
      PhysicalAction.push,
      PhysicalAction.pull,
    ]) {
      for (final target
          in action is PhysicalAction
              ? [Property.looseWet, Property.looseElectrical, Property.heavy]
              : [...Property.heatTargets, Property.wetFlammable]) {
        for (final reach in Spell.reaches) {
          final transfer = action == HeatAction.transfer;
          final parts = (
            action: action,
            source: transfer
                ? (target == Property.liquid
                      ? Property.flammable
                      : Property.liquid)
                : null,
            target: target,
            reach: reach,
          );
          if (parts.program == null) continue;
          await tester.pumpWidget(Mark(reach, parts: parts));
          final painter = tester
              .widget<CustomPaint>(find.byType(CustomPaint))
              .painter!;
          for (final side in [40, 144]) {
            if (await shapes(tester, painter, side) !=
                (transfer ||
                        target == Property.looseWet ||
                        target == Property.looseElectrical
                    ? 4
                    : 3)) {
              failures.add('$action $target $reach $side');
            }
          }
        }
      }
    }
    expect(failures, isEmpty);
  });

  testWidgets('handwritten Give ends at the drop but stays visually separate', (
    tester,
  ) async {
    InkStroke stroke(List<Offset> points) =>
        InkStroke([for (final p in points) p + const Offset(150, 150)]);
    final lines = [
      stroke(transferAhead[GlyphStroke.ahead]!),
      stroke([
        for (final p in liquidAhead[GlyphStroke.give]!)
          p * .65 - const Offset(0, 36),
      ]),
      stroke(transferAhead[GlyphStroke.flammable]!),
      stroke([
        for (final p in transferAhead[GlyphStroke.liquid]!)
          p - const Offset(60, 0),
      ]),
    ];
    for (final ink in [lines, lines.reversed.toList()]) {
      expect(Inscription.fromStrokes(ink).parts?.target, Property.wetFlammable);
      expect(
        await shapes(tester, Handwriting.editor(ink, live: const []), 300),
        3,
      );
      expect(await shapes(tester, Handwriting.editor(ink), 64), 3);
      expect(await shapes(tester, Handwriting.slot(ink), 40), 3);
    }
  });

  testWidgets('the dry Conservatory rush shares both edges with the wick', (
    tester,
  ) async {
    final a = Attempt(Level.conservatory);
    final wick = a.bodies.singleWhere((b) => b.capillaryRate > 0 && b.row == 5);
    final rush = a.bodies.singleWhere((b) => b.contraction > 0);
    expect((rush.column, rush.row), (wick.column + 1, wick.row));
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (final cell in [wick, rush]) {
      Specimen.cell(
        a.grid,
        cell.column,
        cell.row,
        body: cell,
      ).paint(canvas, const Size.square(100));
      canvas.translate(100, 0);
    }
    final pixels = await raster(tester, recorder, 200, 100);
    // Compare painted silhouettes. Equal widget bounds can hide short fibres.
    List<int> rows(int start) => [
      for (var y = 0; y < 100; y++)
        if (pixels.getUint8(4 * (200 * y + start + 50) + 3) >= 128) y,
    ];
    final gold = rows(0), green = rows(100);
    expect(gold.length, greaterThan(90));
    expect((green.first, green.last), (gold.first, gold.last));
  });

  testWidgets('wick stays visually centred for every contact and water level', (
    tester,
  ) async {
    const side = 80, width = 16 * side;
    const moisture = [0.0, .25, 1.0];
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (final (row, wet) in moisture.indexed) {
      for (var mask = 0; mask < 16; mask++) {
        canvas.save();
        canvas.translate(mask * side.toDouble(), row * side.toDouble());
        Specimen(
          'J',
          fibres: mask,
          moisture: wet,
        ).paint(canvas, const Size.square(side * 1.0));
        canvas.restore();
      }
    }
    final data = await raster(tester, recorder, width, side * moisture.length);
    for (final (row, wet) in moisture.indexed) {
      for (var mask = 0; mask < 16; mask++) {
        int pixel(int x, int y) =>
            4 * ((row * side + y) * width + mask * side + x);
        // The round centre must match its half-turn. Include the asymmetric
        // fibres in the brightness balance of the whole tile.
        double xSum = 0, ySum = 0, light = 0;
        int difference = 0, samples = 0;
        for (var y = 0; y < side; y++) {
          for (var x = 0; x < side; x++) {
            final dx = x + .5 - side / 2, dy = y + .5 - side / 2;
            final p = pixel(x, y);
            final opposite = pixel(side - 1 - x, side - 1 - y);
            for (var i = 0; i < 3; i++) {
              final value = data.getUint8(p + i);
              light += value;
              xSum += value * dx;
              ySum += value * dy;
              if (dx * dx + dy * dy < side * side * .30 * .30) {
                difference += (value - data.getUint8(opposite + i)).abs();
                samples++;
              }
            }
          }
        }
        final reason = 'contacts $mask, moisture $wet';
        expect(difference / samples, lessThan(1.5), reason: reason);
        expect(
          Offset(xSum, ySum).distance / light,
          lessThan(.8),
          reason: reason,
        );
      }
    }
  });

  testWidgets('every assembled mark and saved ink fit a centred slot', (
    tester,
  ) async {
    final icons = [
      for (final action in <GlyphAction>[
        ...HeatAction.values,
        ...PhysicalAction.values,
      ])
        for (final source in [null, ...Property.heatTargets])
          for (final target in [null, ...Property.heatTargets, Property.heavy])
            for (final reach in [null, ...Spell.reaches])
              (action: action, source: source, target: target, reach: reach),
    ].where((p) => p.program != null).toList();
    await tester.pumpWidget(
      Wrap(
        textDirection: TextDirection.ltr,
        children: [for (final p in icons) Mark(p.program!, parts: p)],
      ),
    );
    final sample = [
      InkStroke(const [Offset(2, 3), Offset(8, 15), Offset(18, 3)]),
    ];
    final painters = [
      for (final p in tester.widgetList<CustomPaint>(find.byType(CustomPaint)))
        p.painter!,
      Handwriting.slot(sample),
      Handwriting.editor(sample),
    ];
    expect(painters.length, icons.length + 2);
    // Render one atlas with padding so overspill is measured too.
    const stride = 48, width = stride * 16;
    final height = stride * (painters.length / 16).ceil();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (final (i, painter) in painters.indexed) {
      canvas.save();
      canvas.translate((i % 16) * stride + 4.0, (i ~/ 16) * stride + 4.0);
      painter.paint(canvas, const Size.square(40));
      canvas.restore();
    }
    final data = await raster(tester, recorder, width, height);
    for (var i = 0; i < painters.length; i++) {
      Rect? bounds;
      for (var y = 0; y < stride; y++) {
        for (var x = 0; x < stride; x++) {
          final pixel = (i ~/ 16 * stride + y) * width + i % 16 * stride + x;
          if (data.getUint8(pixel * 4 + 3) < 64) continue;
          final dot = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
          bounds = bounds?.expandToInclude(dot) ?? dot;
        }
      }
      final reason = icons.elementAtOrNull(i)?.toString() ?? 'handwriting';
      expect(bounds, isNotNull, reason: reason);
      if (painters[i] is Handwriting) {
        expect(bounds!.size, const Size.square(40), reason: reason);
      }
      expect(
        bounds!.intersect(const Rect.fromLTWH(4, 4, 40, 40)),
        bounds,
        reason: reason,
      );
      expect(
        (bounds.center - const Offset(24, 24)).distance,
        lessThanOrEqualTo(1.5),
        reason: reason,
      );
    }
  });

  for (final (level, code) in [
    (Level.kindling, 'B'),
    (Level.spillway, 'Cz 2 D'),
    (Level.narrowLanding, 'Cd PAl 1 D'),
  ]) {
    testWidgets('${level.title} keeps slot ink centred while editing', (
      tester,
    ) async {
      screen(tester, const Size(320, 568));
      final attempt = Attempt(level, marks(code));
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            initial: attempt,
            settings: GameSettings(),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final (i, glyph) in attempt.marks.indexed) {
        final slot = find.bySemanticsLabel(RegExp('Edit glyph ${i + 1}'));
        final centre = tester.getCenter(slot);
        final mark = find.descendant(of: slot, matching: find.byType(Mark));
        expect(tester.getCenter(mark), centre, reason: glyph.label);
        if (glyph.isEmpty) continue;
        await tester.tap(slot);
        await tester.pumpAndSettle();
        final preview = find.descendant(
          of: find.bySemanticsLabel('Close glyph editor'),
          matching: find.byType(Mark),
        );
        expect(tester.getCenter(preview), centre, reason: glyph.label);
        await tester.tap(find.bySemanticsLabel('Cancel changes').last);
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('chamber icons follow their cells at rest and between steps', (
    tester,
  ) async {
    screen(tester, const Size(390, 620));
    Future<void> check(Attempt a, double blend) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Chamber(
            attempt: a,
            frame: 0,
            blend: blend,
            finishing: false,
            showLines: false,
            onSelect: (_) {},
          ),
        ),
      );
      final board = tester.getRect(find.byType(Chamber));
      final view = Chamber.viewFor(board.size, a.plan, Cavern.forLevel(a.plan));
      if (a.level.spark) {
        final nib = find.byType(SparkNib);
        final middle =
            board.topLeft + view.position(a.x.floor() + .5, a.y.floor() + .5);
        expect(tester.getSize(nib).width, closeTo(view.cell * .8, .01));
        expect((tester.getCenter(nib) - middle).distance, lessThan(.01));
        expect(
          (tester.getCenter(find.bySemanticsLabel('Spark Nib')) - middle)
              .distance,
          lessThan(.01),
        );
      }
      for (final cell in <ThermalCell>[...a.sources, ...a.bodies]) {
        final name = nameOf(a, cell);
        final expected =
            board.topLeft +
            view.position(cell.leftAt(blend) + .5, cell.topAt(blend) + .5);
        final icon = find.bySemanticsLabel(name);
        if (a.level.spark && cell is Body && !cell.solid) {
          expect(icon, findsNothing, reason: 'Retracted $name');
          continue;
        }
        expect(icon, findsOneWidget, reason: '${a.level.title} / $name');
        expect(
          (tester.getCenter(icon) - expected).distance,
          lessThan(.01),
          reason: '${a.level.title} / $name',
        );
      }
    }

    for (final level in Level.values) {
      await check(Attempt(level), 1);
    }
    final relay = Attempt(Level.theRelay, marks(sparkRoutes[Level.theRelay]!));
    advance(relay, 15);
    expect(relay.y, greaterThan(5.5));
    await check(relay, 1);
    final falling = Attempt(fallingWick, marks('Cd PAl 1 D'));
    advance(falling, 2);
    expect(falling.bodies.any((b) => b.falling), isTrue);
    final moving = Attempt(Level.corkLift, marks('PAr'));
    advance(moving, 1);
    moving.advance();
    for (final blend in [0.0, .5, 1.0]) {
      await check(falling, blend);
      await check(moving, blend);
    }
  });

  testWidgets('the last Give stops motion before the result delay ends', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    final run = Attempt(Level.corkLift, marks('B'));
    await tester.pumpWidget(
      MaterialApp(
        home: Room(initial: run, settings: GameSettings(), onAttempt: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    await tester.pump();
    Chamber board() => tester.widget<Chamber>(find.byType(Chamber));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      expect(run.step, (i + 1) * HeatEngine.beat);
      expect(run.casts.single.rule.action, HeatAction.give);
    }
    expect(run.remaining, 0);
    expect(run.stallReason, StallReason.depleted);
    expect(run.outcome, isNull);
    await tester.pump(const Duration(milliseconds: 200));
    expect(run.step, 4 * HeatEngine.beat);
    expect(run.outcome, Outcome.extinguished);
    expect(board().finishing, isFalse);
    await tester.pumpAndSettle();
    expect(find.byType(SpentNib), findsNWidgets(2));
  });

  test('motion and moisture interpolate without changing gameplay', () {
    final a = Attempt(Level.plug, marks('Cu 2'));
    final braid = a.bodies.singleWhere((b) => b.swelling > 0);
    advance(a, 1);
    expect(braid.boundWater, .25);
    expect(braid.quantityAt(24), .5);
    expect(braid.quantityAt(36), .375);
    expect(braid.quantityAt(48), .25);

    final c = Attempt(Level.corkLift, marks('PAr'));
    advance(c, 1);
    final cork = c.bodies.firstWhere((b) => b.free);
    final left = cork.left;
    c.advance();
    expect(cork.left, isNot(left));
    expect(cork.leftAt(.5), closeTo((left + cork.left) / 2, 1e-9));

    final b = Attempt(Level.counterweight, marks('Cr PAl 2 LAl D Bc'));
    advance(b, 3);
    final drop = b.released.single;
    final x = drop.x, y = drop.y;
    b.advance();
    expect(drop.y, isNot(y));
    for (final blend in [0.0, .25, .5, .75, 1.0]) {
      expect(drop.yAt(blend), closeTo(y + (drop.y - y) * blend, 1e-9));
      expect(drop.xAt(blend), closeTo(x + (drop.x - x) * blend, 1e-9));
    }
  });

  testWidgets('a pool above Nib does not displace or shrink the flame', (
    tester,
  ) async {
    final a = Attempt(Level.siphon);
    final pool = a.waters.first;
    a.x = pool.column + .5;
    a.y = pool.row + 1.5;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Chamber(
          attempt: a,
          frame: 0,
          blend: 1,
          finishing: false,
          showLines: false,
          onSelect: (_) {},
        ),
      ),
    );
    final view = ChamberView(tester.getSize(find.byType(Chamber)), a.grid);
    final nib = find.image(const AssetImage(nibArt));
    expect(tester.getSize(nib).width, closeTo(view.cell, .01));
    expect(
      (tester.getCenter(nib) - view.position(a.x, a.y)).distance,
      lessThan(.01),
    );
  });

  testWidgets(
    'glyph lines keep a bright centre and dark edge across materials',
    (tester) async {
      const size = Size(100, 24);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      const backgrounds = [
        paper,
        Color(0xff111111),
        Color(0xffffa11b),
        Color(0xff91e9ff),
      ];
      for (final (i, color) in backgrounds.indexed) {
        canvas.drawRect(
          Rect.fromLTWH(i * 20.0, 0, 20, size.height),
          Paint()..color = color,
        );
      }
      final view = ChamberView(size, Level.corkLift.grid);
      const push = Rule(
        Property.heavy,
        Spell.right,
        action: PhysicalAction.push,
      );
      InteractionLines(
        view.shifted(const Offset(96, 12) - view.position(2.5, 2.5)),
        const Offset(0, 12),
        {push: (2.5, 2.5)},
        progress: .25,
        strength: 1,
      ).paint(canvas, size);
      final pixels = await raster(tester, recorder, 100, 24);
      for (final x in [10, 30, 50, 70]) {
        int red(int y) => pixels.getUint8(4 * (100 * y + x));
        expect(red(12), greaterThan(235));
        expect(red(10), lessThan(85));
      }
    },
  );

  testWidgets('normal play lights only firing slots with glyph lines off', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    final a = Attempt(Level.conservatory, marks('Cu PAl 2 D Md'));
    await tester.pumpWidget(
      MaterialApp(
        home: Room(
          initial: a,
          settings: GameSettings(lines: false),
          onAttempt: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    Set<int> glowing() => {
      for (final (index, pulse)
          in tester.widgetList<GlyphPulse>(find.byType(GlyphPulse)).indexed)
        if (pulse.strength > 0) index + 1,
    };
    expect(glowing(), isEmpty);
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 210));
    expect(glowing(), {1, 2, 3});
    expect(
      tester.widgetList<Mark>(find.byType(Mark)).map((m) => m.ink),
      everyElement(paper),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(a.beatsLeft, 1);
    expect(glowing(), isEmpty);
    await tester.pump(const Duration(milliseconds: 200));
    expect(glowing(), {4});
    await tester.tap(find.bySemanticsLabel('Pause'));
    await tester.pumpAndSettle();
    expect(glowing(), isEmpty);
  });

  testWidgets('Reduce Motion stills pool waves', (tester) async {
    final run = Attempt(Level.siphon, marks('Cx'));
    Future<PoolPainter> pool({required bool reduced}) async {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Chamber(
              attempt: run,
              frame: 0,
              blend: 1,
              finishing: false,
              showLines: true,
              highlight: 1,
              onSelect: (_) {},
            ),
          ),
        ),
      );
      return tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<PoolPainter>()
          .first;
    }

    for (var i = 0; i < 30; i++) {
      run.advance();
    }
    final moving = await pool(reduced: false);
    final still = await pool(reduced: true);
    expect(moving.time, greaterThan(0));
    expect(still.time, 0);
    expect(still.hits, isEmpty);
    expect(still.depth, moving.depth);
  });

  testWidgets('each sprite makes room for cargo and eases back on release', (
    tester,
  ) async {
    for (final a in [
      Attempt(Level.conservatory, marks('Cu 2 D')),
      Attempt(Level.slipstream, marks('Cx PAr TLMr')),
      Attempt(Level.ebbLine, marks('Pr 3 Cl Qx')),
      Attempt(Level.wetHusk, airStrip('Cr Gc')),
      Attempt(Level.twinGalleries, airStrip('Cl Au Gz')),
    ]) {
      Future<void> render({bool reduced = false}) => tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Chamber(
              attempt: a,
              frame: 0,
              blend: 1,
              finishing: false,
              showLines: true,
              highlight: 1,
              onSelect: (_) {},
            ),
          ),
        ),
      );

      await render();
      final sprite = find.byType(AnimatedScale);
      double scale() => tester
          .widget<ScaleTransition>(
            find.descendant(of: sprite, matching: find.byType(ScaleTransition)),
          )
          .scale
          .value;
      expect(scale(), 1);
      while (a.cargo == null && a.outcome == null && a.step < forecastSteps) {
        a.advance();
      }
      expect(a.cargo, isNotNull, reason: a.level.title);
      await render();
      expect(scale(), 1);
      const half = Duration(milliseconds: 80);
      await tester.pump(half);
      expect(scale(), inExclusiveRange(.86, 1));
      await tester.pump(half);
      expect(scale(), closeTo(.86, .001));
      final load = a.cargo;
      a.cargo = null;
      await render();
      expect(scale(), closeTo(.86, .001));
      await tester.pump(half);
      expect(scale(), inExclusiveRange(.86, 1));
      await tester.pump(half);
      expect(scale(), 1);

      a.cargo = load;
      await render();
      await tester.pump(half);
      final halfway = scale();
      a.cargo = null;
      await render();
      expect(scale(), halfway);
      await tester.pump(half);
      expect(scale(), inExclusiveRange(halfway, 1));
      await tester.pump(half);

      a.cargo = load;
      await render(reduced: true);
      await tester.pump();
      expect(scale(), closeTo(.86, .001));
      a.cargo = null;
      await render(reduced: true);
      await tester.pump();
      expect(scale(), 1);
    }
  });

  testWidgets(
    'physical lines share a contact and follow the glyph line preference',
    (tester) async {
      final a = Attempt(Level.corkLift, marks('PAl PAl LAl'));
      advance(a, 1);
      expect(a.interactions, hasLength(3));
      final lines = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is InteractionLines,
      );
      Future<void> render(
        Attempt run, {
        bool visible = true,
        bool editing = false,
      }) async {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Chamber(
              attempt: run,
              frame: 0,
              blend: 1,
              finishing: false,
              showLines: visible,
              editing: editing,
              highlight: 1,
              onSelect: (_) {},
            ),
          ),
        );
      }

      Set<GlyphAction> actions() =>
          (tester.widget<CustomPaint>(lines).painter! as InteractionLines)
              .targets
              .values
              .single;

      await render(a);
      expect(actions(), {PhysicalAction.push, PhysicalAction.pull});
      await render(a, visible: false);
      expect(lines, findsNothing);
      await render(a, editing: true);
      expect(lines, findsNothing);

      final nearby = Attempt(Level.corkLift, marks('PAx'));
      advance(nearby, 1);
      await render(nearby);
      expect(nearby.nearbyCentre, (nearby.x.floor(), nearby.y.floor()));
      expect(actions(), {PhysicalAction.push});

      final cargo = Attempt(Level.conservatory, marks('Cu 2 D'));
      advance(cargo, 1);
      await render(cargo);
      expect(actions(), {PhysicalAction.pickUp});
      advance(cargo, 1);
      await render(cargo);
      expect(lines, findsNothing);
      advance(cargo, 1);
      await render(cargo);
      expect(actions(), {PhysicalAction.drop});
    },
  );

  for (final speed in Speed.values) {
    testWidgets(
      'stable slots and identical Conservatory escape at ${speed.label}',
      (tester) async {
        screen(tester, const Size(390, 844));
        const program = 'Cu PAl 2 D Md';
        final a = Attempt(Level.conservatory, marks(program));
        final reference = run(Level.conservatory, program);
        await tester.pumpWidget(
          MaterialApp(
            home: Room(initial: a, settings: GameSettings(), onAttempt: (_) {}),
          ),
        );
        await tester.pumpAndSettle();
        await cycleTo(tester, speed);
        List<Rect> slots() => [
          for (var i = 1; i <= 6; i++)
            tester.getRect(
              find.descendant(
                of: find.bySemanticsLabel(RegExp('Edit glyph $i')),
                matching: find.byType(Mark),
              ),
            ),
        ];
        final idle = slots();
        await tester.tap(find.bySemanticsLabel('Release Nib'));
        await tester.pump();
        await tester.pump(Duration(microseconds: 840000 ~/ speed.quarters));
        expect(a.interactions, isNotEmpty);
        expect(slots(), idle);
        final flame = tester.getRect(find.byType(AnimatedScale));
        final bead = tester.getRect(find.byType(CargoBead));
        expect(bead.center.dx, closeTo(flame.center.dx, .01));
        expect(bead.top, greaterThanOrEqualTo(flame.top + .74 * flame.height));
        expect(bead.bottom, lessThanOrEqualTo(flame.bottom + .01));
        double blend() => tester.widget<Chamber>(find.byType(Chamber)).blend;
        final fraction = blend();
        expect(fraction, inExclusiveRange(0, 1));
        await tester.tap(find.bySemanticsLabel('Pause'));
        await tester.pumpAndSettle();
        expect(blend(), fraction);
        await tester.tap(find.bySemanticsLabel('Resume'));
        await tester.pump();
        expect(blend(), fraction);
        for (var i = 0; i < 160 && a.outcome == null; i++) {
          await tester.pump(const Duration(milliseconds: 500));
        }
        expect(a.outcome, Outcome.escaped);
        expect(a.escapedThrough, reference.escapedThrough);
        expect(a.step, reference.step);
        expect(a.remaining, reference.remaining);
        expect(a.cargo?.mass, reference.cargo?.mass);
        expect(a.waters.map((b) => b.gap), reference.waters.map((b) => b.gap));
        await tester.pumpAndSettle();
      },
    );
  }

  for (final size in const [Size(390, 844), Size(1180, 820)]) {
    testWidgets('play only rebuilds the moving parts at $size', (tester) async {
      screen(tester, size);
      final a = Attempt(Level.siphon, programs[Level.siphon]!.first);
      await tester.pumpWidget(
        MaterialApp(
          home: Room(settings: GameSettings(), initial: a, onAttempt: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Release Nib'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 17));

      final rebuilt = <Type, int>{};
      debugOnRebuildDirtyWidget = (element, _) => rebuilt.update(
        element.widget.runtimeType,
        (n) => n + 1,
        ifAbsent: () => 1,
      );
      final step = a.step;
      try {
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 17));
        }
      } finally {
        debugOnRebuildDirtyWidget = null;
      }
      expect(a.step, greaterThan(step));
      expect(a.outcome, isNull);
      expect(rebuilt[Chamber], 20);
      for (final still in [Room, HelpAndSettings, ControlBand, EraseButton]) {
        expect(rebuilt[still], isNull, reason: '$still');
      }

      // The reserve meter still follows the run.
      expect(
        find.bySemanticsLabel(
          '${a.form.resource} reserve ${amount(a.reserve)}',
        ),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
    });
  }
}
