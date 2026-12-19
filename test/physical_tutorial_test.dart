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
      (Property.heavy, 54),
      (Property.looseWet, 65),
      (Property.looseElectrical, 110),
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
      for (final icon in [
        Icons.arrow_back_rounded,
        Icons.chevron_right_rounded,
      ]) {
        expect(
          find.descendant(of: find.byType(Editor), matching: find.byIcon(icon)),
          findsNothing,
        );
      }
      for (final label in ['Wait 1', 'Wait 2', 'Wait 3', 'Pull', 'Pick up']) {
        expect(find.text(label), findsNothing);
      }
      expect(find.text('Drop'), findsNothing);
      await tester.tap(find.text('Push'));
      await tester.pumpAndSettle();
      expect(find.text('Optional'), findsNothing);
      final ahead = tester.getCenter(find.text('Ahead')).dy;
      final nearby = tester.getCenter(find.text('Nearby')).dy;
      final up = tester.getCenter(find.bySemanticsLabel('Up')).dy;
      expect(ahead, lessThan(nearby));
      expect(nearby, lessThan(up));
    }
  });

  testWidgets('new signs appear on an empty strip and leave the editor free', (
    tester,
  ) async {
    screen(tester, const Size(320, 568));
    for (final (level, sign) in [
      (Level.spillway, PhysicalAction.drop),
      (Level.rainRoom, PhysicalAction.drop),
      (Level.cistern, Property.liquid),
      (Level.leak, Property.wetFlammable),
      (Level.wetFuse, Property.wetFlammable),
      (Level.foothold, Property.heavy),
      (Level.crossCurrent, Property.looseWet),
      (Level.falseTwin, Property.looseElectrical),
      (Level.roundAgain, HeatAction.give),
      (Level.drawIn, HeatAction.take),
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
      final mark = tester.widget<Mark>(
        find.descendant(of: bubble, matching: find.byType(Mark)),
      );
      expect(mark.parts?.action ?? mark.slot, sign, reason: level.title);
      await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')).first);
      await tester.pumpAndSettle();
      expect(bubble, findsNothing);
      expect(run.marks.every((mark) => mark.isEmpty), isTrue);
    }
  });

  const lessons = {
    Level.corkLift: 'Pr',
    Level.interval: 'Pl 2',
    Level.drawbridge: 'Lc',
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

  test('lowering the pool does not count as dipping the cork halfway', () {
    final run = Attempt(Level.corkLift, marks('P Cd'));
    advance(run, 30);
    final cork = run.art.keys.singleWhere((b) => run.art[b] == Appearance.cork);
    expect(cork.top, greaterThan(cork.initialRow + .5));
    expect(cork.top + .5, lessThan(run.waters.last.faceTop));
    final goal = run.starGoals(const StarRecord()).last;
    expect(goal.title, 'Dip the cork halfway through the water line');
    expect(goal.met, isFalse);
  });

  testWidgets('physical tips stay above an unmarked drawing pad', (
    tester,
  ) async {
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
      for (final (i, example) in level.physicalExamples.indexed) {
        await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph ${i + 1}')));
        await tester.pumpAndSettle();
        final pad = find.byType(DrawingPad);
        final tip = find.text('Try ${Inscription.assembled(example).label}');
        expect(
          tester.getBottomLeft(tip).dy,
          lessThan(tester.getTopLeft(pad).dy),
        );
        final surface = find
            .ancestor(of: pad, matching: find.byType(ClipRRect))
            .first;
        final paints = find.descendant(
          of: surface,
          matching: find.byType(CustomPaint),
        );
        expect(tester.widget<CustomPaint>(paints).painter, isA<Handwriting>());
        expect(tester.widget<DrawingPad>(pad).lines, isEmpty);
        await tester.tap(find.byTooltip('Cancel changes'));
        await tester.pumpAndSettle();
      }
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
    expect(find.text('Push + arrow'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    await tester.pumpAndSettle();
    expect(find.text('Try Push · Right'), findsOneWidget);
    expect(tester.widget<DrawingPad>(find.byType(DrawingPad)).lines, isEmpty);
    final pad = tester.getRect(find.byType(DrawingPad));
    for (final (stroke, y, extent) in [
      (GlyphStroke.push, .64, .46),
      (GlyphStroke.right, .21, .25),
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
    }
    expect(find.bySemanticsLabel('Example matched'), findsOneWidget);
    await tester.tap(find.byTooltip('Confirm spell'));
    await tester.pumpAndSettle();
    expect(game(tester).marks.first.ink, hasLength(2));
    await tester.tap(find.byTooltip('Release Nib'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(settings.completed, {Level.corkLift});
    expect(find.text('Level complete!'), findsOneWidget);
    await tester.tap(find.text('Levels'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Level.corkLift.title));
    await tester.pumpAndSettle();
    expect(game(tester).marks.first.ink, hasLength(2));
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
        expect(find.text('Try ${mark.label}'), findsOneWidget);
        await tap(find.text('Assemble'));
        await tap(
          find.descendant(
            of: find.byType(Editor),
            matching: find.text(mark.parts!.action!.label),
          ),
        );
        if (mark.parts!.reach case final reach?) {
          final direction = find.bySemanticsLabel(reach.reachLabel);
          await tester.ensureVisible(direction);
          await tester.pumpAndSettle();
          await tap(direction);
        }
        expect(find.bySemanticsLabel('Example matched'), findsOneWidget);
        await tap(find.byTooltip('Confirm spell'));
        expect(game(tester).marks[i].parts, mark.parts);
        expect(cached, same(game(tester)));
      }
      expect(game(tester).program, hasLength(3));
      await tap(find.byTooltip('Release Nib'));
      expect(settings.completed, {Level.spillway});
      expect(find.text('Level complete!'), findsOneWidget);
    },
    variant: TargetPlatformVariant.mobile(),
  );
}
