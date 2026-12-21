import 'dart:math' as math;

import 'gale_routes.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/inspection_data.dart';
import 'package:glyph/recognizer.dart';
import 'package:glyph/tutorial.dart';
import 'package:glyph/shaft.dart';

import 'deepworks_test.dart' show advance, glyph, marks;
import 'freehand.dart' show liquidAhead;
import 'star_programs.dart' show sparkRoutes;

// Fixed boards for edge-by-edge circuit regression tests. Campaign
// solutions and alternative routes run separately on the live grids.
final _shortBranch = RoomPlan(Level.shortBranch, [
  '###.###',
  '##..a##',
  '#KOG###',
  '#g#.###',
  '#KaGOM#',
  '#K.PJ.M',
  '#S«CK##',
  'MMBKKMM',
]);
final _passingContact = RoomPlan(Level.passingContact, [
  '##.#####',
  '#..#####',
  '##GMMOMM',
  '##.MMgMM',
  '##GOMKM#',
  '#.PJ...M',
  '###C»kMM',
  'MMMK»KKM',
]);
final _breakBeforeMake = RoomPlan(Level.breakBeforeMake, [
  '####.####',
  '###..####',
  '##O#G####',
  '####.####',
  '#M#MGOMa#',
  'M..JPJ..M',
  '##kKCKk##',
  'MMK«K»KMM',
]);
final _theRelay = RoomPlan(Level.theRelay, [
  'MDM#.#####',
  '#B##..####',
  '#M#OG#####',
  '#MMa.KaaM#',
  '#MKCGMMOM#',
  '#..JPJ...M',
  '##KMKK»KKM',
  '##KK»KKKKM',
]);

final push = glyph('Pr');
final give = glyph('Qx');
final one = glyph('1');
final two = glyph('2');
final three = glyph('3');

Attempt _start(RoomPlan room, List<Inscription> marks) {
  final run = Attempt(room, marks);
  if (room == _theRelay) {
    // This fixed board used the original heavy jumpers.
    for (final body in run.bodies) {
      if (run.art[body] == Appearance.jumper) body.mass = 1.65;
    }
  }
  return run;
}

Attempt replay(RoomPlan room, List<Inscription> marks) {
  expect(marks.length, lessThanOrEqualTo(room.profile.slots));
  final run = _start(room, marks);
  for (var i = 0; i < forecastSteps && run.outcome == null; i++) {
    run.advance();
    if (run.step % HeatEngine.beat == 0) {
      expect(
        run.remaining -
            run.recovered +
            run.boundCost +
            2 *
                quanta *
                (run.circuit!.charged.length +
                    (run.circuit!.pulse.isEmpty ? 0 : 1) +
                    run.circuit!.lost +
                    run.circuit!.spent),
        run.initialReserve + 2 * quanta,
      );
      for (final shutter in run.circuit!.coils.values) {
        expect(shutter.top, shutter.initialRow);
        expect(shutter.left, shutter.initialColumn);
      }
    }
  }
  expect(run.outcome, isNotNull);
  if (run.outcome == Outcome.escaped) {
    expect(run.circuit!.coils.values.every((gate) => !gate.solid), isTrue);
  }
  return run;
}

