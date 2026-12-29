import 'lesson_routes.dart';
import 'star_programs.dart' show starProgram;

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/drawing_pad.dart';
import 'package:glyph/glyph.dart';
import 'package:glyph/main.dart';
import 'package:glyph/recognizer.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial.dart';
import 'package:glyph/tutorial_bubble.dart';
import 'package:material_ui/material_ui.dart';

import 'deepworks_test.dart' show advance, marks;
import 'inscription_test.dart' show trace;
import 'widget_test.dart' show game, screen;

void main() {
  test('Assemble introduces each sign in campaign order', () {
    for (final (action, number) in <(GlyphAction, int)>[
      (HeatAction.give, 1),
      (HeatAction.take, 3),
      (HeatAction.transfer, 3),
      (PhysicalAction.push, 4),
      (PhysicalAction.wait1, 6),
      (PhysicalAction.wait2, 6),
      (PhysicalAction.wait3, 6),
      (PhysicalAction.pull, 8),
      (PhysicalAction.pickUp, 10),
      (PhysicalAction.drop, 12),
    ]) {
      for (final room in Level.campaign) {
        expect(
          room.introducesAction(action),
          room.number >= number,
          reason: '${room.title} $action',
        );
      }
    }
    for (final (target, number) in [
      (Property.flammable, 1),
      (Property.meltable, 2),
      (Property.hot, 3),
      (Property.liquid, 3),
      (Property.wetFlammable, 17),
      (Property.loose, 4),
      (Property.heavy, 4),
      (Property.looseOrHeavy, 4),
      (Property.looseWet, 65),
      (Property.looseElectrical, 110),
      (Property.charged, 101),
      (Property.chargeable, 101),
      (Property.pressurized, 151),
      (Property.refillable, 151),
    ]) {
      for (final room in Level.campaign) {
        expect(
          room.introducesTarget(target),
          room.number >= number,
          reason: '${room.title} $target',
        );
      }
    }
  });

  testWidgets('Cork Lift shows only taught signs even after later rooms', (
    tester,
  ) async {
    for (final replay in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            key: UniqueKey(),
            initial: Attempt(Level.corkLift),
            settings: GameSettings(
              completed: [
                if (replay) ...[Level.corkLift, Level.crossCurrent],
              ],
            ),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Assemble'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(Editor),
          matching: find.byIcon(Icons.arrow_back_rounded),
        ),
        findsNothing,
      );
      for (final label in ['Wait 1', 'Wait 2', 'Wait 3', 'Pull', 'Pick up']) {
        expect(find.text(label), findsNothing);
      }
      expect(find.text('Drop'), findsNothing);
      await tester.tap(find.text('Push'));
      await tester.pumpAndSettle();
      expect(find.text('Optional'), findsNothing);
      await tester.tap(find.text('Loose'));
      await tester.pumpAndSettle();
      final ahead = tester.getCenter(find.text('Ahead')).dy;
      final nearby = tester.getCenter(find.text('Nearby')).dy;
      final up = tester.getCenter(find.bySemanticsLabel('Up')).dy;
      expect(ahead, lessThan(nearby));
      expect(nearby, lessThan(up));
    }
  });

  testWidgets('room prompts explain mechanics without showing a glyph', (
    tester,
  ) async {
    screen(tester, const Size(320, 568));
    for (final level in [
      Level.spillway,
      Level.leak,
      Level.handoff,
      Level.priority,
      Level.graft,
    ]) {
      final run = Attempt(level);
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            key: ValueKey(level),
            initial: run,
            settings: GameSettings(),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final bubble = find.byType(TutorialBubble);
      expect(bubble, findsOneWidget);
      expect(
        find.descendant(of: bubble, matching: find.byType(Mark)),
        findsNothing,
      );
      await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')).first);
      await tester.pumpAndSettle();
      expect(
        bubble,
        [Level.spillway, Level.leak].contains(level)
            ? findsOneWidget
            : findsNothing,
      );
      if (level == Level.leak) {
        final sign = tester.widget<Mark>(
          find.descendant(of: bubble, matching: find.byType(Mark)),
        );
        expect(sign.layer, 1);
        expect(sign.slot, Property.wetFlammable);
      }
      expect(run.marks.every((mark) => mark.isEmpty), isTrue);
    }
  });

  for (final (level, strip) in [
    (Level.interval, 'PAl 2'),
    (Level.siphon, 'THLc Mx'),
    (Level.kickoff, 'Br Br Cr'),
    (Level.undercroft, 'Mx PAx'),
    (Level.falseTwin, 'PEx Pr 3'),
  ]) {
    testWidgets('${level.title} skips the lesson after earning its star', (
      tester,
    ) async {
      final settings = GameSettings();
      final run = Attempt(level, starProgram(strip));
      advance(run, 200);
      final result = settings.finish(run)!;
      expect(result.record.earned(level.routeLesson!.goal), isTrue);
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            initial: Attempt(level),
            settings: settings,
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TutorialBubble), findsNothing);
    });

    testWidgets('${level.title} teaches the alternate route on return', (
      tester,
    ) async {
      screen(tester, const Size(320, 568));
      final settings = GameSettings(completed: [level]);
      for (final expected in [findsOneWidget, findsNothing]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Room(
              key: UniqueKey(),
              initial: Attempt(level),
              settings: settings,
              onAttempt: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(level.routeLesson!.prompt.detail), expected);
        final bubble = find.byType(TutorialBubble);
        if (bubble.evaluate().isNotEmpty) {
          final rect = tester.getRect(bubble);
          expect(rect.intersect(const Rect.fromLTWH(0, 0, 320, 568)), rect);
          final slot = find.bySemanticsLabel(RegExp('Edit glyph 1')).first;
          expect(rect.overlaps(tester.getRect(slot)), isFalse);
        }
      }
    });

    testWidgets(
      '${level.title} keeps star goals separate and skips repeat lessons',
      (tester) async {
        screen(tester, const Size(390, 844));
        await tester.pumpWidget(const GlyphApp());
        await tester.pumpAndSettle();
        Future<void> tap(Finder target) async {
          await tester.ensureVisible(target);
          await tester.pumpAndSettle();
          await tester.tap(target);
          await tester.pumpAndSettle();
        }

        await tap(find.text(LevelBook.group(level)));
        await tap(find.text(level.title));
        final bubble = find.byType(TutorialBubble);
        final detail = level.routeLesson!.prompt.detail;
        expect(find.text(detail), findsNothing);
        await tap(find.bySemanticsLabel(RegExp('^Star goals,')));
        expect(find.textContaining(detail, findRichText: true), findsNothing);
        await tap(find.text('Close'));
        expect(find.text(detail), findsOneWidget);
        expect(bubble, findsOneWidget);
        await tap(find.bySemanticsLabel('Back to levels'));
        await tap(find.text(level.title));
        expect(bubble, findsNothing);
        await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')).first);
        expect(bubble, findsNothing);
      },
    );
  }

  testWidgets('Retry after earning a star stays on the first visit', (
    tester,
  ) async {
    final settings = GameSettings();
    await tester.pumpWidget(
      MaterialApp(
        home: Room(
          initial: Attempt(Level.interval, marks('Pl')),
          settings: settings,
          onAttempt: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    await tester.pumpAndSettle();
    expect(settings.isComplete(Level.interval), isTrue);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.byType(TutorialBubble), findsNothing);
  });

  test('later applications leave the player to use familiar signs', () {
    for (final level in [
      Level.elbow,
      Level.rainRoom,
      Level.wetFuse,
      Level.firstRime,
      Level.turnstile,
      Level.shortGust,
      Level.lastAnchor,
    ]) {
      expect(level.guided, isFalse, reason: level.title);
      expect(level.mechanicLesson, isNull, reason: level.title);
    }
    expect(
      Level.kickoff.routeLesson!.prompt.detail,
      contains('twice in one beat'),
    );
    expect(Level.campaign.where((l) => l.routeLesson != null), hasLength(5));
    expect(
      Level.campaign.where((l) => l.guided || l.mechanicLesson != null),
      hasLength(13),
    );
    final lessons = <String>{};
    for (final level in Level.campaign) {
      for (final lesson in [
        level.mechanicLesson,
        level.routeLesson?.prompt,
        if (level.guided) level.introduction,
      ].whereType<Prompt>()) {
        expect(lessons.add(lesson.title), isTrue, reason: level.title);
      }
    }
  });

  test('room guidance avoids quantities and recipes across the campaign', () {
    for (final level in Level.campaign) {
      for (final prompt in [
        level.mechanicLesson,
        level.routeLesson?.prompt,
        if (level.guided) level.introduction,
      ].whereType<Prompt>()) {
        expect(
          '${prompt.title} ${prompt.detail}',
          isNot(matches(r'[0-9¼½%]|Try |→')),
          reason: level.title,
        );
      }
    }
  });

  const lessons = {
    Level.corkLift: 'PAr',
    Level.interval: 'PAl 2',
    Level.drawbridge: 'LAc',
    Level.lastGrain: 'Cl',
    Level.spillway: 'Cz 2 D',
  };
  test('introductions are numbered levels in the same progression', () {
    expect(
      [
        for (final level in Level.values)
          if (level.physicalExamples.isNotEmpty)
            (level.index + 1, level.physicalExamples.last.action),
      ],
      [
        (15, PhysicalAction.push),
        (16, PhysicalAction.wait2),
        (18, PhysicalAction.pull),
        (20, PhysicalAction.pickUp),
        (22, PhysicalAction.drop),
      ],
    );
    expect(
      Level.values.firstWhere((level) => level.slotCount == 6),
      Level.counterweight,
    );
  });

  for (final entry in lessons.entries) {
    final level = entry.key;
    test('${level.title} example works in the ordinary simulation', () {
      final board = Attempt(level);
      final example = marks(entry.value);
      expect(board.program, isEmpty);
      expect(board.marks, hasLength(4));
      expect(level.physicalExamples, example.map((m) => m.parts));
      final run = Attempt(level, example);
      advance(run, 200);
      expect(run.outcome, Outcome.escaped);
      for (var i = 0; i < example.length; i++) {
        final missing = Attempt(
          level,
          [...example]..[i] = const Inscription.empty(),
        );
        advance(missing, 200);
        expect(
          missing.outcome,
          isNot(Outcome.escaped),
          reason: 'Without slot ${i + 1}',
        );
        expect(missing.repairSlot, i);
      }
    });
  }

  test('lowering the pool does not count as submerging the cork’s centre', () {
    final run = Attempt(Level.corkLift, marks('PA Cd'));
    advance(run, 30);
    final cork = run.art.keys.singleWhere((b) => run.art[b] == Appearance.cork);
    expect(cork.top, greaterThan(cork.initialRow + .5));
    expect(cork.top + .5, lessThan(run.waters.last.faceTop));
    final goal = run.starGoals(const StarRecord()).last;
    expect(goal.title, 'Lower the cork’s centre to the waterline');
    expect(goal.met, isFalse);
  });

  testWidgets('a saved action retires its drawing example across slots', (
    tester,
  ) async {
    for (final (level, code) in [
      (Level.interval, '2'),
      (Level.drawbridge, 'LAc'),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            key: ValueKey(level),
            initial: Attempt(level, marks(code)),
            settings: GameSettings(),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 2')).first);
      await tester.pumpAndSettle();
      expect(find.byType(TutorialBubble), findsNothing);
    }
  });

  testWidgets('physical tips leave the drawing pad unmarked', (tester) async {
    screen(tester, const Size(320, 568));
    for (final level in Level.campaign.where(
      (l) => l.physicalExamples.isNotEmpty,
    )) {
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            key: ValueKey(level),
            initial: Attempt(level),
            settings: GameSettings(),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final (i, _) in level.physicalExamples.indexed) {
        await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph ${i + 1}')));
        await tester.pumpAndSettle();
        final pad = find.byType(DrawingPad);
        expect(find.textContaining('Try '), findsNothing);
        final example = tester.widget<Mark>(
          find.descendant(
            of: find.byType(TutorialBubble),
            matching: find.byType(Mark),
          ),
        );
        expect(example.layer, 0);
        expect(example.parts!.action, level.newAction);
        expect(example.parts!.reach, isNull);
        expect(example.parts!.target, isNull);
        final surface = find
            .ancestor(of: pad, matching: find.byType(ClipRRect))
            .first;
        final paints = find.descendant(
          of: surface,
          matching: find.byType(CustomPaint),
        );
        expect(tester.widget<CustomPaint>(paints).painter, isA<Handwriting>());
        expect(tester.widget<DrawingPad>(pad).lines, isEmpty);
        await tester.tap(find.bySemanticsLabel('Cancel changes').last);
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('target lessons prompt only for a missing reach', (tester) async {
    screen(tester, const Size(320, 568));
    const choices = 'Add an arch, circle or arrow.';
    for (final (level, action, targets, label)
        in <(Level, GlyphAction, List<Property>, String?)>[
          (
            Level.corkLift,
            PhysicalAction.push,
            [Property.loose],
            'Draw an arch',
          ),
          (
            Level.drawbridge,
            PhysicalAction.pull,
            [Property.loose],
            'Draw an arrow',
          ),
          (
            Level.lastGrain,
            PhysicalAction.pickUp,
            [Property.loose],
            'Draw an arch',
          ),
          (Level.openCircuit, HeatAction.give, [Property.chargeable], choices),
          (Level.openCircuit, HeatAction.take, [Property.charged], choices),
          (Level.firstBreath, HeatAction.give, [Property.refillable], choices),
          (Level.firstBreath, HeatAction.take, [Property.pressurized], choices),
          (Level.airPocket, HeatAction.take, [Property.pressurized], null),
          (
            Level.leak,
            HeatAction.give,
            [Property.wet, Property.flammable],
            choices,
          ),
          (
            Level.crossCurrent,
            PhysicalAction.push,
            [Property.loose, Property.wet],
            choices,
          ),
          (
            Level.falseTwin,
            PhysicalAction.push,
            [Property.loose, Property.electrical],
            choices,
          ),
          (Level.interval, PhysicalAction.push, [Property.loose], null),
        ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            key: UniqueKey(),
            initial: Attempt(level),
            settings: GameSettings(),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')).first);
      await tester.pumpAndSettle();
      Future<void> draw(GlyphStroke symbol) async {
        final line = InkStroke(trace(symbol));
        expect(line.symbol, symbol, reason: level.title);
        tester.widget<DrawingPad>(find.byType(DrawingPad)).onStroke(line);
        await tester.pumpAndSettle();
      }

      final bubble = find.byType(TutorialBubble);
      await draw(action.stroke);
      for (final target in targets) {
        await draw(target.stroke);
      }
      if (label == null) {
        expect(bubble, findsNothing);
        continue;
      }
      final hint = tester.widget<TutorialBubble>(bubble);
      expect(hint.label, label, reason: level.title);
      if (level == Level.drawbridge) {
        expect((hint.example! as Mark).spell, Spell.downRight);
      }
      await draw(GlyphStroke.right);
      expect(bubble, findsNothing, reason: level.title);
      await tester.tap(find.bySemanticsLabel('Undo'));
      await tester.pumpAndSettle();
      expect(tester.widget<TutorialBubble>(bubble).label, label);
    }
  });

  testWidgets('drawing Push earns a completion mark for the numbered room', (
    tester,
  ) async {
    screen(tester, const Size(320, 568));
    final settings = GameSettings(lastLevel: Level.corkLift.name);
    await tester.pumpWidget(GlyphApp(settings: settings));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(LevelBook.group(Level.corkLift)));
    await tester.tap(find.text(LevelBook.group(Level.corkLift)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(Level.corkLift.title));
    await tester.tap(find.text(Level.corkLift.title));
    await tester.pumpAndSettle();
    expect(game(tester).level, Level.corkLift);
    expect(find.byType(TutorialBubble), findsOneWidget);
    expect(find.text('Push'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    await tester.pumpAndSettle();
    expect(find.text('Try Push · Right'), findsNothing);
    expect(tester.widget<DrawingPad>(find.byType(DrawingPad)).lines, isEmpty);
    final pad = tester.getRect(find.byType(DrawingPad));
    for (final (stroke, y, extent) in [
      (GlyphStroke.push, .64, .46),
      (GlyphStroke.loose, .66, .28),
      (GlyphStroke.ahead, .21, .25),
    ]) {
      final path = strokePath(stroke);
      final bounds = path.getBounds();
      final metric = path.computeMetrics().first;
      Offset point(int i) =>
          Offset(pad.center.dx, pad.top + pad.height * y) +
          (metric.getTangentForOffset(metric.length * i / 60)!.position -
                  bounds.center) *
              (pad.shortestSide * extent / bounds.longestSide);
      final gesture = await tester.startGesture(point(0));
      for (var i = 1; i <= 60; i++) {
        await gesture.moveTo(point(i));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      if (stroke == GlyphStroke.push) {
        final sign = tester.widget<Mark>(
          find.descendant(
            of: find.byType(TutorialBubble),
            matching: find.byType(Mark),
          ),
        );
        expect(sign.slot, Property.loose);
      } else if (stroke == GlyphStroke.loose) {
        final hint = tester.widget<TutorialBubble>(find.byType(TutorialBubble));
        expect(hint.label, 'Draw an arch');
        expect((hint.example! as Mark).spell, Spell.ahead);
        expect((hint.example! as Mark).layer, 2);
      } else {
        expect(find.byType(TutorialBubble), findsNothing);
      }
    }
    expect(find.bySemanticsLabel('Example matched'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Confirm spell'));
    await tester.pumpAndSettle();
    expect(game(tester).marks.first.ink, hasLength(3));
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(settings.completed, {Level.corkLift});
    expect(find.text('Level complete!'), findsOneWidget);
    await tester.tap(find.text('Levels'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Level.corkLift.title));
    await tester.pumpAndSettle();
    expect(game(tester).marks.first.ink, hasLength(3));
    expect(find.byType(DrawingPad), findsNothing);
  }, variant: TargetPlatformVariant.mobile());

  testWidgets(
    'Assemble teaches the three-step delivery in an ordinary four-slot level',
    (tester) async {
      screen(tester, const Size(320, 568));
      final settings = GameSettings();
      final original = Attempt(Level.spillway);
      var cached = original;
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            initial: original,
            settings: settings,
            onAttempt: (a) => cached = a,
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      expect(game(tester).marks, hasLength(4));
      for (final (i, mark) in marks('Cz 2 D').indexed) {
        await tap(find.bySemanticsLabel(RegExp('Edit glyph ${i + 1}')));
        expect(find.text('Try ${mark.label}'), findsNothing);
        await tap(find.text('Assemble'));
        final action = find.descendant(
          of: find.byType(Editor),
          matching: find.text(mark.parts!.action!.label),
        );
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        await tap(action);
        if (mark.parts!.target case final property?) {
          await tester.ensureVisible(find.text(property.label));
          await tester.pumpAndSettle();
          await tap(find.text(property.label));
        }
        if (mark.parts!.reach case final reach?) {
          final direction = find.bySemanticsLabel(reach.reachLabel);
          await tester.ensureVisible(direction);
          await tester.pumpAndSettle();
          await tap(direction);
        }
        expect(find.bySemanticsLabel('Example matched'), findsNothing);
        await tap(find.bySemanticsLabel('Confirm spell'));
        expect(game(tester).marks[i].parts, mark.parts);
        expect(cached, same(game(tester)));
      }
      expect(game(tester).program, hasLength(3));
      await tap(find.bySemanticsLabel('Release Nib'));
      expect(settings.completed, {Level.spillway});
      expect(find.text('Level complete!'), findsOneWidget);
    },
    variant: TargetPlatformVariant.mobile(),
  );
}
