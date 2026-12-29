import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/drawing_pad.dart';
import 'package:glyph/glyph.dart';
import 'package:glyph/recognizer.dart';
import 'package:glyph/main.dart';
import 'package:glyph/shaft.dart';
import 'package:material_ui/material_ui.dart' show Material;

import 'freehand.dart';
import 'widget_test.dart' show open, screen, game;

void main() {
  testWidgets(
    'a recognised sign pulses above a fixed pad and restores the wrapped hint',
    (tester) async {
      screen(tester, const Size(320, 568));
      await open(tester, compose: false);
      await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
      await tester.pumpAndSettle();
      final pad = find.byType(DrawingPad);
      final rect = tester.getRect(pad);
      final detail = find.textContaining('Transfer moves heat between cells');
      expect(tester.getSize(detail).height, greaterThan(30));
      final stroke = wideTransfer[GlyphStroke.hot]!;
      Offset map(Offset p) =>
          rect.center + (p - const Offset(640, 262)) * (rect.width / 1125);
      final pen = await tester.startGesture(map(stroke.first));
      for (final point in stroke.skip(1)) {
        await pen.moveTo(map(point));
      }
      await pen.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.getBottomLeft(find.text('Hot')).dy, lessThan(rect.top));
      expect(tester.widget<DrawingPad>(pad).emphasis, 1);
      expect(tester.getRect(pad), rect);
      await tester.pumpAndSettle();
      expect(find.text('Hot'), findsNothing);
      expect(tester.widget<DrawingPad>(pad).emphasis, 0);
      expect(tester.getRect(pad), rect);
    },
  );

  for (final level in [Level.firstLight, Level.siphon]) {
    testWidgets(
      '${level.title} identifies and repairs an incomplete Transfer',
      (tester) async {
        screen(tester, const Size(390, 844));
        await tester.pumpWidget(const GlyphApp());
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(LevelBook.group(level)));
        await tester.tap(find.text(LevelBook.group(level)));
        await tester.pumpAndSettle();
        Future<void> tap(Finder finder) async {
          await tester.tap(finder);
          await tester.pumpAndSettle();
        }

        final pad = find.byType(DrawingPad);
        Future<void> draw(List<Offset> points) async {
          final centre = tester.getCenter(pad);
          final pen = await tester.startGesture(centre + points.first);
          for (final point in points.skip(1)) {
            await pen.moveTo(centre + point);
          }
          await pen.up();
          await tester.pumpAndSettle();
        }

        await tester.ensureVisible(find.text(level.title));
        await tester.pumpAndSettle();
        await tap(find.text(level.title));
        final water = level == Level.siphon;
        if (water) {
          await tap(find.bySemanticsLabel(RegExp('Edit glyph 2')));
          await draw(const [
            Offset(0, -63),
            Offset(66, 3),
            Offset(0, 70),
            Offset(-66, 3),
            Offset(0, -63),
          ]);
          expect(find.text('Draw a vertical wave'), findsOneWidget);
          await draw(liquidAhead[GlyphStroke.give]!);
          await draw(transferAhead[GlyphStroke.ahead]!);
          expect(find.text('Save'), findsNothing);
          await tap(find.bySemanticsLabel('Confirm spell'));
          expect(
            find.text('Nib gives heat to meltable material'),
            findsOneWidget,
          );
          expect(game(tester).instructions[1]!.target, Property.meltable);
        }

        await tap(find.bySemanticsLabel(RegExp('Edit glyph 4')));
        expect(
          find.textContaining('Transfer moves heat between cells'),
          findsOneWidget,
        );
        await draw(transferAhead[GlyphStroke.transfer]!);
        await draw(
          transferAhead[water ? GlyphStroke.liquid : GlyphStroke.flammable]!,
        );
        await draw(nearbyCircle);
        expect(find.text('Transfer moves heat'), findsOneWidget);
        await tap(find.bySemanticsLabel('Confirm spell'));
        expect(find.text('Check the drawing'), findsOneWidget);
        expect(find.textContaining('source on the left'), findsOneWidget);
        await tap(find.bySemanticsLabel('Release Nib'));
        expect(game(tester).step, greaterThan(0));
        expect(find.text('Nib couldn’t read the drawing.'), findsOneWidget);
        await tap(find.text('Edit glyph'));
        expect(tester.widget<DrawingPad>(pad).lines, hasLength(3));
        await draw(transferAhead[GlyphStroke.hot]!);
        expect(find.text('Save'), findsNothing);
        await tap(find.bySemanticsLabel('Confirm spell'));
        final run = game(tester);
        expect(run.instructions.last!.source, Property.hot);
        expect(run.instructions.last!.reach, Spell.nearby);
        await tap(find.bySemanticsLabel('Release Nib'));
        expect(run.outcome, Outcome.escaped);
      },
      variant: TargetPlatformVariant.mobile(),
    );
  }

  testWidgets('a shallow wave transfers lava heat in First Light', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await open(tester, compose: false);
    await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    await tester.pumpAndSettle();
    final centre = tester.getCenter(find.byType(DrawingPad));
    Future<void> draw(List<Offset> points) async {
      final pen = await tester.startGesture(centre + points.first);
      for (final point in points.skip(1)) {
        await pen.moveTo(centre + point);
      }
      await pen.up();
      await tester.pumpAndSettle();
    }

    expect(find.text('Draw a horizontal wave'), findsOneWidget);
    await draw([
      for (var i = 0; i <= 48; i++)
        Offset(72 - i * 3.0, -42 + 11 * math.sin(4 * math.pi * i / 48)),
    ]);
    expect(find.text('Transfer moves heat'), findsOneWidget);
    await draw(const [
      Offset(-85, 55),
      Offset(-50, -5),
      Offset(-15, 55),
      Offset(-85, 55),
    ]);
    await draw([
      for (var i = 0; i <= 6; i++) Offset(12 + 12.0 * i, i.isEven ? 45 : 20),
    ]);
    await draw(nearbyCircle);
    await tester.tap(find.bySemanticsLabel('Confirm spell'));
    await tester.pumpAndSettle();
    expect(game(tester).program.single.action, HeatAction.transfer);
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    await tester.pumpAndSettle();
    expect(game(tester).outcome, Outcome.escaped);
  }, variant: TargetPlatformVariant.mobile());

  testWidgets(
    'Transfer requires an explicit source and saves both ends independently',
    (tester) async {
      screen(tester, const Size(320, 568));
      await open(tester, compose: false);
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      final edit = find.bySemanticsLabel(RegExp('Edit glyph 1'));
      await tap(edit);
      for (final text in [
        'Assemble',
        'Action',
        'Transfer',
        'Reach',
        'Nearby',
        'Target',
        'Meltable',
      ]) {
        await tap(find.text(text));
      }
      final confirm = find.bySemanticsLabel('Confirm spell');
      expect(
        tester
            .widget<ActionButton>(
              find.ancestor(of: confirm, matching: find.byType(ActionButton)),
            )
            .onTap,
        isNull,
      );
      // The only missing part is Source, even though Reach was set first.
      expect(find.text('To Meltable'), findsOneWidget);
      expect(find.text('Nearby'), findsOneWidget);
      for (final text in ['Hot', 'From Hot', 'Liquid']) {
        await tap(find.text(text));
      }
      await tap(find.bySemanticsLabel('Undo'));
      expect(find.text('From Hot'), findsOneWidget);
      await tap(find.text('From Hot'));
      await tap(find.text('Liquid'));
      await tap(confirm);
      final mark = game(tester).marks.first;
      expect(mark.parts, (
        action: HeatAction.transfer,
        source: Property.liquid,
        target: Property.meltable,
        reach: Spell.nearby,
      ));
      expect(mark.label, contains('Liquid → Meltable'));
      expect(
        tester
            .widget<Mark>(
              find.descendant(of: edit, matching: find.byType(Mark)),
            )
            .parts,
        mark.parts,
      );
      await tap(edit);
      for (final text in ['To Meltable', 'Flammable', 'Transfer', 'Give']) {
        await tap(find.text(text));
      }
      expect(find.text('From Liquid'), findsNothing);
      await tap(confirm);
      expect(game(tester).marks.first.parts, (
        action: HeatAction.give,
        source: null,
        target: Property.flammable,
        reach: Spell.nearby,
      ));
    },
  );

  testWidgets(
    'action, target and reach stay independent through undo and save',
    (tester) async {
      screen(tester, const Size(390, 844));
      await open(tester, compose: false);
      final edit = find.bySemanticsLabel(RegExp('Edit glyph 1'));
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(edit);
      for (final text in [
        'Assemble',
        'Action',
        'Give',
        'Reach',
        'Nearby',
        'Target',
        'Liquid',
      ]) {
        await tap(find.text(text));
      }
      expect(find.text('Give'), findsOneWidget);
      await tap(find.text('Give'));
      for (final action in HeatAction.values) {
        expect(find.text(action.label), findsOneWidget);
      }
      await tap(find.text('Transfer'));
      expect(find.text('Source'), findsOneWidget);
      expect(find.text('To Liquid'), findsOneWidget);
      expect(find.text('Nearby'), findsOneWidget);
      await tap(find.bySemanticsLabel('Undo'));
      expect(find.text('Give'), findsOneWidget);
      for (final text in ['Liquid', 'Hot', 'Give', 'Take']) {
        await tap(find.text(text));
      }
      await tap(find.bySemanticsLabel('Confirm spell'));
      final mark = game(tester).marks.first;
      expect(mark.parts, (
        action: HeatAction.take,
        source: null,
        target: Property.hot,
        reach: Spell.nearby,
      ));
      expect(
        tester
            .widget<Mark>(
              find.descendant(of: edit, matching: find.byType(Mark)),
            )
            .parts,
        mark.parts,
      );
      await tap(edit);
      for (final text in ['Take', 'Hot', 'Nearby']) {
        expect(find.text(text), findsOneWidget);
      }
    },
  );

  testWidgets(
    'ink spans the full toolbar width and can be erased at the edge',
    (tester) async {
      screen(tester, const Size(430, 932));
      await open(tester, compose: false);
      final slot = find.bySemanticsLabel(RegExp('Edit glyph 1'));
      await tester.tap(slot);
      await tester.pumpAndSettle();
      final pad = find.byType(DrawingPad);
      final bounds = tester.getRect(pad);
      final start = bounds.centerLeft + const Offset(5, 0);
      final end = bounds.centerRight - const Offset(5, 0);
      final pen = await tester.startGesture(start);
      await pen.moveTo(end);
      await pen.up();
      await tester.pump();
      final points = tester.widget<DrawingPad>(pad).lines.single.points;
      expect(points.first.dx, closeTo(300 - points.last.dx, .01));
      expect(points.first.dy, closeTo(150, .01));
      expect(points.last.dy, closeTo(150, .01));
      await tester.tap(find.bySemanticsLabel('Confirm spell'));
      await tester.pumpAndSettle();
      await tester.tap(slot);
      await tester.pumpAndSettle();
      await tester.longPressAt(end);
      await tester.pumpAndSettle();
      expect(tester.widget<DrawingPad>(pad).lines, isEmpty);
    },
  );

  testWidgets(
    'long press removes one stroke and Undo restores its original layer',
    (tester) async {
      screen(tester, const Size(390, 844));
      await open(tester, compose: false);
      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      final slot = find.bySemanticsLabel(RegExp('Edit glyph 1'));
      await tap(slot);
      final pad = find.byType(DrawingPad);
      InkLines lines() => tester.widget<DrawingPad>(pad).lines;
      final centre = tester.getCenter(pad);
      Future<void> draw(Offset from, Offset to) async {
        final pen = await tester.startGesture(centre + from);
        await pen.moveTo(centre + to);
        await pen.up();
        await tester.pump();
      }

      await draw(const Offset(-85, 0), const Offset(85, 0));
      await draw(const Offset(0, -80), const Offset(0, 80));
      final original = lines();
      expect(original, hasLength(2));
      // Between recorded points, near the horizontal line.
      await tester.longPressAt(centre + const Offset(-40, 4));
      await tester.pumpAndSettle();
      expect(lines(), [original.last]);
      await tap(find.bySemanticsLabel('Undo'));
      expect(lines(), original);
      // Both lines cross here. Only the one on top should disappear.
      await tester.longPressAt(centre);
      await tester.pumpAndSettle();
      expect(lines(), [original.first]);
      await tester.longPressAt(centre + const Offset(0, 60));
      await tester.pumpAndSettle();
      expect(lines(), [original.first]);
      final gesture = await tester.startGesture(centre);
      await gesture.moveBy(const Offset(12, 0));
      await tester.pump(const Duration(seconds: 1));
      await gesture.moveBy(const Offset(80, 60));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(lines(), hasLength(2));
      expect(lines().first, same(original.first));
      await tap(find.bySemanticsLabel('Undo'));
      await tap(find.bySemanticsLabel('Undo'));
      expect(lines(), original);
      await tap(find.bySemanticsLabel('Confirm spell'));
      await tap(slot);
      await tester.longPressAt(centre);
      await tester.pumpAndSettle();
      expect(lines(), [original.first]);
      await tap(find.bySemanticsLabel('Cancel changes').last);
      expect(game(tester).marks.first.ink, original);
    },
  );

  testWidgets('the same hand-drawn strokes work in every order and direction', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await open(tester, compose: false);
    final slot = find.bySemanticsLabel(RegExp('Edit glyph 1'));
    final strokes = [
      const [
        Offset(0, 4),
        Offset(10, -6),
        Offset(15, -15),
        Offset(12, -24),
        Offset(-11, -43),
        Offset(-15, -52),
        Offset(-11, -61),
        Offset(0, -73),
      ],
      // Uneven peaks: the last valley is shallower than the first.
      const [
        Offset(-59, 32),
        Offset(-40, 3),
        Offset(-35, 2),
        Offset(-9, 25),
        Offset(9, -1),
        Offset(15, -2),
        Offset(34, 16),
        Offset(49, 7),
        Offset(53, 8),
        Offset(68, 22),
      ],
      [
        for (var i = 0; i <= 24; i++)
          Offset.fromDirection(math.pi + math.pi * i / 24, 110),
      ],
    ];
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    for (final order in [
      [0, 1, 2],
      [0, 2, 1],
      [1, 0, 2],
      [1, 2, 0],
      [2, 0, 1],
      [2, 1, 0],
    ]) {
      await tap(slot);
      final pad = find.byType(DrawingPad);
      final centre = tester.getCenter(pad);
      if (tester.widget<DrawingPad>(pad).lines.isNotEmpty) {
        await tap(find.bySemanticsLabel('Erase glyph'));
      }
      for (final (i, index) in order.indexed) {
        final points = i.isOdd ? strokes[index].reversed : strokes[index];
        final pen = await tester.startGesture(centre + points.first);
        for (final point in points.skip(1)) {
          await pen.moveTo(centre + point);
        }
        await pen.up();
      }
      await tester.pump();
      await tap(find.bySemanticsLabel('Confirm spell'));
      final glyph = game(tester).marks.first;
      expect(glyph.parts, (
        action: HeatAction.give,
        source: null,
        target: Property.flammable,
        reach: Spell.ahead,
      ), reason: '$order read as ${glyph.ink!.map((s) => s.symbol)}');
    }
  });

  testWidgets(
    'recognised ink stays coloured while editing an invalid glyph only',
    (tester) async {
      screen(tester, const Size(390, 844));
      await open(tester, compose: false);
      final slot = find.bySemanticsLabel(RegExp('Edit glyph 1'));
      await tester.tap(slot);
      await tester.pumpAndSettle();
      final centre = tester.getCenter(find.byType(DrawingPad));
      await tester.tapAt(centre);
      await tester.pump();
      final pen = await tester.startGesture(centre + const Offset(-30, 28));
      for (final pt in const [
        Offset(-19, 13),
        Offset(-10, 29),
        Offset(0, 12),
        Offset(11, 27),
        Offset(20, 11),
        Offset(30, 28),
      ]) {
        await pen.moveTo(centre + pt);
      }
      await tester.pump();
      Handwriting painter() {
        final pad = find.byType(DrawingPad);
        final canvas = find.descendant(
          of: pad.evaluate().isEmpty ? slot : pad,
          matching: find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is Handwriting,
          ),
        );
        return tester.widget<CustomPaint>(canvas).painter! as Handwriting;
      }

      final glowing = find.byWidgetPredicate(
        (w) => w is GlyphPulse && w.strength > 0,
      );
      expect(painter().lines, hasLength(1));
      expect(glowing, findsNothing);
      await pen.up();
      await tester.pump();
      final drawing = painter();
      expect(drawing.lines, hasLength(2));
      expect(drawing.strokeColor(drawing.lines.first), basalt);
      expect(drawing.strokeColor(drawing.lines.last), flammableInk);
      await tester.pump(const Duration(seconds: 3));
      expect(glowing, findsNothing);
      expect(painter().strokeColor(painter().lines.last), flammableInk);
      await tester.tap(find.bySemanticsLabel('Confirm spell'));
      await tester.pump();
      final saved = painter();
      expect(saved.strokeColor(saved.lines.first), paper);
      expect(saved.strokeColor(saved.lines.last), paper);
      expect(game(tester).program, isEmpty);
      await tester.pumpAndSettle();
      expect(glowing, findsNothing);
      await tester.tap(find.bySemanticsLabel('Release Nib'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(glowing, findsNothing);
      expect(painter().strokeColor(painter().lines.last), paper);
      expect(game(tester).casts, isEmpty);
      expect(tester.widget<Chamber>(find.byType(Chamber)).highlight, 0);
      await tester.pumpAndSettle();
      expect(find.textContaining('couldn’t read'), findsOneWidget);
      await tester.tap(find.text('Edit glyph'));
      await tester.pumpAndSettle();
      expect(painter().strokeColor(painter().lines.last), flammableInk);
      await tester.tap(find.bySemanticsLabel('Undo'));
      await tester.pumpAndSettle();
      expect(painter().lines.single.symbol, isNull);
    },
  );
  for (final size in [const Size(320, 568), const Size(430, 932)]) {
    testWidgets('keep arbitrary ink separate from assembly at $size', (
      tester,
    ) async {
      screen(tester, size);
      await open(tester, compose: false);
      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      final slot = find.bySemanticsLabel(RegExp('Edit glyph 1'));
      await tap(slot);
      final pad = find.byType(DrawingPad);
      final centre = tester.getCenter(pad);
      InkLines lines() => tester.widget<DrawingPad>(pad).lines;
      Future<void> draw(List<Offset> points, {bool cancel = false}) async {
        final gesture = await tester.startGesture(centre + points.first);
        for (final point in points.skip(1)) {
          await gesture.moveTo(centre + point);
          await tester.pump();
        }
        if (cancel) {
          await gesture.cancel();
        } else {
          await gesture.up();
        }
        await tester.pumpAndSettle();
      }

      final loop = [
        for (var i = 0; i <= 32; i++)
          Offset.fromDirection(i * math.pi / 16, 48),
      ];
      expect(
        find.descendant(of: pad, matching: find.byType(Mark)),
        findsNothing,
      );
      expect(find.text('Reach'), findsNothing);
      await draw(loop, cancel: true);
      expect(lines(), isEmpty);
      await draw(loop);
      await draw(const [
        Offset(-30, 28),
        Offset(-19, 13),
        Offset(-10, 29),
        Offset(0, 12),
        Offset(11, 27),
        Offset(20, 11),
        Offset(30, 28),
      ]);
      await draw(const [
        Offset(0, -28),
        Offset(-6, -21),
        Offset(-5, -17),
        Offset(6, -9),
        Offset(6, -5),
        Offset(0, 2),
      ]);
      await draw(const [Offset(-30, -30), Offset.zero, Offset(30, 30)]);
      final all = lines();
      expect(all, hasLength(4));
      void checkSheet() {
        final sheet = find.ancestor(
          of: find.text('Draw'),
          matching: find.byWidgetPredicate(
            (w) => w is Material && w.color == paper,
          ),
        );
        for (final control in [
          find.text('Assemble'),
          find.bySemanticsLabel('Undo'),
          find.bySemanticsLabel('Erase glyph'),
        ]) {
          expect(find.descendant(of: sheet, matching: control), findsOneWidget);
        }
        final footer = find.byType(ControlBand).last;
        expect(tester.widget<ControlBand>(footer).paperAbove, isTrue);
        expect(tester.getBottomLeft(sheet).dy, tester.getTopLeft(footer).dy);
      }

      checkSheet();
      await tap(find.text('Assemble'));
      checkSheet();
      expect(pad, findsNothing);
      expect(find.text('Target'), findsOneWidget);
      await tap(find.text('Action'));
      await tap(find.text('Give'));
      await tap(find.text('Draw'));
      expect(lines(), all);
      await tap(find.bySemanticsLabel('Confirm spell'));
      final invalid = game(tester);
      expect(invalid.program, isEmpty);
      expect(invalid.marks.first.ink, all);
      while (invalid.outcome == null && invalid.step < 1000) {
        invalid.advance();
        expect(invalid.casts, isEmpty);
      }
      expect(invalid.outcome, Outcome.stalled);
      expect(invalid.heat, 10);
      await tap(slot);
      expect(lines(), all);
      await tap(find.bySemanticsLabel('Erase glyph'));
      expect(lines(), isEmpty);
      await tap(find.bySemanticsLabel('Undo'));
      await tap(find.bySemanticsLabel('Undo'));
      expect(lines(), hasLength(3));
      await tap(find.bySemanticsLabel('Confirm spell'));
      expect(game(tester).spell, Spell.nearby);
      await tap(slot);
      await tap(pad);
      await tap(find.bySemanticsLabel('Cancel changes').last);
      expect(game(tester).marks.first.ink, hasLength(3));
    });
  }

  testWidgets('freehand heat, drop and arch stay recognised in either slot', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await tester.pumpWidget(const GlyphApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(LevelBook.group(Level.siphon)));
    await tester.tap(find.text(LevelBook.group(Level.siphon)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tester.ensureVisible(find.text(Level.siphon.title));
    await tester.pumpAndSettle();
    await tap(find.text(Level.siphon.title));
    final strokes = liquidAhead;
    final pad = find.byType(DrawingPad);
    for (final first in strokes.keys) {
      final rest = strokes.keys.where((s) => s != first);
      for (final slot in [1, 2]) {
        await tap(find.bySemanticsLabel(RegExp('Edit glyph $slot')));
        if (tester.widget<DrawingPad>(pad).lines.isNotEmpty) {
          await tap(find.bySemanticsLabel('Erase glyph'));
        }
        final centre = tester.getCenter(pad);
        final order = [first, ...slot == 1 ? rest : rest.toList().reversed];
        for (final (i, symbol) in order.indexed) {
          final points = strokes[symbol]!;
          final pen = await tester.startGesture(centre + points.first);
          for (final p in points.skip(1)) {
            await pen.moveTo(centre + p);
          }
          await pen.up();
          await tester.pump();
          final ink = tester.widget<DrawingPad>(pad).lines;
          expect(ink.map((s) => s.symbol), order.take(i + 1));
        }
        await tap(find.bySemanticsLabel('Confirm spell'));
        final mark = game(tester).marks[slot - 1];
        expect(mark.ink!.map((s) => s.symbol), order);
        expect(mark.compile()!.target, Property.liquid);
        expect(mark.reach, Spell.ahead);
      }
    }
  });

  testWidgets('either slot can hold the same target', (tester) async {
    screen(tester, const Size(390, 844));
    await tester.pumpWidget(const GlyphApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(LevelBook.group(Level.siphon)));
    await tester.tap(find.text(LevelBook.group(Level.siphon)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tester.ensureVisible(find.text(Level.siphon.title));
    await tester.pumpAndSettle();
    await tap(find.text(Level.siphon.title));
    for (final i in [2, 1]) {
      await tap(find.bySemanticsLabel(RegExp('Edit glyph $i')));
      for (final label in [
        'Assemble',
        'Target',
        'Flammable',
        'Action',
        'Give',
        'Reach',
        'Nearby',
      ]) {
        await tap(find.text(label));
      }
      await tap(find.bySemanticsLabel('Confirm spell'));
    }
    final run = game(tester);
    expect(run.program.map((r) => r.target), [
      Property.flammable,
      Property.flammable,
    ]);
    expect(run.instructions.first, isNot(same(run.instructions[1])));
  });

  testWidgets('only a real transfer flashes, then fades while paused', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await open(tester);
    Chamber chamber() => tester.widget<Chamber>(find.byType(Chamber));
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    await tester.pump();
    for (var i = 0; i < 80 && game(tester).casts.isEmpty; i++) {
      expect(chamber().highlight, 0);
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(game(tester).casts.single.transfers.keys, [game(tester).fuel[1]]);
    expect(chamber().highlight, greaterThan(0));
    await tester.tap(find.bySemanticsLabel('Pause'));
    await tester.pumpAndSettle();
    expect(chamber().highlight, 0);
  });
}
