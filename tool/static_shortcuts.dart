// bin/flutter test --no-pub tool/static_shortcuts.dart -r expanded
// Read only catalog data and the campaign fixtures. No game runs.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;

typedef Cell = (int, int);

String glyph(Inscription mark) {
  final p = mark.parts!;
  return [
    p.action!.label,
    if (p.source != null) '${p.source!.label} to',
    ?p.target?.label,
    if (p.reach != null && p.reach != Spell.empty)
      p.reach!.direction == null
          ? p.reach!.reachLabel
          : '↑↗→↘↓↙←↖'[Spell.directions.indexOf(p.reach!)],
  ].join(' ');
}

bool subsequence(List<String> small, List<String> large) {
  var i = 0;
  for (final item in large) {
    if (i < small.length && small[i] == item) i++;
  }
  return i == small.length && i < large.length;
}

Cell offset(Cell c, Spell direction, [int n = 1]) {
  final (dx, dy) = direction.direction!;
  return (c.$1 + n * dx, c.$2 + n * dy);
}

// Only ordinary air cells and explicit bare ports. Ignore forces and timing.
// A straight line of sight is not enough. Require a connected walk.
List<Cell> corridor(Map<Cell, String> grid, Cell start, Set<Cell> exits) {
  final paths = <Cell, List<Cell>>{
    start: [start],
  };
  final queue = [start];
  for (var i = 0; i < queue.length; i++) {
    final c = queue[i];
    if (exits.contains(c)) return paths[c]!;
    for (final d in [Spell.up, Spell.left, Spell.right, Spell.down]) {
      final next = offset(c, d);
      if (paths.containsKey(next) ||
          !const {'.', '<', '>', '^', 'v'}.contains(grid[next])) {
        continue;
      }
      paths[next] = [...paths[c]!, next];
      queue.add(next);
    }
  }
  return [];
}

// Compare the initial Pressurized and Refillable endpoint sets. Relays
// (3,4,5) are not tanks. Only report an unambiguous source and receiver.
Map<String, (Cell, Cell)> transfers(Map<Cell, String> grid, Cell start) {
  final result = <String, (Cell, Cell)>{};
  for (final d in [Spell.nearby, ...Spell.directions]) {
    final cells = d == Spell.nearby
        ? [for (final s in Spell.directions) offset(start, s)]
        : [
            for (var i = -1; i <= Rule.transferRange; i++)
              if (i != 0) offset(start, d, i),
          ];
    final from = cells
        .where((c) => const {'1', '2'}.contains(grid[c]))
        .toList();
    final to = cells
        .where((c) => const {'0', '6', '7', '8'}.contains(grid[c]))
        .toList();
    if (from.length != 1 || to.length != 1) continue;
    if (d != Spell.nearby &&
        ![
          for (var n = 1; n < Rule.transferRange; n++)
            offset(from.single, d, n),
        ].contains(to.single)) {
      continue;
    }
    result[d.reachLabel] = (from.single, to.single);
  }
  return result;
}