void main() {
  test('exit inspector lists only open columns across Spark', () {
    final rooms = Level.values.where((level) => level.form == NibForm.spark);
    expect(rooms, hasLength(50));
    for (final level in rooms) {
      final run = Attempt(level);
      final top = run.grid.first;
      final expected = [
        for (var x = 0; x < top.length; x++)
          if (top[x] == '.') x,
      ];
      expect(
        inspectItem(run, Landmark.exit).metrics['Columns'],
        expected.join(', '),
        reason: level.title,
      );
    }
  });

  test('Spark Give requires the Chargeable sign', () {
    const signs = [GlyphStroke.give, GlyphStroke.nearby];
    final ink = [
      liquidAhead[GlyphStroke.give]!,
      [
        for (var i = 0; i <= 40; i++)
          Offset.fromDirection(i * math.pi / 20, 70),
      ],
    ];
    expect(Inscription.drawn(ink, form: NibForm.spark).parts, isNull);
    expect(Inscription.drawn(ink, form: NibForm.frost).parts, isNull);
    expect(parseGlyph(signs), isNull);
    expect(parseGlyph(signs, form: NibForm.spark), isNull);
    expect(
      parseGlyph([...signs, GlyphStroke.chargeable], form: NibForm.spark),
      give.parts,
    );
    expect(
      parseGlyph([...signs, GlyphStroke.hot], form: NibForm.spark),
      isNull,
    );
  });

  test('the same Give stroke sends the resource stored by Nib', () {
    final flame = Attempt(Level.kindling, [glyph('B')]);
    final frost = Attempt(Level.firstRime, [
      glyph('GLu'),
      const Inscription.assembled((
        action: HeatAction.take,
        source: null,
        target: Property.liquid,
        reach: Spell.up,
      )),
    ]);
    final spark = Attempt(_shortBranch, [give]);
    final gale = Attempt(Level.firstBreath, airStrip('Gc'));
    final stone = Attempt(Level.throughStone, airStrip("Gc"));
    expect([
      flame.form,
      frost.form,
      spark.form,
      gale.form,
      stone.form,
    ], NibForm.values);
    for (final run in [flame, frost, spark, gale, stone]) {
      expect(run.program.first.action.stroke, GlyphStroke.give);
    }
    advance(flame, 20);
    expect(flame.spentHeat, greaterThan(0));
    advance(frost, 1);
    expect(frost.casts.map((cast) => cast.coreCost), [4 * quanta, -4 * quanta]);
    expect(frost.heat, frost.startingHeat);
    expect(frost.reserve, frost.initialReserve / quanta);
    expect(frost.pulseLesson.title, contains('cold'));
    expect(frost.pulseLesson.detail, contains('cold'));
    final info = inspectItem(frost, Spell.ahead);
    expect(info.metrics['Cold moved'], '8');
    expect(info.metrics['Heat transferred'], '0');
    expect(info.details!()['Glyph 1']!['Nib’s cold'], '−4');
    expect(info.details!()['Glyph 2']!['Nib’s cold'], '+4');
    expect(frost.waters.every((b) => b.iceDepth == 0), isTrue);
    advance(spark, 2);
    expect(spark.circuit!.charge, 0);
    expect(spark.circuit!.stored, isTrue);
    expect(spark.casts, isEmpty);
    expect(inspectItem(spark, Spell.nearby).metrics['Charge given'], '2');
    expect(spark.interactions.keys, [spark.program.single]);
  });

  test('Transfer sends heat directly between cells even in Frost', () {
    final run = Attempt(Level.borrowedFire, [glyph('THM')]);
    for (var i = 0; i < 20 && run.casts.isEmpty; i++) {
      advance(run, 1);
    }
    final cast = run.casts.single;
    expect(cast.delta(cast.donor!), -cast.amount);
    expect(cast.transfers.values.single, cast.amount);
    expect(cast.coreCost, 0);
    expect(run.given, 0);
    expect(run.taken, 0);
    expect(run.pulseLesson.title, contains('heat'));
    expect(inspectItem(run, Spell.ahead).metrics['Cold moved'], '0');
  });

  test('101 stores a pulse until a loose contact closes the circuit', () {
    final idle = replay(Level.openCircuit, [one]);
    expect(idle.outcome, Outcome.stalled);
    expect(idle.circuit!.stored, isTrue);
    expect(idle.circuit!.path, isEmpty);
    for (final strip in [
      [push],
      [push, three],
    ]) {
      final run = replay(Level.openCircuit, strip);
      expect(run.outcome, Outcome.escaped);
      expect(run.circuit!.spent, 1);
      expect(run.circuit!.lost, 0);
    }
  });

  test('the forecast lets a travelling pulse reach the short coil', () async {
    final run = Attempt(_shortBranch, [give]);
    final predicted = await forecastFailure(run, budget: null);
    expect(predicted!.outcome, Outcome.stalled);
    expect(predicted.lastCastStep, 6 * HeatEngine.beat);
  });

  test(
    'A pulse advances one edge per beat and lets an open coil draw again',
    () {
      final run = Attempt(_shortBranch, [give]);
      expect(run.circuit!.path, [(3, 6), (4, 6), (4, 5), (4, 4)]);
      for (final expected in [(3, 6), (4, 6), (4, 5)]) {
        for (var i = 0; i < HeatEngine.beat; i++) {
          run.advance();
        }
        expect(run.circuit!.pulse.first, expected);
        expect(run.circuit!.coils.values.every((g) => g.solid), isTrue);
      }
      final drained = replay(_shortBranch, [give]);
      expect(drained.circuit!.spent, 2);
      expect(
        drained.circuit!.coils.values.where((gate) => gate.solid),
        hasLength(1),
      );
      expect(drained.outcome, Outcome.stalled);
    },
  );

  test('A premature push breaks contact, a delayed one reroutes Give', () {
    final early = replay(_shortBranch, [push]);
    expect(early.circuit!.lost, 1);
    expect(early.outcome, Outcome.stalled);
    for (final delay in [two, three]) {
      final run = replay(_shortBranch, [delay, push, three, give]);
      expect(run.outcome, Outcome.escaped);
      expect(run.circuit!.spent, 2);
      expect(run.circuit!.lost, 0);
    }
  });

  test('a short repeating strip saves the charge for its second pass', () {
    final marks = [push, push, give, two];
    expect(replay(_shortBranch, marks).stallReason, StallReason.depleted);
    final run = Attempt(_passingContact, marks);
    for (var i = 0; i < HeatEngine.beat; i++) {
      run.advance();
    }
    expect(run.circuit!.charge, 1);
    expect(run.circuit!.pulse, isNotEmpty);
    expect(replay(_passingContact, marks).outcome, Outcome.escaped);
  });

  test('Momentum and charge timing both matter', () {
    final short = replay(_passingContact, [three, push, three, give]);
    expect(short.outcome, Outcome.stalled);
    expect(short.circuit!.movingContacts.keys.single.$1, lessThan(5));
    final late = replay(_passingContact, [three, push, one, push, three, give]);
    expect(late.outcome, Outcome.stalled);
    expect(late.circuit!.lost, 1);
    for (final strip in [
      [three, push, push, three, give],
      [two, push, one, push, three, give],
    ]) {
      final run = replay(_passingContact, strip);
      expect(run.outcome, Outcome.escaped);
      expect(run.circuit!.spent, 2);
      expect(run.circuit!.movingContacts.keys.single.$1, 6);
      expect(run.circuit!.path, isEmpty);
    }
  });

  final left = glyph('Pl');

  test('104 two equally loose conductors lead to different components', () {
    final run = Attempt(Level.steelReturn, [left, three]);
    final nodes = run.circuit!.movingContacts;
    expect(nodes.keys, unorderedEquals([(3, 5), (5, 5)]));
    for (final item in nodes.values) {
      expect(run.hasProperty(item, Property.loose), isTrue);
      expect(run.hasProperty(item, Property.heavy), isTrue);
      expect(run.hasProperty(item, Property.electrical), isTrue);
    }
    expect(run.hasProperty((2, 4), Property.heavy), isTrue);
    expect(run.hasProperty((2, 4), Property.loose), isFalse);
    expect(run.hasProperty((2, 4), Property.electrical), isTrue);
    expect(run.hasProperty((3, 4), Property.electrical), isFalse);
    expect(run.circuit!.contacts.touches((2, 4), (3, 5)), isFalse);
    expect(run.circuit!.contacts.touches((2, 3), (3, 2)), isFalse);
    expect(run.circuit!.contacts.component((2, 4)), contains((2, 2)));
    expect(run.circuit!.contacts.component((6, 4)), isNot(contains((2, 2))));
    expect(run.circuit!.path, isEmpty);
    final wrong = replay(Level.steelReturn, [push, three]);
    expect(wrong.outcome, Outcome.stalled);
    expect(wrong.circuit!.stored, isTrue);
    final overshoot = replay(Level.steelReturn, [left, two]);
    expect(overshoot.circuit!.lost, 1);
    final result = replay(Level.steelReturn, [left, three]);
    expect(result.outcome, Outcome.escaped);
    expect(result.circuit!.path, [
      (4, 6),
      (3, 6),
      (2, 6),
      (2, 5),
      (2, 4),
      (2, 3),
      (2, 2),
    ]);
    expect(
      result.circuit!.contacts.component(result.circuit!.capacitor),
      contains((2, 2)),
    );
    expect(
      result.circuit!.contacts.component(result.circuit!.capacitor),
      isNot(contains((6, 4))),
    );
  });

  test('A later pulse crosses the steel only after the short branch opens', () {
    final run = Attempt(_breakBeforeMake, [push, three, left, three, give]);
    expect(
      run.hasProperty(run.circuit!.capacitor, Property.chargeable),
      isFalse,
    );
    for (var beat = 1; beat <= 14; beat++) {
      for (var i = 0; i < HeatEngine.beat; i++) {
        run.advance();
      }
      if (beat == 1) {
        expect(
          run.hasProperty(run.circuit!.capacitor, Property.chargeable),
          isTrue,
        );
      }
      if (beat == 4) expect(run.circuit!.coils[(5, 4)]!.solid, isFalse);
      if (beat == 7) {
        expect(run.circuit!.stored, isTrue);
        expect(run.circuit!.path, isEmpty);
      }
      if (beat == 8) expect(run.circuit!.pulse.last, (2, 2));
      if (beat == 12) {
        expect(
          run.circuit!.materialOf(run.circuit!.pulse.first),
          SparkMaterial.steel,
        );
      }
      expect(run.circuit!.coils[(2, 2)]!.solid, beat < 14);
    }
    expect(
      replay(_breakBeforeMake, [left, three, push, three, give]).outcome,
      Outcome.stalled,
    );
    for (final strip in [
      [push, give, three, left],
      [give, push, three, left],
      [push, three, left, three, give],
    ]) {
      expect(replay(_breakBeforeMake, strip).outcome, Outcome.escaped);
    }
  });

  test('Heavy matches a wall on the return pass and changes recoil', () {
    final loose = replay(_breakBeforeMake, [push, three, left, three, give]);
    final heavy = replay(_breakBeforeMake, [
      glyph('PHr'),
      three,
      glyph('PHl'),
      three,
      give,
    ]);
    expect(heavy.outcome, Outcome.escaped);
    expect(heavy.step, isNot(loose.step));
    expect(
      heavy.circuit!.movingContacts.keys,
      unorderedEquals(loose.circuit!.movingContacts.keys),
    );
  });

  test('Take checks reach and cannot retrieve a launched pulse', () {
    final run = Attempt(_shortBranch, marks('Wu 1 Wx'));
    final circuit = run.circuit!;
    expect(run.hasProperty(circuit.capacitor, Property.charged), isTrue);
    advance(run, 2);
    expect(circuit.pulse, isNotEmpty);
    expect(run.hasProperty(circuit.capacitor, Property.charged), isFalse);
    expect(circuit.charge, 1);
    expect(run.taken, 0);

    final held = Attempt(_shortBranch, marks('Wd Wx 1'));
    advance(held, 1);
    expect(held.circuit!.pulse, isEmpty);
    expect(held.reserve, held.capacity);
    expect(held.taken, 2 * quanta);
    expect(inspectItem(held, Spell.nearby).metrics['Charge taken'], '2');
  });

  test('106 Take holds the second charge until the jumper changes route', () {
    final strip = marks('Wx 2 Lr Qx');
    final run = Attempt(Level.drawIn, strip);
    final circuit = run.circuit!;
    advance(run, 1);
    expect(circuit.charge, 2);
    expect(circuit.stored, isFalse);
    advance(run, 2);
    expect(circuit.pulse.last, (4, 4));
    advance(run, 4);
    expect(circuit.spent, 1);
    expect(circuit.charge, 1);
    expect(circuit.pulse, isEmpty);
    advance(run, 2);
    expect(circuit.pulse.last, (2, 2));
    expect(replay(Level.drawIn, strip).outcome, Outcome.escaped);

    final early = replay(Level.drawIn, strip.sublist(1));
    expect(early.circuit!.lost, 1);
    expect(early.outcome, Outcome.stalled);
  });

  test('106 pull into the space Nib vacates before the next release', () {
    const level = Level.drawIn;
    final run = Attempt(level, marks(sparkRoutes[level]!));
    advance(run, 2);
    expect(run.circuit!.stored, isTrue);
    expect(run.circuit!.pulse.last, (4, 4));
    advance(run, 3);
    expect(run.circuit!.coils[(4, 4)]!.solid, isFalse);
    expect(run.circuit!.pulse.last, (2, 2));
    expect(run.circuit!.movingContacts.keys.single, (2, 5));
    expect(replay(level, marks('1 Pr Qd')).outcome, Outcome.stalled);
    expect(replay(level, marks('1 Lr Qd 3')).circuit!.lost, 1);
    expect(replay(level, marks('1 Lx Qx')).outcome, Outcome.escaped);
  });

  test('107 a single pulse needs both jumpers in series', () {
    const level = Level.inSeries;
    for (final code in ['Pl 3', 'Pl']) {
      final partial = replay(level, marks(code));
      expect(partial.circuit!.stored, isTrue);
      expect(partial.circuit!.path, isEmpty);
    }
    final run = replay(level, marks(sparkRoutes[level]!));
    expect(run.outcome, Outcome.escaped);
    expect(run.circuit!.path, containsAllInOrder([(2, 5), (4, 6), (6, 5)]));
    expect(replay(level, marks('Pl Pr 2')).circuit!.lost, 1);
    // The new copper contact carries the pulse through the first jumper
    // at rest. The old Nearby timing loses the pulse.
    expect(replay(level, marks('Pr 3')).circuit!.path, contains((3, 5)));
    final alternate = replay(level, marks('Px 3'));
    expect(alternate.outcome, Outcome.stalled);
    expect(alternate.circuit!.lost, 1);
  });

  test('107 Heavy catches the mica instead of pushing past the pad', () {
    const level = Level.inSeries;
    final heavy = Attempt(level, marks('PHx'));
    advance(heavy, 4);
    expect(heavy.interactions.values.single, (5.5, 4.5));
    expect(heavy.circuit!.materialOf((5, 4)), SparkMaterial.mica);
    expect(heavy.hasProperty((5, 4), Property.heavy), isTrue);
    expect(heavy.hasProperty((5, 4), Property.electrical), isFalse);
    advance(heavy, 5);
    expect(
      heavy.circuit!.movingContacts.keys,
      unorderedEquals([(1, 5), (6, 5)]),
    );
    expect(heavy.circuit!.pulse.first, (4, 6));
    expect(replay(level, marks('PHx')).outcome, Outcome.escaped);
    final loose = replay(level, marks('Px'));
    expect(
      loose.circuit!.movingContacts.keys,
      unorderedEquals([(1, 5), (7, 5)]),
    );
    expect(loose.circuit!.lost, 1);
  });

  test('108 a shorter route cannot divert a pulse in flight', () {
    const level = Level.priority;
    final run = Attempt(level, marks(sparkRoutes[level]!));
    advance(run, 8);
    expect(run.circuit!.pulse.last, (1, 2));
    expect(run.circuit!.path.last, (6, 4));
    advance(run, 4);
    expect(run.circuit!.spent, 1);
    expect(run.circuit!.pulse.last, (6, 4));
    final reversed = replay(level, marks('Pr 3 Pl Qx'));
    expect(reversed.outcome, Outcome.stalled);
    expect(reversed.circuit!.spent, 2);
    expect(reversed.circuit!.coils[(1, 2)]!.solid, isTrue);
    expect(replay(level, marks('Pl 2 Pr 3 Qx')).outcome, Outcome.escaped);
  });

  test('109 follow the jumper to refill and connect two exposed pads', () {
    const level = Level.followThrough;
    final run = Attempt(level, marks(sparkRoutes[level]!));
    final circuit = run.circuit!;
    advance(run, 12);
    expect(circuit.charge, 1);
    expect(circuit.spent, 1);
    expect(circuit.contacts.touches((3, 5), (2, 6)), isFalse);
    advance(run, 8);
    expect(circuit.stored, isTrue);
    expect(circuit.charge, 0);
    advance(run, 2);
    expect(circuit.contacts.touches((2, 5), (2, 6)), isTrue);
    expect(circuit.pulse, containsAllInOrder([(2, 6), (2, 5), (1, 2)]));
    expect(replay(level, marks('Pl 1 Qx')).circuit!.lost, 1);
    expect(replay(level, marks('Pl 2 Qx')).outcome, Outcome.escaped);
  });

  test('The return through steel and the shortcut share the left pad', () {
    final level = _theRelay;
    final run = _start(level, marks('Pl Pr 3 2 Pr Qq'));
    final circuit = run.circuit!;
    advance(run, 7);
    expect(circuit.pulse, hasLength(15));
    expect(circuit.pulse, containsAllInOrder([(2, 5), (0, 6), (0, 1), (3, 2)]));
    advance(run, 6);
    expect(circuit.stored, isTrue);
    expect(circuit.pulse.last, (3, 2));
    expect(circuit.path, hasLength(13));
    expect(circuit.path, containsAllInOrder([(2, 5), (3, 7), (7, 5), (7, 4)]));
    advance(run, 8);
    expect(circuit.spent, 1);
    expect(circuit.pulse, circuit.path);
    for (final wait in [1, 3]) {
      expect(
        replay(level, marks('Pl Pr 3 $wait Pr Qq')).outcome,
        anyOf(Outcome.stalled, Outcome.extinguished),
      );
    }
    expect(replay(level, marks('Pl Pr 3 2 Pr Qd')).circuit!.charge, 1);
    expect(replay(level, marks('Pl Pr 2 Qq 3 Pr')).outcome, Outcome.escaped);
  });
}
