import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show MaterialApp, Dialog, AlertDialog;
import 'package:glyph/tutorial_bubble.dart';
import 'package:glyph/glyph.dart' show Etching;
import 'package:glyph/room.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/chamber.dart' show RoomControls;
import 'package:glyph/settings.dart';

void main() {
  for (final size in const [Size(320, 568), Size(390, 844), Size(1024, 768)]) {
    test('campaign doors and mechanism center between controls at $size', () {
      for (final room in HollowOpening.rooms) {
        final inset = size.width > size.height
            ? 0.0
            : RoomControls.bounds(
                size,
                room.profile,
                EdgeInsets.zero,
              ).meters.bottom;
        final view = ChamberView.opening(size, room, meterHeight: inset);
        final cave = Cavern.forLevel(room);
        final doors = cave.openings.values;
        final extents = doors
            .map((p) => Rect.fromCircle(center: p, radius: 89))
            .reduce((a, b) => a.expandToInclude(b));
        final upper = cave.openings[room.port(CubeSide.east)]!;
        final bounds = room.seedBed == null
            ? extents
            : extents.expandToInclude(
                Rect.fromPoints(upper, upper + const Offset(212, -168)),
              );
        final start = view.origin + bounds.topLeft * view.scale;
        final end = view.origin + bounds.bottomRight * view.scale;
        expect(start.dx, closeTo(size.width - end.dx, .001));
        expect(start.dy - inset, closeTo(size.height - end.dy, .001));
        expect(start.dx, greaterThan(11));
        expect(start.dy - inset, greaterThan(13));
      }
    });
    testWidgets('campaign controls keep separate targets at $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      final inset = size.height >= 700
          ? const FakeViewPadding(top: 47, bottom: 34)
          : const FakeViewPadding();
      tester.view.padding = tester.view.viewPadding = inset;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            settings: GameSettings(),
            initial: Attempt(HollowOpening.vestibule),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final backgrounds = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is Etching,
      );
      expect(backgrounds, findsNWidgets(2));
      final targets = [
        find.bySemanticsLabel('How to Play'),
        find.bySemanticsLabel('Settings'),
        find.bySemanticsLabel('Erase all glyphs'),
        find.bySemanticsLabel(RegExp('Edit glyph 1')),
        find.bySemanticsLabel(RegExp('Playback speed,')),
        find.bySemanticsLabel('Release Nib'),
      ];
      final boxes = <Rect>[];
      for (final f in targets) {
        expect(f, findsOneWidget);
        final rect = tester.getRect(f);
        expect((Offset.zero & size).contains(rect.center), isTrue);
        expect(rect.top, greaterThanOrEqualTo(inset.top));
        expect(rect.bottom, lessThanOrEqualTo(size.height - inset.bottom));
        for (final previous in boxes) {
          expect(
            previous.overlaps(rect),
            isFalse,
            reason: '$previous overlaps $rect',
          );
        }
        boxes.add(rect);
      }
      final note = tester.getRect(find.byType(TutorialBubble));
      expect(note.bottom, lessThan(boxes[3].top));
      final mouths = <Rect>[];
      for (final link in HollowOpening.vestibule.passages) {
        final target = find.bySemanticsLabel(RegExp('^${link.label},'));
        final rect = tester.getRect(target);
        expect(rect.width, greaterThanOrEqualTo(44));
        expect(rect.overlaps(note), isFalse, reason: '$rect vs $note');
        for (final previous in [...boxes, ...mouths]) {
          expect(
            rect.overlaps(previous),
            isFalse,
            reason: '${link.label} $rect overlaps $previous',
          );
        }
        mouths.add(rect);
      }
      await tester.tap(find.bySemanticsLabel('West, Spiral Stair, blocked'));
      await tester.pumpAndSettle();
      expect(find.text(CubeGate.collar.hint), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      await tester.tap(targets[3]);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Cancel changes').last, findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
  for (final campaign in [true, false]) {
    testWidgets('shared dialogs respect campaign mode $campaign', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Room(
            settings: GameSettings(),
            initial: Attempt(
              campaign ? HollowOpening.vestibule : Level.firstLight,
            ),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap(find.bySemanticsLabel('How to Play'));
      expect(find.byType(Dialog), findsOneWidget);
      expect(
        find.text('Choose a passage'),
        campaign ? findsOneWidget : findsNothing,
      );
      await tap(find.bySemanticsLabel('Close'));
      await tap(find.bySemanticsLabel('Settings'));
      await tester.drag(find.byType(ListView), const Offset(0, -700));
      await tester.pumpAndSettle();
      await tap(find.text('Reset levels'));
      expect(find.byType(AlertDialog), findsOneWidget);
      await tap(find.text('Cancel'));
      await tap(find.bySemanticsLabel('Back'));
      expect(tester.takeException(), isNull);
    });
  }
  final melt = Inscription.assembled((
    action: HeatAction.give,
    source: null,
    target: Property.meltable,
    reach: Spell.ahead,
  ));
  test('the vine wraps over and under the brass throughout the lift', () async {
    final room = HollowOpening.vestibule;
    final cave = Cavern.forLevel(room);
    final shoot = SeedChannel(cave, room, seed: 42);
    const size = Size(1300, 1800);
    final view = ChamberView.opening(size, room);
    for (final t in [.82, .91, 1.0]) {
      final rise =
          97 * Curves.easeInOut.transform(((t - .82) / .18).clamp(0.0, 1.0));
      final center = shoot.latch - Offset(0, 18 + rise);
      final recorder = ui.PictureRecorder();
      final c = Canvas(recorder)
        ..translate(12, 30)
        ..scale(1 / view.scale)
        ..translate(-view.origin.dx, -view.origin.dy)
        ..translate(-center.dx * view.scale, -center.dy * view.scale);
      PassagePainter(cave, view, room, t).paint(c, size);
      FirstShoot(view, shoot, t).paint(c, size);
      final picture = recorder.endRecording();
      final image = await picture.toImage(110, 65);
      picture.dispose();
      final pixels = (await image.toByteData())!;
      image.dispose();
      bool green(int x, int y) {
        final i = ((30 + y) * 110 + 12 + x) * 4;
        return pixels.getUint8(i + 1) > pixels.getUint8(i);
      }

      expect(green(0, 18), isTrue, reason: 'stem joint at $t');
      for (int i = 0; i < 5; i++) {
        expect(green(7 + i * 15, 0), i.isEven, reason: 'half-turn $i at $t');
      }
    }
  });

  test('only the returning shoot opens both branches', () {
    final room = HollowOpening.vestibule;
    final a = Attempt(room, [melt]);
    final gates = [room.port(CubeSide.south), room.port(CubeSide.east)];
    var sawMelt = false, sawSeed = false, sawLeaf = false;
    while (a.outcome == null && a.step < playStepLimit) {
      a.advance();
      if (a.waterCells.length > 2 && !HollowOpening.corkInCup(a)) {
        sawMelt = true;
        expect(a.shootProgress, 0);
      }
      if (a.shootProgress > 0 && a.shootProgress < 1) {
        sawSeed = true;
        expect(gates.any(a.outletOpen), isFalse);
      }
      if (a.shootProgress == 1) {
        sawLeaf = true;
        expect(gates.every(a.outletOpen), isTrue);
      }
    }
    expect(sawMelt && sawSeed && sawLeaf, isTrue);
    expect(a.outcome, Outcome.escaped);
  });
  test('the two-cell pool spills into soil and the shoot stays in rock', () {
    final room = HollowOpening.vestibule;
    final cave = Cavern.forLevel(room);
    final route = SeedChannel(cave, room);
    for (double x = -40; x <= 90; x++) {
      final point = route.lip + Offset(x, -22);
      expect(cave.rock.contains(point), isFalse);
      expect(cave.lips.contains(point), isFalse);
      expect(cave.retainingRock.contains(point), isFalse);
    }
    expect(cave.rock.contains(route.lip + const Offset(9, 29)), isTrue);
    expect(cave.rock.contains(route.root), isFalse);
    final lengths = <double>{};
    for (int seed = 1; seed <= 64; seed++) {
      final route = SeedChannel(cave, room, seed: seed);
      lengths.add(route.stem.length);
      for (double d = 0; d <= route.stem.length; d += 2) {
        final point = route.stem.getTangentForOffset(d)!.position;
        expect(
          cave.rock.contains(point) || route.pocket.contains(point),
          isTrue,
          reason: 'Shoot leaves the wall at $point',
        );
      }
    }
    expect(lengths.length, greaterThan(60));
    final a = Attempt(room, [melt]);
    final bed = room.seedBed!;
    final lip = bed.lip(a);
    expect(lip.basinWidth, 2);
    expect(lip.surfaceGap(), greaterThan(SeedBed.lipGap));
    expect(a.soilWater, 0);
    while (a.outcome == null && a.step < playStepLimit) {
      a.advance();
      bed.checkContainment(a);
      expect(
        a.spillRisks.where((risk) => risk.row == bed.row),
        isEmpty,
        reason: 'step ${a.step}',
      );
      if (a.waterCells.length > 2) {
        expect(
          a.waterCells.fold<int>(a.soilWater, (n, b) => n + b.liquidUnits),
          Body.waterLatent * 3 ~/ 2,
        );
      }
    }
    expect(a.soilWater, greaterThanOrEqualTo(SeedBed.germination));
    expect(1 - lip.surfaceGap(), lessThanOrEqualTo(1 - SeedBed.lipGap));
    expect(a.outcome, Outcome.escaped);
    expect(
      lip.basin.fold<int>(a.soilWater, (total, b) => total + b.liquidUnits),
      Body.waterLatent * 3 ~/ 2,
    );
  });
  test('the original low bank fails as soon as meltwater arrives', () {
    final a = Attempt(HollowOpening.vestibule, [melt]);
    final bed = a.seedBed!;
    a.banks[(bed.column, bed.row)] = .29;
    bed.checkContainment(a);
    expect(
      () {
        while (a.outcome == null && a.step < playStepLimit) {
          a.advance();
        }
      },
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'violation',
          contains('Water above bank'),
        ),
      ),
    );
  });
  test('the cup needs soil on a solid footing', () {
    expect(
      () => const SeedBed(0, 0).validate(['w_.', '###']),
      throwsArgumentError,
    );
    expect(
      () => const SeedBed(0, 0).validate(['w_#', '##.']),
      throwsArgumentError,
    );
  });
  test('a seed bed needs a continuous bank and paired shutters', () {
    final room = HollowOpening.vestibule;
    final broken = [...room.grid]..[4] = '#....';
    for (final rows in [broken, room.grid]) {
      expect(
        () => CampaignRoom(
          'A',
          'Test',
          Level.thinGlass,
          rows,
          passages: rows == broken
              ? room.passages
              : [
                  for (final link in room.passages)
                    CubePassage(
                      link.cell,
                      link.side,
                      'B',
                      'Test',
                      CubeGate.open,
                    ),
                ],
          seedBed: room.seedBed,
        ),
        throwsArgumentError,
      );
    }
  });
  Attempt play(
    RoomPlan plan, [
    List<Inscription> marks = const [],
    Outlet? target,
  ]) {
    final a = Attempt(plan, marks, target);
    Cavern.forLevel(plan);
    while (a.outcome == null && a.step < playStepLimit) {
      a.advance();
    }
    return a;
  }

  test('campaign rooms share the grid and profile checks', () {
    expect(
      () => CampaignRoom('A', 'Test', Level.kindling, ['..']),
      throwsArgumentError,
    );
    expect(
      () => CampaignRoom.channels('A', 'Test', Level.kindling, 3, 2, [
        (0, 0, 'P.'),
        (1, 0, '.'),
      ]),
      throwsArgumentError,
    );
    expect(
      () => CampaignRoom('A', 'Test', Level.kindling, ['P'], startCharge: 0),
      throwsArgumentError,
    );
    expect(
      () => CampaignRoom('A', 'Test', Level.kindling, ['PP']),
      throwsArgumentError,
    );
    for (final room in HollowOpening.rooms) {
      final run = Attempt(room);
      expect(run.grid, same(room.grid));
      expect(run.marks, hasLength(room.profile.slotCount));
      expect(run.spillRisks, isEmpty);
      expect(run.capacity, room.profile.capacity);
    }
  });
  test('the campaign preserves the original proposal simulation', () {
    for (final room in HollowOpening.rooms) {
      final original = RoomPlan(room.profile, room.grid);
      expect(room.startCharge, original.startCharge);
      for (final marks in [
        <Inscription>[],
        [melt],
      ]) {
        final run = play(room, marks);
        final reference = play(original, marks, room.forward);
        if (room.seedBed == null || marks.isEmpty) {
          expect(run.step, reference.step);
          expect(run.remaining, reference.remaining);
        } else {
          // The campaign spill changes buoyancy and the wait for the gate.
          expect(run.step, lessThan(playStepLimit));
          final replay = play(room, marks);
          expect(run.step, replay.step);
          expect(run.remaining, replay.remaining);
        }
        expect(run.outcome, reference.outcome);

        expect(run.waterCells.length, reference.waterCells.length);
      }
    }
  });

  test('each face leads to its atlas neighbour and both branches share the shutter', () {
    final door = HollowOpening.northDoor;
    final hall = HollowOpening.vestibule;
    for (final room in [door, hall]) {
      expect(room.passages.map((link) => link.side), CubeSide.values);
      expect(
        room.passages.map((link) => link.address),
        room == door
            ? ['', '3C2', '3B1', '3D1', '4C1', '2C1']
            : ['3C1', '3C3', '3B2', '3D2', '4C2', '2C2'],
      );
    }
    List<String> open(Attempt a) => (a.plan as CampaignRoom).passages
        .where((p) => p.open(HollowOpening.rooted(a)))
        .map((p) => p.address)
        .toList();
    expect(open(Attempt(door)), ['3C2', '3D1']);
    expect(open(play(hall)), ['3C1']);
    final run = Attempt(hall, [melt]);
    while (run.outcome == null && run.step < playStepLimit) {
      run.advance();
      if (run.bodies.first.top <= 5) expect(open(run), ['3C1']);
    }
    expect(open(run), ['3C1', '3C3', '3D2']);
  });

  test('constructor requires a distinct outward cell for every passage', () {
    const west = CubePassage((0, 0), CubeSide.west, 'A', 'Left');
    const east = CubePassage((2, 0), CubeSide.east, 'B', 'Right');
    CampaignRoom make(String row, List<CubePassage> links) =>
        CampaignRoom.channels('Z', 'Fork', Level.kindling, 3, 1, [
          (0, 0, row),
        ], passages: links);
    expect(() => make('<P>', [west]), throwsArgumentError);
    expect(() => make('>P>', [west, east]), throwsArgumentError);
    expect(() => make('<P>', [west, west]), throwsArgumentError);
    expect(
      () => make('<P>', [
        west,
        const CubePassage((2, 0), CubeSide.west, 'B', 'Right'),
      ]),
      throwsArgumentError,
    );
    final fork = make('<P>', [west, east]);
    for (final link in fork.passages) {
      expect(play(fork, [], fork.port(link.side)).crossedPassage, same(link));
    }
  });

  test('return is possible without thawing either shutter exit', () async {
    final room = HollowOpening.vestibule;
    final back = Attempt(room, [], room.port(CubeSide.north));
    expect(await forecastFailure(back), isNull);
    for (final side in [CubeSide.east, CubeSide.south]) {
      final run = play(room, [], room.port(side));
      expect(run.outcome, Outcome.stalled);
      expect(run.crossedPassage, isNull);
    }
  });

  test('crossings follow each selected open port', () {
    for (final room in HollowOpening.rooms) {
      for (final link in room.passages) {
        final port = room.port(link.side);
        final a = play(room, link.gate == CubeGate.shoot ? [melt] : [], port);
        final cave = Cavern.forLevel(room);
        final end = cave.openings[port]!;
        expect(cave.rock.contains(end), isFalse);
        for (int i = 0; i <= Cavern.passageReach; i += 4) {
          expect(
            cave.rock.contains(
              end -
                  Offset(port.dx.toDouble(), port.dy.toDouble()) * i.toDouble(),
            ),
            isFalse,
            reason: link.label,
          );
        }
        if (link.open(true)) {
          expect(a.outcome, Outcome.escaped, reason: link.label);
          expect(a.escapedThrough, port);
          expect(a.crossedPassage, same(link));
        } else {
          expect(a.outcome, Outcome.stalled, reason: link.label);
          expect(a.escapedThrough, isNull);
        }
      }
    }
  });

  test(
    'return from the fork, then cross the other branch with the same cup',
    () {
      final room = HollowOpening.vestibule;
      final a = play(room, [melt]);
      for (final side in [CubeSide.north, CubeSide.east]) {
        a.advanceFlightTo(120);
        a.redirect(room.port(side));
        for (int i = 0; i < playStepLimit && a.outcome == null; i++) {
          a.advance();
        }
        expect(
          a.crossedPassage?.side,
          side,
          reason: '${a.outcome} ${a.step} ${a.x},${a.y} ${a.stallReason}',
        );
        expect(HollowOpening.rooted(a), isTrue);
      }
    },
  );

  test('North Door opens on release with a blank strip', () {
    final a = play(HollowOpening.northDoor);
    expect(a.outcome, Outcome.escaped);
    expect(a.program, isEmpty);
    expect(GameSettings().finish(a), isNull);
  });
  test('the frozen seam follows both banks and leaves the ice face clear', () {
    final room = HollowOpening.vestibule;
    final cave = Cavern.forLevel(room);
    final row = room.grid.indexWhere((line) => line.contains('I'));
    final col = room.grid[row].indexOf('I');
    final fit = cave.lips.shift(
      -Offset(
        470 + 144 * (col - room.grid.first.length / 2),
        Cavern.gridTop + 144 * row,
      ),
    );
    for (final x in [2.0, 142.0]) {
      expect(fit.contains(Offset(x, 72)), isTrue);
    }
    expect(fit.contains(const Offset(72, 72)), isFalse);
  });

  test('Vestibule holds the cork until the ice melts', () async {
    final plan = HollowOpening.vestibule;
    final idle = play(plan);
    expect(idle.outcome, Outcome.stalled);
    expect(idle.bodies.first.top, 2);
    expect(idle.bodies.firstWhere((b) => b.meltsToWater).received, 0);
    final a = play(plan, [melt]);
    expect(a.outcome, Outcome.escaped);
    expect(a.bodies.first.top, greaterThan(5));
    expect(a.waterCells.length, greaterThan(idle.waterCells.length));
    expect(await forecastFailure(Attempt(plan, [melt])), isNull);
    expect(GameSettings().finish(a), isNull);
  });
}
