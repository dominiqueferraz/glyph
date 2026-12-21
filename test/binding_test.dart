import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/exit_progress.dart';
import 'package:glyph/shaft.dart';

import 'campaign_test.dart' show programs;
import 'deepworks_test.dart' show marks;
import 'legacy_rooms.dart';
import 'lesson_order.dart';

const bind = Rule(Property.loose, Spell.right, action: PhysicalAction.bind);
Body block(int x, {double mass = 1, Property kind = Property.loose}) =>
    Body(x, 1, property: kind, mass: mass, heatLimit: 8, free: true);
HeatEngine bench(
  List<Body> pieces, {
  int charge = 4,
  List<Rule> rules = const [bind],
  int wall = 3,
  List<HeatSource> sources = const [],
}) => HeatEngine(
  x: 1.5,
  y: 1.5,
  startingHeat: charge,
  capacity: 24,
  walls: List.generate(
    8,
    (y) => List.generate(7, (x) => x == 0 || x == wall || y == 0 || y == 7),
  ),
  exitLeft: 1,
  exitRight: 2,
  bodies: pieces,
  sources: sources,
  program: rules,
);
void ticks(HeatEngine run, [int count = HeatEngine.beat]) {
  for (int i = 0; i < count; i++) {
    run.advance();
  }
}

