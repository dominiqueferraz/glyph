import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

HeatEngine scene({
  List<Body> bodies = const [],
  List<HeatSource> sources = const [],
  Map<(int, int), double> banks = const {},
  Set<(int, int)> sockets = const {},
}) => HeatEngine(
  x: 3.5,
  y: 3.5,
  startingHeat: 10,
  capacity: 10,
  walls: List.generate(5, (_) => List.filled(5, false)),
  exitLeft: 3,
  exitRight: 4,
  bodies: bodies,
  sources: sources,
  program: const [],
  banks: banks,
  sockets: sockets,
);

void main() {
  void rejects(HeatEngine run, String reason) {
    expect(
      () => run.validateLayout('Fixture'),
      throwsA(
        isA<StateError>().having((e) => e.message, 'reason', contains(reason)),
      ),
    );
  }

  test('layout validation rejects disconnected rock and unanchored iron', () {
    final rock = scene();
    rock.walls[2][2] = true;
    rock.walls[1][1] = true;
    rock.walls[0][1] = true;
    rejects(rock, 'floating rock at (2, 2)');
    rock.walls[1][2] = true;
    rock.validateLayout('Connected');
    final iron = scene(
      sources: [HeatSource(2, 2, supply: 28)],
      sockets: const {(2, 2)},
    );
    rejects(iron, 'missing fixed attachment');
  });

  test('a side joint holds a pane but a rope needs a ceiling connection', () {
    final pane = Body(1, 2, property: Property.meltable, heatLimit: 32);
    final rope = Body(
      1,
      2,
      property: Property.flammable,
      heatLimit: 4,
      hangs: true,
      batches: 8,
      mass: 2,
    );
    final rigid = scene(bodies: [pane], sockets: const {(1, 2)});
    rejects(rigid, 'missing solid attachment');
    rigid.walls[2][0] = true;
    rigid.validateLayout('Supported pane');
    expect(rigid.hasProperty(pane, Property.needsAttachment), isTrue);
    expect(rigid.hasProperty(pane, Property.retainsLiquid), isTrue);
    expect(rigid.hasProperty(pane, Property.needsCeiling), isFalse);
    pane.received = pane.heatLimit;
    expect(rigid.hasProperty(pane, Property.retainsLiquid), isFalse);
    expect(rigid.hasProperty(pane, Property.needsAttachment), isFalse);
    final hanging = scene(bodies: [rope]);
    hanging.walls[2][0] = true;
    expect(hanging.hasProperty(rope, Property.needsCeiling), isTrue);
    expect(hanging.hasProperty(rope, Property.retainsLiquid), isFalse);
    rejects(hanging, 'missing ceiling attachment');
    hanging.walls[1][1] = hanging.walls[0][1] = true;
    hanging.validateLayout('Hanging rope');
  });

  test('a retaining bank separates adjacent water surfaces', () {
    final full = Body(0, 4, property: Property.liquid, heatLimit: 16);
    final dry = Body(
      1,
      4,
      property: Property.liquid,
      heatLimit: 16,
      missing: 16 * quanta,
    );
    final run = scene(bodies: [full, dry], banks: {(1, 4): 1});
    run.validateLayout('Divided bed');
    expect(full.gap, 0);
    expect(dry.gap, 1);
  });

  test('a full pool cannot carry the former ice joint', () {
    final ice = Body(
      0,
      2,
      property: Property.meltable,
      heatLimit: 4,
      meltsToWater: true,
    );
    final beam = Body(
      1,
      2,
      property: Property.flammable,
      heatLimit: 12,
      mass: 1,
      batches: 1,
    );
    final run = HeatEngine(
      x: 1.5,
      y: 3.5,
      startingHeat: 10,
      capacity: 10,
      walls: List.generate(5, (_) => List.filled(5, false)),
      exitLeft: 3,
      exitRight: 4,
      bodies: [ice, beam],
      sockets: const {(0, 2), (1, 2)},
      program: const [Rule(Property.meltable, Spell.nearby)],
    );
    expect(run.attached(beam), isTrue);
    expect(run.hasProperty(beam, Property.loose), isFalse);
    for (var i = 0; i < HeatEngine.beat; i++) {
      run.advance();
    }
    expect(ice.property, Property.liquid);
    expect(ice.passable, isFalse);
    expect(run.attached(beam), isFalse);
    run.advance();
    expect(beam.falling, isTrue);
    expect(run.hasProperty(beam, Property.loose), isTrue);
  });

  test('a bank must reach the surface and have a stable footing', () {
    rejects(scene(banks: {(1, 2): 1}), 'unanchored bank');
    final lava = HeatSource.lava(1, 4, supply: 30);
    final low = scene(sources: [lava], banks: {(1, 4): 1, (2, 4): .5});
    rejects(low, 'open right at (1, 4)');
    final full = scene(sources: [lava], banks: {(1, 4): 1, (2, 4): 1});
    full.validateLayout('Contained well');
    expect(full.hasProperty(lava, Property.supportsDeposits), isTrue);
    expect(full.hasProperty(lava, Property.retainsLiquid), isFalse);
  });

  test('a shaft divider cannot collect ash inside its wall', () {
    final run = scene();
    for (final row in run.walls) {
      row[0] = row[2] = true;
    }
    run.particles.add(Parcel(1, 1.99, 1.5, 2, 1, buoyant: false, mass: .1));
    for (int i = 0; i < 3 * HeatEngine.hz && run.particles.isNotEmpty; i++) {
      run.advance();
    }
    expect(run.deposits.keys, [(1, 4)]);
    expect(run.depositSupported(run.deposits.values.single), isTrue);
    expect(run.depositSupported(Deposit(2, 2)), isFalse);
    expect(run.depositSupported(Deposit(1, 2)), isFalse);
  });

  test('physical properties cannot be used as heat instructions', () {
    for (final p in [
      Property.porous,
      Property.saturated,
      Property.capillary,
      Property.absorbent,
      Property.conductive,
      Property.needsAttachment,
      Property.needsCeiling,
      Property.retainsLiquid,
      Property.spillable,
      Property.supportsDeposits,
    ]) {
      expect(Property.heatTargets, isNot(contains(p)));
      expect(
        (
          action: HeatAction.give,
          source: null,
          target: p,
          reach: Spell.ahead,
        ).program,
        isNull,
      );
    }
  });
}
