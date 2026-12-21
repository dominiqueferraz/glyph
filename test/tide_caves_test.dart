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

Body sponge(Attempt a) =>
    a.art.keys.singleWhere((b) => a.art[b] == Appearance.sponge);
Body rush(HeatEngine a) => a.bodies.singleWhere((b) => b.contraction > 0);

Attempt replay(Level level, String code, Outcome expected) {
  final a = cave(level, code);
  final (energy, mass) = totals(a);
  while (a.outcome == null && a.step < forecastSteps) {
    advance(a, 1);
    final reason = '$code at step ${a.step}';
    final (e, m) = totals(a);
    expect(e, closeTo(energy, 1e-7), reason: reason);
    expect(m, closeTo(mass, 1e-7), reason: reason);
    expect(a.spillRisks, isEmpty, reason: reason);
    if (a.stallReason == StallReason.overload) {
      expect(a.reserve, greaterThan(a.capacity));
    } else {
      expect(a.reserve, inInclusiveRange(0, a.capacity), reason: reason);
    }
    expect(a.cargo?.mass ?? 0, lessThanOrEqualTo(.5), reason: reason);
    expect(a.cargo?.volume ?? 0, lessThanOrEqualTo(.5), reason: reason);
    for (final b in a.bodies.where((b) => b.poreCapacity > 0)) {
      expect(b.boundWater, inInclusiveRange(0, b.poreCapacity), reason: reason);
    }
  }
  expect(
    a.outcome,
    expected == Outcome.stalled
        ? anyOf(Outcome.stalled, Outcome.extinguished)
        : expected,
    reason: code,
  );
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
    for (final target
        in action.needsReach ? NibForm.frost.targets(action) : [null]) {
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
  test(
    '70 · one freeze leads to opposite shafts with a different thaw and push',
    () {
      final level = Level.undertow;
      final down = replay(level, routes[level]!.$1, Outcome.escaped);
      final up = replay(level, upper, Outcome.escaped);
      expect(down.mouth, Mouth.bottom);
      expect(up.mouth, Mouth.top);
      expect(
        replay(level, routes[level]!.$2, Outcome.escaped).mouth,
        Mouth.right,
      );
    },
  );

  test('69 · each rush fills and the starting feed can freeze over', () {
    for (final code in [routes[Level.theLoom]!.$1, routes[Level.theLoom]!.$2]) {
      final a = replay(Level.theLoom, code, Outcome.escaped);
      final rushes = a.art.keys.where((b) => a.art[b] == Appearance.rush);
      expect(rushes, hasLength(2));
      expect(rushes.every((b) => b.saturated), isTrue);
      final feed = a.art.keys.singleWhere(
        (b) => b.initialColumn == 2 && b.initialRow == 2,
      );
      expect(feed.iceDepth == 1, a.cargo == null);
    }
  });

  test('61 · inspection shows pore fill separately from moving mass', () {
    final run = cave(buoyancy, '');
    final body = sponge(run);
    expect(nameOf(run, body), startsWith('Sponge'));
    expect(inspectItem(run, body).metrics['Mass'], '0.25');
    advance(run, 1);
    final light = inspectItem(run, body);
    expect(light.metrics['Pores filled'], '25%');
    expect(light.metrics['Mass'], '0.50');
    expect(light.state, isNot(contains('Heavy')));
    advance(run, 1);
    final heavy = inspectItem(run, body);
    expect(heavy.state, contains('Heavy'));
    expect(body.movingMass, lessThan(1));
    expect(run.hasProperty(body, Property.loose), isTrue);
    advance(run, 10);
    expect(body.saturated, isTrue);
    expect(body.movingMass, greaterThan(1));
    final full = inspectItem(run, body);
    expect(full.metrics['Mass'], '1.25');
    expect(full.details!()['Material']!['Mass'], full.metrics['Mass']);
    expect(body.top, greaterThan(body.initialRow));
  });

  test('61 · Nearby shares the pulse between ice faces', () {
    final a = cave(buoyancy, 'GLl AMx');
    advance(a, 1);
    final split = a.casts.last.transfers;
    expect(split.length, greaterThan(1));
    expect(split.values.reduce((a, b) => a + b), 4 * quanta);
    expect(split.keys.whereType<Body>().every((b) => b.meltsToWater), isTrue);
  });

  test('62 · Nib circles back as the sponge clears the upper passage', () {
    final loop = routes[ballast]!.$1;
    final a = replay(ballast, loop, Outcome.escaped);
    expect(sponge(a).top, greaterThan(1.5));
    final direct = replay(ballast, routes[ballast]!.$2, Outcome.escaped);
    expect(direct.step, lessThan(a.step));
    replay(ballast, 'GLd AM', Outcome.stalled);
    replay(ballast, 'GLd AM PAr', Outcome.escaped);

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
    final first = cells.indexOf((4, 1));
    final last = cells.lastIndexOf((4, 1));
    // The ledge redirects the entry. The full circuit occurs later.
    expect(cells, containsAllInOrder([(4, 1), (4, 2), (3, 2), (3, 1), (4, 1)]));
    expect(cells[last + 1], (5, 1));
    expect(heights[last] - heights[first], greaterThan(.1));
    expect(run.outcome, Outcome.escaped);
  });

  test('Ballast redirects the third push beat from sponge to granite', () {
    final a = cave(ballast, routes[ballast]!.$1);
    final push = a.program[2];
    advance(a, 1);
    expect(a.interactions[push], (4.5, 1.5));
    advance(a, 1);
    expect(a.interactions[push]!.$1, greaterThan(4.5));
    advance(a, 1);
    expect(a.interactions[push], (4.5, 3.5));
  });

  test('Taking at full cold overloads before the next Heavy push', () {
    final a = cave(ballast, 'AM Cl')..remaining = 0;
    advance(a, 60);
    expect(a.stallReason, StallReason.overload);
    expect(a.interactions, isEmpty);
    expect(a.step % HeatEngine.beat, 0);
  });

  test('63 · a scoop releases the folded rush from the ice', () {
    final (first, second, _) = routes[competingSupply]!;
    final fixed = replay(competingSupply, first, Outcome.escaped);
    final loose = replay(competingSupply, second, Outcome.escaped);
    expect(fixed.canPass(rush(fixed)), isTrue);
    expect(loose.canPass(rush(loose)), isTrue);
    expect(rush(fixed).detached, isFalse);
    expect(rush(loose).detached, isTrue);
    expect(loose.cargo?.mass, HeatEngine.payloadLimit);
  });
}
