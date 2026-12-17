import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'deepworks_test.dart' show advance, checkedRun, marks, run;

// Two escapes and a nearby miss. GL gives cold to Liquid, AM takes cold from Meltable.
const routes = {
  Level.firstRime: ('GLu AM', 'GLu AMr Cx', 'GLd AMr'),
  Level.coldSpark: ('GLd AMu', 'GLr AM', 'GLu AMu'),
  Level.twoWells: ('GLz GLc AMu AMu', 'GLz GLc AMu AMu 3 3', 'GLx GLx AMu AMu'),
  Level.foothold: ('GLu GLl AFr AFr AMr PHl', 'GLl AM', 'GLd GLl AFr AMr'),
  Level.fourthBeat: (
    'THMx GLx AMr Pl',
    'THMx THMx 3 GLx GLx AMr AMr',
    'THMx GLx AMr',
  ),
  Level.letItSink: ('GLx AMr', 'GLl Pr AMr AMr 2', 'GLl AMu'),
  Level.tradingPlaces: ('GLr AM', 'GLu AM', 'GLl AMr'),
  Level.shortPool: ('GLl GLl GLx AMr AMr', 'GLl AMr', 'GLl AMu'),
  Level.borrowedFire: ('GLl AM', 'THM', 'THMx'),
  Level.breakwater: ('GLl GLx AMr AMu', 'GLu AM', 'THMx'),
};

HeatEngine wellBench(String code) => HeatEngine(
  x: 2.5,
  y: 1.5,
  startingHeat: 0,
  capacity: 8,
  frost: true,
  walls: List.generate(
    3,
    (y) => List.generate(5, (x) => y != 1 || x == 0 || x == 4),
  ),
  exitLeft: 0,
  exitRight: 0,
  bodies: [
    Body(
      1,
      1,
      property: Property.liquid,
      heatLimit: Body.waterLimit,
      warmup: Body.waterWarmup,
    ),
  ],
  program: [for (final m in marks(code)) m.compile()!],
);

