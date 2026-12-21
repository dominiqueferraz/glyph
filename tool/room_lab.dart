// Offline hypotheses only. No campaign layouts, progress or glyph definitions
// are changed by running this file.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/deepworks_test.dart' show marks;
import '../test/gale_routes.dart' show airStrip;
import 'solution_variety.dart' show Strip, earlierStrips, eligible, orders;

typedef Cell = (int, int);
Iterable<Cell> sides(Cell c) sync* {
  final (x, y) = c;
  yield (x, y - 1);
  yield (x - 1, y);
  yield (x + 1, y);
  yield (x, y + 1);
}

class Study {
  const Study(this.name, this.level, this.rows, this.solutions);
  final String name;
  final Level level;
  final List<String> rows;
  final List<String> solutions;
  String tile(Cell c) {
    final (x, y) = c;
    return y < 0 || y >= rows.length || x < 0 || x >= rows[y].length
        ? ' '
        : rows[y][x];
  }

  Iterable<Cell> cells(String t) sync* {
    for (final (y, row) in rows.indexed) {
      for (var x = 0; x < row.length; x++) {
        if (row[x] == t) yield (x, y);
      }
    }
  }

  RoomPlan get plan => RoomPlan(level, [
    for (final row in rows)
      row.replaceAll('&', '#').replaceAll('=', level.spark ? 'M' : '#'),
  ]);
}

enum Sign { sift, shunt }

class Trial {
  Trial(this.study, this.run, this.sign);
  final Study study;
  final Attempt run;
  final Sign? sign;
  final retained = <Cell, int>{};
  final events = <String>{};
  bool near(Cell c) =>
      (run.x.floor() - c.$1).abs() <= 1 && (run.y.floor() - c.$2).abs() <= 1;
  void sift() {
    for (final wall in study.cells('&').where(near)) {
      final used = retained[wall] ?? 0;
      final space = Body.waterLatent * 3 ~/ 4 - used;
      if (space == 0) continue;
      for (final p in sides(wall)) {
        for (final b in run.bodies) {
          if ((b.column, b.row) != p || !b.inPlace) continue;
          final salt = run.frost;
          if (salt
              ? b.property != Property.liquid
              : !b.porous || b.soluteUnits != 0 || b.heat != 0) {
            continue;
          }
          final before = salt ? b.soluteUnits : b.waterUnits;
          final amount = math.min(
            space,
            math.min(before, Body.waterLatent ~/ 4),
          );
          if (amount <= 0) continue;
          if (salt) {
            b.soluteUnits -= amount;
          } else {
            b.boundWater -= amount / Body.waterLatent;
          }
          retained[wall] = used + amount;
          expect(
            (salt ? b.soluteUnits : b.waterUnits) + retained[wall]!,
            before + used,
          );
          events.add('sift $p into $wall');
          return;
        }
      }
    }
  }

  void shunt() {
    for (final start in study.cells('=').where(near)) {
      final pending = [start];
      final vein = <Cell>{};
      final contacts = <Cell>{};
      while (pending.isNotEmpty) {
        final c = pending.removeLast();
        if (!vein.add(c)) continue;
        for (final n in sides(c)) {
          if (study.tile(n) == '=') {
            pending.add(n);
          } else {
            contacts.add(n);
          }
        }
      }
      final circuit = run.circuit;
      if (circuit != null) {
        final source = contacts
            .where((c) => study.tile(c) == 'C' && circuit.charged.contains(c))
            .firstOrNull;
        final target = contacts
            .where((c) => study.tile(c) == 'A' && !circuit.charged.contains(c))
            .firstOrNull;
        if (source == null || target == null) continue;
        circuit.charged.remove(source);
        circuit.charged.add(target);
        events.add('shunt $source to $target');
        return;
      }
      final tanks = run.stores!.tanks;
      final source = contacts
          .where((c) => study.tile(c) == '2' && tanks[c]!.units > 0)
          .firstOrNull;
      final target = contacts
          .where((c) => study.tile(c) == '0' && tanks[c]!.units == 0)
          .firstOrNull;
      if (source == null || target == null) continue;
      tanks[target]!.units = tanks[source]!.units;
      tanks[source]!.units = 0;
      events.add('shunt $source to $target');
      return;
    }
  }