Inscription mark(Property target, Spell reach) => Inscription.assembled((
  action: PhysicalAction.bind,
  source: null,
  target: target,
  reach: reach,
));
void main() {
  test('first visit belongs to the form and resets with progress', () async {
    final settings = GameSettings();
    expect(
      Level.campaign.where(settings.shouldIntroduce).map((l) => l.number),
      [1, 51, 101, 151, 201],
    );
    for (final form in NibForm.values) {
      final level = Level.campaign.firstWhere((l) => l.form == form);
      expect(settings.shouldIntroduce(level), isTrue);
      settings.introduce(form);
      expect(settings.shouldIntroduce(level), isFalse);
    }
    await settings.resetLevels();
    expect(Level.campaign.where(settings.shouldIntroduce), hasLength(5));
  });
  test('wall bond charges once, reserves a slot and releases its load under gravity', () {
    for (final mass in [1.0, 2.0]) {
      final b = block(2, mass: mass);
      final a = bench([b]);
      a.walls[2][3] = false;
      ticks(a);
      expect(a.bonds, hasLength(1));
      final y = b.top;
      expect(a.reserve, 3);
      expect(a.cargoLimit, closeTo(HeatEngine.payloadLimit * 2 / 3, 1e-8));
      ticks(a);
      expect(a.reserve, closeTo(3.12, 1e-6));
      expect(b.top, y);
      ticks(a, (5 * HeatEngine.hz / mass).round() - HeatEngine.beat - 1);
      expect(a.bonds, hasLength(1));
      ticks(a, 1);
      expect(a.bonds, isEmpty);
      expect(a.cargoLimit, HeatEngine.payloadLimit);
      expect(b.top, greaterThan(y));
      expect(a.reserve, 4);
    }
  });
  test('a free pair falls together and melting releases the slot', () {
    final b = block(2), c = block(3, kind: Property.meltable);
    final a = bench([b, c], wall: 6);
    ticks(a);
    expect(a.bonds.single.second, c);
    final y = b.top;
    ticks(a, 12);
    expect(b.top, greaterThan(y));
    expect(c.top, closeTo(b.top, 1e-7));
    c.received = c.heatLimit;
    ticks(a, 1);
    expect(a.bonds, isEmpty);
    expect(a.volumeLimit, Mechanics.capacityVolume);
  });
  test('a solid beside molten lava cannot bind to it', () {
    final lava = HeatSource.lava(3, 1, supply: 48);
    final a = bench([block(2)], sources: [lava]);
    a.walls[2][3] = false;
    a.walls[0][2] = false;
    ticks(a);
    expect(lava.molten, isTrue);
    expect(a.bonds, isEmpty);
    expect(a.reserve, 4);
  });
  test('a vertical pair wears under the combined load', () {
    final top = block(2);
    final bottom = Body(
      2,
      2,
      property: Property.loose,
      heatLimit: 8,
      mass: 2,
      free: true,
    );
    final a = bench([top, bottom], wall: 6);
    a.walls[3][2] = true;
    ticks(a);
    final joint = a.bonds.single;
    expect(joint.second, bottom);
    ticks(a, HeatEngine.hz - 1);
    expect(a.bonds, contains(joint));
    ticks(a, 1);
    expect(a.bonds, isNot(contains(joint)));
    expect(joint.strain, closeTo(1, 1e-9));
  });
  test('misses and liquids cost nothing', () {
    for (final pieces in [
      <Body>[],
      [Body(2, 1, property: Property.liquid, heatLimit: 16)],
    ]) {
      final a = bench(pieces);
      ticks(a);
      expect(a.bonds, isEmpty);
      expect(a.reserve, 4);
    }
  });
  test('depletion stops the strip and forecast on the same cast', () async {
    final a = Attempt(
      RoomPlan(Level.twinBells, submergedCork.grid, startCharge: 1),
      [mark(Property.loose, Spell.left)],
    );
    final predicted = await forecastFailure(a, budget: null);
    ticks(a, forecastSteps);
    expect(a.stallReason, StallReason.depleted);
    expect(a.reserve, 0);
    expect(predicted?.reason, a.stallReason);
    expect(predicted?.lastCastStep, a.step);
  });

  test('three joints fill the shared slots and the fourth costs nothing', () {
    final a = HeatEngine(
      x: 2.5,
      y: 2.5,
      startingHeat: 10,
      capacity: 24,
      walls: List.generate(
        6,
        (y) => List.generate(5, (x) => x == 0 || x == 4 || y == 0 || y == 5),
      ),
      exitLeft: 2,
      exitRight: 3,
      bodies: [
        for (final x in [1, 3])
          for (final y in [1, 3])
            Body(
              x,
              y,
              property: Property.loose,
              heatLimit: 8,
              mass: 1,
              free: true,
            ),
      ],
      program: [
        for (final d in [
          Spell.upLeft,
          Spell.upRight,
          Spell.downLeft,
          Spell.downRight,
        ])
          Rule(Property.loose, d, action: PhysicalAction.bind),
      ],
    );
    ticks(a);
    expect(a.bonds, hasLength(3));
    expect(a.cargoLimit, 0);
    expect(a.volumeLimit, 0);
    expect(a.carriedMass, 0);
    expect(a.reserve, 7);
  });
  test('a full load leaves no room for a bond', () {
    const scoop = Rule(
      Property.loose,
      Spell.down,
      action: PhysicalAction.pickUp,
    );
    final water = Body(
      1,
      2,
      sea: true,
      property: Property.liquid,
      heatLimit: Body.waterLimit,
      warmup: Body.waterWarmup,
    );
    final a = bench([block(2), water], rules: [scoop, scoop, bind]);
    a.walls[3][1] = true;
    ticks(a);
    expect(a.cargo?.volume, .5);
    expect(a.bonds, isEmpty);
    expect(a.reserve, 4);
  });
  test('Give still melts a bound face in strip order', () {
    final ice = block(2, kind: Property.meltable);
    const give = Rule(Property.meltable, Spell.right);
    final a = bench([ice], charge: 10, rules: [bind, give, give]);
    ticks(a);
    expect(ice.full, isTrue);
    expect(a.bonds, isEmpty);
    expect(a.reserve, 1);
  });
  test('the same faces cannot renew a snapped joint in place', () {
    final cork = Attempt(Level.corkLift, [mark(Property.loose, Spell.nearby)]);
    ticks(cork, forecastSteps);
    expect(cork.outcome, isNotNull);
    expect(cork.bonds, isEmpty);

    final a = bench([block(2, mass: 2)]);
    a.walls[2][3] = false;
    ticks(a, HeatEngine.beat);
    expect(a.bonds, hasLength(1));
    ticks(a, HeatEngine.hz * 3);
    expect(a.bonds, isEmpty);
  });
  for (final (low, high) in [
    (Level.kindling, Level.firstLight),
    (Level.borrowedFire, Level.ballast),
    (Level.roundAgain, Level.twinVaults),
    (Level.firstBreath, Level.airPocket),
    (Level.throughStone, Level.twoTeeth),
  ]) {
    for (final level in [low, high]) {
      final depleted = level == low;
      final reason = depleted ? StallReason.depleted : StallReason.overload;
      test(
        '${level.form.title} forecast and live play agree on ${reason.name}',
        () async {
          final plan = RoomPlan(
            level,
            level.grid,
            startCharge: depleted ? 1 : level.capacity,
          );
          for (final p in [
            if (level.spark && depleted) marks("JHx"),
            ...programs[level]!,
          ]) {
            final a = Attempt(plan, p);
            ticks(a, 4800);
            if (!a.chargeFailure) continue;
            expect(a.outcome, Outcome.extinguished);
            expect(a.stallReason, reason);
            final predicted = await forecastFailure(
              Attempt(plan, p),
              budget: null,
            );
            expect(predicted?.reason, reason);
            expect(predicted?.lastCastStep, a.step);
            return;
          }
          fail('No reference strip hit the requested limit');
        },
      );
    }
  }

  for (final (level, property, reach, rest) in [
    (Level.leak, Property.heavy, Spell.down, 'Cd Bd Bu'),
    (Level.rainRoom, Property.loose, Spell.nearby, 'GFr'),
    (Level.lowTide, Property.loose, Spell.nearby, 'Cx D Cd'),
    (Level.hotCoals, Property.heavy, Spell.upLeft, 'AM'),
  ]) {
    test(
      '${level.title} escapes using a bond and fails without Bind',
      () async {
        final strip = [mark(property, reach), ...marks(rest)];
        final run = Attempt(level, strip);
        final progress = ExitProgress(run);
        expect(await forecastFailure(run, budget: null), isNull);
        Bond? joint;
        var snapped = false;
        while (run.outcome == null && run.step < forecastSteps) {
          run.advance();
          if (run.outcome == null && run.step % HeatEngine.beat == 0) {
            progress.sample(run);
          }
          joint ??= run.bonds.firstOrNull;
          if (joint != null &&
              !run.bonds.contains(joint) &&
              joint.strain > .999) {
            snapped = true;
          }
        }
        expect(joint, isNotNull);
        expect(progress.firstWarningStep, isNull);
        expect(snapped, isTrue);
        expectSolution(run);
        final cut = Attempt(level, marks(rest));
        ticks(cut, forecastSteps);
        expect(
          cut.outcome,
          anyOf(Outcome.stalled, Outcome.loop, Outcome.extinguished),
        );
      },
    );
  }
}