void main() {
  for (final e in routes.entries) {
    test('${e.key.title} has two balanced escapes and traps an idle Nib', () {
      final (a, b, miss) = e.value;
      for (final code in [a, b, miss, '']) {
        final result = checkedRun(e.key, code);
        expect(
          result.outcome,
          code == a || code == b ? Outcome.escaped : Outcome.stalled,
          reason: code,
        );
        if (code.isEmpty) expect(result.stallReason, StallReason.frozen);
        expect(result.recovered, 0);
        expect(result.heat, inInclusiveRange(0, 8));
      }
    });
  }

  test('Nib can swim into a melted border away from the exit', () {
    final a = Attempt(Level.firstRime, marks('GLd AMr'));
    final edge = a.bodies.singleWhere((b) => b.column == 8 && b.row == 3);
    expect(a.canPass(edge), isFalse);
    for (var i = 0; i < 200 && a.x < 8 && a.outcome == null; i++) {
      advance(a, 1);
    }
    expect(a.x, inExclusiveRange(8, 9));
    expect(a.y, inExclusiveRange(3, 4));
    expect(a.canPass(edge), isTrue);
    expect(a.outcome, isNull);
    advance(a, 200);
    expect(a.stallReason, StallReason.frozen);
    expect(a.escapedThrough, isNull);
  });

  test('Give spends cold and Take restores it within the same beat', () {
    final a = wellBench('ALl GLl ALl');
    expect(a.reserve, 8);
    advance(a, 1);
    expect(a.coreLimited, contains(a.program.first));
    expect(a.casts.map((cast) => cast.coreCost), [4 * quanta, -4 * quanta]);
    expect(a.given, 4 * quanta);
    expect(a.taken, a.given);
    expect(a.reserve, 8);
    expect(a.bodies.single.iceDepth, 0);
  });

  test('the first pulse leaves a liquid surface and an ice floor', () {
    final a = wellBench('GLl');
    final well = a.bodies.single;
    expect(a.heat, 0);
    advance(a, 1);
    expect(a.heat, 4);
    expect(a.reserve, 4);
    expect(well.gap, 0);
    expect(well.iceDepth, .5);
    expect(well.liquidDepth, .5);
    expect(a.hasProperty(well, Property.hot), isFalse);
    expect(a.hasProperty(well, Property.liquid), isTrue);
    advance(a, 1);
    expect(a.heat, 8);
    expect(a.reserve, 0);
    expect(well.iceDepth, 1);
    expect(well.liquidDepth, 0);
    expect(a.hasProperty(well, Property.heavy), isTrue);
    expect(a.hasProperty(well, Property.meltable), isTrue);
    expect(a.hasProperty(well, Property.liquid), isFalse);
  });

  test('contact builds gradually and holds Nib at the surface', () {
    final a = Attempt(Level.firstRime);
    // Swim around the overhang before lingering at the exit.
    advance(a, 55 + HeatEngine.crossingBeats);
    expect(a.immersion, HeatEngine.crossingBeats);
    expect(a.heat, 0);
    expect(a.chilling, isNull);
    advance(a, 1);
    final well = a.chilling!;
    expect(well.iceDepth, 1 / 32);
    expect(a.heat, .25);
    expect(a.waterContactHeat, quanta ~/ 4);
    expect(a.spentHeat, 0);
    expect(a.outcome, isNull);
    advance(a, 30);
    expect(a.stallReason, StallReason.frozen);
    expect(a.blockedBy, same(well));
    expect(
      well.bottom - well.iceDepth,
      closeTo(a.y + HeatEngine.radius, 1 / Body.fusion + 1e-10),
    );
    expect(well.liquidDepth, greaterThan(0));
  });

  test('a straight swim crosses successive squares before ice forms', () {
    const grid = ['#######', '#p~~~~>', '#######'];
    final a = HeatEngine(
      x: 1.5,
      y: 1.5,
      startingHeat: 0,
      capacity: 8,
      frost: true,
      walls: [
        for (final line in grid) [for (final c in line.split('')) c == '#'],
      ],
      exitLeft: 0,
      exitRight: 0,
      outlets: gridOutlets(grid),
      bodies: [
        for (var x = 1; x <= 5; x++)
          Body(
            x,
            1,
            property: Property.liquid,
            heatLimit: Body.waterLimit,
            warmup: Body.waterWarmup,
            sea: true,
          ),
      ],
      program: [],
    );
    advance(a, 50);
    expect(a.outcome, Outcome.escaped);
    expect(a.waterContactHeat, 0);
    expect(a.bodies.map((b) => b.iceDepth), everyElement(0));
  });

  test('swimming clears liquid until a half-square of ice blocks it', () {
    final a = Attempt(Level.firstRime, marks('GLu AMr'));
    final b = a.waters.firstWhere((b) => b.column == 3 && b.row == 4);
    expect(a.canPass(b), isTrue);
    expect(b.passable, isFalse);
    advance(a, 1);
    expect(b.iceDepth, .5);
    expect(a.canPass(b), isFalse);
    advance(a, 1);
    expect(b.frozenBed, isTrue);
    advance(a, 50);
    expect(a.outcome, Outcome.escaped);
  });

  for (final (level, x, y) in [
    (Level.twoWells, 4, 3),
    (Level.foothold, 8, 5),
    (Level.shortPool, 8, 9),
  ]) {
    test('${level.title} forms a partial shelf before opening the passage', () {
      final (first, second, _) = routes[level]!;
      for (final code in [first, second]) {
        final a = Attempt(level, marks(code));
        final seal = a.bodies.singleWhere(
          (b) => b.initialColumn == x && b.initialRow == y,
        );
        var mixed = false;
        for (var i = 0; i < 200 && a.outcome == null; i++) {
          advance(a, 1);

          mixed |= a.waters.any(
            (b) => b != seal && b.iceDepth > 0 && b.liquidDepth > 0,
          );
          if (seal.fusionHeat > 0) break;
        }
        expect(mixed, isTrue, reason: code);
        expect(seal.fusionHeat, Body.fusion);
      }
    });
  }

  test('pushing off the iron beats contact freezing on the deck', () {
    final a = run(Level.fourthBeat, routes[Level.fourthBeat]!.$3);
    expect(a.stallReason, StallReason.frozen);
    final seal = a.bodies.singleWhere(
      (b) => b.initialColumn == 2 && b.initialRow == 5,
    );
    expect(seal.fusionHeat, greaterThan(0));
    expect(
      run(Level.fourthBeat, routes[Level.fourthBeat]!.$1).outcome,
      Outcome.escaped,
    );
  });

  test('sensible heat first, then ice, then the storage limit', () {
    final a = wellBench('GLl GLl GLl');
    final well = a.bodies.single..received = 2 * quanta;
    advance(a, 1);
    expect(a.casts.map((c) => c.amount), [4 * quanta, 4 * quanta]);
    expect(well.heat, 0);
    expect(a.coreLimited, contains(a.program.last));
    expect(well.iceDepth, .75);
    expect(well.liquidDepth, .25);
    expect(a.heat, 8);
    expect(well.fusionHeat + a.remaining, 2 * quanta);
    a.program[0] = const Rule(
      Property.liquid,
      Spell.left,
      action: HeatAction.take,
    );
    a.program.removeRange(1, 3);
    advance(a, 1);
    expect(well.iceDepth, .25);
    expect(well.liquidDepth, .75);
    expect(well.heat, 0);
    advance(a, 1);
    expect(well.iceDepth, 0);
    expect(well.heat, 2 * quanta);
    expect(well.fusionHeat, 0);
    expect(a.heat, 0);
  });

  test('a half-full well thaws back to the same depth repeatedly', () {
    final a = wellBench('GLl AMl');
    final well = a.bodies.single..missing = Body.waterLatent ~/ 2;
    advance(a, 1);
    expect(a.casts.map((c) => c.amount), [4 * quanta, 4 * quanta]);
    expect(well.fusionHeat, 0);
    expect(well.liquidDepth, .5);
    expect(well.iceDepth, 0);
    expect(a.heat, 0);
    advance(a, 1);
    expect(a.taken, 8 * quanta);
    expect(well.gap, .5);
    expect(well.fusionHeat, 0);
  });

  test('Hot, Transfer and ordinary Flame cannot extract fusion heat', () {
    for (final frost in [true, false]) {
      final well = Body(
        1,
        2,
        property: Property.liquid,
        heatLimit: Body.waterLimit,
        warmup: Body.waterWarmup,
      );
      final ice = Body(
        3,
        2,
        property: Property.meltable,
        heatLimit: 8,
        meltsToWater: true,
      );
      final a = HeatEngine(
        x: 2.5,
        y: 2.5,
        startingHeat: 1,
        capacity: 8,
        frost: frost,
        walls: List.generate(4, (y) => List.filled(5, y == 3)),
        exitLeft: 0,
        exitRight: 0,
        bodies: [well, ice],
        program: [
          Rule(
            Property.hot,
            Spell.left,
            action: frost ? HeatAction.give : HeatAction.take,
          ),
          const Rule(
            Property.meltable,
            Spell.nearby,
            action: HeatAction.transfer,
            source: Property.liquid,
          ),
          if (!frost)
            const Rule(Property.liquid, Spell.left, action: HeatAction.take),
        ],
      );
      advance(a, 1);
      expect(a.taken, 0);
      expect(ice.received, 0);
      expect(well.iceDepth, 0);
      expect(a.recovered > 0, !frost);
    }
  });

  test('only liquid can enter the pocket, even on the freezing beat', () {
    final a = wellBench('GLl Cl Cl Cl');
    final well = a.bodies.single;
    advance(a, 1);
    expect(a.cargo!.mass, .5);
    expect(well.iceDepth, .5);
    expect(well.frozenBed, isTrue);
    expect(a.hasProperty(well, Property.wet), isFalse);
    expect(well.liquidUnits, 0);
  });

  test('a submerged shelf stays connected when its local water is scooped', () {
    final wells = [
      for (var x = 2; x <= 4; x++)
        Body(
          x,
          2,
          property: Property.liquid,
          heatLimit: Body.waterLimit,
          warmup: Body.waterWarmup,
        ),
    ];
    final a = HeatEngine(
      x: 3.5,
      y: 1.5,
      startingHeat: 0,
      capacity: 8,
      frost: true,
      walls: List.generate(
        4,
        (y) => List.generate(7, (x) => y == 3 || y == 0 || x < 2 || x > 4),
      ),
      exitLeft: 0,
      exitRight: 0,
      bodies: wells,
      program: [for (final m in marks('GLz Cz Cz')) m.compile()!],
    );
    final left = wells.first;
    advance(a, 1);
    expect(a.cargo!.mass, .5);
    expect(left.basinWidth, 3);
    expect(left.iceDepth, .5);
    expect(left.liquidDepth, closeTo(1 / 3, 1e-4));
    for (final b in wells) {
      expect(b.gap, closeTo(1 / 6, 1e-5));
    }
  });

  test('a returning bead keeps its mass when the parent bed freezes', () {
    final a = wellBench('GLl');
    final well = a.bodies.single..missing = Body.waterLatent ~/ 2;
    final drop = Condensate(well, 1.5, 1.2, 0, 4 * quanta, 0);
    expect(drop.mass, .25);
    advance(a, 1);
    expect(well.frozenBed, isTrue);
    expect(drop.mass, .25);
    a.mist.add(
      drop
        ..phase = Phase.falling
        ..y = well.faceTop,
    );
    a.advance();
    expect(a.mist, isEmpty);
    expect(well.iceDepth, .5);
    expect(well.liquidDepth, .25);
    expect(a.moistureOf(well), .25);
    expect(well.frozenBed, isFalse);
    expect(well.gap, .25);
    expect(a.impacts.single.volume, .25);
  });

  test('water dropped onto a low shelf melts only the heat it brings', () {
    final a = wellBench('GLl');
    final well = a.bodies.single..missing = Body.waterLatent ~/ 2;
    advance(a, 1);
    final load = Load(Property.liquid, .25, .25, quanta)
      ..x = well.left + .5
      ..y = well.faceTop - .19
      ..vy = .5;
    a.released.add(load);
    a.advance();
    expect(well.iceDepth, .375);
    expect(well.liquidDepth, .375);
    expect(well.gap, .25);
    expect(well.heat, 0);
    expect(a.remaining + well.fusionHeat, quanta);
  });

  test('Push Heavy can use the ice created in this same beat', () {
    final a = Attempt(Level.firstRime, marks('GLu GLu PHu AMr'));
    advance(a, 1);
    expect(
      a.interactions.keys.map((r) => r.action),
      contains(PhysicalAction.push),
    );
    expect(
      a.bodies.singleWhere((b) => b.column == 3 && b.row == 4).frozenBed,
      isTrue,
    );
  });

  test('a colder floor cannot grow through a sinking block', () {
    final a = Attempt(Level.letItSink, marks(routes[Level.letItSink]!.$2));
    final block = a.bodies.singleWhere((b) => b.property == Property.loose);
    while (a.outcome == null && a.step < 1200) {
      a.advance();
      for (final b in a.bodies.where((b) => b.iceDepth > 0)) {
        if (block.faceTop < b.bottom &&
            block.left < b.left + 1 &&
            block.left + block.faceWidth > b.left) {
          expect(
            block.faceBottom,
            lessThanOrEqualTo(b.bottom - b.iceDepth + 1e-6),
          );
        }
      }
    }
    expect(a.outcome, Outcome.escaped);
  });
}
