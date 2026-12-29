import 'dart:math' as math;

import 'package:glyph/level_book.dart';
import 'package:glyph/cavern.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/completion_mark.dart';
import 'package:glyph/glyph.dart' show ControlBand;
import 'package:glyph/main.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tips.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'deepworks_test.dart' show glyph, run;
import 'star_programs.dart';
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
  Future<void> setStringList(String key, List<String> value) async {
    data[key] = value;
  }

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
    'form introductions survive a restart until level progress is reset',
    () async {
      final store = _Store();
      final original = await GameSettings.load(store: store);
      await original.introduce(NibForm.frost);
      final restored = await GameSettings.load(store: store);
      expect(restored.shouldIntroduce(Level.borrowedFire), isFalse);
      expect(restored.shouldIntroduce(Level.kindling), isTrue);
      await restored.resetLevels();
      expect(
        (await GameSettings.load(store: store))
            .shouldIntroduce(Level.borrowedFire),
        isTrue,
      );
    },
  );
  test('route lessons survive a restart and reset with progress', () async {
    final store = _Store();
    final original = await GameSettings.load(store: store);
    await original.markRouteSeen(Level.interval);
    final restored = await GameSettings.load(store: store);
    expect(restored.hasSeenRoute(Level.interval), isTrue);
    expect(restored.hasSeenRoute(Level.kickoff), isFalse);
    await restored.resetLevels();
    expect(
      (await GameSettings.load(store: store)).hasSeenRoute(Level.interval),
      isFalse,
    );
  });
  for (final size in const [Size(320, 568), Size(680, 520)]) {
    testWidgets('tips and stars fit the editor at $size', (tester) async {
      screen(tester, size);
      const level = Level.lastCrossing;
      final settings = GameSettings(tipMode: true);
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
      await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
      await tester.pumpAndSettle();
      expect(find.text(level.numberLabel), findsOneWidget);
      for (final label in ['Star goals', 'Tips']) {
        await tester.tap(
          find.bySemanticsLabel(
            label == 'Star goals' ? RegExp('^Star goals,') : label,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(StarList), findsOneWidget);
        if (label == 'Tips') {
          await tester.tap(find.text('Escape'));
          await tester.pumpAndSettle();
          expect(find.text(level.tips.first), findsOneWidget);
        }
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Confirm spell'), findsOneWidget);
      }
      expect(settings.records, isEmpty);
    });
  }

  testWidgets('a single-star room opens its only tip immediately', (
    tester,
  ) async {
    const level = Level.kindling;
    await tester.pumpWidget(
      MaterialApp(
        home: Room(
          initial: Attempt(level),
          settings: GameSettings(tipMode: true),
          onAttempt: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Tips'));
    await tester.pumpAndSettle();
    expect(find.text(level.tips.single), findsOneWidget);
  });

  test('goals use whole numbers and visible cold readings', () {
    final fraction = RegExp(r'\d[.,/]\d|[¼½¾]|halfway|quarter');
    for (final level in Level.campaign) {
      for (final goal in Attempt(level).starGoals(const StarRecord())) {
        expect(goal.title, isNot(matches(fraction)), reason: level.title);
      }
    }
    for (final (level, limit) in [
      (Level.borrowedFire, 44),
      (Level.buoyancy, 36),
      (Level.saltWheel, 68),
      (Level.rainShadow, 12),
      (Level.catchBasin, 36),
    ]) {
      final run = Attempt(level);
      bool met() => run
          .starGoals(const StarRecord())
          .singleWhere((g) => g.title == 'Finish with $limit cold or less')
          .met;
      run.remaining = (run.capacity - limit) * quanta - quanta ~/ 2;
      expect(met(), isFalse);
      run.remaining++;
      expect(met(), isTrue);
    }
  });

  test('each star has a distinct tip available before play', () {
    final seen = <String>{};
    for (final level in Level.values) {
      final goals = Attempt(level).starGoals(const StarRecord());
      expect(level.tips, hasLength(goals.length), reason: level.title);
      expect(level.tips, hasLength(level.starCount), reason: level.title);
      for (final tip in level.tips) {
        expect(seen.add(tip.trim()), isTrue, reason: '${level.title}: $tip');
        expect(tip, matches(r'^[A-Z].*[.?]$'), reason: level.title);
        expect(
          tip,
          isNot(matches(r'[0-9¼½%↑↗→↘↓↙←↖]|\b(?:two|three|four|twice)\b')),
          reason: level.name,
        );
      }
    }
  });

  testWidgets('Frost compares existing heat records as cold remaining', (
    tester,
  ) async {
    const record = StarRecord(mostHeat: 6);
    await tester.pumpWidget(
      const MaterialApp(home: PersonalBests(record, coldCapacity: 8)),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Least cold left')).value,
      '2',
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: PersonalBests(
          StarRecord(mostHeat: 8),
          previous: record,
          coldCapacity: 8,
        ),
      ),
    );
    expect(find.text('Cold 2 → 0'), findsOneWidget);
    expect(find.textContaining('Heat'), findsNothing);
  });

  test('failure timing survives reload and level reset', () async {
    final store = _Store();
    var settings = await GameSettings.load(store: store);
    expect(settings.failureDelay, FailureDelay.oneSecond);
    for (final delay in FailureDelay.values) {
      settings.setFailureDelay(delay);
      await settings.resetLevels();
      settings = await GameSettings.load(store: store);
      expect(settings.failureDelay, delay);
    }
    store.data['failureDelay'] = 'unknown';
    expect(
      (await GameSettings.load(store: store)).failureDelay,
      FailureDelay.oneSecond,
    );
  });

  test('finale stars survive reload and a different escape', () {
    for (final (level, first, other) in [
      (Level.pendulum, 'D Cz PAr THMx THMx LAr Mx', 'Cx Mx PAr D 2 THMx'),
      (
        Level.rekindling,
        'Bd Bd THMx Cr Cc D KHc Be',
        'Bd Bd THMx Cr Cc D AHe B',
      ),
    ]) {
      final saved = run(level, first).score(null)!.record.toJson();
      final restored = StarRecord.fromJson(level, saved);
      expect(restored.mastery, isTrue);
      expect(StarRecord.fromJson(Level.dryWell, saved).mastery, isFalse);
      final next = run(level, other).score(restored)!;
      expect(next.goals.last.met, isFalse);
      expect(next.record.count, 4);
    }
  });

  test('both controls clear every cell and exit, even with the inspector', () {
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
          viewport.height -
              (level.frost ? 50 : 85) -
              (level.slotCount > 4 ? 138 : 84),
        );
        final controls = RoomControls.bounds(size, level, EdgeInsets.zero);
        final view = Chamber.viewFor(size, level, cave);
        final reason = '${level.title} at $viewport';
        expect(controls.meters.left, 10, reason: reason);
        expect(controls.stars.right, size.width - 10, reason: reason);
        expect(controls.stars.height, greaterThanOrEqualTo(48), reason: reason);
        expect(controls.stars.top, controls.meters.top, reason: reason);
        expect(
          controls.stars.overlaps(controls.meters),
          isFalse,
          reason: reason,
        );
        if (viewport == const Size(390, 766) && level == Level.siphon) {
          final base = Chamber.baseView(size, level);
          expect(view.origin, base.origin);
          expect(view.cell, base.cell);
        }
        bool covered(Rect rect) =>
            controls.stars.overlaps(rect) || controls.meters.overlaps(rect);
        for (final light in cave.lights) {
          final rect = Rect.fromCircle(
            center: view.at(light.dx, light.dy),
            radius: math.max(24, view.cell / 2),
          );
          expect(covered(rect), isFalse, reason: reason);
        }
        for (final (y, line) in level.grid.indexed) {
          for (var x = 0; x < line.length; x++) {
            if (line[x] == '#') continue;
            final square = Rect.fromPoints(
              view.position(x.toDouble(), y.toDouble()),
              view.position(x + 1.0, y + 1.0),
            );
            expect(covered(square), isFalse, reason: '$reason ($x,$y)');
          }
        }
      }
    }
  });
  testWidgets('all forms align the reserve symbol, bar and star pill', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    for (final level in [
      Level.kindling,
      Level.tap,
      Level.returnFlame,
      Level.corkLift,
      Level.pump,
      Level.spillway,
      Level.firstDraw,
      Level.hopper,
      Level.wetFuse,
      Level.pendulum,
      Level.firstRime,
      Level.lastCrossing,
      Level.openCircuit,
      Level.breakBeforeMake,
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            key: UniqueKey(),
            initial: Attempt(level),
            settings: GameSettings(completed: [level]),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final header = tester.getRect(find.byType(ControlBand).first);
      final rule = header.bottom - (level.frost ? 5 : 20);
      final meters = tester.getRect(find.byKey(const ValueKey('meter-pill')));
      final stars = tester.getRect(find.byKey(const ValueKey('star-pill')));
      expect(meters.top, rule + 10);
      expect(stars.top, meters.top);
      expect(stars.height, meters.height);
      expect(
        find.descendant(
          of: find.bySemanticsLabel(RegExp('^Star goals,')),
          matching: find.byType(Text),
        ),
        findsNothing,
        reason: level.title,
      );
      expect(meters.left, 10);
      expect(header.right - stars.right, 10);
      final board = tester.getRect(find.byType(Chamber));
      final controls = RoomControls.bounds(board.size, level, EdgeInsets.zero);
      expect(
        tester.getRect(find.bySemanticsLabel(RegExp('^Star goals,'))),
        controls.stars.shift(board.topLeft),
      );
      final (resource, symbol, count) = level.spark
          ? ('Charge', Icons.bolt_rounded, level.startCharge)
          : level.frost
          ? ('Cold', Icons.ac_unit_rounded, level.startCharge)
          : ('Heat', Icons.local_fire_department_rounded, level.startCharge);
      final reserve = find.bySemanticsLabel('$resource reserve $count');
      final bounds = tester.getRect(reserve);
      final icon = tester.getRect(
        find.descendant(of: reserve, matching: find.byIcon(symbol)),
      );
      final bar = tester.getRect(
        find.descendant(
          of: reserve,
          matching: find.byType(LinearProgressIndicator),
        ),
      );
      expect(icon.size, const Size.square(19));
      expect(icon.left, bounds.left + 10);
      expect(icon.center.dy, meters.center.dy);
      expect(bar.left - icon.right, 5);
      expect(bar.center.dy, meters.center.dy);
      final cargo = tester.getRect(find.bySemanticsLabel('Cargo'));
      expect(
        bounds.expandToInclude(cargo),
        controls.meters.shift(board.topLeft),
      );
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
      final stars = tester.getRect(
        find.bySemanticsLabel(RegExp('^Star goals,')),
      );
      final title = tester.getRect(find.text(level.title));
      expect(stars.right, 310);
      expect(stars.top, greaterThan(title.bottom));
      expect(
        tester.getRect(find.bySemanticsLabel('Heat reserve 42')).top,
        stars.top,
      );
      await tester.tap(find.bySemanticsLabel(RegExp('^Star goals,')));
      await tester.pumpAndSettle();
      expect(
        find.text('${Level.counterweight.numberLabel} The Counterweight'),
        findsOneWidget,
      );
      expect(find.text('Leave sand in pit, exit right'), findsOneWidget);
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
      for (final code in ['THMx AHe Mu', 'THMx AHe Mu', 'Cl Bl']) {
        settings.finish(run(level, code));
      }
      await Future<void>.delayed(Duration.zero);
      settings = await GameSettings.load(store: store);
      final partial = settings.record(level)!;
      expect(partial.count, 1);
      expect(partial.exits, {Mouth.top, Mouth.left});
      expect(partial.shortExits, {Mouth.left});
      expect(partial.fewest, 2);
      expect(partial.mostHeat, 15);
      expect(settings.finish(run(level, '')), isNull);
      expect(settings.finish(Attempt(level)), isNull);
      expect(settings.record(level), same(partial));
      expect(settings.finish(run(level, 'Cr Br'))!.record.count, 2);
      final complete = settings.finish(run(level, 'Cz D Cd'))!.record;
      expect(complete.count, 3);
      expect(complete.mastery, isFalse);
      expect(complete.exits, hasLength(4));
      expect(complete.fewest, 2);
      expect(complete.mostHeat, 30);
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

  test('Cork Lift bonuses accumulate across runs and survive a later miss', () {
    final settings = GameSettings();
    expect(settings.finish(run(Level.corkLift, 'P'))!.record.count, 2);
    final first = settings.finish(run(Level.corkLift, 'PAl PAr'))!;
    expect(first.record.count, 3);
    final next = settings.finish(run(Level.corkLift, 'PAr'))!;
    expect(next.goals.map((goal) => goal.met), [true, false, false]);
    expect(next.record.count, 3);
    expect(next.record.fewest, 1);
  });

  test(
    'first-escape variations survive reload and reset with the other stars',
    () async {
      final store = _Store();
      var settings = await GameSettings.load(store: store);
      for (final entry in variations.entries) {
        final a = Attempt(entry.key, starProgram(entry.value));
        expect(settings.record(entry.key), isNull);
        while (a.outcome == null && a.step < 40 * HeatEngine.hz) {
          a.advance();
        }
        final result = settings.finish(a)!;
        expect(result.record.earned(RoomStar.mastery), isTrue);
        expect(
          result.record.count,
          {Level.fork, Level.shuttle, Level.wetFuse}.contains(entry.key)
              ? 3
              : 2,
          reason: entry.key.toString(),
        );
      }
      await Future<void>.delayed(Duration.zero);
      settings = await GameSettings.load(store: store);
      for (final level in variations.keys) {
        expect(settings.record(level)!.mastery, isTrue);
      }
      final next = settings.finish(run(Level.elbow, 'Bz'))!;
      expect(next.record.count, 3);
      expect(next.record.mastery, isTrue);
      expect(next.goals.last.met, isFalse);
      await settings.resetLevels();
      expect((await GameSettings.load(store: store)).records, isEmpty);
    },
  );

  test(
    'legacy saves keep three stars and other rooms ignore variation data',
    () {
      final data = {'ingenuity': true, 'discovery': true};
      expect(StarRecord.fromJson(Level.elbow, data).count, 3);
      data['variation'] = true;
      expect(StarRecord.fromJson(Level.siphon, data).count, 3);
      expect(StarRecord.fromJson(Level.kindling, data).count, 1);
      expect(StarRecord.fromJson(Level.elbow, data).count, 4);
    },
  );

  test('lighting both exit timbers without escaping earns nothing', () {
    final a = run(Level.fork, 'Br Br TFFe TFFc');
    expect(a.outcome, Outcome.stalled);
    expect(a.starGoals(const StarRecord()).last.met, isTrue);
    expect(a.score(null), isNull);
  });

  testWidgets('every star label fits at full text size on a small phone', (
    tester,
  ) async {
    screen(tester, const Size(320, 568));
    const record = StarRecord();
    for (final level in Level.values) {
      final goals = Attempt(level).starGoals(record);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: StarList(record, goals, result: true),
            ),
          ),
        ),
      );
      final labels = tester.widgetList<Text>(
        find.descendant(of: find.byType(StarList), matching: find.byType(Text)),
      );
      expect(
        labels.map((label) => label.data),
        goals.map((goal) => goal.title),
        reason: level.title,
      );
      expect(labels.length, level.starCount);
      expect(labels.first.data, 'Nib escaped');
      for (final label in labels) {
        expect(label.maxLines, isNull, reason: label.data);
        expect(label.softWrap, isNot(false));
        expect(
          tester.getRect(find.byWidget(label)).height,
          greaterThanOrEqualTo(16),
          reason: label.data,
        );
        expect(
          tester.getRect(find.byWidget(label)).width,
          lessThanOrEqualTo(214.01),
          reason: label.data,
        );
      }
      expect(tester.takeException(), isNull, reason: level.title);
    }
  });

  test('star gold contrasts with paper and the dark level cards', () {
    final gold = StarIcon.gold.computeLuminance() + .05;
    expect((paper.computeLuminance() + .05) / gold, greaterThanOrEqualTo(3));
    expect(
      gold / (const Color(0xff332926).computeLuminance() + .05),
      greaterThanOrEqualTo(3),
    );
  });

  testWidgets(
    'old and new stars have the same fill and unmet goals stay hollow',
    (tester) async {
      final win = run(Level.elbow, '3 M');
      final result = win.score(const StarRecord(mastery: true))!;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StarList(result.record, result.goals, result: true),
          ),
        ),
      );
      final filled = tester.widgetList<Icon>(find.byIcon(Icons.star_rounded));
      expect(filled, hasLength(3));
      expect(filled.map((icon) => icon.color), everyElement(StarIcon.gold));
      expect(find.byIcon(Icons.star_outline_rounded), findsOneWidget);
      expect(find.textContaining('Earned'), findsNothing);
      expect(find.text('Nib escaped'), findsOneWidget);
      expect(find.bySemanticsLabel('Nib escaped. Earned'), findsOneWidget);
      expect(find.bySemanticsLabel('Use 1 glyph. Not earned'), findsOneWidget);
    },
  );

  testWidgets('only improved records with a previous value are announced', (
    tester,
  ) async {
    final win = run(Level.elbow, 'Bz');
    Future<void> show(StarRecord? before) async {
      final result = win.score(before)!;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PersonalBests(result.record, previous: result.previous),
          ),
        ),
      );
    }

    for (final before in [
      null,
      const StarRecord(),
      const StarRecord(fewest: 1, mostHeat: 30),
      const StarRecord(fewest: 1, mostHeat: 36),
    ]) {
      await show(before);
      expect(find.textContaining('New personal best'), findsNothing);
      expect(find.byIcon(Icons.emoji_events_rounded), findsNothing);
    }

    await show(const StarRecord(fewest: 3, mostHeat: 32));
    expect(find.text('New personal best'), findsOneWidget);
    expect(find.textContaining('Heat '), findsNothing);
    expect(find.text('Glyphs 3 → 1'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Fewest glyphs')).value,
      '1, previous best 3',
    );

    await show(const StarRecord(mostHeat: 15));
    expect(find.text('New personal best'), findsOneWidget);
    expect(find.textContaining('Glyphs '), findsNothing);
    expect(find.text('Heat 15 → 30'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Most heat left')).value,
      '30, previous best 15',
    );
  });

  testWidgets(
    'both new records fit a compact result and stay off the goals sheet',
    (tester) async {
      screen(tester, const Size(320, 568));
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final settings = GameSettings();
      settings.finish(run(Level.elbow, '3 M'));
      final previousHeat = settings.record(Level.elbow)!.mostHeat!;
      final bestHeat = run(Level.elbow, 'Bz').score(null)!.record.mostHeat!;
      expect(bestHeat, greaterThan(previousHeat));
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            initial: Attempt(Level.elbow, [glyph('Bz')]),
            settings: settings,
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Release Nib'));
      await tester.pumpAndSettle();
      expect(find.text('New personal bests'), findsOneWidget);
      expect(find.text('Nib escaped'), findsOneWidget);
      expect(find.textContaining('glyph ·'), findsNothing);
      expect(find.text('Glyphs 2 → 1'), findsOneWidget);
      expect(find.text('Heat $previousHeat → $bestHeat'), findsOneWidget);
      expect(find.text('Levels').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(RegExp('^Star goals,')));
      await tester.pumpAndSettle();
      expect(find.text('Personal bests'), findsOneWidget);
      expect(find.textContaining('→'), findsNothing);
      expect(settings.record(Level.elbow)!.fewest, 1);
      expect(settings.record(Level.elbow)!.mostHeat, bestHeat);
    },
    variant: TargetPlatformVariant.mobile(),
  );

  test('the Skating Hall counts only exits with a full load', () {
    final settings = GameSettings();
    for (final code in ['Cz D', 'Bu M', 'Cd Bu M', 'Cd Bu M']) {
      settings.finish(run(Level.skatingHall, code));
    }
    expect(settings.record(Level.skatingHall)!.exits, {Mouth.top});
    expect(settings.record(Level.skatingHall)!.count, 2);
    expect(
      settings.finish(run(Level.skatingHall, 'Cd 1 PAl B'))!.record.count,
      3,
    );
  });

  testWidgets(
    'stars appear before escape, retry opens the goals and keeps the program',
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
      expect(find.bySemanticsLabel(RegExp('^Star goals,')), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Release Nib'));
      await tester.pumpAndSettle();
      expect(
        find.text('Leave the rush wet and water in the pool'),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(StarList),
          matching: find.textContaining('Scoops ×'),
        ),
        findsNothing,
      );
      expect(settings.record(Level.spillway)!.count, 2);
      expect(
        tester
            .widget<Icon>(find.byIcon(Icons.star_outline_rounded).first)
            .color,
        StarIcon.gold,
      );
      await tester.ensureVisible(find.text('Retry'));
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Chamber>(find.byType(Chamber)).attempt.glyphCount,
        2,
      );
      expect(find.textContaining('Scoops ×'), findsNothing);
      await tester.tap(find.bySemanticsLabel(RegExp('^Star goals,')));
      await tester.pumpAndSettle();
      expect(find.text('Personal bests'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Leave the rush wet.*Not earned')),
        findsOneWidget,
      );
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.mobile(),
  );

  testWidgets('Large text shows the exit goals without progress captions', (
    tester,
  ) async {
    screen(tester, const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final settings = GameSettings(lastLevel: Level.cathedral.name);
    final record = settings.finish(run(Level.cathedral, 'THMx AHe Mu'))!.record;
    await tester.pumpWidget(GlyphApp(settings: settings));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap(find.text(LevelBook.group(Level.cathedral)));
    await tap(find.text('The Cathedral'));
    await tap(find.bySemanticsLabel(RegExp('^Star goals,')));
    expect(find.text('Use all four exits'), findsOneWidget);
    expect(find.text('Use two exits in ≤2 glyphs each'), findsOneWidget);
    expect(find.textContaining('1 of 4'), findsNothing);
    expect(find.textContaining('1 of 2'), findsNothing);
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
