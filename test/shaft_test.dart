import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/phase_painter.dart';
import 'package:glyph/shaft.dart';

Inscription glyph(Property target, Spell reach) => reach == Spell.empty
    ? const Inscription.empty()
    : Inscription.assembled((
        action: target == Property.liquid
            ? HeatAction.transfer
            : HeatAction.give,
        source: target == Property.liquid ? Property.hot : null,
        target: target,
        reach: reach,
      ));

const transferTimber = Inscription.assembled((
  action: HeatAction.transfer,
  source: Property.hot,
  target: Property.flammable,
  reach: Spell.ahead,
));

void checkBalance(
  Attempt run, {
  required double initialEnergy,
  required double initialMass,
}) {
  var energy = run.heat + run.exportedEnergy, mass = run.exportedMass;
  for (final source in run.sources) {
    energy += source.remaining / quanta;
  }
  for (final body in run.fuel) {
    energy += body.energy;
    mass += body.mass * body.fraction;
  }
  for (final pile in run.deposits.values) {
    energy += pile.energy;
    mass += pile.mass;
  }
  for (final p in run.particles) {
    energy += p.energy;
    mass += p.mass;
    if (p.y >= 0) {
      expect(run.walls[p.y.floor()][p.x.floor()], isFalse);
    }
    if (!p.buoyant) {
      final dx = p.x - run.x, dy = p.y - run.y;
      expect(
        math.sqrt(dx * dx + dy * dy),
        greaterThanOrEqualTo(HeatEngine.radius - 1e-8),
      );
    }
  }
  expect(energy, closeTo(initialEnergy + run.recoveredHeat, 1e-8));
  expect(mass, closeTo(initialMass, 1e-8));
}

