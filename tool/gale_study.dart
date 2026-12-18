// bin/flutter test --no-pub tool/gale_study.dart -r expanded
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/containment.dart';
import 'package:glyph/shaft.dart';

import '../test/deepworks_test.dart' show marks;

const hz = HeatEngine.hz;
const force = 2.8;
const vault = [
  '#######',
  '#W.####',
  '##.####',
  '##.####',
  '##.####',
  '##....>',
  '#######',
];
const bench = [
  '########',
  '#..#####',
  '<......#',
  '#..#####',
  '#..#####',
  '#..#####',
  '########',
];

HeatEngine chamber(List<String> grid, String strip) {
  final ride = grid == vault;
  return HeatEngine(
    x: ride ? 2.5 : 5.5,
    y: ride ? 4.5 : 2.5,
    startingHeat: 20,
    capacity: 20,
    walls: [
      for (final row in grid) [for (final c in row.split('')) c == '#'],
    ],
    exitLeft: 0,
    exitRight: 0,
    outlets: [
      (
        x: ride ? grid.first.length - 1 : 0,
        y: ride ? 5 : 2,
        dx: ride ? 1 : -1,
        dy: 0,
      ),
    ],
    banks: containerWalls(grid),
    bodies: [if (ride) Body(1, 1, property: Property.liquid, heatLimit: 16)],
    program: [
      if (strip.isNotEmpty)
        for (final m in marks(strip)) m.compile()!,
    ],
  )..validateLayout('Seed Vault');
}

// Equal exposed areas for Nib and the loose pieces. The small rain drops
// have negligible windage in this trial. Each shaft is straight and open.
void advance(HeatEngine a, double thrust) {
  bool exposed(double x) => x >= 1 && x < 3;
  if (exposed(a.x)) a.velocity -= thrust / (1 + a.carriedMass) / hz;
  for (final l in a.released) {
    if (l.property == Property.loose && exposed(l.x)) {
      l.vy -= thrust / l.mass / hz;
    }
  }
  tick(a);
}

Load piece(double x, double mass) => Load(Property.loose, mass, .25, 0)
  ..x = x
  ..y = 5.5;

// The same falling droplet either runs off or joins the seed's pores.
// Bound water adds mass within the existing outline.
void contact(HeatEngine a, Load seed, Load drop, {required bool waxed}) {
  if (!a.released.contains(drop) ||
      drop.vx != 0 ||
      drop.y + drop.radius < seed.y - seed.radius) {
    return;
  }
  if (waxed) {
    drop.vx = .8;
  } else {
    seed.vy =
        (seed.mass * seed.vy + drop.mass * drop.vy) / (seed.mass + drop.mass);
    seed.mass += drop.mass;
    a.released.remove(drop);
  }
}

void tick(HeatEngine a) {
  final before = a.carriedMass;
  a.advance();
  if (before != a.carriedMass) {
    stdout.writeln('cargo at ${a.step}: ${a.carriedMass}');
  }
}

void finish(HeatEngine a) {
  while (a.step < 20 * hz && a.outcome == null) {
    tick(a);
  }
  expect(a.outcome, Outcome.escaped);
}

void main() {
  test('catch the seed as it rises past the stone', () {
    for (final (strip, duration, catchSeed) in [
      ('Cl', 1, false),
      ('Cl', 2 * hz, true),
      ('Cq', 2 * hz, true),
      ('Cr', 2 * hz, false),
    ]) {
      final a = chamber(bench, strip);
      final seed = piece(2.5, .5), stone = piece(1.5, 1);
      a.released.addAll([seed, stone]);
      for (var i = 0; i < 2 * hz; i++) {
        advance(a, i < duration ? force : 0);
      }
      expect(stone.y, greaterThan(5));
      expect(seed.y, duration == 1 ? greaterThan(5) : lessThan(3));
      stdout.writeln('sort $strip $duration: ${seed.y}, ${stone.y}');
      finish(a);
      expect(a.released.contains(seed), !catchSeed);
      expect(a.carriedMass, catchSeed ? .5 : 0);
      stdout.writeln('catch $strip ${a.step} ${a.carriedMass}');
    }
  });

  test('rain changes which twin Nearby picks up', () {
    for (final (rain, strip, takesWaxed, takesPorous) in [
      (false, 'Cx', false, true),
      (true, 'Cx', true, false),
      (true, 'Cr', false, false),
      (false, '3 3 Cq', true, false),
      (false, '3 3 Cu', false, true),
    ]) {
      final a = chamber(bench, strip);
      final waxed = piece(1.5, .5), porous = piece(2.5, .5);
      a.released.addAll([waxed, porous]);
      final drops = [
        for (final s in [waxed, porous])
          Load(Property.liquid, .25, .25, 0)
            ..x = s.x
            ..y = 4.5,
      ];
      if (rain) a.released.addAll(drops);
      for (var i = 0; i < 2 * hz; i++) {
        contact(a, waxed, drops.first, waxed: true);
        contact(a, porous, drops.last, waxed: false);
        advance(a, force);
      }
      expect(waxed.y, lessThan(3));
      expect(porous.y, rain ? greaterThan(5) : lessThan(3));
      expect(
        a.released.fold<double>(a.carriedMass, (sum, l) => sum + l.mass),
        rain ? 1.5 : 1,
      );
      finish(a);
      stdout.writeln(
        'rain $rain $strip ${a.step} waxed taken ${!a.released.contains(waxed)}',
      );
      expect(a.released.contains(waxed), !takesWaxed);
      expect(a.released.contains(porous), !takesPorous);
      expect(a.carriedMass, takesWaxed || takesPorous ? .5 : 0);
    }
  });

  test('ride up empty and return through the same jet with water', () {
    for (final (strip, mass) in [
      ('', 0.0),
      ('Cr', 0.0),
      ('Cl D', 0.0),
      ('Cl', .5),
      ('Cx', .5),
      ('Cl 3 3 3', .25),
    ]) {
      final a = chamber(vault, strip);
      var peak = a.y;
      var returned = false;
      var dropped = false;
      while (a.step < 20 * hz && a.outcome == null) {
        advance(a, force);
        if (a.interactions.keys.any((r) => r.action == PhysicalAction.drop)) {
          dropped = true;
        }
        if (a.y < peak) peak = a.y;
        if (peak < 3 && a.y >= 4.5 && a.x.floor() == 2 && a.carriedMass > 0) {
          returned = true;
        }
      }
      stdout.writeln(
        'ride $strip: ${a.outcome} ${a.step} $peak ${a.carriedMass}',
      );
      expect(dropped, strip == 'Cl D');
      expect(peak, lessThan(3));
      expect(returned, mass > 0);
      expect(a.carriedMass, mass);
      expect(a.outcome, mass > 0 ? Outcome.escaped : Outcome.stalled);
    }
  });
}
