import 'lesson_routes.dart';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/completion_mark.dart';
import 'package:glyph/drawing_pad.dart';
import 'package:glyph/main.dart';
import 'package:glyph/glyph.dart';
import 'package:glyph/tutorial.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial_bubble.dart';

import 'widget_test.dart' show game, screen;

void main() {
  testWidgets('control labels use the tutorial bubble theme', (tester) async {
    await tester.pumpWidget(const GlyphApp());
    await tester.pumpAndSettle();
    await tester.longPress(find.byTooltip('Settings'));
    await tester.pump(const Duration(milliseconds: 250));
    final label = find.text('Settings');
    final theme = TutorialBubble.tooltipTheme;
    expect(tester.widget<Text>(label).style, theme.textStyle);
    expect(
      find.ancestor(
        of: label,
        matching: find.byWidgetPredicate(
          (w) => w is Container && w.decoration == theme.decoration,
        ),
      ),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
  });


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
      if (level == Level.kindling) await tap(find.text('Continue'));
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
      final sign = tester.widget<Mark>(
        find.descendant(of: bubble, matching: find.byType(Mark)),
      );
      expect(sign.layer, 0);
      expect(sign.parts!.action, HeatAction.give);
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
        prompt(
          choice == 'Give'
              ? 'Choose an action'
              : choice == 'Ahead'
              ? 'Choose a reach'
              : 'Choose a target',
        );
        await tap(find.text(choice));
      }
      await tap(find.text('Draw'));
      expect(tester.widget<DrawingPad>(pad).lines, isEmpty);
      await tap(find.text('Assemble'));
      await tap(find.byTooltip('Erase glyph'));
      prompt('Choose an action');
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
      prompt('Nib gives heat to $material');
      final combined = run.pulseLesson.detail;
      expect(combined, contains(level == Level.kindling ? 'ash' : 'drains'));
      expect(find.text(combined), findsOneWidget);
      expect(run.pulseLesson.detail, isNot(matches(r'[0-9]')));
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      prompt('Nib gives heat to $material');
      await tester.tap(find.byTooltip('Resume'));
      await tester.pump();
      for (var i = 0; i < 40 && run.casts.isNotEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(run.reaction, isNotNull);
      for (var i = 0; i < 12; i++) {
        prompt('Nib gives heat to $material');
        expect(find.text(combined), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      prompt(run.reaction!.title);
      if (level == Level.kindling) {
        expect(find.text('The timber caught fire'), findsOneWidget);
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

  testWidgets('The Siphon explains saved glyphs after editing', (tester) async {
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
    expect(find.text(Level.siphon.introduction.detail), findsOneWidget);
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 2')));
    expect(find.text('Draw a horizontal wave'), findsOneWidget);
    await tap(find.text('Assemble'));
    for (final choice in ['Transfer', 'Hot', 'Liquid', 'Nearby']) {
      expect(
        find.text(switch (choice) {
          'Transfer' => 'Choose an action',
          'Hot' => 'Choose a source',
          'Liquid' => 'Choose a target',
          _ => 'Choose a reach',
        }),
        findsOneWidget,
      );
      await tap(find.text(choice));
    }
    expect(find.text('Move heat from Hot to Liquid'), findsOneWidget);
    await tap(find.byTooltip('Confirm spell'));
    expect(find.text('Move heat from Hot to Liquid'), findsOneWidget);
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
    expect(find.text('Nearby shares a pulse across matches.'), findsOneWidget);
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
    expect(find.text('Move heat from Liquid to Hot'), findsOneWidget);
    await tap(find.byTooltip('Confirm spell'));
    expect(find.text('Move heat from Liquid to Hot'), findsOneWidget);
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
    expect(find.text('Move heat from Hot to Liquid'), findsOneWidget);
    expect(find.textContaining('Try '), findsNothing);
  }, variant: TargetPlatformVariant.mobile());

  test('alternative casts are described without prescribing a solution', () {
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
      expect(run.ready.title, 'Nib tries glyphs from left to right');
      expect(run.instructions[1]!.source, target);
      expect(run.checkRelease(), isTrue);
    }
  });

  Attempt repeatedCasts(int count) {
    final run = Attempt(
      Level.siphon,
      List.filled(
        count,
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
    return run;
  }

  test('identical casts share a caption', () {
    final run = repeatedCasts(2);
    expect(run.pulseLesson.title, 'Nib gives heat to nearby matches');
    expect(run.pulseLesson.detail, 'Both glyphs fired on the same beat.');
  });

  test('a long sequence explains the effect of cast order', () {
    final run = repeatedCasts(4);
    expect(run.pulseLesson.title, 'Glyphs act in order');
    expect(run.pulseLesson.detail, isNot(matches(r'[0-9]')));
  });

  for (final speed in [1, 4]) {
    test('The Siphon groups only rapid transfers at $speed×', () {
      final run = Attempt(Level.siphon, [
        for (final rule in Level.siphon.examples)
          Inscription.assembled((
            action: rule.action,
            source: rule.source,
            target: rule.target,
            reach: rule.reach,
          )),
      ]);
      final lesson = PlaybackLesson();
      final titles = <String>[];
      while (run.outcome == null && run.step < 30 * HeatEngine.hz) {
        run.advance();
        if (run.step % HeatEngine.beat != 0) continue;
        lesson.elapse(Duration(milliseconds: 200 ~/ speed));
        if (run.casts.isEmpty) continue;
        lesson.cast(run);
        final title = run.pulseLesson.title;
        if (titles.lastOrNull != title) titles.add(title);
        if (titles.length == 2) {
          expect(
            lesson.guidance(run),
            speed == 4 ? (title: titles.first, detail: title) : run.pulseLesson,
          );
        }
      }
      expect(titles.length, greaterThanOrEqualTo(2));
      expect(run.outcome, Outcome.escaped);
    });
  }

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
    expect(run.pulseLesson.title, contains('nearby matches'));
    expect(run.pulseLesson.detail, contains('shares the pulse'));
    while (run.outcome == null && run.step < 3000) {
      run.advance();
    }
    expect(run.reaction?.title, contains('caught fire'));
  });

  for (final level in [Level.firstLight, Level.siphon]) {
    test('${level.title} explains the actual giver and recipient', () {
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
        expect(events, contains('lava supplies heat to timber'));
      } else {
        expect(events.first, 'lava supplies heat to water');
        expect(events, contains('Nib gives heat to glass'));
      }
    });
  }
}
