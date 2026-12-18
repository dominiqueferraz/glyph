// bin/flutter test --no-pub tool/thermal_probes.dart -r expanded
// Directed transfers in campaign rooms, including the zero crossing.
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/inspection_data.dart';
import 'package:glyph/shaft.dart';

import '../test/deepworks_test.dart' show advance, marks;

Inscription nearby(Property source, Property target) => Inscription.assembled((
  action: HeatAction.transfer,
  source: source,
  target: target,
  reach: Spell.nearby,
));

Attempt firstBeat(Level level, List<Inscription> strip) {
  final run = Attempt(level, strip);
  expect(run.checkRelease(), isFalse);
  advance(run, 1);
  return run;
}

Body cell(Attempt run, int x, int y) =>
    run.bodies.singleWhere((b) => b.column == x && b.row == y);

String? energy(Attempt run, int x, int y) =>
    inspectItem(run, cell(run, x, y)).metrics['Thermal energy'];

void stalls(Attempt run) {
  advance(run, 199);
  expect(run.outcome, Outcome.stalled);
}

void main() {
  const ice = Property.meltable, water = Property.liquid;
  const room = Level.firstRime;
  // Compare a prefix alone with the full strip at the same beat. This keeps
  // the pre-transfer readings independent of the later cast's mutable cells.
  final prime = marks('GLu AMx');
  for (final source in [Property.hot, ice]) {
    test('First Rime · Give Liquid Up, Take Meltable Nearby, '
        'Transfer ${source.label} → Meltable Nearby · equal ice', () {
      final before = firstBeat(room, prime);
      for (final y in [4, 6]) {
        expect(energy(before, 2, y), '−6');
        expect(cell(before, 2, y).heat, 2 * quanta);
      }
      final run = firstBeat(room, [...prime, nearby(source, ice)]);
      if (source == Property.hot) {
        expect(run.casts.where((c) => c.donor != null), isEmpty);
        for (final y in [4, 6]) {
          expect(energy(run, 2, y), '−6');
        }
        return;
      }
      final cast = run.casts.last;
      expect(cast.donor, same(cell(run, 2, 4)));
      expect(cast.transfers, {cell(run, 2, 6): 2 * quanta});
      expect(energy(run, 2, 4), '−8');
      expect(energy(run, 2, 6), '−4');
      stalls(run);
    });
  }

  test('First Rime · Give Liquid Up, Take Meltable Nearby, '
      'Transfer Meltable → Liquid Nearby · negative to zero', () {
    final before = firstBeat(room, prime);
    expect(energy(before, 2, 4), '−6');
    final run = firstBeat(room, [...prime, nearby(ice, water)]);
    final cast = run.casts.last;
    expect(cast.donor, same(cell(run, 2, 4)));
    expect(cast.amount, 2 * quanta);
    expect(cast.transfers, hasLength(7));
    expect(cast.transfers.values, everyElement(isPositive));
    final initial = cast.transfers.keys.map(
      (b) => energy(before, b.column, b.row),
    );
    expect(initial, unorderedEquals(['−4', ...List.filled(6, '0')]));
    stalls(run);
  });

  test('First Rime · neutral liquid can supply two ice faces', () {
    final run = firstBeat(room, [nearby(water, ice)]);
    final cast = run.casts.single;
    final donor = cast.donor! as Body;
    expect(energy(Attempt(room), donor.column, donor.row), '0');
    expect(donor.thermalEnergy, -cast.amount);
    expect(donor.iceDepth, greaterThan(0));
    expect(cast.transfers, hasLength(2));
    expect(cast.transfers.values.reduce((a, b) => a + b), cast.amount);
    for (final target in cast.transfers.keys) {
      expect(run.hasProperty(target, Property.hot), isFalse);
    }
  });

  test('Cold Shoulder · Give Flammable Left, Give Flammable Nearby, '
      'Transfer Flammable → Flammable Nearby · lower to higher', () {
    final give = marks('GFl GFx');
    final before = firstBeat(Level.coldShoulder, give);
    expect(energy(before, 2, 5), '2');
    expect(energy(before, 1, 6), '6');
    final run = firstBeat(Level.coldShoulder, [
      ...give,
      nearby(Property.flammable, Property.flammable),
    ]);
    final cast = run.casts.last;
    expect(cast.donor, same(cell(run, 2, 5)));
    expect(cast.transfers, {cell(run, 1, 6): 2 * quanta});
    expect(energy(run, 2, 5), '0');
    expect(energy(run, 1, 6), '8');
    stalls(run);
  });
}
