import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart'
    show
        Cavern,
        CavernPainter,
        ChamberView,
        SparkNib,
        GlacierPainter,
        amber,
        paper,
        nibArt;
import 'package:glyph/chamber.dart';
import 'package:glyph/gale_art.dart';
import 'package:glyph/lodestone_art.dart';
import 'package:glyph/completion_mark.dart';
import 'package:glyph/drawing_pad.dart';
import 'package:glyph/room.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/main.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/tutorial.dart';
import 'package:glyph/tutorial_bubble.dart';
import 'package:glyph/glyph.dart';
import 'package:glyph/inspection.dart';
import 'package:glyph/phase_painter.dart'
    show IcePainter, PoolPainter, SeaSquare, motionStep;
import 'package:material_ui/material_ui.dart'
    show
        Dialog,
        IconButton,
        Icons,
        MaterialApp,
        LinearProgressIndicator,
        Tab,
        TabBar,
        TabBarView,
        TextField,
        TextButton;
import 'package:shared_preferences/shared_preferences.dart';

import 'deepworks_test.dart' show marks;
import 'granite_ledge.dart';

class _LevelStore extends Fake implements SharedPreferencesAsync {
  _LevelStore(this.onClear);
  final Future<void> Function(Set<String>?) onClear;

  @override
  Future<void> clear({Set<String>? allowList}) => onClear(allowList);
}

class _DisplayStore extends Fake implements SharedPreferencesAsync {
  final values = <String, bool>{};

  @override
  Future<Map<String, Object?>> getAll({Set<String>? allowList}) async =>
      Map.of(values)
        ..removeWhere((key, _) => allowList?.contains(key) == false);

  @override
  Future<List<String>?> getStringList(String key) async => null;

  @override
  Future<void> setBool(String key, bool value) async => values[key] = value;
}

class _DamagedStore extends Fake implements SharedPreferencesAsync {
  @override
  Future<Map<String, Object?>> getAll({Set<String>? allowList}) async => {
    'lastLevel': 42,
    'debug': true,
    'glyphLines': false,
  };

  @override
  Future<List<String>?> getStringList(String key) async => throw TypeError();

  @override
  Future<void> setString(String key, String value) async =>
      throw Exception('write');

  @override
  Future<void> setBool(String key, bool value) async =>
      throw Exception('write');

  @override
  Future<void> setStringList(String key, List<String> value) async =>
      throw Exception('write');
}

void screen(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

Future<void> open(
  WidgetTester tester, {
  bool compose = true,
  bool transfer = false,
  bool debug = false,
}) async {
  await tester.pumpWidget(GlyphApp(settings: GameSettings(debug: debug)));
  await tester.pumpAndSettle();
  expect(find.bySemanticsLabel('Nib and the Living Script'), findsOneWidget);
  await tester.tap(find.text(LevelBook.group(Level.firstLight)));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text(Level.firstLight.title));
  await tester.pumpAndSettle();
  await tester.tap(find.text(Level.firstLight.title));
  await tester.pumpAndSettle();
  expect(game(tester).spell, Spell.empty);
  if (compose) {
    await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    await tester.pumpAndSettle();
    for (final label in [
      'Assemble',
      if (transfer) ...['Transfer', 'Hot'] else 'Give',
      'Flammable',
      transfer ? 'Nearby' : 'Ahead',
    ]) {
      final target = find.text(label);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byTooltip('Confirm spell'));
    await tester.pumpAndSettle();
    expect(game(tester).spell, transfer ? Spell.nearby : Spell.ahead);
  }
}

Attempt game(WidgetTester tester) =>
    tester.widget<Chamber>(find.byType(Chamber)).attempt;

Future<void> cycleTo(WidgetTester tester, Speed target) async {
  for (
    var i = 0;
    i < Speed.values.length && find.text(target.label).evaluate().isEmpty;
    i++
  ) {
    await tester.tap(find.bySemanticsLabel(RegExp('Playback speed')));
    await tester.pump();
  }
  expect(find.text(target.label), findsOneWidget);
}

