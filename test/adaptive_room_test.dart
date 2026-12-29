import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/drawing_pad.dart';
import 'package:glyph/glyph.dart';
import 'package:glyph/inspection.dart';
import 'package:glyph/room.dart';
import 'package:glyph/room_layout.dart';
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
  test(
    'a vertical fold allows side-by-side play only with enough safe space',
    () {
      const window = MediaQueryData(
        size: Size(720, 760),
        viewPadding: EdgeInsets.only(top: 50),
      );
      const fold = DisplayFeature(
        bounds: Rect.fromLTWH(360, 0, 0, 760),
        type: DisplayFeatureType.fold,
        state: DisplayFeatureState.postureFlat,
      );
      expect(RoomLayout(window).split, isFalse);
      final unfolded = window.copyWith(displayFeatures: [fold]);
      expect(RoomLayout(unfolded).split, isTrue);
      expect(
        RoomLayout(
          unfolded.copyWith(viewPadding: const EdgeInsets.only(right: 121)),
        ).split,
        isFalse,
      );
    },
  );

  testWidgets('rotation restores the chosen side after portrait play', (
    tester,
  ) async {
    screen(tester, openBook);
    await tester.pumpWidget(
      MaterialApp(
        home: Room(
          initial: Attempt(Level.firstLight),
          settings: GameSettings(glyphsOnLeft: true),
          onAttempt: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final size in [openBook, portrait, openBook]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      final frame = tester.getRect(board);
      final glyph = tester.getRect(slot());
      if (size == portrait) {
        expect(glyph.top, greaterThanOrEqualTo(frame.bottom));
      } else {
        expect(glyph.right, lessThan(frame.left));
      }
    }
  });

  for (final (width, level) in [
    (834.0, Level.kindling),
    (834.0, Level.firstLight),
    (600.0, Level.softStop),
    (600.0, Level.rekindling),
    (548.0, Level.rekindling),
    (834.0, Level.rekindling),
  ]) {
    testWidgets(
      'centred toolbar keeps ${level.slotCount} glyphs aligned at $width',
      (tester) async {
        screen(tester, Size(width, 1210));
        await tester.pumpWidget(
          MaterialApp(
            home: Room(
              initial: Attempt(level),
              settings: GameSettings(),
              onAttempt: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        final slots = find.bySemanticsLabel(RegExp('Edit glyph [0-9]'));
        expect(slots.hitTestable(), findsNWidgets(level.slotCount));
        final first = tester.getRect(slots.first);
        final last = tester.getRect(slots.last);
        final erase = tester.getRect(find.bySemanticsLabel('Erase all glyphs'));
        final speed = tester.getRect(
          find.bySemanticsLabel(RegExp('Playback speed')),
        );
        expect(first.left - erase.right, closeTo(speed.left - last.right, .01));
        double right = 0;
        for (final target in [
          find.bySemanticsLabel('Erase all glyphs'),
          for (var i = 0; i < level.slotCount; i++) slots.at(i),
          find.bySemanticsLabel(RegExp('Playback speed')),
          find.bySemanticsLabel('Release Nib'),
        ]) {
          expect(target.hitTestable(), findsOneWidget);
          final rect = tester.getRect(target);
          expect(rect.left, greaterThanOrEqualTo(right - .01));
          expect(rect.center.dy, closeTo(first.center.dy, .01));
          right = rect.right;
        }
        expect(right, lessThanOrEqualTo(width));
        if (level.slotCount == 1) {
          expect(first.width, greaterThanOrEqualTo(48));
        } else {
          expect(last.right - first.left, closeTo(48 * level.slotCount, .01));
        }
        await tester.tap(slots.last);
        await tester.pumpAndSettle();
        final close = find.bySemanticsLabel('Close glyph editor');
        expect(tester.getRect(close), last);
        await tester.tap(find.text('Assemble'));
        await tester.pumpAndSettle();
        expect(tester.getRect(close), last);
      },
    );
  }

  for (final size in const [Size(320, 568), Size(680, 520)]) {
    testWidgets('the title clears three evenly spaced header icons at $size', (
      tester,
    ) async {
      screen(tester, size);
      const level = Level.competingSupply;
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            settings: GameSettings(tipMode: true),
            initial: Attempt(level),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final title = tester.getRect(find.text(level.title));
      final icons = [
        for (final icon in [
          Icons.lightbulb_outline_rounded,
          Icons.help_outline_rounded,
          Icons.settings_outlined,
        ])
          tester.getRect(find.byIcon(icon)),
      ];
      expect(icons.first.left - title.right, greaterThanOrEqualTo(20));
      for (var i = 1; i < icons.length; i++) {
        expect(icons[i].center - icons[i - 1].center, const Offset(36, 0));
      }
      for (final label in ['Tips', 'How to Play', 'Settings']) {
        final target = tester.getRect(
          find.bySemanticsLabel(label).hitTestable(),
        );
        expect(target.width, greaterThanOrEqualTo(48));
        expect(target.height, greaterThanOrEqualTo(48));
      }
    });
  }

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
        final help = tester.getRect(find.bySemanticsLabel('How to Play'));
        final settings = tester.getRect(find.bySemanticsLabel('Settings'));
        expect(settings.left, closeTo(help.right, .01));
        expect(settings.center.dy, closeTo(help.center.dy, .01));
        final question = tester.getCenter(
          find.byIcon(Icons.help_outline_rounded),
        );
        final gear = tester.getCenter(find.byIcon(Icons.settings_outlined));
        expect(gear.dx - question.dx, closeTo(36, .01));
        expect(question.dy, closeTo(gear.dy, .01));
        expect(help.width, greaterThanOrEqualTo(48));
        expect(settings.width, greaterThanOrEqualTo(48));
        final erase = tester.getRect(find.bySemanticsLabel('Erase all glyphs'));
        final speed = tester.getRect(
          find.bySemanticsLabel(RegExp('Playback speed')),
        );
        final footer = tester.getRect(find.byType(ControlBand).last);
        expect(footer.contains(erase.center), isTrue);
        expect(erase.right, lessThanOrEqualTo(speed.left));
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
      if (size.height > size.width) {
        expect(frame.width, size.width);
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
    await tester.tap(find.bySemanticsLabel('Confirm spell'));
    await tester.pumpAndSettle();
    expect(game(tester).spell, Spell.ahead);
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.bySemanticsLabel('Pause'));
    await tester.pumpAndSettle();
    final run = game(tester);
    final step = run.step;
    expect(step, greaterThan(0));
    for (final size in [folded, openBook, portrait]) {
      await resize(size);
      expect(game(tester), same(run));
      expect(run.step, step);
      expect(find.bySemanticsLabel('Resume').hitTestable(), findsOneWidget);
    }
  });

  for (final right in [true, false]) {
    for (final left in [false, true]) {
      testWidgets(
        'Duo keeps glyphs and inspection together (left $left, right inset $right)',
        (tester) async {
          screen(tester, openBook);
          tester.view.padding = tester.view.viewPadding = FakeViewPadding(
            left: right ? 0 : 84,
            right: right ? 84 : 0,
            bottom: 34,
          );
          await open(tester, compose: false);
          final attempt = game(tester);
          if (left) {
            await tester.tap(find.bySemanticsLabel('Settings'));
            await tester.pumpAndSettle();
            final toggle = find.text('Glyphs on the left');
            await tester.scrollUntilVisible(toggle, 120);
            await tester.pumpAndSettle();
            await tester.tap(toggle);
            await tester.pumpAndSettle();
            await tester.tap(find.bySemanticsLabel('Back'));
            await tester.pumpAndSettle();
            expect(game(tester), same(attempt));
          }
          final frame = tester.getRect(board);
          final controls = tester.getRect(find.byType(ControlBand).first);
          expect(frame.height, openBook.height);
          expect(frame.overlaps(controls), isFalse);
          expect(controls.left < frame.left, left);
          expect(controls.left, greaterThanOrEqualTo(right ? 0 : 84));
          expect(
            controls.right,
            lessThanOrEqualTo(openBook.width - (right ? 84 : 0)),
          );
          expect(
            controls.width,
            closeTo(left == right ? 867 * .44 : 951 * .44 - 84, .01),
          );
          final first = tester.getRect(slot());
          final release = tester.getRect(find.bySemanticsLabel('Release Nib'));
          expect(first.left, closeTo(controls.left + 16, .01));
          expect(release.right, closeTo(controls.right - 16, .01));
          await tester.tap(slot());
          await tester.pumpAndSettle();
          final area = tester.getRect(pad);
          expect(area.center.dx, closeTo(controls.center.dx, .01));
          await tester.drag(pad, const Offset(12, 42));
          await tester.pumpAndSettle();
          expect(tester.getRect(pad), area);
          await tester.tap(find.bySemanticsLabel('Cancel changes').last);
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
          await tester.tap(find.bySemanticsLabel('Close'));
          await tester.pumpAndSettle();
          expect(tester.getRect(find.bySemanticsLabel('Release Nib')), release);
        },
      );
    }
  }

  testWidgets('showing and hiding a lesson leaves all glyphs in place', (
    tester,
  ) async {
    screen(tester, openBook);
    await tester.pumpWidget(
      MaterialApp(
        home: Room(
          initial: Attempt(Level.leak),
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
      for (var i = 0; i < Level.leak.slotCount; i++)
        tester.getRect(slots.at(i)),
    ];
    final before = geometry();
    expect(hint, findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    await tester.pump();
    expect(hint, findsNothing);
    expect(geometry(), before);
    await tester.tap(find.bySemanticsLabel('Pause'));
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
    testWidgets('glyphs and inspector adapt to $size', (tester) async {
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
        final stacked = size.height > size.width;
        if (stacked) {
          expect(frame.width, size.width);
        } else {
          expect(frame.height, size.height);
        }
        final slots = find.bySemanticsLabel(RegExp('Edit glyph [0-9]'));
        expect(slots.hitTestable(), findsNWidgets(level.slotCount));
        for (var i = 0; i < level.slotCount; i++) {
          final rect = tester.getRect(slots.at(i));
          expect(rect.shortestSide, greaterThanOrEqualTo(44));
          if (stacked) {
            expect(rect.top, greaterThanOrEqualTo(frame.bottom));
          } else {
            expect(rect.left, greaterThan(frame.right));
          }
          expect(rect.right, lessThanOrEqualTo(size.width));
        }
        for (final target in [
          find.byType(Inspector),
          find.bySemanticsLabel('Release Nib'),
          find.byKey(const ValueKey('meter-pill')),
        ]) {
          final rect = tester.getRect(target);
          if (!stacked) expect(rect.left, greaterThan(frame.right));
          expect(rect.right, lessThanOrEqualTo(size.width));
        }
        await tester.tap(slot());
        await tester.pumpAndSettle();
        expect(tester.getRect(board), frame);
        final editor = tester.getRect(find.byType(Editor));
        if (stacked) {
          expect(editor.bottom, size.height);
        } else {
          expect(editor.left, greaterThan(frame.right));
        }
        expect(pad.hitTestable(), findsOneWidget);
        if (stacked) {
          await tester.tap(find.bySemanticsLabel('Cancel changes').last);
        } else {
          await tester.tapAt(frame.center);
        }
        await tester.pumpAndSettle();
        expect(find.byType(Editor), findsNothing);
        expect(tester.getRect(board), frame);
      }
    });
  }
}
