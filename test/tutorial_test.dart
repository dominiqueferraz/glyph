import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/completion_mark.dart';
import 'package:glyph/drawing_pad.dart';
import 'package:glyph/main.dart';
import 'package:glyph/tutorial.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial_bubble.dart';

import 'widget_test.dart' show game, screen;

void main() {
  for (final (level, target) in [
    (Level.kindling, Property.flammable),
    (Level.thinGlass, Property.meltable),
  ]) {
    testWidgets('assemble and replay ${level.title} on a small phone', (
      tester,
    ) async {
      screen(tester, const Size(320, 568));
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(const GlyphApp());
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(LevelBook.group(level)));
      await tester.tap(find.text(LevelBook.group(level)));
      await tester.pumpAndSettle();
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      final bubble = find.byType(TutorialBubble);
      Rect prompt(String label) {
        final message = find.byWidgetPredicate(
          (w) => w is TutorialBubble && w.label == label,
        );
        expect(message, findsOneWidget);
        final rect = tester.getRect(message);
        expect(
          const Rect.fromLTWH(0, 0, 320, 568).contains(rect.center),
          isTrue,
        );
        return rect;
      }

      await tap(find.text(level.title));
      final slot = find.bySemanticsLabel(RegExp('Edit glyph 1'));
      expect(
        prompt('Add a glyph').center.dx,
        closeTo(tester.getCenter(slot).dx, .01),
      );
      await tap(slot);
      final pad = find.byType(DrawingPad);
      expect(
        prompt('Draw a vertical wave').bottom,
        lessThan(tester.getRect(pad).top),
      );
      expect(tester.widget<DrawingPad>(pad).lines, isEmpty);
      await tap(pad);
      expect(
        prompt('Undo').center.dx,
        closeTo(tester.getCenter(find.byTooltip('Undo')).dx, .01),
      );
      await tap(find.byTooltip('Undo'));
      expect(tester.widget<DrawingPad>(pad).lines, isEmpty);
      await tap(find.text('Assemble'));
      for (final choice in ['Give', target.label, 'Ahead']) {
        prompt('Choose $choice');
        await tap(find.text(choice));
      }
      await tap(find.text('Draw'));
      expect(tester.widget<DrawingPad>(pad).lines, isEmpty);
      await tap(find.text('Assemble'));
      await tap(find.byTooltip('Erase glyph'));
      prompt('Choose Give');
      await tap(find.byTooltip('Undo'));
      expect(
        prompt('Save').right,
        lessThan(tester.getRect(find.byTooltip('Confirm spell')).left),
      );
      await tap(find.byTooltip('Confirm spell'));
      expect(bubble, findsOneWidget);
      expect(find.byTooltip('Release Nib').hitTestable(), findsOneWidget);
      final run = game(tester);
      expect(run.marks.single.parts, (
        action: HeatAction.give,
        target: target,
        source: null,
        reach: Spell.ahead,
      ));
      await tap(slot);
      await tap(find.text('Draw'));
      await tap(find.byTooltip('Confirm spell'));
      expect(find.byType(DrawingPad), findsOneWidget);
      await tap(find.byTooltip('Cancel changes'));
      expect(game(tester), same(run));
      await tester.tap(find.byTooltip('Release Nib'));
      await tester.pump();
      prompt('Ahead checks the next barrier');
      for (var i = 0; i < 150 && run.casts.isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final material = level == Level.kindling ? 'timber' : 'glass';
      prompt('Nib → $material · 4 heat');
      expect(find.textContaining('4 of '), findsOneWidget);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      prompt('Nib → $material · 4 heat');
      await tester.tap(find.byTooltip('Resume'));
      await tester.pump();
      for (var i = 0; i < 40 && run.casts.isNotEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(run.reaction, isNotNull);
      prompt(run.reaction!.title);
      if (level == Level.kindling) {
        expect(find.text('Three pulses lit the timber'), findsOneWidget);
      }
      await tester.pumpAndSettle();
      expect(run.outcome, Outcome.escaped);
      expect(bubble, findsNothing);
      await tap(find.text('Retry'));
      expect(bubble, findsOneWidget);
      expect(game(tester).marks.single, same(run.marks.single));
      expect(find.byType(CompletionMark), findsOneWidget);
      await tester.tap(find.byTooltip('Release Nib'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text(level.title));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Resume ${level.title}, complete'),
        findsOneWidget,
      );
      await tap(find.text(level.title));
      expect(find.byType(CompletionMark), findsOneWidget);
      expect(find.byTooltip('Resume'), findsOneWidget);
    }, variant: TargetPlatformVariant.mobile());
  }

  testWidgets('The Siphon suggests the other barrier in either slot', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await tester.pumpWidget(const GlyphApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(LevelBook.group(Level.siphon)));
    await tester.tap(find.text(LevelBook.group(Level.siphon)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tester.ensureVisible(find.text(Level.siphon.title));
    await tester.pumpAndSettle();
    await tap(find.text(Level.siphon.title));
    expect(find.text('Combine two glyphs'), findsOneWidget);
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 2')));
    expect(find.text('Draw a horizontal wave'), findsOneWidget);
    await tap(find.text('Assemble'));
    for (final choice in ['Transfer', 'Hot', 'Liquid', 'Nearby']) {
      expect(find.text('Choose $choice'), findsOneWidget);
      await tap(find.text(choice));
    }
    expect(find.text('Move heat from Hot to Liquid'), findsOneWidget);
    await tap(find.byTooltip('Confirm spell'));
    expect(find.text('Add a second glyph'), findsOneWidget);
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    expect(find.text('Draw a vertical wave'), findsOneWidget);
    await tap(find.text('Assemble'));
    for (final choice in [
      'Action',
      'Give',
      'Target',
      'Meltable',
      'Reach',
      'Nearby',
    ]) {
      await tap(find.text(choice));
    }
    expect(find.textContaining('Nearby shares'), findsOneWidget);
    await tap(find.byTooltip('Confirm spell'));
    expect(find.text('Nib tries glyphs from left to right'), findsOneWidget);
  });

  testWidgets('The Siphon points back to the reversed slot', (tester) async {
    screen(tester, const Size(390, 844));
    await tester.pumpWidget(const GlyphApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(LevelBook.group(Level.siphon)));
    await tester.tap(find.text(LevelBook.group(Level.siphon)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tester.ensureVisible(find.text(Level.siphon.title));
    await tester.pumpAndSettle();
    await tap(find.text(Level.siphon.title));
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    for (final label in [
      'Assemble',
      'Action',
      'Transfer',
      'Source',
      'Liquid',
      'Target',
      'Hot',
      'Reach',
      'Ahead',
    ]) {
      await tap(find.text(label));
    }
    expect(find.text('Set From to Hot and To to Liquid.'), findsOneWidget);
    await tap(find.byTooltip('Confirm spell'));
    expect(find.text('Glyph 1 · Liquid → Hot'), findsOneWidget);
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 2')));
    expect(find.text('Draw a vertical wave'), findsOneWidget);
    await tap(find.byTooltip('Cancel changes'));
    await tap(find.byTooltip('Release Nib'));
    expect(game(tester).step, 0);
    expect(find.text('Nib can’t get through.'), findsOneWidget);
    await tap(find.text('Edit glyph'));
    expect(find.text('From Liquid'), findsOneWidget);
    expect(find.text('To Hot'), findsOneWidget);
    for (final label in ['From Liquid', 'Hot', 'To Hot', 'Liquid']) {
      await tap(find.text(label));
    }
    await tap(find.byTooltip('Confirm spell'));
    expect(find.text('Add a second glyph'), findsOneWidget);
    expect(find.text('Give · Meltable'), findsOneWidget);
  }, variant: TargetPlatformVariant.mobile());

  test('a reversed transfer or taking water cannot satisfy the lesson', () {
    for (final level in [Level.firstLight, Level.siphon]) {
      final target = level.examples.first.target;
      final reversed = Inscription.assembled((
        action: HeatAction.transfer,
        source: target,
        target: Property.hot,
        reach: Spell.ahead,
      ));
      final run = Attempt(level, [
        const Inscription.empty(),
        reversed,
        Inscription.assembled((
          action: HeatAction.take,
          source: null,
          target: target,
          reach: Spell.ahead,
        )),
      ]);
      expect(run.ready.title, 'Glyph 2 · ${target.label} → Hot');
      expect(run.ready.detail, 'Set From to Hot and To to ${target.label}.');
      expect(run.repairSlot, 1);
      expect(run.missingExamples(1).first.action, HeatAction.transfer);
      if (level == Level.siphon) {
        expect(run.missingExamples(0).first.target, Property.meltable);
      }
      expect(run.checkRelease(), isTrue);
    }
  });

  test('four successful slots all appear in pass order', () {
    final run = Attempt(
      Level.siphon,
      List.filled(
        4,
        const Inscription.assembled((
          action: HeatAction.give,
          source: null,
          target: Property.liquid,
          reach: Spell.nearby,
        )),
      ),
    );
    while (run.casts.isEmpty && run.step < 1200 && run.outcome == null) {
      run.advance();
    }
    expect(run.casts.map((cast) => cast.rule), run.program);
    expect(run.pulseLesson.title, matches(r'Glyph 1 .*Glyph 2 '));
    expect(run.pulseLesson.detail, matches(r'Glyph 3 .*Glyph 4 '));
  });

  test('Nearby explains a split, then the result of burning the gate', () {
    final run = Attempt(Level.firstLight, [
      const Inscription.assembled((
        action: HeatAction.transfer,
        source: Property.hot,
        target: Property.flammable,
        reach: Spell.nearby,
      )),
    ]);
    while (run.casts.isEmpty && run.outcome == null && run.step < 1200) {
      run.advance();
    }
    expect(run.casts.single.transfers, hasLength(3));
    expect(run.pulseLesson.title, contains('3 cells'));
    expect(run.pulseLesson.detail, contains('splits one pulse'));
    while (run.outcome == null && run.step < 3000) {
      run.advance();
    }
    expect(run.reaction?.title, contains('caught fire'));
  });

  for (final level in [Level.firstLight, Level.siphon]) {
    test('${level.title} explains the actual giver, recipient and slot', () {
      final first = level.examples.first;
      final second = level.examples.last;
      final run = Attempt(level, [
        if (level == Level.siphon)
          Inscription.assembled((
            action: second.action,
            source: null,
            target: second.target,
            reach: Spell.ahead,
          )),
        Inscription.assembled((
          action: first.action,
          source: first.source,
          target: first.target,
          reach: level == Level.firstLight ? Spell.upRight : Spell.downRight,
        )),
      ]);
      final events = <String>{};
      while (run.outcome == null && run.step < 30 * HeatEngine.hz) {
        run.advance();
        if (run.step % HeatEngine.beat == 0 && run.casts.isNotEmpty) {
          events.add(run.pulseLesson.title);
        }
      }
      expect(run.outcome, Outcome.escaped);
      if (level == Level.firstLight) {
        expect(events, contains('lava → timber · 4 heat'));
      } else {
        expect(events.first, 'Glyph 2 · lava → water · 4 heat');
        expect(events, contains('Glyph 1 · Nib → glass · 4 heat'));
      }
    });
  }
}