void main() {
  test('static detectors respect order, barriers and transfer reach', () {
    expect(subsequence(['a', 'a'], ['a', 'b', 'a']), isTrue);
    expect(subsequence(['a', 'a'], ['a', 'b']), isFalse);
    expect(subsequence(['b', 'a'], ['a', 'b', 'c']), isFalse);
    const start = (0, 0);
    expect(corridor({(1, 0): 'G', (2, 0): '>'}, start, {(2, 0)}), isEmpty);
    expect(corridor({(1, 0): '.', (2, 0): '>'}, start, {(2, 0)}), hasLength(3));
    expect(
      transfers({(-1, 0): '2', (1, 0): '0'}, start).keys,
      containsAll(['Nearby', 'Right']),
    );
    expect(transfers({(-1, 0): '2', (2, 0): '0'}, start), isEmpty);
    expect(transfers({(-1, 0): '2', (1, 0): '3'}, start), isEmpty);
  });

  test('inspect the Home catalog', () {
    final totals = <String, int>{};
    final repeats = <String, List<String>>{};
    final frostPair = RegExp(r'^Give Liquid [^,]+, Take Meltable [^,]+$');
    final prior = <NibForm, Set<String>>{};
    final layouts = <String, List<String>>{};
    expect(programs.keys, unorderedEquals(Level.campaign));
    for (final l in Level.campaign) {
      final name = '${l.numberLabel} ${l.title}';
      final flags = <String>{};
      void report(String kind, String detail) {
        if (flags.add(kind)) totals[kind] = (totals[kind] ?? 0) + 1;
        stdout.writeln('$kind | $name | $detail');
      }

      final grid = {
        for (final (y, row) in l.grid.indexed)
          for (final (x, t) in row.split('').indexed) (x, y): t,
      };
      final start = grid.keys.singleWhere(
        (c) => grid[c] == 'P' || grid[c] == 'p',
      );
      final exits = l.outlets.isEmpty
          ? {for (int x = l.exitLeft; x < l.exitRight; x++) (x, 0)}
          : {for (final o in l.outlets) (o.x, o.y)};
      final walk = corridor(grid, start, exits);
      if (walk.isNotEmpty) report('AIR', walk.join(' '));
      (layouts['${l.form.name} ${l.grid.join('/')}'] ??= []).add(name);
      final strips = programs[l]!;
      final routes = <String, List<String>>{};
      for (final strip in strips) {
        for (final mark in strip) {
          expect(mark.compile(form: l.form), isNotNull, reason: name);
        }
        final words = strip.where((m) => !m.isEmpty).map(glyph).toList();
        expect(words, isNotEmpty);
        expect(words.length, strip.length);
        routes[words.join(', ')] = words;
      }
      final sorted = routes.keys.toList()
        ..sort((a, b) => routes[a]!.length.compareTo(routes[b]!.length));
      final known = prior.putIfAbsent(l.form, () => <String>{});
      for (final key in sorted.where(known.contains)) {
        report('REUSE', key);
      }
      known.addAll(sorted);
      if (routes[sorted.first]!.length <= 2) report('SHORT', sorted.first);
      if (l.frost && sorted.any(frostPair.hasMatch)) {
        report('FROST PAIR', sorted.firstWhere(frostPair.hasMatch));
      }
      report('ROOM', '${l.slotCount} slots | ${sorted.join(' / ')}');
      if (routes[sorted.first]!.length == 1) report('ONE', sorted.first);
      if (routes[sorted.first]!.length == 1 &&
          routes[sorted.last]!.length > 1) {
        report('MIX', sorted.join(' / '));
      }
      for (final key in sorted) {
        (repeats['${l.form.name} $key'] ??= []).add(name);
        for (final longer in sorted) {
          if (subsequence(routes[key]!, routes[longer]!)) {
            report('CUT', '$longer => $key');
          }
        }
      }
      if (l.form.usesStores) {
        // Wet store-room pieces start as i. Plain seeds and waxed
        // pieces have no starting water. Compare only this initial set.
        if (grid.values.where((t) => t == 'i').length == 1) {
          for (final s in sorted.where((s) => s.contains('Loose + Wet'))) {
            report('WET FILTER', '$s => ${s.replaceAll("Loose + Wet", "Wet")}');
          }
        }
        final alternatives = transfers(grid, start);
        // Only compress consecutive opening instructions with explicit
        // directions. Check the same endpoints at the starting square.
        if (l.startingHeat == 0 &&
            !sorted.any((s) => s.startsWith('Transfer '))) {
          for (final strip in strips.where((v) => v.length >= 2)) {
            final a = strip.first, b = strip[1];
            if (a.parts!.action != HeatAction.take ||
                b.parts!.action != HeatAction.give ||
                a.reach.direction == null ||
                b.reach.direction == null) {
              continue;
            }
            final pair = (offset(start, a.reach), offset(start, b.reach));
            for (final e in alternatives.entries.where(
              (e) => e.value == pair,
            )) {
              report(
                strip.length == 2 ? 'SINGLE CANDIDATE' : 'PREFIX CANDIDATE',
                '${strip.map(glyph).join(', ')} => ${['Transfer Pressurized to Refillable ${e.key}', ...strip.skip(2).map(glyph)].join(', ')} | $pair',
              );
            }
          }
        }
        for (final s in sorted) {
          if (!RegExp(r'Give |Take |Transfer ').hasMatch(s)) {
            report('NO STORE', s);
          }
        }
      }
      if (l.spark) {
        final sliders = grid.entries
            .where((e) => SparkMaterial.byTile[e.value]?.slider ?? false)
            .toList();
        if (sliders.isNotEmpty &&
            sliders.every((e) => SparkMaterial.byTile[e.value]!.conducts)) {
          if (sorted.any(
            (s) => s.contains('Loose + Electrically conductive'),
          )) {
            report('FILTER', sorted.join(' / '));
          }
          report(
            'ALL CONDUCTING',
            sliders.map((e) => '${e.value}${e.key}').join(' '),
          );
        }
        for (final s in sorted) {
          if (!s.contains('Loose') &&
              (s.contains('Push Heavy') || s.contains('Pull Heavy'))) {
            report('HEAVY', s);
          }
        }
      }
    }
    for (final e in repeats.entries.where((e) => e.value.length >= 3)) {
      stdout.writeln('REPEAT | ${e.key} | ${e.value.join(', ')}');
    }
    for (final group in layouts.values.where((v) => v.length > 1)) {
      stdout.writeln('IDENTICAL | ${group.join(', ')}');
    }
    stdout.writeln(
      'TOTAL | $totals | ${programs.values.expand((v) => v).length} fixtures',
    );
  });
}
