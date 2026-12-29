import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/main.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial.dart';
import 'package:glyph/tutorial_bubble.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Frozen Sill heats the water in the same pass that melts the ice',
    (tester) async {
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
      while (run.outcome == null &&
          run.casts.length < 2 &&
          run.step < 5 * HeatEngine.hz) {
        run.advance();
      }
      expect(run.casts.map((cast) => cast.rule), run.program);
      final ice = run.casts.first.transfers.keys.single;
      expect(run.casts.last.transfers, {ice: 4 * quanta});
      // Pause partway through the animation of both transfers.
      for (var i = 0; i < HeatEngine.beat ~/ 2; i++) {
        run.advance();
      }
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Room(
            initial: run,
            settings: GameSettings(debug: true),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TutorialBubble), findsNothing);
      expect(find.textContaining('→'), findsWidgets);
      expect(find.text('−4'), findsOneWidget);
      if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
        // The first room can appear while iOS is fading the launch screen
        // and Flutter is still decoding the cavern and sprite textures.
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        final bytes = await binding.takeScreenshot('ordered');
        await File('${Directory.systemTemp.path}/glyph-thaw-ordered.png')
            .writeAsBytes(bytes);
      }
      await tester.tap(find.bySemanticsLabel('Resume'));
      for (var i = 0; i < 300 && run.outcome == null; i++) {
        await tester.pump(const Duration(milliseconds: 75));
      }
      expect(run.outcome, Outcome.escaped);
    },
  );

  testWidgets('use four slots to enter the middle chimney', (tester) async {
    await tester.pumpWidget(const GlyphApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(LevelBook.group(Level.threeChimneys)));
    await tester.tap(find.text(LevelBook.group(Level.threeChimneys)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Future<void> capture(String name) async {
      if (!const bool.fromEnvironment('GLYPH_CAPTURE')) return;
      if (name != 'transfer' && name != 'thaw') {
        await tester.pump(const Duration(milliseconds: 450));
      }
      final bytes = await binding.takeScreenshot(name);
      await File('${Directory.systemTemp.path}/glyph-thaw-$name.png')
          .writeAsBytes(bytes);
    }

    await tap(find.text('Three Chimneys'));
    await capture('start');
    for (final (index, (source, target, reach)) in [
      ('Hot', 'Meltable', 'Nearby'),
      ('Liquid', 'Meltable', 'Ahead'),
      (null, 'Meltable', 'Ahead'),
      (null, 'Flammable', 'Ahead'),
    ].indexed) {
      await tap(find.bySemanticsLabel(RegExp('Edit glyph ${index + 1}')));
      for (final label in [
        'Assemble',
        if (source != null) ...['Transfer', source] else 'Give',
        target,
        reach,
      ]) {
        await tap(find.text(label));
      }
      expect(find.byType(TutorialBubble), findsNothing);
      await tap(find.bySemanticsLabel('Confirm spell'));
    }
    final run = tester.widget<Chamber>(find.byType(Chamber)).attempt;
    await capture('ready');
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 55));
    }
    await capture('transfer');
    for (int i = 0; i < 18; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(TutorialBubble), findsNothing);
    await capture('thaw');
    for (int frame = 0; frame < 400 && run.outcome == null; frame++) {
      await tester.pump(const Duration(milliseconds: 75));
    }
    expect(run.outcome, Outcome.escaped);
    expect(run.x.floor(), 2);
    expect(run.panes.where((p) => p.full).single.column, 2);
    expect(run.bodies.singleWhere((b) => b.hangs).solid, isTrue);
    expect(run.waters, hasLength(3));
  });

  Inscription mark(
    Property target, {
    bool transfer = false,
    bool nearby = false,
  }) => Inscription.assembled((
    action: transfer ? HeatAction.transfer : HeatAction.give,
    source: transfer ? Property.hot : null,
    target: target,
    reach: nearby ? Spell.nearby : Spell.ahead,
  ));
  final heatPane = mark(Property.meltable, transfer: true);
  final melt = mark(Property.meltable);
  for (final (name, marks, column) in [
    ('blocked', <Inscription>[], null),
    (
      'left',
      [
        mark(Property.meltable, transfer: true, nearby: true),
        heatPane,
        melt,
        mark(Property.flammable, nearby: true),
      ],
      0,
    ),
    (
      'right',
      [
        melt,
        const Inscription.assembled((
          action: HeatAction.take,
          source: null,
          target: Property.hot,
          reach: Spell.left,
        )),
        mark(Property.flammable),
      ],
      4,
    ),
  ]) {
    testWidgets('Three Chimneys · $name', (tester) async {
      final run = Attempt(Level.threeChimneys, marks);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Room(initial: run, settings: GameSettings(), onAttempt: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Release Nib'));
      if (column == null) {
        await tester.pumpAndSettle();
        expect(find.text('Path blocked'), findsOneWidget);
        expect(run.outcome, Outcome.stalled);
        expect(run.step, greaterThan(0));
      } else {
        var seenHotSlag = false, seenThaw = false, seenSteam = false;
        for (int i = 0; i < 370 && run.y > 2.5 && run.outcome == null; i++) {
          await tester.pump(const Duration(milliseconds: 75));
          if (column != 4 || run.flows.isEmpty) continue;
          final flow = run.flows.single;
          final contact =
              !seenHotSlag && flow.conducted > 0 && run.waters.length == 2;
          final thaw =
              !seenThaw &&
              run.waters.length == 3 &&
              flow.rivulets.any((d) => d.submergedAt != null);
          final steam =
              !seenSteam &&
              flow.toWater > 0 &&
              run.mist.any(
                (p) =>
                    p.parent.meltsToWater &&
                    p.phase == Phase.vapour &&
                    p.y < 5.8,
              );
          if (contact || thaw || steam) {
            seenHotSlag |= contact;
            seenThaw |= thaw;
            seenSteam |= steam;
            if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
              final moment = contact
                  ? 'slag-contact'
                  : thaw
                  ? 'slag-thaw'
                  : 'slag-steam';
              final bytes = await binding.takeScreenshot(moment);
              await File('${Directory.systemTemp.path}/glyph-thaw-$moment.png')
                  .writeAsBytes(bytes);
            }
          }
        }
        if (column == 4) {
          expect(seenHotSlag, isTrue);
          expect(seenThaw, isTrue);
          expect(seenSteam, isTrue);
        }
        expect(run.x.floor(), column);
      }
      if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
        final bytes = await binding.takeScreenshot(name);
        await File('${Directory.systemTemp.path}/glyph-thaw-$name.png')
            .writeAsBytes(bytes);
      }
      if (column == null) return;
      for (int i = 0; i < 180 && run.outcome == null; i++) {
        await tester.pump(const Duration(milliseconds: 75));
      }
      expect(run.outcome, Outcome.escaped);
      expect(run.x.floor(), column);
      expect(run.panes.where((p) => p.full).single.column, column);
      expect(run.bodies.singleWhere((b) => b.hangs).solid, column != 0);
      if (column == 4) {
        await tester.pumpAndSettle();
        await tester.tap(find.bySemanticsLabel('Close'));
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Ice (4, 6)'), findsNothing);
        expect(find.bySemanticsLabel('Water (4, 6)'), findsOneWidget);
        expect(find.bySemanticsLabel('Ash pile (4, 6)'), findsOneWidget);
        expect(run.flows.single.toIce, 8 * quanta);
        expect(run.flows.single.toWater, greaterThan(0));
        expect(run.deposits[(4, 6)]!.grains, greaterThan(1));
        if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
          final bytes = await binding.takeScreenshot('ash');
          await File('${Directory.systemTemp.path}/glyph-thaw-ash.png')
              .writeAsBytes(bytes);
        }
      }
    });
  }

  testWidgets('inspect each glass pane in Three Chimneys', (tester) async {
    final run = Attempt(Level.threeChimneys);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: Room(
          initial: run,
          settings: GameSettings(debug: true),
          onAttempt: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final name in ['Glass (0, 2)', 'Glass (4, 3)', 'Glass (2, 4)']) {
      await tester.tap(find.bySemanticsLabel(name));
      await tester.pumpAndSettle();
      expect(find.text(name), findsOneWidget);
    }
    if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
      await tester.pump(const Duration(milliseconds: 450));
      final bytes = await binding.takeScreenshot('pane-inspector');
      await File('${Directory.systemTemp.path}/glyph-thaw-pane-inspector.png')
          .writeAsBytes(bytes);
    }
  });

  testWidgets('Check each starting chamber with its material sprites', (
    tester,
  ) async {
    for (final level in Level.values) {
      final run = Attempt(level);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Room(
            key: ValueKey(level),
            initial: run,
            settings: GameSettings(),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<Chamber>(find.byType(Chamber)).attempt, same(run));
      for (final b in run.bodies.where((b) => b.solid)) {
        expect(
          run.attached(b),
          run.hasProperty(b, Property.needsAttachment),
          reason: level.title,
        );
      }
      final board = tester.getRect(find.byType(Chamber));
      final view = tester
          .widget<Chamber>(find.byType(Chamber))
          .view(board.size, EdgeInsets.zero);
      final floor = view.position(0, level.grid.length.toDouble());
      if (!level.guided && level.mechanicLesson == null) {
        expect(find.byType(TutorialBubble), findsNothing);
      } else if (level.guided) {
        final prompt = tester.getRect(find.byType(TutorialBubble));
        expect(
          prompt.right <= board.left ||
              prompt.left >= board.right ||
              prompt.bottom <= board.top + view.position(0, 0).dy ||
              prompt.top >= board.top + floor.dy,
          isTrue,
          reason: level.title,
        );
      } else {
        expect(find.byType(TutorialBubble), findsOneWidget);
      }
      if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
        await tester.pump(const Duration(milliseconds: 250));
        final name = 'room-${level.index + 1}';
        final bytes = await binding.takeScreenshot(name);
        await File('${Directory.systemTemp.path}/glyph-thaw-$name.png')
            .writeAsBytes(bytes);
      }
    }
  });
}