Future<void> play(WidgetTester tester, int seconds) async {
  await tester.tap(find.byTooltip('Release Nib'));
  await tester.pump();
  for (var i = 0; i < seconds * 2; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Future<void> playToFirstLightExit(WidgetTester tester) async {
  await play(tester, 12);
  for (int i = 0; i < 80 && game(tester).outcome == null; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(game(tester).outcome, Outcome.escaped);
}

void main() {
  testWidgets('How to Play opens on Home and preserves a draft', (
    tester,
  ) async {
    screen(tester, const Size(320, 568));
    await tester.pumpWidget(GlyphApp(settings: GameSettings()));
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('How to Play'));
    expect(find.text('Write a glyph').hitTestable(), findsOneWidget);
    expect(find.text('Glyphs'), findsOneWidget);
    expect(find.text('Flame'), findsOneWidget);
    await tap(find.byTooltip('Close'));
    await tap(find.text(LevelBook.group(Level.firstLight)));
    await tester.ensureVisible(find.text(Level.firstLight.title));
    await tester.pumpAndSettle();
    await tap(find.text(Level.firstLight.title));
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    await tap(find.text('Assemble'));
    await tap(find.text('Give'));
    await tap(find.byTooltip('Settings'));
    await tap(find.byTooltip('Back'));
    expect(find.text('Flammable'), findsOneWidget);
    await tap(find.byTooltip('How to Play'));
    expect(find.text('How to Play'), findsOneWidget);
    await tester.ensureVisible(find.text('Glyphs'));
    await tester.pumpAndSettle();
    await tap(find.text('Glyphs'));
    expect(find.text('Transfer'), findsOneWidget);
    expect(find.text('Frost'), findsOneWidget);
    expect(find.text('Spark'), findsOneWidget);
    expect(find.text('Physical actions'), findsOneWidget);
    await tap(find.byTooltip('Close'));
    expect(find.text('Give'), findsOneWidget);
    expect(find.text('Flammable'), findsOneWidget);
  });

  testWidgets('How to Play includes every action from the start', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await tester.pumpWidget(GlyphApp(settings: GameSettings()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('How to Play'));
    await tester.pumpAndSettle();
    Future<void> expand(String title) async {
      await tester.ensureVisible(find.text(title));
      await tester.pumpAndSettle();
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
    }

    await expand('Controls and timing');
    final guide = find.byType(Dialog);
    expect(
      find.descendant(
        of: guide,
        matching: find.textContaining('Drag a glyph to another slot.'),
      ),
      findsOneWidget,
    );
    for (final name in {
      Level.undercroft.title,
      ...Level.campaign.map(LevelBook.location),
    }) {
      expect(
        find.descendant(of: guide, matching: find.textContaining(name)),
        findsNothing,
      );
    }
    await expand('Glyphs');
    await expand('Physical actions');
    for (final op in <GlyphAction>[
      ...HeatAction.values,
      ...PhysicalAction.values.where((op) => op.beats == 0),
    ]) {
      expect(find.text(op.label), findsOneWidget);
    }
    expect(find.text('Wait'), findsOneWidget);
    await expand('Materials');
    await tester.enterText(find.byType(TextField), 'timber');
    await tester.pumpAndSettle();
    expect(find.text('Timber'), findsOneWidget);
    expect(find.text('Flammable'), findsOneWidget);
    await expand('Properties');
    await tester.enterText(find.byType(TextField), 'Absorbent');
    await tester.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
  });

  testWidgets('Wait counts down only beneath its own glyph', (tester) async {
    screen(tester, const Size(320, 568));
    const wait = Inscription.assembled((
      action: PhysicalAction.wait2,
      reach: null,
      target: null,
      source: null,
    ));
    for (final level in [Level.drySpan, Level.cathedral, Level.pendulum]) {
      final run = Attempt(level, [
        wait,
        for (var i = 1; i < level.slotCount - 1; i++) const Inscription.empty(),
        wait,
      ]);
      for (final (first, last) in [(0, 0), (2, 0), (1, 0), (0, 2)]) {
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
        expect(find.textContaining('Wait'), findsNothing);
        for (final (index, left) in [(1, first), (level.slotCount, last)]) {
          final slot = find.bySemanticsLabel('Edit glyph $index. Wait 2');
          final filled = find.descendant(
            of: slot,
            matching: find.byIcon(Icons.circle),
          );
          final empty = find.descendant(
            of: slot,
            matching: find.byIcon(Icons.circle_outlined),
          );
          expect(filled, findsNWidgets(left));
          expect(empty, findsNWidgets(2 - left));
          if (left > 0) {
            expect(
              tester.getCenter(filled.first).dy,
              greaterThan(tester.getCenter(slot).dy),
            );
            expect(
              tester.getSemantics(slot).value,
              left == 1 ? '1 beat left' : '2 beats left',
            );
          }
        }
        for (var i = 0; i < HeatEngine.beat; i++) {
          run.advance();
        }
      }
    }
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('the sixth slot and both editors fit a compact phone', (
    tester,
  ) async {
    screen(tester, const Size(320, 568));
    var run = Attempt(Level.cathedral);
    await tester.pumpWidget(
      MaterialApp(
        home: Room(
          initial: run,
          settings: GameSettings(),
          onAttempt: (a) => run = a,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final slot = find.bySemanticsLabel(RegExp('Edit glyph 6'));
    final bounds = tester.getRect(slot);
    expect(bounds.bottom, lessThanOrEqualTo(568));
    await tester.tap(slot);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.bySemanticsLabel('Close glyph editor')), bounds);
    expect(find.byType(DrawingPad), findsOneWidget);
    await tester.tap(find.text('Assemble'));
    await tester.pumpAndSettle();
    final wait = find.text('Wait 3');
    await tester.ensureVisible(wait);
    await tester.pumpAndSettle();
    await tester.tap(wait);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Confirm spell'));
    await tester.pumpAndSettle();
    expect(run.instructions.last?.action, PhysicalAction.wait3);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.mobile());

  test(
    'a failed settings read starts with writable session defaults',
    () async {
      final settings = await loadSettings(
        () async => throw Exception('store unavailable'),
      );
      expect(settings.debug, isFalse);
      expect(settings.lines, isTrue);
      settings.setLines(false);
      expect(settings.showLines, isFalse);
    },
  );

  test(
    'malformed progress and failed writes keep valid session settings',
    () async {
      final settings = await GameSettings.load(store: _DamagedStore());
      expect(settings.debug, isTrue);
      expect(settings.lines, isFalse);
      expect(settings.lastLevel, isNull);
      expect(settings.completed, isEmpty);
      settings.setDebug(false);
      settings.setLines(true);
      settings.rememberLevel(Level.thinGlass.name);
      final run = Attempt(Level.kindling, [
        const Inscription.assembled((
          action: HeatAction.give,
          target: Property.flammable,
          source: null,
          reach: Spell.ahead,
        )),
      ]);
      while (run.outcome == null) {
        run.advance();
      }
      settings.finish(run);
      await Future<void>.delayed(Duration.zero);
      expect(settings.debug, isFalse);
      expect(settings.lines, isTrue);
      expect(settings.lastLevel, Level.thinGlass.name);
      expect(settings.completed, {Level.kindling});
    },
  );

  test('each starting material has a distinct inspector name', () {
    for (final level in Level.values) {
      final run = Attempt(level);
      final cells = [...run.bodies, ...run.sources];
      expect(
        cells.map((c) => nameOf(run, c)).toSet(),
        hasLength(cells.length),
        reason: level.title,
      );
    }
  });

  testWidgets('system back pauses the climb before the route fades', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await open(tester, transfer: true);
    await play(tester, 1);
    final run = game(tester);
    final step = run.step;
    expect(step, greaterThan(0));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(run.step, step);
    await tester.tap(find.text(Level.firstLight.title));
    await tester.pumpAndSettle();
    expect(game(tester), same(run));
    expect(run.step, step);
  });

  testWidgets('Assemble follows missing parts through revisions and undo', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await open(tester, compose: false);
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    await tap(find.text('Assemble'));
    await tap(find.text('Transfer'));
    await tap(find.text('Hot'));
    expect(find.text('From Hot'), findsOneWidget);
    await tap(find.text('From Hot'));
    await tap(find.text('Liquid'));
    await tap(find.text('Meltable'));
    expect(find.text('3 cells'), findsOneWidget);
    expect(find.text('Choose a reach'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(Editor),
        matching: find.byIcon(Icons.arrow_back_rounded),
      ),
      findsNothing,
    );
    await tap(find.byTooltip('Undo'));
    expect(find.text('From Liquid'), findsOneWidget);
    await tap(find.text('Draw'));
    await tap(find.text('Assemble'));
    await tap(find.text('Flammable'));
    await tap(find.text('Ahead'));
    expect(find.text('To Flammable'), findsOneWidget);
    expect(game(tester).program, isEmpty);
    await tap(find.byTooltip('Confirm spell'));
    expect(game(tester).marks.first.parts, (
      action: HeatAction.transfer,
      source: Property.liquid,
      target: Property.flammable,
      reach: Spell.ahead,
    ));
  });

  test('Lodestone distinguishes fixed magnetite from windings', () {
    final run = Attempt(Level.throughStone);
    expect(nameOf(run, (0, 0)), 'Magnetite wall (0, 0)');
    expect(nameOf(run, Landmark.stone), 'Magnetite wall');
    expect(inspectItem(run, (0, 0)).states, contains('Heavy'));
    expect(nameOf(run, (3, 5)), isNot(contains('Magnetite')));
  });

  test('Gale distinguishes fixed pumice from tanks and vents', () {
    final run = Attempt(Level.theLastGale);
    expect(nameOf(run, (0, 0)), 'Pumice wall (0, 0)');
    expect(nameOf(run, Landmark.stone), 'Pumice wall');
    expect(inspectItem(run, (0, 0)).states, contains('Heavy'));
    expect(nameOf(run, (8, 3)), 'Air tank (8, 3)');
    expect(nameOf(run, (9, 5)), 'Vent (9, 5)');
    expect(inspectItem(run, (8, 3)).metrics['Air'], '100%');
    expect(inspectItem(run, (9, 5)).metrics['Air'], '0%');
  });

  testWidgets('changing layouts with the same profile replaces the glacier', (
    tester,
  ) async {
    for (final plan in [
      Level.borrowedFire,
      recoilFixture,
      Level.borrowedFire,
    ]) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Chamber(
            attempt: Attempt(plan),
            frame: 0,
            blend: 1,
            finishing: false,
            showLines: true,
            onSelect: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final glacier = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<GlacierPainter>()
          .single;
      expect(glacier.cave.grid, same(plan.grid));
      expect(glacier.view.columns, plan.grid.first.length);
    }
  });

  testWidgets('a Frost preview keeps its grid through an edit', (tester) async {
    screen(tester, const Size(390, 844));
    final graniteLedge = RoomPlan(
      Level.borrowedFire,
      Level.kilnMouth.grid,
      startCharge: 48,
      title: 'Granite ledge',
    );
    var run = Attempt(graniteLedge, marks('THFu GHd AM'));
    await tester.pumpWidget(
      MaterialApp(
        home: Room(
          initial: run,
          settings: GameSettings(),
          onAttempt: (next) => run = next,
        ),
      ),
    );
    Future<void> verifyGrid() async {
      await tester.pumpAndSettle();
      final glacier = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<GlacierPainter>()
          .single;
      expect(find.text('Granite ledge'), findsOneWidget);
      expect(find.text(Level.borrowedFire.title), findsNothing);
      // The empty bed below the loose granite reserves space for later
      // meltwater. The rock alone must not paint a square of sea behind it.
      final water = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<SeaSquare>();
      expect(water, isEmpty);
      expect(run.plan, same(graniteLedge));
      expect(glacier.cave.grid, same(graniteLedge.grid));
      expect(glacier.view.columns, graniteLedge.grid.first.length);
    }

    await verifyGrid();
    await tester.tap(find.byTooltip('Erase all glyphs'));
    await verifyGrid();
    expect(run.marks.every((m) => m.isEmpty), isTrue);
  });

  testWidgets('reserve labels and inspection agree across forms', (
    tester,
  ) async {
    screen(tester, const Size(320, 568));
    List<Rect>? firstMeters;
    for (final form in NibForm.values) {
      final level = form == NibForm.frost
          ? Level.emberStair
          : Level.campaign.firstWhere((l) => l.form == form);
      final run = Attempt(level);
      final whole = run.capacity ~/ 2;
      final units = whole * quanta + quanta ~/ 5;
      run.remaining = run.frost ? run.capacity * quanta - units : units;
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            key: ValueKey(form),
            initial: run,
            settings: GameSettings(),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final label = form.resource;
      final field = run.frost || form == NibForm.flame ? '$label now' : label;
      expect(inspectItem(run, run).metrics[field], '$whole');
      final meters = [
        for (final name in ['$label reserve $whole', 'Momentum', 'Cargo'])
          tester.getRect(find.bySemanticsLabel(name)),
      ];
      firstMeters ??= meters;
      expect(meters, firstMeters, reason: label);
      expect(find.text('$whole / ${run.capacity}'), findsNothing);
      expect(run.reserveUnits, units);
    }
  });

  testWidgets('Gale fills the bar from the exact air reserve', (tester) async {
    screen(tester, const Size(320, 568));
    for (final (units, expected) in [
      (0, '0'),
      (1, '<1'),
      (quanta ~/ 5, '<1'),
      (quanta, '1'),
    ]) {
      final run = Attempt(Level.theLastGale)..remaining = units;
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            key: ValueKey(units),
            initial: run,
            settings: GameSettings(),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(inspectItem(run, run).metrics['Air'], expected);
      final meter = find.bySemanticsLabel('Air reserve $expected');
      expect(meter, findsOneWidget);
      expect(tester.getSize(meter), const Size(88, 52));
      final bar = tester.widget<LinearProgressIndicator>(
        find.descendant(
          of: meter,
          matching: find.byType(LinearProgressIndicator),
        ),
      );
      expect(bar.value, run.reserve / run.capacity);
    }
  });

  testWidgets(
    'Gale Transfer requires both store properties and opens the shaft',
    (tester) async {
      screen(tester, const Size(320, 568));
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            initial: Attempt(Level.crossDraft),
            settings: GameSettings(),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final target in [
        find.bySemanticsLabel(RegExp('Edit glyph 1')),
        find.text('Assemble'),
        find.text('Transfer'),
        find.text('Pressurized'),
        find.text('Refillable'),
        find.bySemanticsLabel('Down right'),
        find.byTooltip('Confirm spell'),
      ]) {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }
      final run = game(tester);
      expect(run.program.single.source, Property.pressurized);
      expect(run.program.single.target, Property.refillable);
      await tester.tap(find.byTooltip('Release Nib'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(run.gale!.tanks[(3, 5)]!.air, quanta);
      expect(run.remaining, run.initialReserve);
    },
  );

  testWidgets('the compass keeps the selected arrow when the action changes', (
    tester,
  ) async {
    screen(tester, const Size(320, 568));
    await open(tester, transfer: true);
    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    await tap(find.text('Nearby'));
    expect(find.text('3 cells'), findsOneWidget);
    expect(find.text('Back'), findsNothing);
    await tap(find.bySemanticsLabel('Down left'));
    await tap(find.text('Transfer'));
    await tap(find.text('Take'));
    await tap(find.text('Down left'));
    expect(find.text('1 cell'), findsOneWidget);
    await tap(find.bySemanticsLabel('Up right'));
    await tap(find.byTooltip('Confirm spell'));
    expect(game(tester).program.single.action, HeatAction.take);
    expect(game(tester).spell, Spell.upRight);
  });

  testWidgets('each room keeps its own paused attempt and glyph', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    Future<void> tap(Finder target) async {
      if (target.hitTestable().evaluate().isEmpty) {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
      }
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await open(tester);
    await play(tester, 2);
    final first = game(tester);
    await tap(find.text(Level.firstLight.title));
    await tap(find.byTooltip('Back'));
    await tap(find.text(LevelBook.group(Level.siphon)));
    expect(
      find.bySemanticsLabel(
        'Level ${Level.siphon.number}, The Siphon, The Ember Caves',
      ),
      findsOneWidget,
    );
    await tap(find.text(Level.siphon.title));
    expect(game(tester).spell, Spell.empty);
    expect(
      find.bySemanticsLabel(RegExp(r'^(Left|Middle|Right) water')),
      findsNWidgets(3),
    );
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    for (final label in [
      'Assemble',
      'Action',
      'Give',
      'Target',
      'Liquid',
      'Reach',
      'Ahead',
    ]) {
      await tap(
        find.descendant(of: find.byType(Editor), matching: find.text(label)),
      );
    }
    await tap(find.byTooltip('Confirm spell'));
    await play(tester, 1);
    final second = game(tester);
    await tap(find.text(Level.siphon.title));
    expect(find.bySemanticsLabel('Resume The Siphon'), findsOneWidget);
    await tap(find.byTooltip('Back'));
    await tap(find.text(LevelBook.group(Level.firstLight)));
    await tap(find.text(Level.firstLight.title));
    expect(game(tester), same(first));
    expect(first.step, 2 * HeatEngine.hz);
    expect(first.spell, Spell.ahead);
    await tap(find.text(Level.firstLight.title));
    await tap(find.byTooltip('Back'));
    await tap(find.text(LevelBook.group(Level.siphon)));
    await tap(find.text(Level.siphon.title));
    expect(game(tester), same(second));
    expect(second.step, HeatEngine.hz);
    await tester.longPress(find.byTooltip('Resume'));
    await tester.pumpAndSettle();
    expect(game(tester).step, 0);
    expect(game(tester).marks, second.marks);
    expect(find.byTooltip('Release Nib'), findsOneWidget);
    expect(game(tester).heat, 64);
    expect(game(tester).level, Level.siphon);
  });

  testWidgets('water inspection and edits use the current shaft', (
    tester,
  ) async {
    screen(tester, const Size(320, 568));
    await tester.pumpWidget(GlyphApp(settings: GameSettings(debug: true)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(LevelBook.group(Level.siphon)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(Level.siphon.title));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Level.siphon.title));
    await tester.pumpAndSettle();
    for (final name in [
      'Left lava',
      'Right lava',
      'Left water',
      'Middle water',
      'Right water',
    ]) {
      await tester.tap(find.bySemanticsLabel(name));
      await tester.pumpAndSettle();
      expect(find.text(name), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          name.endsWith('lava') ? 'Thermal energy 30' : 'Thermal energy 0',
        ),
        findsOneWidget,
      );
    }
    expect(find.bySemanticsLabel('Water depth 100%'), findsOneWidget);
    expect(inspectItem(game(tester), Landmark.exit).metrics['Columns'], '4, 5');
    await tester.tap(find.bySemanticsLabel('Heat reserve 64'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Give spends heat'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close debug mode'));
    await tester.pumpAndSettle();
    await play(tester, 8);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit glyph'));
    await tester.pumpAndSettle();
    for (final label in [
      'Assemble',
      'Target',
      'Liquid',
      'Action',
      'Transfer',
      'Source',
      'Hot',
      'Reach',
      'Nearby',
    ]) {
      final row = find.descendant(
        of: find.byType(Editor),
        matching: find.text(label),
      );
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
    }
    expect(game(tester).level, Level.siphon);
    expect(game(tester).sources, hasLength(2));
    await tester.tap(find.byTooltip('Confirm spell'));
    await tester.pumpAndSettle();
    expect(game(tester).step, 0);
    expect(game(tester).spell, Spell.nearby);
    expect(game(tester).heat, 64);
  });

  testWidgets('erase the room program at double speed', (tester) async {
    var run = Attempt(Level.firstLight, const [
      Inscription.assembled((
        action: HeatAction.transfer,
        source: Property.hot,
        target: Property.flammable,
        reach: Spell.ahead,
      )),
      Inscription.assembled((
        action: HeatAction.give,
        source: null,
        target: Property.flammable,
        reach: Spell.ahead,
      )),
    ]);
    await tester.pumpWidget(
      MaterialApp(
        home: Room(
          initial: run,
          settings: GameSettings(),
          onAttempt: (a) => run = a,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('1×'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Release Nib'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(run.step, greaterThan(0));
    await tester.tap(find.byTooltip('Erase all glyphs'));
    await tester.pumpAndSettle();
    expect(run.marks.every((m) => m.isEmpty), isTrue);
    expect(run.step, 0);
    expect(find.byTooltip('Release Nib'), findsOneWidget);
    expect(find.text('2×'), findsOneWidget);
    final erase = find.byWidgetPredicate(
      (w) => w is IconButton && w.tooltip == 'Erase all glyphs',
    );
    expect(tester.widget<IconButton>(erase).onPressed, isNull);
  });

  for (final width in [320.0, 375.0, 390.0, 430.0]) {
    testWidgets('four slots keep one row and a stable editor at $width', (
      tester,
    ) async {
      screen(tester, Size(width, 700));
      await open(tester, compose: false);
      expect(find.byTooltip('Retry'), findsNothing);
      expect(find.byTooltip('Undo'), findsNothing);
      final cells = [
        find.byTooltip('Erase all glyphs'),
        for (int i = 1; i <= 4; i++)
          find.bySemanticsLabel(RegExp('Edit glyph $i')),
        find.bySemanticsLabel(RegExp('Playback speed')),
        find.byTooltip('Release Nib'),
      ];
      final centre = tester.getCenter(cells.first).dy;
      double right = 0;
      for (final finder in cells) {
        expect(finder.hitTestable(), findsOneWidget);
        final rect = tester.getRect(finder);
        expect(rect.center.dy, closeTo(centre, .01));
        expect(rect.left, greaterThanOrEqualTo(right - .01));
        right = rect.right;
      }
      expect(right, lessThanOrEqualTo(width));
      final fourth = tester.getRect(cells[4]);
      expect(
        tester.getRect(cells[5]).left - fourth.right,
        closeTo(
          tester.getRect(cells[1]).left - tester.getRect(cells.first).right,
          .01,
        ),
      );
      await tester.tap(cells[4]);
      await tester.pumpAndSettle();
      final close = find.bySemanticsLabel('Close glyph editor');
      expect(tester.getRect(close), fourth);
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(find.byType(Editor), findsNothing);
    });
  }

  for (final size in const [Size(320, 568), Size(390, 844), Size(430, 932)]) {
    testWidgets(
      'eight slots stay readable and aligned in both editors at $size',
      (tester) async {
        screen(tester, size);
        await tester.pumpWidget(
          MaterialApp(
            home: Room(
              initial: Attempt(Level.rekindling),
              settings: GameSettings(),
              onAttempt: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        final slots = [
          for (var i = 1; i <= 8; i++)
            find.bySemanticsLabel(RegExp('Edit glyph $i')),
        ];
        final bounds = slots.map(tester.getRect).toList();
        final controls = [
          find.byTooltip('Settings'),
          find.byTooltip('Erase all glyphs'),
          find.bySemanticsLabel(RegExp('Playback speed')),
          find.byTooltip('Release Nib'),
        ];
        final erase = tester.getRect(find.byTooltip('Erase all glyphs'));
        final speed = tester.getRect(
          find.bySemanticsLabel(RegExp('Playback speed')),
        );
        expect(
          bounds.first.left - erase.right,
          closeTo(speed.left - bounds.last.right, .01),
        );
        for (final control in controls) {
          expect(control.hitTestable(), findsOneWidget);
          expect(bounds.any(tester.getRect(control).overlaps), isFalse);
        }
        for (final (i, slot) in slots.indexed) {
          final rect = bounds[i];
          expect(tester.getSize(slot).width, 48);
          expect(rect.height, greaterThanOrEqualTo(48));
          expect(
            rect.left,
            closeTo(bounds.first.left + (i % 4) * rect.width, .01),
          );
          expect(
            rect.top,
            closeTo(bounds.first.top + (i ~/ 4) * rect.height, .01),
          );
          final mark = find.descendant(of: slot, matching: find.byType(Mark));
          expect(tester.getSize(mark), const Size.square(40));
          await tester.tap(slot);
          await tester.pumpAndSettle();
          final close = find.bySemanticsLabel('Close glyph editor');
          expect(tester.getRect(close), rect);
          expect(find.byType(DrawingPad), findsOneWidget);
          final active = find.descendant(
            of: close,
            matching: find.byType(Mark),
          );
          expect(tester.widget<Mark>(active).ink, amber);
          expect(
            (tester.getCenter(active) - rect.center).distance,
            lessThan(.01),
          );
          await tester.tap(find.text('Assemble'));
          await tester.pumpAndSettle();
          expect(tester.getRect(close), rect);
          await tester.tap(close);
          await tester.pumpAndSettle();
          expect(find.byType(Editor), findsNothing);
        }
      },
    );
  }

  for (final right in [true, false]) {
    testWidgets('art spans a screen with a ${right ? 'right' : 'left'} inset', (
      tester,
    ) async {
      const size = Size(466, 678);
      screen(tester, size);
      final padding = FakeViewPadding(
        left: right ? 0 : 84,
        right: right ? 84 : 0,
        bottom: 34,
      );
      tester.view.padding = padding;
      tester.view.viewPadding = padding;
      void fillsWidth(Finder finder) {
        final rect = tester.getRect(finder);
        expect(rect.left, 0);
        expect(rect.right, size.width);
      }

      void reachable(Finder finder) {
        final rect = tester.getRect(finder);
        expect(rect.left, greaterThanOrEqualTo(padding.left));
        expect(rect.right, lessThanOrEqualTo(size.width - padding.right));
      }

      await open(tester, compose: false);
      fillsWidth(find.byType(Chamber));
      fillsWidth(find.byType(ControlBand).last);
      final view = ChamberView(
        tester.getSize(find.byType(Chamber)),
        Level.firstLight.grid,
      );
      // First Light has an extra open column on the right of Nib.
      expect(
        tester.getCenter(find.bySemanticsLabel('Nib')).dx,
        closeTo(size.width / 2 - view.cell / 2, .01),
      );
      final slot = find.bySemanticsLabel(RegExp('Edit glyph 1'));
      final last = find.bySemanticsLabel(RegExp('Edit glyph 4'));
      expect(
        tester.getCenter(slot).dx + tester.getCenter(last).dx,
        closeTo(
          tester.getRect(find.byTooltip('Erase all glyphs')).right +
              tester
                  .getRect(find.bySemanticsLabel(RegExp('Playback speed')))
                  .left,
          .01,
        ),
      );
      reachable(find.byTooltip('Release Nib'));
      reachable(find.byTooltip('Settings'));
      reachable(find.bySemanticsLabel('Cargo'));
      await tester.tap(slot);
      await tester.pumpAndSettle();
      fillsWidth(find.byType(Editor));
      fillsWidth(find.byType(ControlBand).last);
      reachable(find.byTooltip('Cancel changes'));
      reachable(find.byTooltip('Confirm spell'));
      await tester.tap(find.byTooltip('Cancel changes'));
      await tester.pumpAndSettle();
      reachable(find.byTooltip('Settings'));
      reachable(find.text('1×'));
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      fillsWidth(
        find.byWidgetPredicate(
          (widget) => widget is CustomPaint && widget.painter is Etching,
        ),
      );
      reachable(find.byTooltip('Back'));
    });
  }

  test('inspection uses whole numbers without rounding the simulation', () {
    final run = Attempt(Level.firstLight, [
      const Inscription.assembled((
        action: HeatAction.transfer,
        source: Property.hot,
        target: Property.flammable,
        reach: Spell.upRight,
      )),
    ]);
    expect(amount(0), '0');
    expect(amount(.175), '<1');
    expect(amount(1.8), '2');
    for (var i = 0; i < 1160; i++) {
      run.advance();
    }
    final raw = run.heat;
    final items = <Object>[
      run,
      run.spell,
      ...Landmark.values,
      ...run.fuel,
      ...run.particles,
      ...run.deposits.values,
    ];
    for (final item in items) {
      final info = inspectItem(run, item);
      expect(
        '${info.metrics} ${info.details?.call()} ${info.heat?.call()}',
        isNot(matches(RegExp(r'\d+\.\d+'))),
      );
    }
    expect(raw, 10);
    expect(run.sources.first.supplied, 26170);
    expect(run.heat, raw);
  });

  testWidgets('heat and cost pulse in place while the meter stays fixed', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await open(tester, debug: true);
    final meter = find.bySemanticsLabel(RegExp('^Heat reserve '));
    final bounds = tester.getRect(meter);
    expect(bounds.size, const Size(88, 52));
    final flame = find.descendant(of: meter, matching: find.byType(Icon));
    final flameBounds = tester.getRect(flame);
    expect(flameBounds.size, const Size.square(19));
    final barCenter = tester.getCenter(
      find.descendant(
        of: meter,
        matching: find.byType(LinearProgressIndicator),
      ),
    );
    expect(flameBounds.center.dy, barCenter.dy);
    expect(
      flameBounds.center.dy,
      tester.getCenter(find.byKey(const ValueKey('meter-pill'))).dy,
    );
    await play(tester, 5);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();
    final heat = find.descendant(
      of: meter,
      matching: find.byType(LinearProgressIndicator),
    );
    final debit = find.text('−4');
    double scale(Finder display) => tester
        .renderObject<RenderBox>(display)
        .getTransformTo(null)
        .entry(0, 0);
    final before = scale(heat), cost = scale(debit);
    await tester.pump(const Duration(milliseconds: 75));
    expect(scale(heat) / before, closeTo(1.04, .001));
    expect(scale(debit) / cost, closeTo(1.04, .001));
    expect(tester.getRect(meter), bounds);
    expect(tester.getRect(flame), flameBounds);
    expect((tester.getCenter(heat) - barCenter).distance, lessThan(1e-9));
    await tester.pump(const Duration(milliseconds: 90));
    expect(scale(heat), lessThanOrEqualTo(before + .001));
    expect(scale(debit), closeTo(cost, .001));
    await tester.tap(meter);
    await tester.pumpAndSettle();
    expect(find.textContaining('slowly recovers heat'), findsOneWidget);
    expect(find.textContaining('4 spent'), findsNothing);
  });

  testWidgets('Reduce Motion shows the transfer without an indicator pulse', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester, debug: true);
    await play(tester, 5);
    await tester.pump(const Duration(milliseconds: 800));
    final meter = find.bySemanticsLabel(RegExp('^Heat reserve '));
    for (final display in [
      find.descendant(
        of: meter,
        matching: find.byType(LinearProgressIndicator),
      ),
      find.text('−4'),
    ]) {
      expect(display, findsOneWidget);
      expect(
        find.ancestor(
          of: display,
          matching: find.byType(TweenAnimationBuilder<double>),
        ),
        findsNothing,
      );
    }
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
  });

  for (final size in [const Size(390, 844), const Size(1024, 768)]) {
    testWidgets('inspect and browse without losing a draft on $size', (
      tester,
    ) async {
      screen(tester, size);
      await open(tester);
      Future<void> tap(Finder target) async {
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      final slot = find.bySemanticsLabel(RegExp('Edit glyph 1'));
      await tap(slot);
      await tap(find.text('Ahead'));
      await tap(find.text('Nearby'));
      final timber = find.bySemanticsLabel('Middle timber');
      await tester.longPress(timber);
      await tester.pumpAndSettle();
      expect(find.text('Middle timber'), findsOneWidget);
      await tap(find.byTooltip('Browse objects'));
      await tester.enterText(find.byType(EditableText), 'nib');
      await tester.pumpAndSettle();
      await tap(find.text('Nib'));
      expect(find.text('Nib'), findsOneWidget);
      await tap(find.byTooltip('Close'));
      expect(game(tester).spell, Spell.ahead);
      await tap(find.byTooltip('Confirm spell'));
      expect(game(tester).spell, Spell.nearby);
      await tap(slot);
      await tap(timber);
      expect(find.byTooltip('Confirm spell'), findsNothing);
    });
  }

  testWidgets('a loose particle can be inspected without debug mode', (
    tester,
  ) async {
    await open(tester, transfer: true);
    await play(tester, 8);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    final grain = find
        .bySemanticsLabel(RegExp(r'^(Ash|Smoke) [0-9]+$'))
        .hitTestable()
        .first;
    await tester.longPress(grain);
    await tester.pumpAndSettle();
    expect(
      find.textContaining(RegExp(r'^(Ash|Smoke) [0-9]+$')),
      findsOneWidget,
    );
    expect(find.byTooltip('Browse objects'), findsOneWidget);
  });

  testWidgets('inspecting during the exit delays the result until close', (
    tester,
  ) async {
    await open(tester, transfer: true);
    await playToFirstLightExit(tester);
    await tester.longPress(find.bySemanticsLabel('Left lava'));
    await tester.pumpAndSettle();
    expect(find.text('Left lava'), findsOneWidget);
    expect(find.text('Level complete!'), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Level complete!'), findsOneWidget);
  });

  testWidgets('normal play ignores taps on the board and meters', (
    tester,
  ) async {
    await open(tester);
    await play(tester, 3);
    for (final label in [
      'Heat reserve 10',
      'Momentum',
      'Cargo',
      'Nib',
      'Middle timber',
      'Exit',
    ]) {
      final target = find.bySemanticsLabel(label);
      final before = game(tester).step;
      await tester.tapAt(tester.getCenter(target));
      await tester.pump(const Duration(milliseconds: 50));
      expect(game(tester).step, greaterThan(before));
      expect(find.byTooltip('Close'), findsNothing);
      expect(find.byType(Inspector), findsNothing);
    }
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
  });

  for (final debug in [false, true]) {
    testWidgets(
      'cell hold keeps the touch-down tick after burnout (debug $debug)',
      (tester) async {
        screen(tester, const Size(390, 844));
        await open(tester, transfer: true, debug: debug);
        await play(tester, 6);
        await tester.pump(const Duration(milliseconds: 900));
        final run = game(tester);
        expect(run.step, 828);
        await cycleTo(tester, Speed.quadruple);
        final finger = await tester.startGesture(
          tester.getCenter(find.bySemanticsLabel('Middle timber')),
        );
        await tester.pump(const Duration(milliseconds: 490));
        expect(run.step, greaterThan(828));
        expect(run.fuel[1].solid, isFalse);
        expect(find.byTooltip('Close'), findsNothing);
        final stopped = run.step;
        await tester.pump(const Duration(milliseconds: 20));
        await tester.pumpAndSettle();
        expect(run.step, stopped);
        expect(find.text('Middle timber'), findsOneWidget);
        expect(find.textContaining('6900 ms'), findsOneWidget);
        expect(find.bySemanticsLabel('Thermal energy 8'), findsOneWidget);
        expect(find.bySemanticsLabel('Ignites at 12'), findsOneWidget);
        expect(find.bySemanticsLabel('Fuel left 100%'), findsOneWidget);
        await finger.up();
        final pages = find.byType(TabBarView);
        final signs = tester.widgetList<Mark>(
          find.descendant(of: pages, matching: find.byType(Mark)),
        );
        expect(
          signs.map((mark) => mark.slot),
          unorderedEquals([Property.heavy, Property.flammable, Property.hot]),
        );
        expect(signs.every((mark) => mark.layer == 1), isTrue);
        expect(
          find.descendant(of: pages, matching: find.byType(Icon)),
          findsNothing,
        );
        await tester.tap(find.widgetWithText(Tab, 'Details'));
        await tester.pumpAndSettle();
        expect(find.text('Unlit'), findsOneWidget);
        await tester.fling(pages, const Offset(-280, 0), 800);
        await tester.pumpAndSettle();
        expect(find.text('Glyphs this beat'), findsOneWidget);
        expect(find.text('Heat added'), findsOneWidget);
        expect(find.text('Heat removed'), findsOneWidget);
        expect(find.text('Glyph 1'), findsOneWidget);
        expect(find.textContaining('6900 ms'), findsOneWidget);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        expect(run.step, stopped);
        expect(find.byTooltip('Resume'), findsOneWidget);
        expect(find.byType(Inspector), debug ? findsOneWidget : findsNothing);
        if (debug) {
          expect(
            tester.widget<Inspector>(find.byType(Inspector)).selection,
            same(run),
          );
        }
      },
    );
  }

  testWidgets(
    'moving off a cell cancels inspection and leaves the run playing',
    (tester) async {
      await open(tester);
      await play(tester, 1);
      final finger = await tester.startGesture(
        tester.getCenter(find.bySemanticsLabel('Nib')),
      );
      await finger.moveBy(const Offset(80, 0));
      await tester.pump(const Duration(milliseconds: 600));
      await finger.up();
      expect(find.byTooltip('Close'), findsNothing);
      expect(find.byTooltip('Pause'), findsOneWidget);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('water and glass use the same property signs as Assemble', (
    tester,
  ) async {
    final run = Attempt(Level.siphon);
    const host = Key('room');
    await tester.pumpWidget(const MaterialApp(home: SizedBox(key: host)));
    for (final body in [run.waters.first, run.panes.first]) {
      showCellProperties(
        tester.element(find.byKey(host)),
        CellSnapshot.capture(run, body),
      );
      await tester.pumpAndSettle();
      final signs = tester.widgetList<Mark>(find.byType(Mark));
      expect(signs.map((mark) => mark.slot), contains(body.property));
      expect(signs.every((mark) => mark.layer == 1), isTrue);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('large text keeps the captured timber and time after flooding', (
    tester,
  ) async {
    screen(tester, const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final run = Attempt(Level.foothold, marks('GLu GLl AFr AFr PHl'));
    final beam = run.bodies.singleWhere((b) => b.column == 4 && b.row == 5);
    final cell = CellSnapshot.capture(run, beam);
    while (beam.solid && run.step < 600 && run.outcome == null) {
      run.advance();
    }
    expect(run.appearance(beam), Appearance.water);
    const host = Key('room');
    await tester.pumpWidget(const MaterialApp(home: SizedBox(key: host)));
    showCellProperties(tester.element(find.byKey(host)), cell);
    await tester.pumpAndSettle();
    expect(find.text('Timber (4, 5)'), findsOneWidget);
    expect(find.text('Flammable'), findsOneWidget);
    final heat = find.widgetWithText(Tab, 'Heat');
    await tester.ensureVisible(heat);
    await tester.pumpAndSettle();
    await tester.tap(heat);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Contact with neighbours'));
    await tester.pumpAndSettle();
    expect(find.text('Contact with neighbours').hitTestable(), findsOneWidget);
    expect(find.textContaining('Tick 0').hitTestable(), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
  });

  testWidgets('hold inspects air and rock while the room is at rest', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await open(tester, compose: false);
    final bounds = tester.getRect(find.byType(Chamber));
    final view = Chamber.baseView(bounds.size, Level.firstLight);
    for (final (col, name) in [(2, 'Air'), (1, 'Stone')]) {
      await tester.longPressAt(bounds.topLeft + view.position(col + .5, 3.5));
      await tester.pumpAndSettle();
      expect(find.text('$name ($col, 3)'), findsOneWidget);
      expect(
        find.byType(TabBar),
        name == 'Air' ? findsOneWidget : findsNothing,
      );
      expect(find.widgetWithText(Tab, 'Details'), findsNothing);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Release Nib'), findsOneWidget);
    }
  });

  testWidgets('Settings fades in place over Home and the paused room', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await tester.pumpWidget(const GlyphApp());
    await tester.pumpAndSettle();

    Future<void> roundTrip(Finder background) async {
      final original = tester.getRect(background);
      for (final button in ['Settings', 'Back']) {
        await tester.tap(find.byTooltip(button));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        expect(tester.getRect(background), original);
        expect(tester.getTopLeft(find.byType(SettingsPage)), Offset.zero);
        final fade = find.ancestor(
          of: find.byType(SettingsPage),
          matching: find.byType(FadeTransition),
        );
        expect(
          tester.widget<FadeTransition>(fade.first).opacity.value,
          inExclusiveRange(0, 1),
        );
        await tester.pumpAndSettle();
      }
      expect(find.byType(SettingsPage), findsNothing);
    }

    await roundTrip(find.byType(HomeCover));
    await tester.tap(find.text(LevelBook.group(Level.firstLight)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Level.firstLight.title));
    await tester.pumpAndSettle();
    await roundTrip(find.byType(Chamber));
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('Settings still follows the iOS back swipe', (tester) async {
    screen(tester, const Size(390, 844));
    await tester.pumpWidget(const GlyphApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    final swipe = await tester.startGesture(const Offset(1, 400));
    await swipe.moveBy(const Offset(30, 0));
    await tester.pump();
    await swipe.moveBy(const Offset(250, 0));
    await tester.pump();
    expect(tester.getTopLeft(find.byType(SettingsPage)).dx, greaterThan(200));
    await swipe.up();
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsNothing);
    expect(find.byType(HomeCover), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('reset from Home clears only level progress after confirmation', (
    tester,
  ) async {
    screen(tester, const Size(320, 568));
    final requests = <Set<String>?>[];
    final settings = GameSettings(
      store: _LevelStore((keys) async {
        requests.add(keys);
        if (requests.length == 1) throw Exception('unavailable');
      }),
      lastLevel: Level.values.last.name,
      completed: [Level.kindling, Level.values.last],
      lines: false,
      debug: true,
    );
    await tester.pumpWidget(GlyphApp(settings: settings));
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    expect(find.text(LevelBook.group(Level.values.last)), findsOneWidget);
    await tap(find.byTooltip('Settings'));
    await tester.scrollUntilVisible(find.text('Reset levels'), 150);
    expect(find.textContaining('Turn off Debug mode'), findsOneWidget);
    await tap(find.text('Reset levels'));
    await tap(find.text('Cancel'));
    expect(requests, isEmpty);
    expect(settings.completed, hasLength(2));
    expect(settings.lastLevel, Level.values.last.name);
    await tap(find.text('Reset levels'));
    final confirm = find.widgetWithText(TextButton, 'Reset levels');
    await tap(confirm);
    expect(find.textContaining('Couldn’t reset'), findsOneWidget);
    expect(settings.completed, hasLength(2));
    expect(settings.lastLevel, Level.values.last.name);
    await tap(confirm);
    expect(requests, hasLength(2));
    expect(
      requests,
      everyElement(
        equals({'lastLevel', 'completedLevels', 'roomStars', 'seenForms'}),
      ),
    );
    expect(settings.completed, isEmpty);
    expect(settings.lastLevel, isNull);
    expect(settings.debug, isTrue);
    expect(settings.lines, isFalse);
    expect(
      find.text(LevelBook.group(Level.firstLight)).hitTestable(),
      findsOneWidget,
    );
    expect(find.text('0 / 26'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is CompletionMark && w.record != null),
      findsNothing,
    );
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('reset from play discards the climb and restarts the lesson', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await open(tester, transfer: true);
    await play(tester, 1);
    final before = game(tester);
    expect(before.step, greaterThan(0));
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Reset levels'), 150);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset levels'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Reset levels'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeCover), findsOneWidget);
    await tester.tap(find.text(LevelBook.group(Level.firstLight)));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Resume First Light'), findsNothing);
    await tester.tap(find.text(Level.firstLight.title));
    await tester.pumpAndSettle();
    final fresh = game(tester);
    expect(fresh, isNot(same(before)));
    expect(fresh.step, 0);
    expect(fresh.marks.every((mark) => mark.isEmpty), isTrue);
    expect(find.text('Lava stores heat'), findsOneWidget);
  }, variant: TargetPlatformVariant.mobile());

  test('glyphs default to the right and remember either side', () async {
    final store = _DisplayStore();
    final settings = await GameSettings.load(store: store);
    expect(settings.glyphsOnLeft, isFalse);
    for (final left in [true, false]) {
      settings.setGlyphsOnLeft(left);
      expect((await GameSettings.load(store: store)).glyphsOnLeft, left);
    }
  });

  test('tip mode is opt-in and remembers both choices', () async {
    final store = _DisplayStore();
    final settings = await GameSettings.load(store: store);
    expect(settings.tipMode, isFalse);
    for (final enabled in [true, false]) {
      settings.setTipMode(enabled);
      expect((await GameSettings.load(store: store)).tipMode, enabled);
    }
  });

  test('assembled display is opt-in and persists across launches', () async {
    final store = _DisplayStore();
    final settings = await GameSettings.load(store: store);
    expect(settings.assembleDrawings, isFalse);
    settings.setAssembleDrawings(true);
    expect((await GameSettings.load(store: store)).assembleDrawings, isTrue);
  });

  testWidgets('Settings retains the line preference when debug overrides it', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    final settings = GameSettings();
    await tester.pumpWidget(GlyphApp(settings: settings));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Glyph lines'));
    await tester.pumpAndSettle();
    expect(settings.showLines, isFalse);
    await tester.tap(find.text('Debug mode'));
    await tester.pumpAndSettle();
    expect(settings.showLines, isTrue);
    expect(settings.lines, isFalse);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(LevelBook.group(Level.firstLight)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Level.firstLight.title));
    await tester.pumpAndSettle();
    expect(find.text('Next tick'), findsOneWidget);
    expect(tester.widget<Chamber>(find.byType(Chamber)).showLines, isTrue);
    await tester.tap(find.byTooltip('Close debug mode'));
    await tester.pumpAndSettle();
    expect(tester.widget<Chamber>(find.byType(Chamber)).showLines, isFalse);
  });

  testWidgets('after draining, only visible runoff selects the glass', (
    tester,
  ) async {
    screen(tester, const Size(390, 680));
    final run = Attempt(Level.siphon, const [
      Inscription.assembled((
        action: HeatAction.transfer,
        source: Property.hot,
        target: Property.liquid,
        reach: Spell.downRight,
      )),
      Inscription.assembled((
        action: HeatAction.give,
        source: null,
        target: Property.meltable,
        reach: Spell.ahead,
      )),
    ]);
    while (run.step < 2460 && run.outcome == null) {
      run.advance();
    }
    final flow = run.flows.single;
    expect(flow.drain, 1);
    Object? selected;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Chamber(
          attempt: run,
          frame: 0,
          blend: 1,
          finishing: false,
          showLines: true,
          selected: flow.parent,
          onSelect: (item) => selected = item,
        ),
      ),
    );
    final bounds = tester.getRect(find.byType(Chamber));
    final view = ChamberView(bounds.size, run.grid);
    await tester.tapAt(bounds.topLeft + view.position(flow.x, flow.y));
    expect(selected, isNot(flow.parent));
    for (final drop in flow.rivulets) {
      selected = null;
      await tester.tapAt(bounds.topLeft + view.position(drop.x, drop.y));
      expect(selected, same(flow.parent));
    }
  });

  testWidgets('Nib stays centred in both Siphon openings', (tester) async {
    screen(tester, const Size(390, 640));
    for (final reach in [Spell.ahead, Spell.nearby]) {
      final run = Attempt(Level.siphon, [
        Inscription.assembled((
          action: reach == Spell.ahead ? HeatAction.transfer : HeatAction.give,
          source: reach == Spell.ahead ? Property.hot : null,
          target: Property.liquid,
          reach: reach == Spell.ahead ? Spell.downRight : reach,
        )),
        const Inscription.assembled((
          action: HeatAction.give,
          source: null,
          target: Property.meltable,
          reach: Spell.ahead,
        )),
      ]);
      for (final x in [4.05, 4.5, 4.95]) {
        while (run.x < x &&
            run.step < 15 * HeatEngine.hz &&
            run.outcome == null) {
          run.advance();
        }
        expect(run.x, closeTo(x, .01));
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Chamber(
              attempt: run,
              frame: 0,
              blend: 1,
              finishing: false,
              showLines: false,
              onSelect: (_) {},
            ),
          ),
        );
        final bounds = tester.getRect(find.byType(Chamber));
        final view = ChamberView(bounds.size, run.grid);
        // The last pulse can still be animating as Nib crosses. Every tile
        // must follow the same interpolated level, including cells outside glyph reach.
        final phase = run.step % HeatEngine.beat / HeatEngine.beat;
        final gap = run.waters[1].surfaceGap(phase: phase);
        final surfaces = tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .map((paint) => paint.painter)
            .whereType<PoolPainter>();
        expect(surfaces, hasLength(gap == 1 ? 0 : 3));
        expect(surfaces.map((p) => p.depth), everyElement(1 - gap));
        final middle =
            bounds.topLeft + view.position(run.x, run.waters[1].row + gap / 2);
        final flame = find.image(const AssetImage(nibArt));
        expect(tester.getSize(flame).height, closeTo(view.cell * .67, .01));
        expect((tester.getCenter(flame) - middle).distance, lessThan(.01));
        expect(
          (tester.getCenter(find.bySemanticsLabel('Nib')) - middle).distance,
          lessThan(.01),
        );
      }
    }
  });

  testWidgets('Nearby highlights only the two local water targets', (
    tester,
  ) async {
    final run = Attempt(Level.siphon, [
      const Inscription.assembled((
        action: HeatAction.give,
        source: null,
        target: Property.liquid,
        reach: Spell.nearby,
      )),
      const Inscription.empty(),
    ]);
    while (run.outcome == null && run.casts.isEmpty && run.step < 1000) {
      run.advance();
    }
    for (final lines in [true, false]) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Chamber(
            attempt: run,
            frame: 0,
            blend: 1,
            finishing: false,
            showLines: lines,
            onSelect: (_) {},
          ),
        ),
      );
      String state(String name) =>
          tester.getSemantics(find.bySemanticsLabel(name)).value;
      expect(state('Left lava'), isEmpty);
      expect(state('Right lava'), isEmpty);
      expect(state('Left water'), lines ? 'Receiving heat' : '');
      expect(state('Middle water'), lines ? 'Receiving heat' : '');
      expect(state('Right water'), isEmpty);
    }
  });

  testWidgets('glyph lines gate target borders on timber, liquid and glass', (
    tester,
  ) async {
    final settings = GameSettings(lines: false);
    for (final level in [
      Level.kindling,
      Level.thinGlass,
      Level.firstLight,
      Level.siphon,
    ]) {
      final run = Attempt(level);
      final targets = run.bodies.length == 1
          ? [run.bodies.single]
          : level == Level.firstLight
          ? [run.fuel[1]]
          : [run.waters[1], run.panes.last];
      // Place Nib in reach of each synthetic flash. The panes and
      // the pool are too far apart to be highlighted by the same cast.
      for (final target in targets) {
        run.x = target.column + .5;
        run.y = target.row + 1.5;
        run.casts.clear();
        run.casts.add(
          GlyphCast(Rule(target.property, Spell.ahead), null, {target: quanta}),
        );
        target.received = quanta;
        for (final (lines, debug) in [
          (false, false),
          (false, true),
          (true, false),
          (false, false),
        ]) {
          settings.setDebug(debug);
          settings.setLines(lines);
          await tester.pumpWidget(
            Directionality(
              textDirection: TextDirection.ltr,
              child: Chamber(
                attempt: run,
                highlight: 1,
                frame: 0,
                blend: 1,
                finishing: false,
                showLines: settings.showLines,
                onSelect: (_) {},
              ),
            ),
          );
          final outlines = tester
              .widgetList<DecoratedBox>(find.byType(DecoratedBox))
              .where(
                (box) =>
                    box.decoration is BoxDecoration &&
                    (box.decoration as BoxDecoration).border != null,
              );
          expect(outlines.length, lines || debug ? 1 : 0);
        }
      }
    }
  });

  test('partial glyphs cannot cast or supply missing strokes', () {
    for (final action in [null, ...HeatAction.values]) {
      for (final target in [null, ...Property.heatTargets]) {
        for (final reach in [null, Spell.ahead, Spell.nearby]) {
          final Composition mark = (
            action: action,
            source: action == HeatAction.transfer ? Property.hot : null,
            target: target,
            reach: reach,
          );
          expect(
            mark.program,
            mark == emptySlot
                ? Spell.empty
                : action != null && target != null
                ? reach
                : null,
          );
        }
      }
    }
  });

  testWidgets('level timber stays aligned and keeps its grain when ignited', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await open(tester, compose: false);
    final timber = game(tester).fuel;
    expect(timber.map((b) => b.bottom), [1.0, 1.0, 1.0]);
    const variants = ['variants/b/', '', 'variants/c/'];
    void checkRow(bool burning) {
      final bounds = [
        for (final variant in variants)
          tester.getRect(
            find.image(
              AssetImage(
                'concepts/sprites/$variant${burning ? "states/png/wood-burning" : "png/wood"}.png',
              ),
            ),
          ),
      ];
      for (final b in bounds) {
        expect(b.top, bounds.first.top);
        expect(b.bottom, bounds.first.bottom);
      }
      expect(bounds[0].left, lessThan(bounds[1].left));
      expect(bounds[1].left, lessThan(bounds[2].left));
    }

    checkRow(false);
    for (final b in timber) {
      b.received = b.heatLimit;
    }
    await tester.tap(find.byTooltip('Release Nib'));
    await tester.pump();
    checkRow(true);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
  });

  testWidgets('speed cycles during play and only Settings pauses it', (
    tester,
  ) async {
    screen(tester, const Size(320, 568));
    await open(tester);
    await play(tester, 1);
    for (final label in ['2×', '4×', '¼×', '½×', '1×', '2×']) {
      final before = game(tester).step;
      await tester.tap(find.bySemanticsLabel(RegExp('Playback speed')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text(label), findsOneWidget);
      expect(find.byTooltip('Pause'), findsOneWidget);
      expect(game(tester).step, greaterThan(before));
    }
    final paused = game(tester).step;
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Resume'), findsOneWidget);
    expect(find.text('2×'), findsOneWidget);
    expect(game(tester).step, paused);
  });

  testWidgets(
    'a late frame and moving off the diagonal leave the glyph unlit',
    (tester) async {
      screen(tester, const Size(390, 844));
      final run = Attempt(Level.siphon, [
        const Inscription.assembled((
          action: HeatAction.transfer,
          source: Property.hot,
          target: Property.liquid,
          reach: Spell.downRight,
        )),
        const Inscription.assembled((
          action: HeatAction.give,
          source: null,
          target: Property.meltable,
          reach: Spell.ahead,
        )),
      ]);
      await tester.pumpWidget(
        MaterialApp(
          home: Room(initial: run, settings: GameSettings(), onAttempt: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      double halo() => tester
          .widget<GlyphPulse>(
            find.byWidgetPredicate(
              (widget) =>
                  widget is GlyphPulse && widget.mark.reach == Spell.downRight,
            ),
          )
          .strength;
      Color ink() => tester
          .widget<Mark>(
            find.byWidgetPredicate(
              (widget) => widget is Mark && widget.spell == Spell.downRight,
            ),
          )
          .ink!;
      await tester.tap(find.byTooltip('Release Nib'));
      await tester.pump();

      // The first frame arrives near the end of the cast.
      await tester.pump(const Duration(milliseconds: 380));
      expect(run.pulseCost, HeatEngine.maxPulse);
      expect(halo(), 0);
      expect(ink(), paper);
      await tester.pump(const Duration(milliseconds: 20));
      expect(ink(), paper);
      expect(halo(), 1);

      final cast = run.casts.single;
      expect(run.visibleCasts, [cast]);
      run.x += 1;
      await tester.pump();
      expect(run.casts, [cast]);
      expect(run.visibleCasts, isEmpty);
      expect(halo(), 0);
      expect(ink(), paper);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'sky and exit shafts reach the dividers without moving the grid',
    (tester) async {
      screen(tester, const Size(390, 844));
      for (final level in [Level.siphon, Level.firstDraw, Level.lowTide]) {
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
        final chamber = tester.getRect(find.byType(Chamber));
        final backdrop = find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is CavernPainter,
        );
        final bounds = tester.getRect(backdrop);
        final sky =
            tester.widget<CustomPaint>(backdrop).painter! as CavernPainter;
        final header = tester.getRect(find.byType(ControlBand).first);
        final footer = tester.getRect(find.byType(ControlBand).last);
        expect(bounds.top, lessThan(header.bottom - Etching.paperEdge - 8));
        expect(bounds.bottom, greaterThan(footer.top + 8));
        final view = Chamber.viewFor(chamber.size, level, sky.cave);
        expect(
          bounds.topLeft + sky.view.position(0, 0),
          chamber.topLeft + view.position(0, 0),
        );
        expect(sky.view.cell, view.cell);
      }
    },
  );

  testWidgets('the glacier follows both curved control dividers', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await tester.pumpWidget(
      MaterialApp(
        home: Room(
          initial: Attempt(Level.breakwater),
          settings: GameSettings(),
          onAttempt: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    final chamber = find.byType(Chamber);
    final bounds = tester.getRect(chamber);
    final header = tester.getRect(find.byType(ControlBand).first);
    final footer = tester.getRect(find.byType(ControlBand).last);
    final trim = tester
        .widget<ClipPath>(
          find.ancestor(of: chamber, matching: find.byType(ClipPath)).first,
        )
        .clipper!
        .getClip(bounds.size);
    bool inside(double fraction, double y) =>
        trim.contains(Offset(bounds.width * fraction, y - bounds.top));
    // At the left edge the header rule is centred five pixels above its base.
    final edge = header.bottom - 5 + Etching.ruleWidth / 2 + Etching.ruleEdge;
    expect(inside(.0001, edge - .1), isFalse);
    expect(inside(.0001, edge + .1), isTrue);
    // The two curves dip on opposite sides of the room.
    expect(inside(.2, header.bottom - 4), isTrue);
    expect(inside(.75, header.bottom - 5), isFalse);
    expect(inside(.2, footer.top + 6), isFalse);
    expect(inside(.75, footer.top + 6), isTrue);
    for (final x in [.01, .25, .5, .75, .99]) {
      expect(inside(x, header.bottom - 1), isTrue);
      expect(inside(x, footer.top + 1), isTrue);
      expect(inside(x, header.bottom - 10), isFalse);
      expect(inside(x, footer.top + 10), isFalse);
    }
  });

  testWidgets(
    'one sheet keeps walls, interior ice and a half shelf selectable',
    (tester) async {
      screen(tester, const Size(390, 844));
      // Measure the settled shelf, independent of interpolation between beats.
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final run = Attempt(Level.firstRime, [
        const Inscription.assembled((
          action: HeatAction.give,
          source: null,
          target: Property.liquid,
          reach: Spell.up,
        )),
      ]);
      final fitted = run.bodies.where((b) => b.meltsToWater).length;
      for (var step = 0; step <= HeatEngine.beat; step++) {
        run.advance();
      }
      expect(run.waters.where((b) => b.iceDepth == .5), hasLength(1));
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            initial: run,
            settings: GameSettings(debug: true),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final sheet = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.painter)
          .whereType<GlacierPainter>()
          .single;
      expect(sheet.depths.values.where((d) => d == 1), hasLength(fitted));
      expect(sheet.depths[(3, 4)], .5);
      expect(sheet.depths[(8, 5)], isNull);
      expect(sheet.depths[(7, 5)], 1);
      final contour = sheet.surface();
      expect(contour.contains(sheet.view.position(3.5, 4.25)), isFalse);
      expect(contour.contains(sheet.view.position(3.5, 4.75)), isTrue);
      for (final (x, y) in [
        (5, 4),
        (5, 5),
        (7, 5),
        (6, 5),
        (3, 4),
        (0, 0),
        (8, 12),
      ]) {
        final target = run.bodies.singleWhere(
          (b) => b.column == x && b.row == y,
        );
        final board = find.byType(Chamber);
        await tester.tapAt(
          tester.getTopLeft(board) + sheet.view.position(x + .5, y + .5),
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<Chamber>(board).selected,
          same(target),
          reason: '$x,$y',
        );
      }
    },
  );

  testWidgets('the Frozen Sill shows indirect heat on the ice', (tester) async {
    screen(tester, const Size(390, 844));
    final run = Attempt(Level.frozenSill, [
      const Inscription.assembled((
        action: HeatAction.give,
        source: null,
        target: Property.liquid,
        reach: Spell.nearby,
      )),
    ]);
    IcePainter ice() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((paint) => paint.painter)
        .whereType<IcePainter>()
        .single;
    Future<void> showIce() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Room(initial: run, settings: GameSettings(), onAttempt: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
    }

    while (run.step < 264 && run.outcome == null) {
      run.advance();
    }
    await showIce();
    final start = ice();
    expect(start.warmth, greaterThan(0));
    for (var i = 0; i < 120; i++) {
      run.advance();
    }
    await showIce();
    expect(ice().warmth, greaterThan(start.warmth));
    expect(ice().time, greaterThan(start.time));

    // Reduce Motion keeps the wet edge and stops the beads.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump(const Duration(seconds: 1));
    expect(ice().time, 0);
    expect(ice().warmth, greaterThan(start.warmth));
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
  });

  for (final speed in Speed.values) {
    testWidgets('ten distinct transfer pulses at ${speed.label}', (
      tester,
    ) async {
      screen(tester, const Size(390, 844));
      await open(tester, transfer: true);
      await cycleTo(tester, speed);
      await tester.tap(find.byTooltip('Release Nib'));
      await tester.pump();
      var remaining = 23200000 ~/ speed.quarters;
      while (remaining > 0) {
        final dt = remaining.clamp(1, 137000);
        await tester.pump(Duration(microseconds: dt));
        remaining -= dt;
      }
      expect(game(tester).step, 696);
      expect(find.text('−4'), findsNothing);
      expect(game(tester).heat, 10);
      expect(game(tester).fuel[1].received, 4 * quanta ~/ 3);
      double glow() => tester.widget<Chamber>(find.byType(Chamber)).highlight;
      for (var hit = 1; hit <= 10; hit++) {
        expect(glow(), greaterThan(.95));
        final run = game(tester);
        expect(
          run.casts.single.donor,
          same(hit <= 8 ? run.sources.first : run.sources.last),
        );
        expect(
          run.sources.fold<int>(0, (n, s) => n + s.supplied),
          run.fuel.fold<int>(0, (n, b) => n + b.received - b.conducted),
        );
        expect(
          run.fuel.fold<int>(0, (n, b) => n + b.received - b.conducted),
          const [4, 8, 12, 16, 20, 24, 28, 30, 34, 36][hit - 1] * quanta,
        );
        await tester.pump(Duration(microseconds: 760000 ~/ speed.quarters));
        expect(glow(), lessThan(.1));
        await tester.pump(Duration(microseconds: 40000 ~/ speed.quarters));
      }
      expect(glow(), 0);
      expect(game(tester).casts, isEmpty);
      expect(game(tester).heat, 10);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      expect(game(tester).heat, 10);
    });
  }

  testWidgets('debugger filters objects and steps with details open', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    screen(tester, const Size(320, 568));
    await open(tester, transfer: true, debug: true);
    final board = tester.getRect(find.byType(Chamber));
    await tester.tap(find.byTooltip('Release Nib'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Nib'));
    await tester.pumpAndSettle();
    final run = game(tester);
    final paused = run.step;
    expect(find.byTooltip('Resume'), findsOneWidget);
    final search = find.byType(EditableText);
    await tester.enterText(search, 'unknown');
    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    await tester.pumpAndSettle();
    expect(find.text('No matching objects'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear filter'));
    await tester.pumpAndSettle();
    await tester.enterText(search, 'MiDdLe');
    await tester.pumpAndSettle();
    expect(find.text('Left timber'), findsNothing);
    await tester.tap(find.text('Middle timber'));
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(run.step, paused);
    expect(tester.getRect(find.byType(Chamber)), board);
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.text('Overview'), findsOneWidget);
    await tester.tap(find.text('Step').hitTestable());
    await tester.pumpAndSettle();
    expect(run.step, paused + 1);
    await tester.tap(find.text('Next tick').hitTestable());
    await tester.pumpAndSettle();
    expect(run.step, 2 * HeatEngine.beat);
    expect(find.textContaining('400 ms').hitTestable(), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Middle timber'), findsOneWidget);
    expect(tester.getRect(find.byType(Chamber)), board);
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('debugger returns to the result when a step ends the run', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await open(tester, compose: false, debug: true);
    final run = game(tester);
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 80 && run.outcome == null; i++) {
      await tester.tap(find.text('Next tick').hitTestable());
      await tester.pumpAndSettle();
    }
    expect(run.outcome, Outcome.stalled);
    expect(find.text('Edit glyph'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Details').hitTestable(), findsOneWidget);
  });

  test('water reports usable heat separately from evaporation and depth', () {
    final run = Attempt(Level.siphon, const [
      Inscription.assembled((
        action: HeatAction.give,
        source: null,
        target: Property.liquid,
        reach: Spell.nearby,
      )),
      Inscription.assembled((
        action: HeatAction.give,
        source: null,
        target: Property.meltable,
        reach: Spell.ahead,
      )),
    ]);
    while (run.outcome == null &&
        run.waters.first.gap < .25 &&
        run.step < 1200) {
      run.advance();
    }
    final cells = [for (final b in run.waters) CellSnapshot.capture(run, b)];
    expect(cells.map((c) => c.metrics['Water depth']), ['70%', '70%', '70%']);
    expect(cells.map((c) => c.metrics['Thermal energy']), ['4', '4', '2']);
    expect(
      cells.first.heat['Water and ice']!['Heat used for evaporation'],
      '8',
    );
  });

  test('inspector separates Give and fractional Flame Take', () {
    final run = Attempt(Level.firstLight, marks('B KH'));
    while (run.outcome == null && run.casts.length < 2 && run.step < 800) {
      run.advance();
    }
    expect(run.casts, hasLength(2));
    final cell = CellSnapshot.capture(run, run.fuel[1]);
    expect(cell.heat['Glyphs this beat'], {
      'Heat added': '4',
      'Heat removed': '0.8',
      'Net change': '+3.2',
    });
    expect(cell.heat['By glyph this beat'], {
      'Glyph 1': '+4',
      'Glyph 2': '−0.8',
    });
    expect(cell.metrics['Thermal energy'], '3');
    expect(cell.metrics['Ignites at'], '12');
  });

  test('debugger distinguishes slots and both ends of each transfer', () {
    final run = Attempt(Level.frozenSill, [
      const Inscription.assembled((
        action: HeatAction.transfer,
        source: Property.hot,
        target: Property.meltable,
        reach: Spell.nearby,
      )),
      const Inscription.assembled((
        action: HeatAction.give,
        source: null,
        target: Property.liquid,
        reach: Spell.ahead,
      )),
    ]);
    while (run.outcome == null && run.casts.length < 2 && run.step < 600) {
      run.advance();
    }
    final first = run.casts.first;
    final cell = first.transfers.keys.single;
    final glyphs = inspectItem(run, run.spell).details!();
    final readings = inspectItem(run, cell).heat!();
    expect(glyphs['Glyph 1']![nameOf(run, first.donor!)], '−4');
    expect(glyphs['Glyph 2']!['Nib'], '−4');
    expect(glyphs['Glyph 2']![nameOf(run, cell)], '+4');
    expect(glyphs['Glyph 3']!['Instruction'], 'Empty slot');
    expect(readings['By glyph this beat']!['Glyph 1'], '+4');
    expect(readings['By glyph this beat']!['Glyph 2'], '+4');
    expect(readings['Glyphs this beat'], {
      'Heat added': '8',
      'Heat removed': '0',
      'Net change': '+8',
    });
    expect(inspectItem(run, first.donor!).heat!()['Glyphs this beat'], {
      'Heat added': '0',
      'Heat removed': '4',
      'Net change': '−4',
    });
  });

  testWidgets('debug keeps its selected body through steps and playback', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await open(tester, transfer: true);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Debug mode'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Middle timber'));
    await tester.pumpAndSettle();
    expect(find.text('Middle timber'), findsOneWidget);
    await tester.tap(find.text('Step'));
    await tester.pump();
    expect(game(tester).step, 1);
    for (var i = 0; i < 34; i++) {
      await tester.tap(find.text('Next tick'));
      await tester.pump();
    }
    expect(game(tester).step, 816);
    expect(find.bySemanticsLabel('Thermal energy 8'), findsOneWidget);
    await cycleTo(tester, Speed.quadruple);
    await tester.tap(find.byTooltip('Resume'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    expect(game(tester).step, 1056);
    expect(find.textContaining('Spent'), findsOneWidget);
    await tester.tap(find.text('Middle timber'));
    await tester.pumpAndSettle();
    // The two lava wells also have entries before the individual grains.
    await tester.scrollUntilVisible(
      find.text('Ash 2'),
      100,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ash 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next tick'));
    await tester.pumpAndSettle();
    expect(find.text('Ash 2'), findsOneWidget);
    expect(find.textContaining('Hit Nib'), findsOneWidget);
    for (var i = 0; i < 16; i++) {
      await tester.tap(find.text('Next tick'));
      await tester.pump();
    }
    expect(find.text('Ash pile (2, 7)'), findsOneWidget);
    expect(find.textContaining('Settled'), findsOneWidget);
    final pile = game(tester).deposits[(2, 7)]!;
    expect(pile.grains, greaterThan(1));
    expect(find.bySemanticsLabel('Grains ${pile.grains}'), findsOneWidget);
  });

  testWidgets('the delay in Settings applies to a paused attempt', (
    tester,
  ) async {
    screen(tester, const Size(320, 568));
    await open(tester, compose: false);
    await tester.tap(find.byTooltip('Release Nib'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('After 1s'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('After 5s').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Release Nib'));
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pump(const Duration(milliseconds: 499));
    expect(game(tester).outcome, isNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(game(tester).outcome, Outcome.stalled);
    await tester.pumpAndSettle();
    expect(find.text('Path blocked'), findsOneWidget);
  });

  testWidgets('immediate feedback shows a blocked release on the first step', (
    tester,
  ) async {
    await open(tester, compose: false);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('After 1s'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Immediately').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Release Nib'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(game(tester).outcome, Outcome.stalled);
    expect(game(tester).step, 0);
    await tester.pumpAndSettle();
    expect(find.text('Path blocked'), findsOneWidget);
  });

  testWidgets('pausing a blocked release preserves the real-time delay', (
    tester,
  ) async {
    await open(tester, compose: false);
    await cycleTo(tester, Speed.quadruple);
    await tester.tap(find.byTooltip('Release Nib'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    expect(game(tester).outcome, isNull);
    await tester.tap(find.byTooltip('Release Nib'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 499));
    expect(game(tester).outcome, isNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(game(tester).outcome, Outcome.stalled);
    await tester.pumpAndSettle();
    expect(find.text('Path blocked'), findsOneWidget);
  });

  testWidgets('a stall keeps Nib lit and offers a fresh edit', (tester) async {
    await open(tester, compose: false);
    // The outer padding of the smaller play circle still accepts a tap.
    final playCenter = tester.getCenter(find.byTooltip('Release Nib'));
    await tester.tapAt(playCenter + const Offset(23, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 999));
    expect(game(tester).outcome, isNull);
    expect(
      tester.widget<TutorialBubble>(find.byType(TutorialBubble)).label,
      'Lava stores heat',
    );
    expect(find.text('Path blocked'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    expect(game(tester).step, 0);
    expect(game(tester).outcome, Outcome.stalled);
    await tester.pumpAndSettle();
    expect(find.text('Path blocked'), findsOneWidget);
    expect(find.text('Nib can’t get through.'), findsOneWidget);
    expect(find.byType(SpentNib), findsNothing);
    await tester.tap(find.text('Edit glyph'));
    await tester.pumpAndSettle();
    expect(find.byType(Editor), findsOneWidget);
    expect(game(tester).step, 0);
    expect(game(tester).outcome, isNull);
  });

  for (final level in Level.values) {
    testWidgets('the glyph toggles its panel in ${level.title}', (
      tester,
    ) async {
      screen(tester, const Size(390, 844));
      await tester.pumpWidget(const GlyphApp());
      await tester.pumpAndSettle();
      final group = find.text(LevelBook.group(level));
      await tester.ensureVisible(group);
      await tester.tap(group);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(level.title));
      await tester.tap(find.text(level.title));
      await tester.pumpAndSettle();
      if (level.number % 50 == 1) {
        expect(find.text('${level.form.title} Nib'), findsOneWidget);
        expect(find.text('${level.form.resource} reserve'), findsOneWidget);
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
      }
      final guided = level.guided;
      expect(
        find.byType(TutorialBubble),
        guided || level.materialLesson != null ? findsOneWidget : findsNothing,
      );
      final slots = find.bySemanticsLabel(RegExp('Edit glyph [1-8]'));
      expect(slots, findsNWidgets(level.slotCount));
      final bounds = tester.getRect(slots.first);
      final attempt = game(tester);
      final chamber = find.byType(Chamber);
      final boundsOfRoom = tester.getRect(chamber);
      final view = Chamber.viewFor(
        boundsOfRoom.size,
        level,
        Cavern.forLevel(level),
      );
      if (level.frost && find.byType(TutorialBubble).evaluate().isNotEmpty) {
        final top = tester.getTopLeft(find.byType(TutorialBubble)).dy;
        for (final light in Cavern.forLevel(level).lights) {
          final bottom =
              boundsOfRoom.top +
              view.at(light.dx, light.dy).dy +
              Cavern.lightRadius * view.scale;
          expect(bottom, lessThan(top), reason: level.title);
        }
      }
      final title = tester.getCenter(find.text(level.title));
      final back = find.bySemanticsLabel('Back to levels');
      final number = find.descendant(
        of: back,
        matching: find.text(level.numberLabel),
      );
      expect(tester.getCenter(number).dy, closeTo(title.dy, .01));
      expect(
        tester.getRect(number).right,
        lessThan(tester.getRect(find.text(level.title)).left),
      );
      expect(
        tester.getSemantics(back).value,
        'Level ${level.number}, ${level.title}',
      );
      for (final label in [
        '${level.form.resource} reserve ',
        'Momentum',
        'Cargo',
      ]) {
        final rect = tester.getRect(find.bySemanticsLabel(RegExp('^$label')));
        expect(rect.top, tester.getRect(back).bottom + 9.5);
        expect(rect.size, Size(label.endsWith('reserve ') ? 88 : 48, 52));
      }
      if (guided) {
        final floor = view.position(0, level.grid.length.toDouble()).dy;
        expect(
          tester.getTopLeft(find.byType(TutorialBubble)).dy,
          greaterThanOrEqualTo(boundsOfRoom.top + floor),
        );
      }
      final nib = find.descendant(
        of: chamber,
        matching: level.lodestone
            ? find.byType(LodestoneNib)
            : level.gale
            ? find.byType(GaleNib)
            : level.spark
            ? find.byType(SparkNib)
            : find.image(const AssetImage(nibArt)),
      );
      final start = boundsOfRoom.topLeft + view.position(attempt.x, attempt.y);
      expect((tester.getCenter(nib) - start).distance, lessThan(.01));
      for (final taps in [
        <String>[],
        ['Assemble', 'Action', 'Give'],
        if (level.spark || level.form.usesStores)
          [
            'Assemble',
            'Action',
            'Take',
            level.spark ? 'Charged' : 'Pressurized',
            'Nearby',
          ],
        if (level.form.usesStores)
          [
            'Assemble',
            'Action',
            'Transfer',
            'Pressurized',
            'Refillable',
            'Nearby',
          ],
        ['Assemble', 'Reach'],
        [
          'Assemble',
          'Action',
          'Give',
          if (level.spark)
            'Chargeable'
          else if (level.form.usesStores)
            'Refillable'
          else ...[
            'Target',
            level == Level.siphon ? 'Liquid' : 'Flammable',
          ],
          'Reach',
          'Ahead',
        ],
      ]) {
        await tester.tapAt(bounds.center);
        await tester.pumpAndSettle();
        if (!guided &&
            level.newAction == null &&
            ![
              Level.leak,
              Level.crossCurrent,
              Level.falseTwin,
            ].contains(level)) {
          expect(find.byType(TutorialBubble), findsNothing);
        }
        for (final text in taps) {
          await tester.tap(
            find.descendant(of: find.byType(Editor), matching: find.text(text)),
          );
          await tester.pumpAndSettle();
        }
        expect(
          tester.getRect(find.bySemanticsLabel('Close glyph editor')),
          bounds,
        );
        await tester.tapAt(bounds.center);
        await tester.pumpAndSettle();
        expect(find.byType(Editor), findsNothing);
        expect(game(tester), same(attempt));
        expect(attempt.spell, Spell.empty);
      }
    });
  }

  testWidgets('chevrons stay midway between heat and cargo as they light up', (
    tester,
  ) async {
    screen(tester, const Size(390, 844));
    await open(tester, transfer: true);
    final meter = find.bySemanticsLabel('Momentum');
    final chevrons = find.descendant(
      of: meter,
      matching: find.byType(CustomPaint),
    );
    Rect artwork(String label) => tester.getRect(
      find.descendant(
        of: find.bySemanticsLabel(label),
        matching: find.byType(Row),
      ),
    );
    final heat = artwork('Heat reserve 10');
    final momentum = artwork('Momentum');
    final cargo = artwork('Cargo');
    expect(momentum.left, greaterThanOrEqualTo(heat.right));
    expect(cargo.left, greaterThanOrEqualTo(momentum.right));
    final centre = momentum.center;
    await tester.tap(find.byTooltip('Release Nib'));
    await tester.pump();
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(chevrons, findsNWidgets(3));
      for (var j = 0; j < 3; j++) {
        expect(
          tester.getCenter(chevrons.at(j)),
          centre + Offset((j - 1) * 10, 0),
        );
      }
    }
  }, variant: TargetPlatformVariant.mobile());

  for (final size in [const Size(320, 568), const Size(430, 932)]) {
    testWidgets('editor fits each tool with fixed controls on $size', (
      tester,
    ) async {
      screen(tester, size);
      await open(tester, compose: false);
      final controls = tester.getRect(find.byType(ControlBand).last);
      final header = tester.getRect(find.byType(ControlBand).first);
      final heat = tester.getRect(find.bySemanticsLabel('Heat reserve 10'));
      final meter = tester.getRect(find.bySemanticsLabel('Momentum'));
      final cargo = tester.getRect(find.bySemanticsLabel('Cargo'));
      final title = tester.getRect(find.text(Level.firstLight.title));
      final number = tester.getRect(find.text('03'));
      expect(number.left, lessThanOrEqualTo(49));
      expect(number.right, lessThan(title.left));
      expect(title.bottom, lessThan(heat.top));
      expect(meter.size, const Size(48, 52));
      expect(heat, Rect.fromLTWH(meter.left - 88, meter.top, 88, 52));
      expect(cargo, meter.shift(const Offset(48, 0)));
      final play = find.byTooltip('Release Nib');
      final target = find.ancestor(of: play, matching: find.byType(IconButton));
      expect(tester.getSize(play), const Size.square(42));
      expect(
        tester.getSize(target),
        tester.getSize(find.byTooltip('Erase all glyphs')),
      );
      expect(heat.left, 10);
      expect(meter.top - header.top, 70.5);
      expect(header.height, 85);
      expect(controls.height, 84);
      final chamber = tester.getRect(find.byType(Chamber));
      expect(chamber.top, header.bottom);
      expect(chamber.bottom, controls.top);
      await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Momentum'), findsNothing);
      final editor = tester.getRect(find.byType(Editor));
      Rect modeBounds(String name) => tester.getRect(
        find.ancestor(of: find.text(name), matching: find.byType(TextButton)),
      );
      final draw = modeBounds('Draw');
      final assemble = modeBounds('Assemble');
      final pad = tester.getRect(find.byType(DrawingPad));
      final erase = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is IconButton && w.tooltip == 'Erase glyph',
        ),
      );
      expect(pad.left, closeTo(draw.left, .01));
      expect(pad.right, closeTo(erase.right, .01));
      expect(pad.center.dx, closeTo(editor.center.dx, .01));
      final hint = tester.getRect(find.byType(TutorialBubble));
      expect(hint.bottom, lessThanOrEqualTo(editor.top));
      expect(hint.bottom, lessThan(pad.top));
      expect(pad.bottom, lessThan(draw.top));
      expect(draw.height, greaterThanOrEqualTo(48));
      expect(assemble.height, draw.height);
      expect(draw.right, lessThan(assemble.left));
      expect(assemble.width, greaterThan(draw.width));
      void checkBounds() {
        expect(modeBounds('Draw'), draw);
        expect(modeBounds('Assemble'), assemble);
        expect(tester.getRect(find.byType(ControlBand).first), header);
        expect(tester.getRect(find.byType(ControlBand).last), controls);
        final panel = tester.getRect(find.byType(Editor));
        expect(panel.bottom, editor.bottom);
        if (find.byType(DrawingPad).evaluate().isEmpty) {
          expect(panel.height, lessThanOrEqualTo(editor.height));
          final rows = tester.getRect(
            find
                .descendant(
                  of: find.byType(Editor),
                  matching: find.byType(SingleChildScrollView),
                )
                .last,
          );
          expect(draw.top - rows.bottom, inInclusiveRange(0, 30));
        } else {
          expect(panel, editor);
        }
      }

      checkBounds();
      expect(find.text('Ahead'), findsNothing);
      expect(find.text('Nearby'), findsNothing);
      for (final control in [
        find.text('Assemble'),
        find.text('Reach'),
        find.text('Nearby'),
        find.text('Target'),
        find.text('Flammable'),
        find.text('Action'),
        find.text('Give'),
        find.byTooltip('Erase glyph'),
      ]) {
        await tester.tap(control);
        await tester.pumpAndSettle();
        checkBounds();
      }
      await tester.tap(find.byTooltip('Confirm spell'));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(ControlBand).last), controls);
    });

    testWidgets('Home, edit, cancel, lose, retry and escape on $size', (
      tester,
    ) async {
      screen(tester, size);
      await open(tester);
      await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Erase glyph'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Cancel changes'));
      await tester.pumpAndSettle();
      expect(game(tester).spell, Spell.ahead);
      await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ahead'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nearby'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Confirm spell'));
      await tester.pumpAndSettle();
      final frame = tester.getRect(find.byType(Chamber));
      await play(tester, 7);
      expect(tester.getRect(find.byType(Chamber)), frame);
      expect(game(tester).outcome, Outcome.extinguished);
      await tester.pumpAndSettle();
      expect(find.text('Level failed'), findsOneWidget);
      expect(find.text('Nib ran out of heat.'), findsOneWidget);
      expect(find.textContaining('heat left'), findsNothing);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(game(tester).spell, Spell.nearby);
      expect(game(tester).heat, 10);
      await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
      await tester.pumpAndSettle();
      for (final label in ['Give', 'Transfer', 'Hot']) {
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byTooltip('Confirm spell'));
      await tester.pumpAndSettle();
      await playToFirstLightExit(tester);
      expect(tester.getRect(find.byType(Chamber)), frame);
      final step = game(tester).step;
      expect(find.text('Level complete!'), findsNothing);
      await tester.pump(const Duration(milliseconds: 350));
      final chamber = tester.widget<Chamber>(find.byType(Chamber));
      expect(chamber.ending.value, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(game(tester).step, step);
      expect(find.text('Level complete!'), findsOneWidget);
      expect(find.textContaining('heat left'), findsNothing);
      await tester.tap(find.text('Levels'));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(
          'Level 3, First Light, The Ember Caves, complete',
        ),
        findsOneWidget,
      );
      final score = tester.widget<Text>(find.textContaining(' / 26')).data!;
      expect(score, isNot('0 / 26'));
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Nib and the Living Script'),
        findsOneWidget,
      );
      expect(find.text(score), findsOneWidget);
    });
  }

  for (final speed in Speed.values) {
    testWidgets('Nib keeps rising through the exit at ${speed.label}', (
      tester,
    ) async {
      await open(tester, transfer: true);
      await cycleTo(tester, speed);
      await tester.tap(find.byTooltip('Release Nib'));
      await tester.pump();
      final run = game(tester);
      while (run.y > -.19 && run.outcome == null && run.step < 1800) {
        run.advance();
      }
      await tester.pump();
      final flame = find.descendant(
        of: find.byType(Chamber),
        matching: find.image(const AssetImage(nibArt)),
      );
      final board = find.byType(Chamber);
      final view = tester
          .widget<Chamber>(board)
          .view(tester.getSize(board), EdgeInsets.zero);
      const frame = Duration(microseconds: 8333);
      final rise = view.cell * speed.quarters / 4 * frame.inMicroseconds / 1e6;
      var last = tester.getCenter(flame).dy;
      var flying = 0;
      for (var i = 0; i < 50 && flying < 3; i++) {
        await tester.pump(frame);
        final y = tester.getCenter(flame).dy;
        expect(last - y, closeTo(rise, rise * .25));
        last = y;
        if (run.outcome == Outcome.escaped) flying++;
      }
      expect(flying, 3);
      final step = run.step;
      final heat = run.remaining;
      double sceneTime() =>
          motionStep(run, tester.widget<Chamber>(find.byType(Chamber)).blend);
      final start = sceneTime();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        sceneTime() - start,
        closeTo(HeatEngine.hz * .1 * speed.quarters / 4, .001),
      );
      await tester.pumpAndSettle();
      expect(run.step, step);
      expect(run.remaining, heat);
      expect(flame, findsNothing);
      expect(find.text('Level complete!'), findsOneWidget);
      final stopped = sceneTime();
      expect(
        stopped,
        closeTo(step - 1 + HeatEngine.hz * Chamber.flightSeconds, .001),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(sceneTime(), stopped);
    });
  }

  testWidgets(
    'quarter speed, the level list and backgrounding preserve the same attempt',
    (tester) async {
      await open(tester);
      await cycleTo(tester, Speed.quarter);
      await play(tester, 4);
      expect(game(tester).step, 120);
      await tester.tap(find.text(Level.firstLight.title));
      await tester.pumpAndSettle();
      expect(find.text('Resume in The Ember Caves'), findsOneWidget);
      await tester.tap(find.text(Level.firstLight.title));
      await tester.pumpAndSettle();
      expect(game(tester).step, 120);
      await tester.tap(find.byTooltip('Resume'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(game(tester).step, 150);
      expect(find.byTooltip('Resume'), findsOneWidget);
    },
  );

  testWidgets(
    'small screen with large text can inspect timber, edit and pause',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      screen(tester, const Size(320, 568));
      await open(tester, transfer: true, debug: true);
      await tester.tap(find.bySemanticsLabel('Middle timber'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Thermal energy 0'), findsOneWidget);
      await tester.tap(find.byTooltip('Close debug mode'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Cancel changes'));
      await tester.pumpAndSettle();
      await play(tester, 5);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      expect(game(tester).heat, 10);
      await tester.tap(find.byTooltip('Resume'));
      await tester.pumpAndSettle();
      expect(find.text('Level complete!'), findsOneWidget);
      await tester.ensureVisible(find.text('Retry'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(game(tester).step, 0);
    },
  );
}
