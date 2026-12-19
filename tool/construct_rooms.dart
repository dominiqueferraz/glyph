import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial.dart';

import '../test/campaign_test.dart' show programs;
import 'glyph_choices.dart';
import 'room_scores.dart' show Route;

typedef Grid = List<String>;
typedef Strip = List<Inscription>;

// Start and goal occupy opposite boundary cells. Reversing the trip leaves
// every obstacle, branch and material in its original position.
Grid reverseTrip(Grid grid) => [
  for (final row in grid) row.replaceAll('P', '<').replaceAll('>', 'P'),
];

Grid tunnel(Random rng, String barriers, int decoys, {bool lava = false}) {
  final width = 5 + barriers.length * 3 + rng.nextInt(3);
  final cells = List.generate(9, (_) => List.filled(width, '#'));
  var y = 2 + rng.nextInt(5);
  cells[y][0] = 'P';
  final pockets = <(int, int)>[];
  final gates = barriers.split('')..shuffle(rng);
  for (var x = 1; x < width - 1; x++) {
    cells[y][x] = '.';
    if (x % 3 == 0 && gates.isNotEmpty) {
      cells[y][x] = gates.removeLast();
      if (lava) cells[y + 1][x] = 'L';
    } else if (x % 3 == 2) {
      final next = 2 + rng.nextInt(5);
      while (y != next) {
        y += (next - y).sign;
        cells[y][x] = '.';
      }
    } else {
      pockets.add((x, y + (rng.nextBool() ? 1 : -1)));
    }
  }
  cells[y].last = '>';
  pockets.shuffle(rng);
  for (var i = 0; i < decoys; i++) {
    final (x, row) = pockets[i];
    cells[row][x] = barriers[rng.nextInt(barriers.length)];
  }
  return [for (final row in cells) row.join()];
}

// Keep authored machinery and outlets in place. Move the start and
// optionally cut a niche or fill an empty cell along the interior wall.
Grid variant(Random rng, Level profile) {
  final rows = [for (final row in profile.grid) row.split('')];
  final submerged = rows.any((row) => row.contains('p'));
  final marker = submerged ? 'p' : 'P';
  final empty = submerged ? '~' : '.';
  final rock = submerged ? 'i' : '#';
  final spaces = <(int, int)>[];
  final walls = <(int, int)>[];
  for (var y = 1; y < rows.length - 1; y++) {
    for (var x = 1; x < rows[y].length - 1; x++) {
      if (rows[y][x] == empty) spaces.add((x, y));
      if (rows[y][x] == rock &&
          [
            rows[y][x - 1],
            rows[y][x + 1],
            rows[y - 1][x],
            rows[y + 1][x],
          ].contains(empty)) {
        walls.add((x, y));
      }
    }
  }
  spaces.shuffle(rng);
  if (spaces.isNotEmpty && rng.nextBool()) {
    final start = rows.firstWhere((row) => row.contains(marker));
    start[start.indexOf(marker)] = empty;
    final (x, y) = spaces.removeLast();
    rows[y][x] = marker;
  }
  if (walls.isNotEmpty && rng.nextBool()) {
    final (x, y) = walls[rng.nextInt(walls.length)];
    rows[y][x] = empty;
  } else if (spaces.isNotEmpty && rng.nextBool()) {
    final (x, y) = spaces.last;
    rows[y][x] = rock;
  }
  return [for (final row in rows) row.join()];
}

Iterable<Strip> strips(List<Inscription> menu, int length) sync* {
  if (length == 0) {
    yield [];
    return;
  }
  for (final prefix in strips(menu, length - 1)) {
    for (final mark in menu) {
      yield [...prefix, mark];
    }
  }
}

class Search {
  Search(
    this.profile,
    List<Inscription> menu,
    this.minimum,
    this.maximum,
    this.families, {
    this.requiredActions = const {},
    this.allSingles = false,
  }) : menu = List.unmodifiable(menu) {
    // A missing target must not silently shorten a candidate strip.
    for (final mark in this.menu) {
      if (mark.compile(form: profile.form) == null ||
          (mark.parts!.action is PhysicalAction &&
              !profile.hasPhysicalGlyphs)) {
        throw ArgumentError('Invalid glyph for ${profile.name}: ${mark.label}');
      }
    }
  }
  final Set<String> requiredActions;
  final bool allSingles;
  final Level profile;
  final List<Inscription> menu;
  final int minimum, maximum, families;
  int attempts = 0;
  final rejects = <String, int>{};

