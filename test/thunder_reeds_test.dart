import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/inspection_data.dart';
import 'package:glyph/shaft.dart';

import 'deepworks_test.dart' show marks;
import 'spark_test.dart' show replay;
import 'star_programs.dart' show sparkRoutes;

void main() {
  test('only a seated shoe joins its vertical neighbours', () {
    final run = Attempt(Level.firstContact, []);
    final c = run.circuit!;
    final reed = c.reeds.single;
    expect(c.seated(reed.rest), isTrue);
    run.step = HeatEngine.beat * 3 + HeatEngine.beat ~/ 2;
    expect(reed.gust.bend(run.step), .5);
    expect(c.contacts.contains(reed.rest), isFalse);
    expect(c.contacts.contains(reed.bent), isFalse);
    run.step = HeatEngine.beat * 4;
    expect(c.contacts.touches(reed.bent, (4, 2)), isTrue);
    expect(c.contacts.touches(reed.bent, (4, 4)), isTrue);
    expect(inspectItem(run, reed.bent).states, contains('Bridging'));
    run.step += Gust.period * HeatEngine.beat;
    expect(c.seated(reed.bent), isTrue);
  });
  test('the hood holds the upper contact through the gust', () {
    final run = Attempt(Level.shelter, []);
    run.step = HeatEngine.beat * 6;
    final c = run.circuit!;
    expect(c.seated(c.reeds.first.rest), isTrue);
    expect(c.seated(c.reeds.last.bent), isTrue);
    final reed = inspectItem(run, c.reeds.first.rest);
    expect(reed.metrics['Gust'], 'Blocked');
    expect(reed.metrics['Contact'], 'Touching');
  });
  test('the sled shares both physical properties but cannot bridge', () {
    final run = Attempt(Level.falseTwin, []);
    final c = run.circuit!;
    final sled = run.bodies.singleWhere(
      (b) => c.materialOf(b) == SparkMaterial.sled,
    );
    expect(run.hasProperty(sled, Property.loose), isTrue);
    expect(run.hasProperty(sled, Property.heavy), isTrue);
    expect(run.hasProperty(sled, Property.electrical), isFalse);
    expect(c.movingContacts.values, isNot(contains(sled)));
  });
  test('Round Again can circle back as the second shutter opens', () {
    const level = Level.roundAgain;
    for (final (code, loops) in [
      (sparkRoutes[level]!, false),
      ('Pl Pr Qx PHx Pl PHz', true),
    ]) {
      final run = Attempt(level, marks(code));
      final visits = <(int, int, int)>[];
      while (run.outcome == null && run.step < 24 * HeatEngine.hz) {
        final x = run.x.floor(), y = run.y.floor();
        if (visits.isEmpty || visits.last.$1 != x || visits.last.$2 != y) {
          final open = run.circuit!.coils.values.where((g) => !g.solid).length;
          visits.add((x, y, open));
        }
        run.advance();
      }
      expect(run.outcome, Outcome.escaped);
      expect(run.circuit!.lost, loops ? 1 : 0);
      if (loops) {
        final start = visits.indexOf((4, 5, 1));
        expect(start, isNonNegative);
        expect(visits.skip(start).take(5), [
          (4, 5, 1),
          (4, 4, 1),
          (5, 4, 1),
          (4, 4, 2),
          (5, 4, 2),
        ]);
        expect(
          visits.skip(start + 5),
          containsAllInOrder([(5, 5, 2), (4, 5, 2)]),
        );
      } else {
        expect(visits.map((v) => (v.$1, v.$2)), isNot(contains((5, 4))));
      }
    }
  });
  test('early push and pull lose contact on different beats', () {
    for (final (level, strip, beat) in [
      (Level.firstContact, 'Pr 2', 7),
      (Level.afterthought, 'Ll', 12),
    ]) {
      final run = replay(level, marks(strip));
      expect(run.circuit!.lost, 1);
      expect(run.step, beat * HeatEngine.beat);
    }
  });
  test(
    'both firing orders escape but a shorter wait repeats the left coil',
    () {
      const level = Level.eyeOfTheStorm;
      for (final (strip, first, won) in [
        (sparkRoutes[level]!, (0, 4), true),
        ('Pr 1 Pl Qx', (7, 1), true),
        ('Pl Pl 3 1 Pr Qx', (0, 4), false),
      ]) {
        final run = Attempt(level, marks(strip));
        final c = run.circuit!;
        while (run.outcome == null && c.spent == 0 && run.step < 480) {
          run.advance();
        }
        expect(c.coils[first]!.solid, isFalse);
        expect(c.coils.values.where((gate) => gate.solid), hasLength(1));
        while (run.outcome == null && run.step < forecastSteps) {
          run.advance();
        }
        expect(c.spent, 2);
        expect(run.outcome, won ? Outcome.escaped : Outcome.stalled);
      }
    },
  );
  for (final level in Level.values.where((l) => l.gusts.isNotEmpty)) {
    test(
      '${level.title} escapes with both contacts and charge accounted for',
      () {
        final run = replay(level, marks(sparkRoutes[level]!));
        expect(run.outcome, Outcome.escaped);
        expect(run.circuit!.lost, 0);
        expect(run.circuit!.sockets, hasLength(level.gusts.length * 2));
      },
    );
  }
}
