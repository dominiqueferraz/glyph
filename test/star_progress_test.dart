import 'dart:math' as math;

import 'package:glyph/cavern.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/main.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'deepworks_test.dart' show glyph, run;
import 'widget_test.dart' show screen;

class _Store extends Fake implements SharedPreferencesAsync {
  final data = <String, Object?>{
    'completedLevels': ['siphon', 'unknown'],
    'debug': true,
  };
  @override
  Future<Map<String, Object?>> getAll({Set<String>? allowList}) async =>
      Map.of(data);
  @override
  Future<List<String>?> getStringList(String key) async =>
      data[key] as List<String>?;
  @override
  Future<void> setString(String key, String value) async {
    data[key] = value;
  }

  @override
  Future<void> clear({Set<String>? allowList}) async {
    data.removeWhere((key, _) => allowList!.contains(key));
  }
}

void main() {
  test(
    'the fourth star survives reload and a different escape only in the finale',
    () {
      for (final (level, first, other) in [
        (Level.pendulum, 'Cz Mx Pr D Pl THM', 'Cz Mx Pr Pr 3 3 D THM'),
        (Level.rekindling, 'Bd Bd THM Cr Cc D Kc B', 'Bd Bd THM Cr Cc D Be'),
      ]) {
        final saved = run(level, first).score(null)!.record.toJson();
        final restored = StarRecord.fromJson(level, saved);
        expect(restored.mastery, isTrue);
        expect(StarRecord.fromJson(Level.dryWell, saved).mastery, isFalse);
        final next = run(level, other).score(restored)!;
        expect(next.goals.last.met, isFalse);
        expect(next.record.count, 4);
      }
    },
  );

  test('the star button clears every open cell and exit, including compact inspector layouts', () {
    for (final level in Level.values) {
      final cave = Cavern.forLevel(level);
      for (final viewport in const [
        Size(320, 405),
        Size(320, 568),
        Size(360, 640),
        Size(390, 766),
        Size(430, 828),
        Size(768, 980),
      ]) {
        final size = Size(
          viewport.width,
          viewport.height - 85 - (level.slotCount > 4 ? 138 : 84),
        );
        final corner = Chamber.starBounds(size, level, 0);
        final base = ChamberView(size, level.grid);
        final view = base.clearCorner(size, cave, corner.inflate(3));
        final reason = '${level.title} at $viewport';
        expect(corner.right, size.width - 6, reason: reason);
        expect(corner.height, greaterThanOrEqualTo(48), reason: reason);
        if (viewport == const Size(390, 766) && level == Level.siphon) {
          expect(view, same(base));
        }
        for (final light in cave.lights) {
          final rect = Rect.fromCircle(
            center: view.at(light.dx, light.dy),
            radius: math.max(24, view.cell / 2),
          );
          expect(corner.overlaps(rect), isFalse, reason: reason);
        }
        for (final (y, line) in level.grid.indexed) {
          for (var x = 0; x < line.length; x++) {
            if (line[x] == '#') continue;
            final square = Rect.fromPoints(
              view.position(x.toDouble(), y.toDouble()),
              view.position(x + 1.0, y + 1.0),
            );
            expect(corner.overlaps(square), isFalse, reason: '$reason ($x,$y)');
          }
        }
      }
    }
  });
  testWidgets(
    'the longest completed title keeps its width, stars sit above the board at right',
    (tester) async {
      screen(tester, const Size(320, 568));
      const level = Level.counterweight;
      final settings = GameSettings(completed: [level]);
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
      final stars = tester.getRect(find.byTooltip('Star goals'));
      final board = tester.getRect(find.byType(Chamber));
      final title = tester.getRect(find.text(level.title));
      expect(stars.top, board.top);
      expect(stars.right, board.right - 6);
      expect(stars.top, greaterThan(title.bottom));
      expect(
        title.right,
        lessThan(tester.getRect(find.bySemanticsLabel('Heat · 42')).left),
      );
      await tester.tap(find.byTooltip('Star goals'));
      await tester.pumpAndSettle();
      expect(find.text('23 · The Counterweight'), findsOneWidget);
      expect(find.textContaining('scoop of sand'), findsOneWidget);
      expect(find.text('Personal bests'), findsNothing);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.mobile(),
  );

  test(
    'upgrade, partial exit sets, two bests, duplicate wins, losses and reset',
    () async {
      final store = _Store();
      var settings = await GameSettings.load(store: store);
      expect(settings.record(Level.siphon)!.count, 1);
      expect(settings.record(Level.siphon)!.fewest, isNull);
      const level = Level.cathedral;
      for (final code in ['Mu', 'Mu', 'Cz 2 D']) {
        settings.finish(run(level, code));
      }
      await Future<void>.delayed(Duration.zero);
      settings = await GameSettings.load(store: store);
      final partial = settings.record(level)!;
      expect(partial.count, 1);
      expect(partial.exits, {Mouth.top, Mouth.bottom});
      expect(partial.shortExits, {Mouth.top});
      expect(partial.fewest, 1);
      expect(partial.mostHeat, 40);
      expect(settings.finish(run(level, '')), isNull);
      expect(settings.finish(Attempt(level)), isNull);
      expect(settings.record(level), same(partial));
      expect(settings.finish(run(level, 'Bl Cl'))!.record.count, 2);
      final complete = settings.finish(run(level, 'Mx 2 Lu'))!.record;
      expect(complete.count, 3);
      expect(complete.exits, hasLength(4));
      expect(complete.fewest, 1);
      expect(complete.mostHeat, 40);
      await settings.resetLevels();
      settings = await GameSettings.load(store: store);
      expect(settings.records, isEmpty);
      expect(settings.debug, isTrue);
    },
  );

  test(
    'an empty slot is free, unreadable ink, repeats and Wait occupy slots',
    () {
      final a = Attempt(Level.cathedral, [
        glyph('Mu'),
        const Inscription.empty(),
        glyph('2'),
        glyph('2'),
        const Inscription.assembled((
          action: HeatAction.give,
          source: null,
          target: null,
          reach: null,
        )),
      ]);
      expect(a.program, hasLength(3));
      expect(a.glyphCount, 4);
    },
  );

  test('two stars can be earned on one run and survive a later miss', () {
    final settings = GameSettings();
    final first = settings.finish(run(Level.corkLift, 'P Cd'))!;
    expect(first.record.count, 3);
    final next = settings.finish(run(Level.corkLift, 'Pr'))!;
    expect(next.goals.map((goal) => goal.met), [true, false, false]);
    expect(next.record.count, 3);
    expect(next.record.fewest, 1);
  });

  test('the Skating Hall counts only exits with a full load', () {
    final settings = GameSettings();
    for (final code in ['Pl', 'B', 'Cd B', 'Cd B']) {
      settings.finish(run(Level.skatingHall, code));
    }
    expect(settings.record(Level.skatingHall)!.exits, {Mouth.top});
    expect(settings.record(Level.skatingHall)!.count, 2);
    expect(settings.finish(run(Level.skatingHall, 'Cd Pl'))!.record.count, 3);
  });

  testWidgets(
    'stars appear on escape, retry opens the goals and keeps the program',
    (tester) async {
      screen(tester, const Size(320, 568));
      final settings = GameSettings();
      final attempt = Attempt(Level.spillway, [glyph('D'), glyph('Cz')]);
      await tester.pumpWidget(
        MaterialApp(
          home: Room(initial: attempt, settings: settings, onAttempt: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Star goals'), findsNothing);
      await tester.tap(find.byTooltip('Release Pip'));
      await tester.pumpAndSettle();
      expect(find.text('Soak the rush with just one scoop'), findsOneWidget);
      expect(find.text('Scoops × 4'), findsWidgets);
      expect(settings.record(Level.spillway)!.count, 2);
      expect(
        tester
            .widget<Icon>(find.byIcon(Icons.star_outline_rounded).first)
            .color,
        Colors.white,
      );
      await tester.ensureVisible(find.text('Retry'));
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Chamber>(find.byType(Chamber)).attempt.glyphCount,
        2,
      );
      expect(find.text('Scoops × 0'), findsOneWidget);
      await tester.tap(find.byTooltip('Star goals'));
      await tester.pumpAndSettle();
      expect(find.text('Personal bests'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Soak the rush.*Not earned')),
        findsOneWidget,
      );
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.mobile(),
  );

  testWidgets('Groups and large text goals show a partial collection', (
    tester,
  ) async {
    screen(tester, const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final settings = GameSettings(lastLevel: Level.cathedral.name);
    final record = settings.finish(run(Level.cathedral, 'Mu'))!.record;
    await tester.pumpWidget(GlyphApp(settings: settings));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap(find.text('The Deepworks'));
    await tap(find.text('The Cathedral'));
    await tap(find.byTooltip('Star goals'));
    expect(find.textContaining('1 of 4'), findsOneWidget);
    expect(find.textContaining('1 of 2'), findsOneWidget);
    final glyphs = find.bySemanticsLabel('Fewest glyphs');
    final heat = find.bySemanticsLabel('Most heat left');
    await tester.ensureVisible(heat);
    await tester.pumpAndSettle();
    expect(tester.getSemantics(glyphs).value, '${record.fewest}');
    expect(tester.getSemantics(heat).value, '${record.mostHeat}');
    expect(
      tester.getRect(heat).top,
      greaterThan(tester.getRect(glyphs).bottom),
    );
    expect(find.text('Close').hitTestable(), findsOneWidget);
    await tap(find.text('Close'));
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.mobile());
}