  List<Route> reject(String reason) {
    rejects.update(reason, (n) => n + 1, ifAbsent: () => 1);
    return [];
  }

  List<Route> solve(Grid grid) {
    final RoomPlan plan;
    final Attempt idle;
    try {
      plan = RoomPlan(profile, grid);
      Cavern(
        grid,
        profile.seed,
        metal: profile.spark,
        gale: profile.form.usesStores,
      );
      idle = Attempt(plan);
    } on ArgumentError {
      return reject('outline');
    } on StateError {
      return reject('support');
    }
    final wins = <String, Route>{};
    for (var length = 0; length <= maximum; length++) {
      final alphabet = allSingles && length == 1
          ? choices(profile).toList()
          : menu;
      for (final strip in strips(alphabet, length)) {
        attempts++;
        final route = Route(strip.isEmpty ? idle : Attempt(plan, strip))
          ..play();
        if (route.a.outcome == null) return reject('step limit');
        if (route.a.outcome != Outcome.escaped) continue;
        if (length < minimum) return reject('shortcut');
        if (!route.actions.containsAll(requiredActions)) {
          return reject('bypass');
        }
        wins.putIfAbsent(route.signature, () => route);
      }
      if (wins.length >= families) return wins.values.toList();
    }
    return reject(wins.isEmpty ? 'no escape' : 'too few routes');
  }
}

Map<String, Object> describe(Route r) => {
  'strip': key(r.a.marks.where((m) => !m.isEmpty).toList()),
  'steps': r.a.step,
  'reserve': r.a.reserve,
  'actions': r.actions.toList(),
  'complexity': r.complexity,
  'route': r.signature,
};

