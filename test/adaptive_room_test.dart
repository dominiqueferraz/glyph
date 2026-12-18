import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/drawing_pad.dart';
import 'package:glyph/glyph.dart';
import 'package:glyph/inspection.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial_bubble.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_test.dart' show screen, open, game;

void main() {
  const folded = Size(466, 678);
  const openBook = Size(951, 669);
  const portrait = Size(669, 951);
  Finder slot() => find.bySemanticsLabel(RegExp('Edit glyph 1\\.'));
  final board = find.byType(Chamber);
  final pad = find.byType(DrawingPad);
  for (final size in [folded, openBook]) {
    testWidgets('brackets enclose both rows on $size', (tester) async {
      screen(tester, size);
      for (final level in [
        Level.softStop,
        Level.lastSpark,
        Level.theExchange,
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Room(
              key: ValueKey(level),
              settings: GameSettings(),
              initial: Attempt(level),
              onAttempt: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        final frame = tester.getRect(
          find.byWidgetPredicate(
            (w) =>
                w is CustomPaint &&
                (w.painter is GlyphBrackets ||
                    w.foregroundPainter is GlyphBrackets),
          ),
        );
        final slots = find.bySemanticsLabel(RegExp('Edit glyph [0-9]'));
        expect(slots, findsNWidgets(level.slotCount));
        expect(frame.contains(tester.getCenter(slots.first)), isTrue);
        expect(frame.contains(tester.getCenter(slots.last)), isTrue);
      }
    });
  }
  testWidgets('opening the phone preserves ink, assembly and paused motion', (
    tester,
  ) async {
    screen(tester, folded);
    await open(tester, compose: false);
    Future<void> resize(Size size) async {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      final frame = tester.getRect(board);
      final bar = tester.getRect(find.byType(ControlBand).first);
      if (size == folded) {
        expect(frame.width, folded.width);
        expect(bar.bottom, lessThanOrEqualTo(frame.top));
      } else {
        expect(frame.right, lessThan(bar.left));
        expect(frame.height, size.height);
      }
    }

    await tester.tap(slot());
    await tester.pumpAndSettle();
    await tester.drag(pad, const Offset(25, 54));
    await tester.pumpAndSettle();
    final ink = tester.widget<DrawingPad>(pad).lines;
    expect(ink, isNotEmpty);
    await resize(openBook);
    expect(tester.widget<DrawingPad>(pad).lines, ink);
    expect(tester.getRect(pad).left, greaterThan(tester.getRect(board).right));
    await tester.tap(find.text('Assemble'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Give'));
    await tester.pumpAndSettle();
    await resize(folded);
    await tester.tap(find.text('Flammable'));
    await tester.pumpAndSettle();
    await resize(portrait);
    await tester.tap(find.text('Ahead'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Confirm spell'));
    await tester.pumpAndSettle();
    expect(game(tester).spell, Spell.ahead);
    await tester.tap(find.byTooltip('Release Nib'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    final run = game(tester);
    final step = run.step;
    expect(step, greaterThan(0));
    for (final size in [folded, openBook, portrait]) {
      await resize(size);
      expect(game(tester), same(run));
      expect(run.step, step);
      expect(find.byTooltip('Resume').hitTestable(), findsOneWidget);
    }
  });

  for (final right in [true, false]) {
    testWidgets(
      'Duo keeps hints and inspection on the safe side (right inset $right)',
      (tester) async {
        screen(tester, openBook);
        tester.view.padding = tester.view.viewPadding = FakeViewPadding(
          left: right ? 0 : 84,
          right: right ? 84 : 0,
          bottom: 34,
        );
        await open(tester, compose: false);
        final frame = tester.getRect(board);
        final controls = tester.getRect(find.byType(ControlBand).first);
        expect(frame.height, openBook.height);
        expect(frame.overlaps(controls), isFalse);
        expect(controls.left < frame.left, right);
        final first = tester.getRect(slot());
        final release = tester.getRect(find.byTooltip('Release Nib'));
        expect(first.left, closeTo(controls.left + 16, .01));
        expect(release.right, closeTo(controls.right - 16, .01));
        await tester.tap(slot());
        await tester.pumpAndSettle();
        final area = tester.getRect(pad);
        expect(area.center.dx, closeTo(controls.center.dx, .01));
        await tester.drag(pad, const Offset(12, 42));
        await tester.pumpAndSettle();
        expect(tester.getRect(pad), area);
        await tester.tap(find.byTooltip('Cancel changes'));
        await tester.pumpAndSettle();
        expect(tester.getRect(slot()), first);
        expect(tester.getRect(board), frame);
        await tester.longPress(find.bySemanticsLabel('Middle timber'));
        await tester.pumpAndSettle();
        expect(
          controls.contains(
            Offset(
              tester.getCenter(find.text('Middle timber')).dx,
              controls.center.dy,
            ),
          ),
          isTrue,
        );
        expect(tester.getRect(board), frame);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byTooltip('Release Nib')), release);
      },
    );
  }

  testWidgets('showing and hiding a lesson leaves all eight glyphs in place', (
    tester,
  ) async {
    screen(tester, openBook);
    await tester.pumpWidget(
      MaterialApp(
        home: Room(
          initial: Attempt(Level.firstDrops),
          settings: GameSettings(),
          onAttempt: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    final hint = find.byType(TutorialBubble);
    final slots = find.bySemanticsLabel(RegExp('Edit glyph [0-9]'));
    List<Rect> geometry() => [
      tester.getRect(board),
      tester.getRect(find.byType(ControlBand).last),
      for (var i = 0; i < 8; i++) tester.getRect(slots.at(i)),
    ];
    final before = geometry();
    expect(hint, findsOneWidget);
    await tester.tap(find.byTooltip('Release Nib'));
    await tester.pump();
    expect(hint, findsNothing);
    expect(geometry(), before);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    expect(geometry(), before);
  });

  for (final size in const [
    Size(600, 500),
    Size(834, 1210),
    Size(1280, 800),
    openBook,
    portrait,
  ]) {
    testWidgets('glyphs and inspector leave every board clear on $size', (
      tester,
    ) async {
      screen(tester, size);
      for (final level in [
        Level.kindling,
        Level.pipeMouth,
        Level.echoChamber,
        Level.firstLight,
        Level.drySpan,
        Level.buoyancy,
        Level.lastSpark,
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Room(
              key: ValueKey(level),
              settings: GameSettings(debug: true),
              initial: Attempt(level),
              onAttempt: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        final frame = tester.getRect(board);
        expect(frame.height, size.height);
        final slots = find.bySemanticsLabel(RegExp('Edit glyph [0-9]'));
        expect(slots.hitTestable(), findsNWidgets(level.slotCount));
        for (var i = 0; i < level.slotCount; i++) {
          final rect = tester.getRect(slots.at(i));
          expect(rect.shortestSide, greaterThanOrEqualTo(44));
          expect(rect.left, greaterThan(frame.right));
          expect(rect.right, lessThanOrEqualTo(size.width));
        }
        for (final target in [
          find.byType(Inspector),
          find.byTooltip('Release Nib'),
          find.byKey(const ValueKey('meter-pill')),
        ]) {
          final rect = tester.getRect(target);
          expect(rect.left, greaterThan(frame.right));
          expect(rect.right, lessThanOrEqualTo(size.width));
        }
        await tester.tap(slot());
        await tester.pumpAndSettle();
        expect(tester.getRect(board), frame);
        expect(
          tester.getRect(find.byType(Editor)).left,
          greaterThan(frame.right),
        );
        expect(pad.hitTestable(), findsOneWidget);
        await tester.tapAt(frame.center);
        await tester.pumpAndSettle();
        expect(find.byType(Editor), findsNothing);
        expect(tester.getRect(board), frame);
      }
    });
  }
}