  Outcome? play() {
    while (run.outcome == null && run.step < forecastSteps) {
      if ((run.step + 1) % HeatEngine.beat == 0) {
        if (sign == Sign.sift) sift();
        if (sign == Sign.shunt) shunt();
      }
      run.advance();
    }
    return run.outcome;
  }
}

const studies = [
  Study(
    'Kiln elbow',
    Level.narrowLanding,
    [
      '#########^##',
      '#########.##',
      '#########B##',
      '#########B##',
      '#########Y&#',
      '#########.##',
      '####.P..G.##',
      '############',
      '############',
    ],
    ['sift Mr Cu Bu'],
  ),
  Study(
    'Brine switchback',
    Level.motherLiquor,
    [
      'iiiiiiiiiiii',
      '###P########',
      '##&bEi...iii',
      '########.iii',
      'iiiiiiii.iii',
      'iii......iii',
      'iii.iiiiiiii',
      '<...iiiiiiii',
      'iiiiiiiiiiii',
    ],
    ['sift GLl AM'],
  ),
  Study(
    'Broken bus',
    Level.seaFan,
    [
      'MM.MMMMMMMM',
      'MM...MMMMMM',
      'MMMM.MMMMMM',
      'MMMMGMMMOMM',
      'MMMM.MMMKMM',
      'MMMPJ....MM',
      'MMM=AKKKKMM',
      'MMC=MMMMMMM',
      'MMMMMMMMMMM',
    ],
    ['shunt Pr'],
  ),
  Study(
    'Split bellows',
    Level.fullChorus,
    [
      '#############',
      '####.#.######',
      '####.#.######',
      '####.#.###.##',
      '##..iPi....##',
      '##.#0=0###.##',
      '##Y##2####..>',
      '##.##########',
      '<..##########',
      '#############',
    ],
    ['shunt Cl Cd', 'Cl Gz Cd', 'Cr Gc'],
  ),
  Study(
    'Opposed chimneys',
    Level.fullChorus,
    [
      '##########^##',
      '####.#.###.##',
      '####.#.##&Y##',
      '####.#.###.##',
      '##..iPi....##',
      '##.#0=0######',
      '##Y&#=#######',
      '##.##2#######',
      '<..##########',
      '#############',
    ],
    ['sift Cl Gz', 'shunt Cl Cd', 'Cl Gz Cd', 'Cr Gc Cu'],
  ),
  Study(
    'Folded shaft',
    Level.twoWaysHome,
    [
      '#################',
      '#######.#########',
      '#######:#########',
      '#######.#########',
      '######Pi....#####',
      '#######0###Y&####',
      '###########.#####',
      '########.##.#####',
      '########.##.#####',
      '########.7#.#####',
      '<.......i...#####',
      '########0########',
      '#################',
    ],
    ['sift Cr Gc Cl Gz'],
  ),
  Study(
    'Folded shaft with shortcut',
    Level.twoWaysHome,
    [
      '#################',
      '###.###.#########',
      '###.###:#########',
      '###.###.#########',
      '<..i..Pi....#####',
      '###0###0###Y&####',
      '###########.#####',
      '########.##.#####',
      '########.##.#####',
      '########.7#.#####',
      '<.......i...#####',
      '########0########',
      '#################',
    ],
    ['Cl Gz'],
  ),
  Study(
    'Counterweight fork',
    Level.twoWaysHome,
    [
      '#^###############',
      '#Y#.###.#########',
      '#Y#.###:#########',
      '#.#.###.#########',
      '#..i..Pi....#####',
      '###0###0###Y&####',
      '###########.#####',
      '########.##.#####',
      '########.##.#####',
      '########.7#.#####',
      '<.......i...#####',
      '########0########',
      '#################',
    ],
    ['sift Cr Gc Cl Gz', 'Cl Gz Cu D'],
  ),
];