void main() {
  group('The Siphon', () {
    test(
      'wisps linger below solid glass and rise through the opening',
      () async {
        const level = Level.siphon;
        final run = Attempt(level, [
          glyph(Property.liquid, Spell.nearby),
          glyph(Property.meltable, Spell.ahead),
        ]);
        while (run.panes.last.received == 0 && run.outcome == null) {
          run.advance();
        }
        // Isolate the evaporated beads from the incoming steam and rain.
        run.mist.retainWhere((p) => p.evaporation != null);
        expect(run.mist, isNotEmpty);
        final pane = run.panes.last;
        final cave = Cavern.forLevel(level);
        final view = ChamberView(const ui.Size(940, 1540), level.grid);
        final face = view.position(pane.column + .5, pane.bottom);
        final shaders = await MaterialShaders.load();
        addTearDown(shaders.dispose);
        Future<int> topOfMist() async {
          // Rasterize just the two cells straddling the underside of the pane.
          final cell = view.cell.round();
          final recorder = ui.PictureRecorder();
          final canvas = ui.Canvas(recorder)
            ..translate(cell / 2 - face.dx, cell - face.dy);
          drawMist(
            canvas,
            view,
            cave,
            run,
            run.step / HeatEngine.hz,
            1,
            shaders,
          );
          final picture = recorder.endRecording();
          final image = await picture.toImage(cell, cell * 2);
          picture.dispose();
          final pixels = (await image.toByteData())!;
          image.dispose();
          for (var i = 3; i < pixels.lengthInBytes; i += 4) {
            if (pixels.getUint8(i) > 0) return i ~/ (4 * cell) - cell;
          }
          fail('Expected visible vapour');
        }

        final start = run.step;
        for (final elapsed in [0, 48, 132]) {
          while (run.step < start + elapsed && run.outcome == null) {
            run.advance();
          }
          expect(pane.solid, isTrue);
          expect(await topOfMist(), greaterThanOrEqualTo(0));
        }
        while (pane.solid && run.step < start + 360 && run.outcome == null) {
          run.advance();
        }
        expect(pane.solid, isFalse);
        for (int i = 0; i < 72; i++) {
          run.advance();
        }
        expect(await topOfMist(), lessThan(0));
      },
    );

    test('condensation meets the seeded rock above the left shaft', () {
      const room = Level.siphon;
      for (final cave in [
        Cavern.forLevel(room),
        for (final seed in [room.seed, 17, 42, 100]) Cavern(room.grid, seed),
      ]) {
        for (final x in [3.14, 3.5, 3.86]) {
          final roof = cave.ceilingAt(x, 5);
          final point = Offset(
            470 + 144 * (x - room.grid.first.length / 2),
            370 + 144 * roof,
          );
          expect(cave.rock.contains(point.translate(0, -.5)), isTrue);
          expect(cave.rock.contains(point.translate(0, .5)), isFalse);
        }
      }
    });

    test('the sunlight and gate align over the right shaft', () {
      const level = Level.siphon;
      final cave = Cavern.forLevel(level);
      expect((level.exitLeft, level.exitRight), (4, 6));
      expect(cave.sunlight, const Offset(758, 180));
      expect(cave.rock.contains(const Offset(686, 1250)), isTrue);
      expect(cave.rock.contains(const Offset(686, 1440)), isFalse);
    });

    test('Nearby hits local cells and their neighbours warm by contact', () {
      final run = Attempt(Level.siphon, [
        const Inscription.assembled((
          action: HeatAction.give,
          source: null,
          target: Property.liquid,
          reach: Spell.nearby,
        )),
        const Inscription.empty(),
      ]);
      while (run.outcome == null && run.step < 1200 && run.casts.isEmpty) {
        run.advance();
      }
      expect(run.nearbyCentre, (3, 6));
      expect(run.casts.single.transfers, {
        run.waters[0]: 2 * quanta,
        run.waters[1]: 2 * quanta,
      });
      expect(run.waters.last.received, 0);
      expect(run.sources.map((s) => s.remaining / quanta), [30, 30]);
      expect(run.casts.single.donor, isNull);
      expect(run.spentHeat, 4);
      for (var i = 0; i < HeatEngine.beat; i++) {
        run.advance();
      }
      expect(run.sources.first.supplied, 0);
      expect(run.sources.first.conducted, 0);
      expect(run.sources.last.conducted, 0);
      expect(run.waters.last.received, greaterThan(0));
      expect(run.waters.last.received, run.waters.last.conducted);
      expect(run.casts.single.transfers, isNot(contains(run.waters.last)));
      while (run.outcome == null &&
          run.step < 1200 &&
          run.waters.last.gap == 0) {
        run.advance();
      }
      expect(run.waters.last.gap, greaterThan(0));
      expect(run.waters.last.gap, run.waters.first.gap);
      expect(run.heat, lessThan(64));
    });

    test('lava bubbles rise independently and stop when their cell cools', () {
      List<Offset> bubbles(double time, int column, double heat) {
        final canvas = TestRecordingCanvas();
        LavaBubbles(
          time,
          column,
          heat,
        ).paint(canvas, const ui.Size.square(144));
        return [
          for (final call in canvas.invocations)
            if (call.invocation.memberName == #drawCircle)
              call.invocation.positionalArguments.first as Offset,
        ];
      }

      final hot = bubbles(0, 0, 1);
      expect(hot, isNotEmpty);
      expect(bubbles(.1, 0, 1).first.dy, lessThan(hot.first.dy));
      expect(bubbles(0, 1, 1), isNot(equals(hot)));
      expect(bubbles(.1, 1, 0), isEmpty);
    });

    test('lava sits one row above water with no shared edge', () {
      final run = Attempt(Level.siphon);
      final cave = Cavern.forLevel(run.level);
      expect(run.grid.last, '###WWW');
      expect(run.sources.map((s) => (s.column, s.row)), [(1, 6), (2, 6)]);
      expect(run.waters.map((b) => (b.column, b.row, b.width)), [
        (3, 7, 1),
        (4, 7, 1),
        (5, 7, 1),
      ]);
      // The right well touches the pool only at the corner. No heat
      // can cross the stone under it without a glyph.
      expect(cave.rock.contains(const Offset(398, 1306)), isFalse);
      expect(cave.rock.contains(const Offset(398, 1450)), isTrue);
      expect(cave.rock.contains(const Offset(542, 1450)), isFalse);
      for (final x in [110.0, 254.0, 398.0, 542.0, 686.0, 830.0]) {
        expect(cave.rock.contains(Offset(x, 1523)), isTrue);
      }
      for (final (y, row) in run.grid.indexed) {
        for (final (x, cell) in row.split('').indexed) {
          final probes = 'LWG'.contains(cell)
              ? const [.5, 72.0, 143.5]
              : const [72.0];
          for (final dx in probes) {
            for (final dy in probes) {
              final point = Offset(38 + 144 * x + dx, 370 + 144 * y + dy);
              expect(
                cave.rock.contains(point),
                cell == '#',
                reason: '($x, $y)',
              );
            }
          }
        }
      }
    });

    test(
      'either slot can resolve first and the runoff separates in flight',
      () {
        final run = Attempt(Level.siphon, [
          glyph(Property.meltable, Spell.ahead),
          glyph(Property.liquid, Spell.ahead),
        ]);
        final sequence = <Property>[];
        var separated = false;
        while (run.step < 30 * HeatEngine.hz && run.outcome == null) {
          run.advance();
          for (final rule in run.casts.map((c) => c.rule)) {
            if (sequence.lastOrNull != rule.target) sequence.add(rule.target);
          }
          for (final f in run.flows) {
            separated |= f.coating && f.rivulets.any((r) => r.y > run.y + .6);
            for (final r in f.rivulets) {
              expect(r.y + r.radius, lessThanOrEqualTo(run.grid.length + 1e-8));
            }
          }
        }
        expect(sequence, [Property.liquid, Property.meltable]);
        expect(separated, isTrue);
        expect(run.flows.single.rivulets, hasLength(4));
        expect(
          run.flows.single.rivulets.every((r) => r.submergedAt != null),
          isTrue,
        );
        expect(run.outcome, Outcome.escaped);
        expect(run.heat, closeTo(23.17, .01));
      },
    );

    for (final water in [Spell.empty, Spell.ahead, Spell.nearby]) {
      for (final glass in [Spell.empty, Spell.ahead, Spell.nearby]) {
        test('${water.name} water, ${glass.name} glass', () {
          final run = Attempt(Level.siphon, [
            glyph(Property.liquid, water),
            glyph(Property.meltable, glass),
          ]);
          int waterHeat() => run.waters.fold(0, (n, b) => n + b.received);
          int supplied() => run.sources.fold(0, (n, s) => n + s.supplied);
          final path = <(int, int)>{};
          final phases = <Phase>{};
          var dragged = false, continued = false;
          var returned = 0, splashes = 0;
          while (run.step < 30 * HeatEngine.hz && run.outcome == null) {
            run.advance();
            for (final hit in run.impacts.where((h) => h.step == run.step)) {
              returned += hit.returned;
              if (hit.returned == 0) splashes++;
            }
            path.add((run.x.floor(), run.y.floor()));
            for (final p in run.mist) {
              phases.add(p.phase);
            }
            // Condensation, evaporation and refill change the whole surface.
            for (final b in run.waters) {
              expect(b.gap, run.waters.first.gap);
            }
            final airborne = run.mist.fold(0.0, (n, p) => n + p.mass);
            expect(
              airborne + run.exportedMass,
              closeTo(
                run.waters.fold<double>(0, (sum, b) => sum + b.gap),
                1e-8,
              ),
            );
            if (run.panes.last.received > 0) {
              expect(
                run.mist.where((p) => p.x.floor() == run.panes.last.column),
                everyElement(
                  predicate<Condensate>((p) => p.phase == Phase.vapour),
                ),
              );
            }
            final vapour = run.mist
                .where((p) => p.phase == Phase.vapour)
                .fold(0, (n, p) => n + p.latent);
            expect(
              vapour + run.wallHeat + (run.exportedEnergy * quanta).round(),
              run.waters.fold<int>(
                run.evaporationHeat,
                (n, b) => n + b.vaporised,
              ),
            );
            for (final flow in run.flows.where((f) => f.coating)) {
              dragged |=
                  run.velocity > .3 && flow.returned > 0 && flow.liquid < 1;
              continued |= dragged && flow.liquid == 1;
            }
            final fromSlag = run.flows.fold<int>(0, (n, f) => n + f.toWater);
            final absorbed =
                waterHeat() -
                fromSlag +
                run.evaporationHeat +
                run.panes.first.received +
                run.panes.last.received;
            expect(
              run.remaining + absorbed - run.contactHeat,
              64 * quanta + run.recovered + supplied(),
            );
            expect(run.remaining, lessThanOrEqualTo(64 * quanta));
            expect(supplied() + fromSlag, waterHeat());
            for (final s in run.sources) {
              expect(s.remaining, inInclusiveRange(0, 30 * quanta));
            }
            expect(
              run.casts.map((c) => c.amount),
              everyElement(lessThanOrEqualTo(4 * quanta)),
            );
            for (final b in run.waters.where((b) => b.spans(run.x))) {
              expect(run.y + HeatEngine.radius, lessThan(b.row + b.gap));
            }
            if (run.x >= 4 && run.x < 5 && run.y >= 7) {
              expect(run.waters[1].passable, isTrue);
              expect(run.y - HeatEngine.radius, greaterThan(7));
            }
            if (run.y < 1 + HeatEngine.radius) expect(run.clear, isTrue);
          }
          if (water == Spell.empty || glass == Spell.empty) {
            expect(run.outcome, Outcome.stalled);
            expect(
              run.obstacle,
              water == Spell.empty ? run.waters.first : run.panes.last,
            );
            return;
          }
          expect(
            path,
            containsAllInOrder([
              (0, 4),
              (1, 5),
              (2, 5),
              (3, 6),
              (4, 7),
              (5, 6),
              (5, 0),
            ]),
          );
          final reserves = run.sources.map((s) => s.remaining).toList();
          expect((reserves.first - reserves.last).abs(), lessThanOrEqualTo(1));
          expect(reserves.reduce((a, b) => a + b) + supplied(), 60 * quanta);
          final split = water == Spell.nearby;
          expect(supplied() / quanta, closeTo(split ? 55.91 : 36, .01));
          expect(run.flows.last.toWater, greaterThan(0));
          final right = run.waters.last;
          // Mixing the lava keeps the local donor warm through the last
          // split. Only Nearby sends a net glyph pulse to the far cell.
          expect(right.received - right.conducted, split ? 5305 : 0);
          expect(run.outcome, Outcome.escaped);
          expect(path, isNot(contains((2, 7))));
          expect(phases, containsAll(Phase.values));
          expect(run.waters.last.returned, 0);
          // The late steam comes from the slag in the open shaft.
          expect(run.mist, isNotEmpty);
          expect(
            run.mist.every((p) => p.phase == Phase.vapour && p.parent == right),
            isTrue,
          );
          expect(run.exportedMass, split ? greaterThan(0) : 0);
          expect(returned, greaterThan(0));
          expect(returned, run.waters.fold<int>(0, (n, b) => n + b.returned));
          expect(splashes, 4);
          expect(dragged && continued, isTrue);
          expect(run.contactHeat, greaterThan(0));
          expect(run.flows.every((f) => !f.coating), isTrue);
          expect(run.panes.last.full, isTrue);
          expect(run.panes.first.full, glass == Spell.nearby);
          expect(
            run.heat,
            closeTo(
              glass == Spell.nearby
                  ? (split ? 9.07 : 9.72)
                  : (split ? 22.52 : 23.17),
              .01,
            ),
          );
        });
      }
    }
  });

  test('an empty program fails at release without moving or spending heat', () {
    final run = Attempt(Level.firstLight);
    final initial = (run.x, run.y);
    run.advance();
    expect(run.outcome, Outcome.stalled);
    expect(run.step, 0);
    expect((run.x, run.y), initial);
    expect(run.fuel.every((b) => b.received == 0), isTrue);
    expect(run.heat, Level.firstLight.startingHeat);
  });

  test('a stationary Nib can still recover heat or wait for falling ash', () {
    final run = Attempt(Level.firstLight)
      ..y = HeatEngine.waitingY
      ..remaining -= quanta;
    run.particles.add(Parcel(1, 2.5, 3, 0, 0, buoyant: false, mass: .175));
    for (var i = 0; i < HeatEngine.hz; i++) {
      run.advance();
    }
    expect(run.heat, 9.6);
    expect(run.outcome, isNull);
    for (var i = 0; i < HeatEngine.hz; i++) {
      run.advance();
    }
    expect(run.heat, 10);
    expect(run.outcome, isNull);
    while (run.outcome == null && run.step < HeatEngine.hz * 6) {
      run.advance();
    }
    expect(run.deposits.values.single.grains, 1);
    expect(run.outcome, Outcome.stalled);
  });

  test('glyph commits once on each beat while motion continues', () {
    final a = Attempt(Level.firstLight, [
      glyph(Property.flammable, Spell.ahead),
    ]);
    while (a.step < 695 && a.outcome == null) {
      a.advance();
    }
    expect(a.heat, 10);
    a.advance();
    expect(a.heat, 6);
    expect(a.casts.single.transfers, {a.fuel[1]: 4 * quanta});
    final start = a.y;
    for (int i = 1; i < HeatEngine.beat; i++) {
      a.advance();
      expect(a.heat, closeTo(6 + i * .6 / HeatEngine.hz, 1e-10));
      expect(a.fuel[1].received, 4 * quanta);
    }
    expect(a.y, lessThan(start));
    a.advance();
    expect(a.heat, 2.12);
  });

  test('recovery stops at capacity and cannot revive an extinguished Nib', () {
    final run = Attempt(Level.firstLight, [
      glyph(Property.flammable, Spell.ahead),
    ])..remaining -= quanta;
    for (int i = 0; i < 3 * HeatEngine.hz; i++) {
      run.advance();
      if (i == HeatEngine.hz - 1) expect(run.heat, 9.6);
    }
    expect(run.heat, 10);
    expect(run.recoveredHeat, 1);
    final lost = Attempt(Level.firstLight, [
      glyph(Property.flammable, Spell.nearby),
    ]);
    for (int i = 0; i < 10 * HeatEngine.hz; i++) {
      lost.advance();
    }
    expect(lost.step, 744);
    expect(lost.heat, 0);
    expect(lost.recoveredHeat, .24);
  });
  for (final spell in [Spell.ahead, Spell.nearby]) {
    test('${spell.name} keeps the entire flame clear of affected timber', () {
      final a = Attempt(Level.firstLight, [glyph(Property.flammable, spell)]);
      var closest = double.infinity;
      while (a.outcome == null && a.step < 14 * HeatEngine.hz) {
        a.advance();
        if (a.obstacle != null && a.obstacle!.received > 0) {
          closest = math.min(closest, a.y - 1);
          expect(a.y, greaterThan(1 + HeatEngine.radius));
        }
      }
      expect(closest, greaterThanOrEqualTo(HeatEngine.castingDistance - 1e-9));
      expect(closest, lessThan(1));
    });
  }

  test('First Light keeps the grass rooted and the ledges fitted', () {
    final cave = Cavern.forLevel(Level.firstLight);
    expect(cave.plants, isNotEmpty);
    for (final (root, _) in cave.plants) {
      expect(cave.rock.contains(root.translate(0, 1)), isTrue);
      expect(cave.rock.contains(root.translate(0, -1)), isFalse);
    }
    for (final x in [326.0, 614.0]) {
      // A fitted stone ledge directly beneath each lava cell.
      expect(cave.rock.contains(Offset(x, 801)), isFalse);
      expect(cave.rock.contains(Offset(x, 803)), isTrue);
    }
    expect(cave.rock.contains(const Offset(470, 1521)), isFalse);
    expect(cave.rock.contains(const Offset(470, 1523)), isTrue);
  });

  test('1000 seeds repeat, keep the same cells and lock the timber faces', () {
    final lengths = <int>{};
    for (int seed = 0; seed < 1000; seed++) {
      final cave = Cavern(Level.firstLight.grid, seed);
      final length = cave.rock.computeMetrics().single.length;
      expect(
        Cavern(Level.firstLight.grid, seed).rock.computeMetrics().single.length,
        length,
      );
      lengths.add(length.round());
      for (final (j, row) in Level.firstLight.grid.indexed) {
        for (var i = 0; i < row.length; i++) {
          final solid = row[i] == '#';
          if (!solid &&
              (j == cave.grid.length - 1 || cave.grid[j + 1][i] == '#')) {
            // Both ends of the full ash sprite must rest on this cell edge.
            for (final dx in const [5.0, 72.0, 136.0]) {
              final base = Offset(110 + 144 * i + dx, 370.0 + 144 * (j + 1));
              if (!cave.rock.contains(base.translate(0, .5)) ||
                  cave.rock.contains(base.translate(0, -.5))) {
                fail('Seed $seed moved the floor of cell ($i,$j) at $dx');
              }
            }
          }
          // A rounded outcrop can project up to 32 units into air. Timber and lava
          // still need the whole square right up to the material seam.
          final probes = switch (row[i]) {
            '#' => const [22.0, 72.0, 122.0],
            '.' || 'P' => const [33.0, 72.0, 111.0],
            _ => const [.5, 72.0, 143.5],
          };
          for (final dx in probes) {
            for (final dy in probes) {
              if (cave.rock.contains(
                    Offset(110 + 144 * i + dx, 370 + 144 * j + dy),
                  ) !=
                  solid) {
                fail('Seed $seed changed cell ($i,$j) at $dx,$dy');
              }
            }
          }
        }
      }
      expect(cave.rock.contains(const Offset(253, 410)), isTrue);
      expect(cave.rock.contains(const Offset(687, 410)), isTrue);
    }
    expect(lengths.length, greaterThan(100));
  });

  test('ash lands above the first support, including a lava surface', () {
    final run = Attempt(Level.firstLight)..y = HeatEngine.waitingY;
    for (final (column, row) in [(1, 1), (2, 2), (3, 5), (4, 6)]) {
      run.particles.add(
        Parcel(column, column + .5, row + .5, 0, 0, buoyant: false, mass: .175),
      );
    }
    for (int i = 0; i < HeatEngine.hz * 4 && run.particles.isNotEmpty; i++) {
      run.advance();
    }
    expect(run.particles, isEmpty);
    expect(
      run.deposits.keys,
      unorderedEquals([(1, 1), (2, 7), (3, 6), (4, 6)]),
    );
    for (final pile in run.deposits.values) {
      expect(pile.grains, 1);
      expect(pile.mass, .175);
    }
  });

  test('ash pushes Nib down before parting and resting on the rock', () {
    final run = Attempt(Level.firstLight, [transferTimber]);
    var highest = 7.5, drop = 0.0, falling = 0;
    while (run.step < 14 * HeatEngine.hz && run.outcome == null) {
      run.advance();
      highest = math.min(highest, run.y);
      drop = math.max(drop, run.y - highest);
      if (run.velocity > 0) falling++;
    }
    expect(drop, greaterThan(.7));
    expect(falling, greaterThan(HeatEngine.hz));
    expect(run.particles, isEmpty);
    expect(run.deposits.map((cell, pile) => MapEntry(cell, pile.grains)), {
      (3, 6): 2,
      (2, 7): 22,
    });
    for (final pile in run.deposits.values) {
      expect(pile.mass, closeTo(pile.grains * .175, 1e-8));
      expect(pile.energy, closeTo(pile.grains * .15, 1e-8));
    }
  });

  for (final reach in [Spell.ahead, Spell.nearby]) {
    test('First Light checks ${reach.name} reach before drawing from lava', () {
      final run = Attempt(Level.firstLight, [
        Inscription.assembled((
          action: HeatAction.transfer,
          source: Property.hot,
          target: Property.flammable,
          reach: reach,
        )),
      ]);
      final donors = <ThermalCell>{};
      expect(run.sources.map((s) => (s.column, s.row)), [(1, 2), (3, 2)]);
      while (run.outcome == null && run.step < 16 * HeatEngine.hz) {
        run.advance();
        if (run.casts.firstOrNull?.donor case final donor?) donors.add(donor);
        if (run.step % HeatEngine.beat == 0) {
          checkBalance(run, initialEnergy: 142, initialMass: 126);
          // Each burning timber releases its own inspectable smoke and ash.
          expect(
            run.particles.map((p) => (p.buoyant, p.id)).toSet(),
            hasLength(run.particles.length),
          );
        }
      }
      final split = reach == Spell.nearby;
      expect(run.outcome, Outcome.escaped);
      expect(run.spentHeat, 0);
      expect(run.heat, 10);
      expect(donors, [run.sources.first, if (split) run.sources.last]);
      expect(
        run.sources.map((s) => s.remaining / quanta),
        split ? [0, 24] : [11.1, 30],
      );
      expect(run.fuel.map((b) => b.passable), [split, true, split]);
      expect(
        run.deposits.values.fold<int>(0, (n, pile) => n + pile.grains),
        split ? 72 : 24,
      );
    });
  }

  for (final spell in Spell.values) {
    test(
      '${spell.name} conserves mass and heat through the entire attempt',
      () {
        final run = Attempt(Level.firstLight, [
          spell == Spell.ahead
              ? transferTimber
              : glyph(Property.flammable, spell),
        ]);
        for (int i = 0; i < 14 * HeatEngine.hz && run.outcome == null; i++) {
          run.advance();
          checkBalance(run, initialEnergy: 142, initialMass: 126);
          if (run.step == 708 && spell == Spell.nearby ||
              run.step == 468 && spell == Spell.ahead) {
            expect(run.heat, spell == Spell.ahead ? 10 : 6.06);
          }
          if (run.step == 552 && spell == Spell.ahead) {
            expect(run.fuel[1].lit, isTrue);
          }
          if (run.step == 695 && spell == Spell.ahead) {
            expect(run.obstacle, isNotNull);
          }
          if (run.step == 696 && spell == Spell.ahead) {
            // Check the split during the shower, before side-wall rebounds.
            final ash = run.particles.where((p) => p.touched);
            expect(ash.any((p) => p.x < run.x - HeatEngine.radius), isTrue);
            expect(ash.any((p) => p.x > run.x + HeatEngine.radius), isTrue);
          }
          if (run.step == 696 && spell == Spell.ahead) {
            expect(run.obstacle, isNull);
          }
        }
        switch (spell) {
          case Spell.ahead:
            expect(run.outcome, Outcome.escaped);
            expect(run.y + HeatEngine.radius, lessThanOrEqualTo(0));
            expect(run.heat, 10);
            expect(run.fuel.map((b) => b.received), [6210, 12 * quanta, 6210]);
            expect(run.exportedMass, closeTo(timberMass * .9, 1e-8));
            expect(run.sources.first.supplied / quanta, 18.9);
          case Spell.nearby:
            expect(run.outcome, Outcome.extinguished);
            expect(run.heat, 0);
            expect(run.spentHeat, 10.24);
            expect(run.fuel.map((b) => b.received), everyElement(6144));
          case Spell.up:
            expect(run.outcome, Outcome.extinguished);
            expect(run.fuel[1].received, greaterThan(0));
          case Spell.upLeft || Spell.upRight:
            expect(run.outcome, Outcome.extinguished);
            expect(
              run.fuel[spell == Spell.upLeft ? 0 : 2].received,
              greaterThan(0),
            );
          case Spell.down ||
              Spell.left ||
              Spell.right ||
              Spell.downLeft ||
              Spell.downRight:
            expect(run.outcome, Outcome.stalled);
            expect(run.spentHeat, 0);
          case Spell.empty:
            expect(run.outcome, Outcome.stalled);
            expect(run.y, 7.5);
            expect(run.velocity, 0);
            expect(run.heat, 10);
        }
        if (run.outcome != null) {
          final step = run.step;
          run.advance();
          expect(run.step, step);
        }
      },
    );
  }
}
