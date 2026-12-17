import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/inspection_data.dart';
import 'package:glyph/shaft.dart';

import 'deepworks_test.dart' show advance, marks;
import 'tide_routes.dart';
import 'thaw_test.dart' show totals;

const buoyancy = Level.buoyancy,
    ballast = Level.ballast,
    competingSupply = Level.competingSupply;
Attempt cave(Level level, String code) => Attempt(level, marks(code));

Body sponge(HeatEngine a) => a.bodies.singleWhere((b) => b.free);
Body rush(HeatEngine a) => a.bodies.singleWhere((b) => b.contraction > 0);

Attempt replay(Level level, String code, Outcome expected) {
  final a = cave(level, code);
  final (energy, mass) = totals(a);
  while (a.outcome == null && a.step < 40 * HeatEngine.hz) {
    advance(a, 1);
    final reason = '$code at step ${a.step}';
    final (e, m) = totals(a);
    expect(e, closeTo(energy, 1e-7), reason: reason);
    expect(m, closeTo(mass, 1e-7), reason: reason);
    expect(a.spillRisks, isEmpty, reason: reason);
    expect(a.heat, inInclusiveRange(0, 8), reason: reason);
    expect(a.cargo?.mass ?? 0, lessThanOrEqualTo(.5), reason: reason);
    expect(a.cargo?.volume ?? 0, lessThanOrEqualTo(.5), reason: reason);
    for (final b in a.bodies.where((b) => b.poreCapacity > 0)) {
      expect(b.boundWater, inInclusiveRange(0, b.poreCapacity), reason: reason);
    }
  }
  expect(a.outcome, expected, reason: code);
  return a;
}

Iterable<Inscription> singleGlyphs() sync* {
  for (final action in HeatAction.values) {
    for (final source
        in action == HeatAction.transfer ? Property.heatTargets : [null]) {
      for (final target in Property.heatTargets) {
        for (final reach in Spell.reaches) {
          yield Inscription.assembled((
            action: action,
            source: source,
            target: target,
            reach: reach,
          ));
        }
      }
    }
  }
  for (final action in PhysicalAction.values) {
    final impulse =
        action == PhysicalAction.push || action == PhysicalAction.pull;
    for (final target in impulse ? [null, Property.heavy] : [null]) {
      for (final reach in action.needsReach ? Spell.reaches : [null]) {
        yield Inscription.assembled((
          action: action,
          source: null,
          target: target,
          reach: reach,
        ));
      }
    }
  }
}

