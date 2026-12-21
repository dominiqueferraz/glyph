import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/containment.dart';
import 'package:glyph/inspection_data.dart';
import 'package:glyph/shaft.dart';

import 'deepworks_test.dart' show advance, marks;
import 'salt_routes.dart';
import 'thaw_test.dart' show totals;
import 'tide_caves_test.dart' show singleGlyphs;

const _line = Level.saltLine,
    _wheel = Level.saltWheel,
    _joints = Level.whiteMortar;

// Keep the independent-well experiment separate from the flooded campaign.
// Here the only solvent a joint can receive is what Nib carries to it.
HeatEngine _washBench(
  String code, {
  required double concentration,
  required double fill,
}) {
  const grid = [
    '#########',
    '##wPh####',
    '###m#####',
    '###..####',
    '####.####',
    '###h.w###',
    '####m####',
    '####....>',
    '#########',
  ];

  final bodies = <Body>[];
  for (final (y, line) in grid.indexed) {
    for (final (x, tile) in line.split('').indexed) {
      if (tile == 'm') {
        bodies.add(
          Body(
            x,
            y,
            property: Property.porous,
            heatLimit: 12,
            poreCapacity: .5,
            solubility: 1 / 8,
            binder: 5 / 16,
          ),
        );
      } else if ('wh'.contains(tile)) {
        bodies.add(
          Body(
            x,
            y,
            property: Property.liquid,
            heatLimit: Body.waterLimit,
            warmup: Body.waterWarmup,
            missing: ((1 - fill) * Body.waterLatent).round(),
            solute: tile == 'h' ? fill * concentration : 0,
          ),
        );
      }
    }
  }
  return HeatEngine(
    x: 3.5,
    y: 1.5,
    startingHeat: 0,
    capacity: 8,
    frost: true,
    exitLeft: -1,
    exitRight: 0,
    outlets: gridOutlets(grid),
    program: [for (final mark in marks(code)) mark.compile()!],
    walls: [
      for (final row in grid) [for (final cell in row.split('')) cell == '#'],
    ],
    sockets: const {(3, 2), (4, 6)},
    banks: containerWalls(grid),
    bodies: bodies,
  );
}

int _salt(HeatEngine run) =>
    run.bodies.fold<int>(0, (n, b) => n + b.binderUnits + b.soluteUnits) +
    [
      ...?run.cargo?.loads,
      ...run.released,
    ].fold<int>(0, (n, l) => n + l.soluteUnits);

void _replay(HeatEngine run, Outcome expected, {void Function()? onStep}) {
  final (energy, mass) = totals(run);
  final salt = _salt(run);
  while (run.outcome == null && run.step < forecastSteps) {
    run.advance();
    onStep?.call();
    if (run.step % HeatEngine.beat != 0 && run.outcome == null) continue;
    final (e, m) = totals(run);
    expect(e, closeTo(energy, 1e-7), reason: 'heat at step ${run.step}');
    expect(m, closeTo(mass, 1e-7), reason: 'water at step ${run.step}');
    expect(_salt(run), salt, reason: 'solute at step ${run.step}');
    expect(run.spillRisks, isEmpty);
    if (run.stallReason == StallReason.overload) {
      expect(run.reserve, greaterThan(run.capacity));
    } else {
      expect(run.reserve, inInclusiveRange(0, run.capacity));
    }
    expect(run.cargo?.volume ?? 0, lessThanOrEqualTo(.5));
    expect(run.cargo?.mass ?? 0, lessThanOrEqualTo(HeatEngine.payloadLimit));
  }
  expect(
    run.outcome,
    expected == Outcome.stalled
        ? anyOf(Outcome.stalled, Outcome.extinguished)
        : expected,
  );
}

