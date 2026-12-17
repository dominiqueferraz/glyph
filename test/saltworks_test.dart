import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/inspection_data.dart';
import 'package:glyph/shaft.dart';

import 'deepworks_test.dart' show advance, marks;
import 'salt_routes.dart';
import 'thaw_test.dart' show totals;
import 'tide_caves_test.dart' show singleGlyphs;

const _line = Level.saltLine,
    _wheel = Level.saltWheel,
    _joints = Level.whiteMortar;

// Change the starting solution in an isolated well for a controlled replay.
Attempt _room(
  Level level,
  String code, {
  required double concentration,
  double fill = 1,
}) {
  final run = Attempt(level, marks(code));
  for (final b in run.bodies.where(
    (b) => b.property == Property.liquid && !b.sea,
  )) {
    b.missing = ((1 - fill) * Body.waterLatent).round();
    if (b.soluteUnits > 0) {
      b.soluteUnits = (fill * concentration * Body.waterLatent).round();
    }
  }
  return run;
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
    expect(run.heat, inInclusiveRange(0, 8));
    expect(run.cargo?.volume ?? 0, lessThanOrEqualTo(.5));
    expect(run.cargo?.mass ?? 0, lessThanOrEqualTo(HeatEngine.payloadLimit));
  }
  expect(run.outcome, expected);
}

void main() {
  test('the two bonus routes require a change in the following room', () {
    for (final entry in routes.entries) {
      if (entry.key == Level.motherLiquor) break;
      final next = Level.values[entry.key.index + 1];
      for (final strip in [entry.value.$1, entry.value.$2]) {
        final run = Attempt(next, marks(strip));
        advance(run, forecastSteps ~/ HeatEngine.beat);
        expect(
          run.outcome,
          anyOf(Outcome.stalled, Outcome.loop),
          reason: '${next.title} · $strip',
        );
      }
    }
  });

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

  test('71 · a full pulse blocks fresh water but leaves brine swimmable', () {
    for (final (code, ice, expected) in [
      ('Kl M', .5, Outcome.escaped),
      ('Kr M', .25, Outcome.stalled),
    ]) {
      final run = _room(_line, code, concentration: .75);
      final wells = run.bodies.where(
        (b) => b.initialRow == 1 && b.property == Property.liquid,
      );
      expect(wells.every((b) => run.hasProperty(b, Property.liquid)), isTrue);
      final well = code == 'Kl M' ? wells.first : wells.last;
      _replay(
        run,
        expected,
        onStep: () {
          if (run.step != HeatEngine.beat) return;
          expect(well.iceDepth, ice);
          expect(run.canPass(well), ice == .25);
          expect(run.taken / quanta, ice * 8);
        },
      );
      if (expected == Outcome.escaped) {
        expect(run.step / HeatEngine.hz, closeTo(8.38, .01));
      }
    }
    // Keep the strip and the corridor unchanged. Change only the left well.
    final bothBrine = Attempt(_line, marks('Kl M'));
    bothBrine.bodies.first.soluteUnits = Body.waterLatent * 3 ~/ 4;
    _replay(bothBrine, Outcome.stalled);
    _replay(_room(_line, 'Kx M', concentration: .75), Outcome.stalled);
  });

  test('75 · return to the hot well as the remaining water saturates', () {
    const code = 'Kx M PHx Kx';
    final run = _room(_wheel, code, concentration: .875);
    final well = run.bodies.singleWhere((b) => b.property == Property.liquid);
    final cells = <(int, int)>[];
    final volumes = <int>[], reserves = <double>[];
    _replay(
      run,
      Outcome.escaped,
      onStep: () {
        final cell = (run.x.floor(), run.y.floor());
        if (cells.lastOrNull == cell) return;
        cells.add(cell);
        if (cells.length == 5) {
          expect(well.solutionSaturated, isTrue);
          expect(
            well.vaporised - well.returned,
            greaterThan(Body.waterLatent ~/ 8),
          );
        }
        volumes.add(well.liquidUnits);
        reserves.add(run.heat);
      },
    );
    expect(cells.take(5), [(3, 2), (3, 1), (4, 1), (4, 2), (3, 2)]);
    expect(volumes.first, greaterThan(well.soluteUnits));
    expect(volumes[4], lessThan(well.soluteUnits));
    expect(reserves[4], 8);
    expect(run.step / HeatEngine.hz, closeTo(16.68, .01));
    expect(well.returned, greaterThan(0));
    _replay(_room(_wheel, 'Kx M', concentration: .875), Outcome.stalled);
    _replay(_room(_wheel, code, concentration: 0), Outcome.escaped);
    _replay(_room(_wheel, 'Kx M PHx', concentration: .875), Outcome.escaped);
  });

  test('76 · swapping the two liquids defeats a fixed-side scoop', () {
    for (final (code, first, second, steps) in [
      ('Cl Cl D', 0, .125, 1368),
      ('Cr Cr D', .3125, .3125, 120),
      ('Cl Cr D', 0, 0, 1725),
      ('Cr Cl D', 0, 0, 1725),
      ('Cl D Cr D', 0, 0, 1749),
      ('Cr D Cl D', 0, 0, 1701),
      ('Cl Cr D 3 3 3', 0, 0, 1922),
    ]) {
      final run = _room(_joints, code, concentration: 1, fill: .5);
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
      _replay(_room(_joints, strip, concentration: 1, fill: .5), Outcome.loop);
    }
    // With weaker brine, water recovered after the first breach can
    // supplement the left well at the second landing.
    final reuse = _room(_joints, 'Cl Cl D', concentration: .5, fill: .5);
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
  });

  test('76 · with one scoop per well, concentration changes opening time', () {
    for (final (concentration, opened) in [
      (0.0, 168),
      (.25, 192),
      (.5, 240),
      (.625, 288),
      (.75, 864),
      (1.0, 0),
    ]) {
      final run = _room(
        _joints,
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
      final wells = run.bodies.where(
        (b) => run.hasProperty(b, Property.liquid),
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
    final run = Attempt(Level.brineLock, marks('Kl M'));
    final pane = run.bodies.singleWhere((b) => b.initialColumn == 4);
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