void main() {
  for (final entry in routes.entries) {
    final level = entry.key;
    final (first, second, miss) = entry.value;
    test('${level.number} · ${level.title} routes balance heat and mass', () {
      for (final code in [first, second, if (level == Level.undertow) upper]) {
        replay(level, code, Outcome.escaped);
      }
      replay(level, miss, Outcome.stalled);
      replay(level, '', Outcome.stalled);
    });
    test(
      '${level.number} · no single glyph escapes within the forecast window',
      () {
        for (final mark in singleGlyphs()) {
          final a = Attempt(level, [mark]);
          advance(a, forecastSteps ~/ HeatEngine.beat);
          expect(a.outcome, isNot(Outcome.escaped), reason: mark.label);
        }
      },
      timeout: const Timeout(Duration(minutes: 2)),
    );
  }
  test('70 · diagonal loose ice clears the shelf corner before melting', () {
    replay(Level.undertow, 'Ku M LHx', Outcome.stalled);
  });
  test('69 · reuse the first rush’s water or tap the second sponge', () {
    final (drain, reuse, _) = routes[Level.theLoom]!;
    for (final code in [drain, reuse]) {
      final run = replay(Level.theLoom, code, Outcome.escaped);
      final bank = run.art.keys.singleWhere(
        (b) => run.art[b] == Appearance.sponge && b.initialColumn == 5,
      );
      final rushes = run.art.keys.where((b) => run.art[b] == Appearance.rush);
      expect(bank.boundWater, closeTo(code == reuse ? 1 / 3 : 0, 1e-7));
      expect(rushes.first.boundWater, code == reuse ? 0 : .25);
      expect(rushes.last.saturated, isTrue);
    }
  });

  test('70 · a second Give skips the return through the left pocket', () {
    final right = replay(Level.undertow, 'Kx M', Outcome.escaped);
    final top = replay(Level.undertow, upper, Outcome.escaped);
    expect(right.mouth, Mouth.right);
    expect(top.mouth, Mouth.top);
    for (final code in ['Kx M', upper]) {
      final run = cave(Level.undertow, code);
      final cells = <(int, int)>[];
      while (run.outcome == null && run.step < 20 * HeatEngine.hz) {
        run.advance();
        final cell = (run.x.floor(), run.y.floor());
        if (cells.lastOrNull != cell) cells.add(cell);
      }
      expect(
        cells.where((cell) => cell == (1, 3)),
        hasLength(code == upper ? 1 : 2),
      );
    }
  });
  test('61 · inspection shows pore fill separately from moving mass', () {
    final run = cave(buoyancy, '');
    final body = sponge(run);
    expect(nameOf(run, body), startsWith('Sponge'));
    expect(inspectItem(run, body).metrics['Mass'], '0.25');
    advance(run, 2);
    final light = inspectItem(run, body);
    expect(light.metrics['Pores filled'], '25%');
    expect(light.metrics['Mass'], '0.50');
    expect(light.state, isNot(contains('Heavy')));
    advance(run, 1);
    final heavy = inspectItem(run, body);
    expect(heavy.metrics['Mass'], '0.63');
    expect(heavy.state, contains('Heavy'));
  });

  test('61 · the third draw changes Heavy before the sponge sinks', () {
    final a = cave(buoyancy, '');
    final b = sponge(a);
    for (var i = 1; i <= 3; i++) {
      advance(a, 1);
      expect(b.boundWater, i / 8);
      expect(a.hasProperty(b, Property.heavy), i == 3);
      expect(a.hasProperty(b, Property.loose), isTrue);
    }
    expect(b.movingMass, lessThan(1));
    final early = replay(buoyancy, 'Kc Kl M', Outcome.escaped);
    expect(sponge(early).boundWater, .25);
    expect(early.hasProperty(sponge(early), Property.heavy), isFalse);
    final late = replay(buoyancy, '2 Kc Kl M', Outcome.stalled);
    expect(late.stallReason, StallReason.frozen);
    expect(late.hasProperty(sponge(late), Property.heavy), isTrue);
    final over = replay(buoyancy, 'Kl M', Outcome.escaped);
    expect(sponge(over).top, 3);
    expect(sponge(over).saturated, isTrue);
  });

  test('61 · Nearby splits a Meltable pulse between glass and ice', () {
    const broad = 'Kc Kl Mx';
    final a = cave(buoyancy, broad);
    advance(a, 1);
    final split = a.casts.last.transfers;
    expect(split.values, unorderedEquals([2 * quanta, 2 * quanta]));
    expect(
      split.keys.whereType<Body>().map((b) => b.meltsToWater),
      unorderedEquals([false, true]),
    );
    replay(buoyancy, broad, Outcome.stalled);
  });

  test('62 · Pip circles back as the sponge clears the upper passage', () {
    const loop = 'Kd M PHx LHe';
    final a = replay(ballast, loop, Outcome.escaped);
    expect(sponge(a).top, 2);
    final direct = replay(ballast, 'Kd M LHe', Outcome.escaped);
    expect(direct.step, lessThan(a.step));
    replay(ballast, 'Kd M', Outcome.stalled);
    replay(ballast, 'Kd M PHx LHr', Outcome.stalled);

    // Follow the cell boundaries, including turns between casts. A return
    // to the same cell is productive only if the obstruction has changed.
    final run = cave(ballast, loop);
    final cells = <(int, int)>[];
    final heights = <double>[];
    while (run.step < a.step && run.outcome == null) {
      run.advance();
      final cell = (run.x.floor(), run.y.floor());
      if (cells.isNotEmpty && cells.last == cell) continue;
      cells.add(cell);
      heights.add(sponge(run).top);
    }
    final returnIndex = cells.lastIndexOf((3, 1));
    expect(returnIndex, inInclusiveRange(4, cells.length - 2));
    expect(cells.sublist(returnIndex - 4, returnIndex + 2), [
      (3, 1),
      (3, 2),
      (2, 2),
      (2, 1),
      (3, 1),
      (4, 1),
    ]);
    expect(heights[returnIndex] - heights[returnIndex - 4], greaterThan(.2));
    expect(run.outcome, Outcome.escaped);
  });

  test('62 · the same Heavy push switches from sponge to anchored ice', () {
    final a = cave(ballast, 'Kd M PHx LHe');
    final push = a.program[2];
    advance(a, 1);
    expect(a.interactions[push], (4.5, 1.5));
    expect(a.hasProperty(sponge(a), Property.heavy), isTrue);
    advance(a, 1);
    expect(a.interactions[push], (3.5, 3.5));
    final ice = a.bodies.singleWhere((b) => b.column == 3 && b.row == 3);
    expect(a.hasProperty(ice, Property.heavy), isTrue);
    expect(a.attached(ice), isTrue);
    expect(a.attached(sponge(a)), isFalse);
  });

  test('63 · reclaim the sponge intake or share the cold well', () {
    final left = replay(competingSupply, 'Kr Cl D M', Outcome.escaped);
    final right = replay(competingSupply, 'Kr Cr D M', Outcome.escaped);
    expect(sponge(left).boundWater, 0);
    expect(sponge(right).boundWater, .25);
    expect(rush(left).saturated, isTrue);
    expect(rush(right).saturated, isTrue);
    expect(left.heat, 4);
    expect(right.heat, 2);
    final idle = replay(competingSupply, 'Kr M', Outcome.stalled);
    expect(sponge(idle).boundWater, .25);
    expect(rush(idle).boundWater, closeTo(1 / 12, 1e-7));
    replay(competingSupply, 'Kx Cl D M', Outcome.stalled);
    final repeated = replay(competingSupply, 'Kr Cx D M', Outcome.loop);
    expect(rush(repeated).passable, isFalse);
  });
}