// A prototype has one optional prefix, evaluated just before the engine beat.
// Leave Wait scheduling to native strips until the signs have a real editor.
Trial probe(Study s, String strip) {
  final codes = strip.split(' ').where((v) => v.isNotEmpty).toList();
  if (codes.length > s.level.slotCount) throw ArgumentError(strip);
  final sign = Sign.values
      .where((v) => v.name == codes.firstOrNull)
      .firstOrNull;
  if (sign != null) codes.removeAt(0);
  final text = codes.join(' ');
  final program = s.level.form.usesStores ? airStrip(text) : marks(text);
  if (sign != null && hasWait(program)) throw ArgumentError(strip);
  return Trial(s, Attempt.diagnostic(s.plan, program), sign);
}

bool hasWait(Strip strip) => strip.any((m) {
  final action = m.parts!.action;
  return action is PhysicalAction && action.beats > 0;
});

class Counts {
  int tried = 0, wins = 0, open = 0;
  bool record(Outcome? result) {
    tried++;
    if (result == null) open++;
    if (result == Outcome.escaped) wins++;
    return result == Outcome.escaped;
  }

  @override
  String toString() => '$wins/$tried ($open open)';
}

void compare(Study s) {
  final level = s.level;
  final base = Counts(), shape = Counts();
  final extended = {
    if (s.cells('&').isNotEmpty) Sign.sift: Counts(),
    if (s.cells('=').isNotEmpty) Sign.shunt: Counts(),
  };
  var redundant = 0;

  Outcome? original(Strip strip) =>
      Trial(s, Attempt.diagnostic(level, strip), null).play();
  for (final strip in earlierStrips(
    level,
  ).values.where((p) => eligible(level, p))) {
    if (base.record(original(strip))) {
      for (var i = 0; i < strip.length; i++) {
        if (original([...strip]..removeAt(i)) == Outcome.escaped) {
          redundant++;
          break;
        }
      }
    }
    shape.record(Trial(s, Attempt.diagnostic(s.plan, strip), null).play());
    if (strip.length < level.slotCount && !hasWait(strip)) {
      for (final e in extended.entries) {
        e.value.record(
          Trial(s, Attempt.diagnostic(s.plan, strip), e.key).play(),
        );
      }
    }
  }
  stdout.writeln(
    'LAB ${s.name} original $base redundant $redundant layout $shape prefixed $extended',
  );
}

void main() {
  test('short exit bypasses the entire filter leg', () {
    final control = studies.singleWhere(
      (s) => s.name == 'Folded shaft with shortcut',
    );
    final trial = probe(control, 'sift Cr Gc Cl Gz');
    expect(trial.play(), Outcome.escaped);
    expect(trial.run.escapedThrough?.y, 4);
    expect(trial.events, isEmpty);
  });
  for (final s in studies) {
    test(s.name, () {
      expect(probe(s, '').play(), isNot(anyOf(isNull, Outcome.escaped)));
      final exits = <Outlet>{};
      for (final code in s.solutions) {
        final t = probe(s, code);
        expect(t.play(), Outcome.escaped, reason: code);
        if (t.run.escapedThrough case final exit?) exits.add(exit);
        if (t.sign != null) expect(t.events, isNotEmpty);
        final slots = code.split(' ');
        for (var i = 0; i < slots.length; i++) {
          final cut = ([...slots]..removeAt(i)).join(' ');
          expect(
            probe(s, cut).play(),
            isNot(anyOf(isNull, Outcome.escaped)),
            reason: '$code without ${slots[i]}',
          );
        }
        final native = slots.skip(t.sign == null ? 0 : 1).join(' ');
        final permutations = Counts();
        final program = s.level.form.usesStores
            ? airStrip(native)
            : marks(native);
        for (final strip in orders(program)) {
          permutations.record(
            Trial(s, Attempt.diagnostic(s.plan, strip), t.sign).play(),
          );
        }
        stdout.writeln(
          'ROUTE ${s.name} $code ${t.run.escapedThrough} ${t.events} orders $permutations',
        );
      }
      if (s.solutions.length > 1) {
        expect(exits, gridOutlets(s.plan.grid).toSet());
      }
      if (const bool.fromEnvironment('COMPARE')) compare(s);
    }, timeout: const Timeout(Duration(minutes: 10)));
  }
}