void main() {
  test(
    'the two bonus routes require a change in the next Saltworks design',
    () {
      for (final entry in routes.entries) {
        if (entry.key == Level.motherLiquor) break;
        final next = Level.values[entry.key.index + 1];
        for (final strip in [entry.value.$1, entry.value.$2]) {
          final run = Attempt(next, marks(strip));
          advance(run, forecastSteps ~/ HeatEngine.beat);
          expect(
            run.outcome,
            anyOf(Outcome.stalled, Outcome.loop, Outcome.extinguished),
            reason: '${next.title} · $strip',
          );
        }
      }
    },
  );

  for (final entry in routes.entries) {
    final l = entry.key;
    final (first, second, miss) = entry.value;
    test('${l.number} · ${l.title} conserves heat, water and salt', () {
      for (final strip in [first, second, if (l == Level.motherLiquor) lower]) {
        _replay(Attempt(l, marks(strip)), Outcome.escaped);
      }
      _replay(Attempt(l, marks(miss)), Outcome.stalled);
      _replay(Attempt(l), Outcome.stalled);
    });
    test('${l.number} · one glyph cannot escape within the forecast', () {
      for (final mark in singleGlyphs()) {
        final a = Attempt(l, [mark]);
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
        }
        expect(a.outcome, isNot(Outcome.escaped), reason: mark.label);
      }
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  test('71 · brine mixes through open faces before the first cast', () {
    final a = Attempt(_line);
    Body feed(int x) =>
        a.waters.singleWhere((b) => b.column == x && b.row == 2);
    final fresh = feed(6), brine = feed(4);
    expect(fresh.saturation, 0);
    expect(brine.saturation, .75);
    expect(
      [fresh, brine].every((b) => a.hasProperty(b, Property.liquid)),
      isTrue,
    );
    final salt = _salt(a);
    advance(a, 1);
    expect(fresh.saturation, greaterThan(0));
    expect(brine.saturation, lessThan(.75));
    expect(fresh.saturation, closeTo(brine.saturation, 1 / Body.waterLatent));
    expect(_salt(a), salt);
    for (final (code, expected) in [
      (routes[_line]!.$1, Outcome.escaped),
      ('GLr AM', Outcome.stalled),
    ]) {
      final run = Attempt(_line, marks(code));
      advance(run, 1);
      expect(run.given, 4 * quanta);
      _replay(run, expected);
    }
  });

  test('75 · a second visit takes Nib through the dissolved joint', () {
    final run = Attempt(_wheel, marks(routes[_wheel]!.$1));
    final joint = run.bodies.singleWhere((b) => b.soluble);
    final cells = <(int, int)>[];
    _replay(
      run,
      Outcome.escaped,
      onStep: () {
        final cell = (run.x.floor(), run.y.floor());
        if (cells.lastOrNull != cell) cells.add(cell);
        if (cell == (8, 1)) expect(joint.binderUnits, 0);
      },
    );
    expect(
      cells,
      containsAllInOrder([
        (6, 1),
        (6, 2),
        (7, 2),
        (7, 1),
        (6, 1),
        (8, 1),
        (7, 1),
        (8, 1),
      ]),
    );
    expect(run.boundCost, greaterThan(0));
    _replay(Attempt.diagnostic(_wheel, marks('AM PHx Jz')), Outcome.loop);
    _replay(
      Attempt.diagnostic(_wheel, marks('AM PHx PHx LHe')),
      Outcome.stalled,
    );
  });

  test(
    'Isolated wells · swapping the two liquids defeats a fixed-side scoop',
    () {
      for (final (code, first, second, steps) in [
        ('Cl Cl D', 0, .125, 1368),
        ('Cr Cr D', .3125, .3125, 120),
        ('Cl Cr D', 0, 0, 1725),
        ('Cr Cl D', 0, 0, 1725),
        ('Cl D Cr D', 0, 0, 1749),
        ('Cr D Cl D', 0, 0, 1701),
        ('Cl Cr D 3 3 3', 0, 0, 1922),
      ]) {
        final run = _washBench(code, concentration: 1, fill: .5);
        final joints = run.bodies
            .where((b) => run.hasProperty(b, Property.soluble))
            .toList();
        expect(joints, hasLength(2));
        final wells = run.bodies.where(
          (b) => run.hasProperty(b, Property.liquid),
        );
        expect(wells.map((b) => b.saturation), [0, 1, 1, 0]);
        _replay(run, second == 0 ? Outcome.escaped : Outcome.stalled);
        expect(joints.map((b) => b.binderUnits / Body.waterLatent), [
          first,
          second,
        ], reason: code);
        expect(run.step, steps, reason: code);
      }
      for (final strip in ['Cx D', 'Cx Cx D']) {
        _replay(_washBench(strip, concentration: 1, fill: .5), Outcome.loop);
      }
      // With weaker brine, water recovered after the first breach can
      // supplement the left well at the second landing.
      final reuse = _washBench('Cl Cl D', concentration: .5, fill: .5);
      final lower = reuse.bodies.lastWhere((b) => b.soluble);
      final wells = reuse.bodies.where((b) => b.initialRow == 5);
      var recovered = false;
      _replay(
        reuse,
        Outcome.escaped,
        onStep: () {
          if (recovered || lower.boundWater == 0) return;
          // Both lower wells are untouched when water from above first
          // wets this joint. It already carries the upper joint's binder.
          expect(wells.map((well) => well.liquidDepth), [.5, .5]);
          expect(lower.boundWater, .5);
          expect(lower.solute, 5 / 16);
          recovered = true;
        },
      );
      expect(recovered, isTrue);
    },
  );

  test('Isolated wells · with one scoop per well, concentration changes opening time', () {
    for (final (concentration, opened) in [
      (0.0, 168),
      (.25, 192),
      (.5, 240),
      (.625, 288),
      (.75, 864),
      (1.0, 0),
    ]) {
      final run = _washBench(
        'Cl Cr D',
        concentration: concentration,
        fill: .25,
      );
      final first = run.bodies.firstWhere((b) => b.soluble);
      var opening = 0;
      _replay(
        run,
        opened == 0 ? Outcome.stalled : Outcome.escaped,
        onStep: () {
          if (!first.solid && opening == 0) opening = run.step;
        },
      );
      expect(opening, opened, reason: 'well saturation $concentration');
      if (opened == 0) expect(first.binderUnits, Body.waterLatent ~/ 16);
    }
  });

  test(
    '76 · the inspector distinguishes solutions with the same glyph target',
    () {
      final run = Attempt(_joints);
      final wells = run.waters.where(
        (b) => [(2, 1), (4, 1), (3, 5), (5, 5)].contains((b.column, b.row)),
      );
      expect(
        wells.map((b) => inspectItem(run, b).metrics['Solution saturation']),
        ['0%', '100%', '100%', '0%'],
      );
      final joint = run.bodies.firstWhere((b) => b.soluble);
      expect(inspectItem(run, joint).state, contains('Soluble'));
      expect(
        inspectItem(
          run,
          wells.elementAt(1),
        ).details!()['Solution']!['Can dissolve'],
        '0',
      );
    },
  );

  test('77 · the dry joint stays intact in saturated brine until the thaw', () {
    final control = Attempt(Level.brineLock);
    final blocked = control.bodies.singleWhere((b) => b.soluble);
    advance(control, 20);
    expect(blocked.binderUnits, blocked.initialBinderUnits);
    final run = Attempt(Level.brineLock, marks(routes[Level.brineLock]!.$1));
    final pane = run.bodies.singleWhere(
      (b) => b.initialColumn == 5 && b.initialRow == 2,
    );
    final joint = run.bodies.singleWhere((b) => b.soluble);
    expect(joint.porous, isFalse);
    _replay(
      run,
      Outcome.escaped,
      onStep: () {
        if (pane.property == Property.meltable && !pane.frozenBed) {
          expect(joint.binderUnits, joint.initialBinderUnits);
        }
      },
    );
    expect(joint.binderUnits, 0);
  });
}