void main() {
  test('construct and rank rooms', () {
    const seed = int.fromEnvironment('SEED', defaultValue: 17);
    const count = int.fromEnvironment('COUNT', defaultValue: 12);
    const barriers = String.fromEnvironment('BARRIERS', defaultValue: 'BG');
    const decoys = int.fromEnvironment('DECOYS', defaultValue: 1);
    const lava = bool.fromEnvironment('LAVA');
    const required = String.fromEnvironment('REQUIRE');
    final actions = required.split(',').where((s) => s.isNotEmpty).toSet();
    const template = String.fromEnvironment('TEMPLATE');
    final profile = template.isEmpty
        ? Level.siphon
        : Level.values.byName(template);
    final reference = programs[profile]!.first
        .where((m) => !m.isEmpty)
        .toList();
    final depth = template.isEmpty ? 2 : reference.length;
    const lower = int.fromEnvironment('MIN');
    final minimum = lower == 0 ? depth : lower;
    const upper = int.fromEnvironment('MAX');
    final maximum = upper == 0 ? depth : upper;
    const families = int.fromEnvironment('FAMILIES', defaultValue: 1);
    final both =
        template.isEmpty &&
        const bool.fromEnvironment('BOTH', defaultValue: true);
    const custom = String.fromEnvironment('MENU');
    final vocabulary = custom.isNotEmpty
        ? custom
        : template.isEmpty
        ? 'give.flammable.ahead give.meltable.ahead give.flammable.nearby give.meltable.nearby'
        : key(reference);
    final legal = {for (final m in choices(profile)) tag(m): m};
    final menu = [
      for (final name in vocabulary.split(' ').toSet())
        legal[name] ?? (throw ArgumentError('Unknown glyph $name')),
    ];
    if (!RegExp(r'^[BG]+$').hasMatch(barriers) ||
        decoys < 0 ||
        decoys > barriers.length + 1 ||
        minimum < 1 ||
        maximum < minimum ||
        maximum > profile.slotCount ||
        families < 1 ||
        count < 1) {
      throw ArgumentError('Invalid construction brief');
    }
    const allSingles = bool.fromEnvironment('ALL_SINGLES');
    const budget = int.fromEnvironment('BUDGET', defaultValue: 5000);
    var combinations = 1;
    for (var i = 0; i < maximum; i++) {
      if (combinations > (budget - 1) ~/ menu.length) {
        throw ArgumentError(
          'Search exceeds BUDGET per direction. Narrow MENU or MAX.',
        );
      }
      combinations = 1 + combinations * menu.length;
    }
    if (allSingles && combinations + legal.length - menu.length > budget) {
      throw ArgumentError('ALL_SINGLES exceeds BUDGET');
    }
    final search = Search(
      profile,
      menu,
      minimum,
      maximum,
      families,
      requiredActions: actions,
      allSingles: allSingles,
    );
    final rng = Random(seed);
    final seen = {for (final level in Level.values) level.grid.join('/')};
    var duplicates = 0;
    final ranked =
        <({int score, Grid grid, List<Route> forward, List<Route> back})>[];
    for (var i = 0; i < count; i++) {
      final grid = template.isEmpty
          ? tunnel(rng, barriers, decoys, lava: lava)
          : variant(rng, profile);
      if (!seen.add(grid.join('/'))) {
        duplicates++;
        continue;
      }
      final forward = search.solve(grid);
      if (forward.isEmpty) continue;
      final back = both ? search.solve(reverseTrip(grid)) : <Route>[];
      if (both && back.isEmpty) continue;
      // Reward the cheapest demonstrated solution and distinct ways through.
      int value(List<Route> routes) => routes.isEmpty
          ? 0
          : routes.map((r) => r.complexity).reduce(min) + routes.length - 1;
      final score = value(forward) + value(back);
      ranked.add((score: score, grid: grid, forward: forward, back: back));
    }
    ranked.sort((a, b) {
      final order = b.score.compareTo(a.score);
      return order != 0 ? order : a.grid.join().compareTo(b.grid.join());
    });
    // Show distinct solution pairs before repeats of the same puzzle.
    final patterns = <String>{};
    final order = <String, int>{};
    for (final r in ranked) {
      final pattern = [r.forward.first, if (both) r.back.first]
          .map((route) => key(route.a.marks.where((m) => !m.isEmpty).toList()))
          .join('/');
      order[r.grid.join('/')] =
          order.length + (patterns.add(pattern) ? 0 : ranked.length);
    }
    ranked.sort(
      (a, b) => order[a.grid.join('/')]!.compareTo(order[b.grid.join('/')]!),
    );
    final report = {
      'distinctFirstSolutions': patterns.length,
      'seed': seed,
      'profile': profile.name,
      'menu': vocabulary,
      'form': profile.form.name,
      'required': actions.toList(),
      'allSingles': allSingles,
      if (template.isEmpty) ...{
        'barriers': barriers,
        'decoys': decoys,
        'lava': lava,
      },
      'generated': count,
      'minimum': minimum,
      'maximum': maximum,
      'families': families,
      'both': both,
      'duplicates': duplicates,
      'attempts': search.attempts,
      'rejected': search.rejects,
      'rooms': [
        for (final r in ranked)
          {
            'grid': r.grid,
            if (both) 'returnGrid': reverseTrip(r.grid),
            'score': r.score,
            'outbound': r.forward.map(describe).toList(),
            if (both) 'return': r.back.map(describe).toList(),
          },
      ],
    };
    const output = String.fromEnvironment('OUTPUT');
    if (output.isNotEmpty) {
      File(output)
        ..createSync(exclusive: true)
        ..writeAsStringSync(jsonEncode(report));
    }
    stdout.writeln(
      '${ranked.length}/$count rooms, ${search.attempts} simulations, ${search.rejects}',
    );
    for (final r in ranked.take(3)) {
      stdout.writeln(r.grid.join('\n'));
      for (final route in r.forward.take(families)) {
        stdout.writeln('Out ${describe(route)}');
      }
      for (final route in r.back.take(families)) {
        stdout.writeln('Back ${describe(route)}');
      }
    }
    expect(ranked, isNotEmpty, reason: 'No match within the configured budget');
  }, timeout: const Timeout(Duration(minutes: 10)));
}
