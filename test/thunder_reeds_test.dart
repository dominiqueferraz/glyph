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
    run.step = HeatEngine.beat * (reed.gust.first - 1) + HeatEngine.beat ~/ 2;
    expect(reed.gust.bend(run.step), .5);
    expect(c.contacts.contains(reed.rest), isFalse);
    expect(c.contacts.contains(reed.bent), isFalse);
    run.step = HeatEngine.beat * reed.gust.first;
    expect(c.contacts.touches(reed.bent, (2, 2)), isTrue);
    expect(c.contacts.touches(reed.bent, (2, 4)), isTrue);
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
      ('Pl PHl Qx PHx Pl PHz', true),
    ]) {
      final run = Attempt(level, marks(code));
      final visits = <(int, int, int)>[];
      while (run.outcome == null && run.step < playStepLimit) {
        final x = run.x.floor(), y = run.y.floor();
        if (visits.isEmpty || visits.last.$1 != x || visits.last.$2 != y) {
          final open = run.circuit!.coils.values.where((g) => !g.solid).length;
          visits.add((x, y, open));
        }
        run.advance();
      }
      expect(run.outcome, Outcome.escaped);
      expect(run.circuit!.lost, 0);
      // The circuit returns through the lower shutter before the upper opens.
      final circuit = containsAllInOrder([
        (4, 4, 1),
        (4, 5, 1),
        (5, 5, 1),
        (5, 4, 1),
        (4, 4, 1),
      ]);
      expect(visits, loops ? circuit : isNot(circuit));
      expect(
        visits,
        containsAllInOrder([(4, 5, 0), (4, 4, loops ? 1 : 2), (4, 3, 2)]),
      );
      expect(run.score(null)!.record.discovery, loops);
    }
  });
  test('early pushes lose contact on different beats', () {
    for (final (level, strip, beat) in [
      (Level.firstContact, '1 Pz', 10),
      (Level.afterthought, 'Pr', 7),
    ]) {
      final run = replay(level, marks(strip));
      expect(run.circuit!.lost, 1);
      expect(run.step, beat * HeatEngine.beat);
    }
  });
  test('Eye of the Storm needs both reserves in either firing order', () {
    const level = Level.eyeOfTheStorm;
    for (final (strip, lower, upper) in [
      (sparkRoutes[level]!, 23, 30),
      ('We Pr Qc 1 Pl Qz', 23, 14),
    ]) {
      final program = marks(strip);
      final run = Attempt(level, program);
      final c = run.circuit!;
      final opened = <(int, int), int>{};
      while (run.outcome == null && run.step < playStepLimit) {
        run.advance();
        if (run.step % HeatEngine.beat != 0) continue;
        for (final coil in c.coils.entries) {
          if (!coil.value.solid) {
            opened.putIfAbsent(coil.key, () => run.step ~/ HeatEngine.beat);
          }
        }
      }
      expect(opened, {(0, 4): lower, (7, 1): upper});
      expect(c.spent, 2);
      expect(c.lost, 0);
      expect(run.outcome, Outcome.escaped);
      for (var i = 0; i < program.length; i++) {
        expect(
          replay(level, [...program]..removeAt(i)).outcome,
          isNot(Outcome.escaped),
          reason: '$strip without slot ${i + 1}',
        );
      }
    }
  });
  test('the two-beat shortcuts miss the reed crossing', () {
    for (final code in [
      'We 2 Pr Qc Pl Qz',
      'Wx 2 Pr Qc Pl Qz',
      'We Pr Qc 2 Pl Qz',
    ]) {
      final run = replay(Level.eyeOfTheStorm, marks(code));
      expect(run.circuit!.lost, greaterThan(0), reason: code);
      expect(run.outcome, isNot(Outcome.escaped), reason: code);
    }
  });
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
