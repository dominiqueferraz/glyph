import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/grid_constructor.dart';
import 'package:glyph/shaft.dart';

// Start and goal occupy opposite boundary cells. Reversing the trip leaves
// every obstacle, branch and material in its original position.
Grid reverseTrip(Grid grid) => buildGrid([
  for (final row in grid) row.replaceAll('P', '<').replaceAll('>', 'P'),
]);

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
  return buildGrid(cells.map((row) => row.join()));
}

// A rock shelf supports a sand pocket and separates the heater from the
// shaft. Keep one rock face on either side of the iron inside the glacier.
Grid kilnPassage(String passage, {bool inset = false}) {
  final width = passage.length;
  String shaft(String cell) =>
      '${inset ? 'iii##' : 'iiii#'}$cell#${'i' * (width - 7)}';
  return buildGrid([
    'i' * width,
    passage,
    inset ? 'i###HB${'#' * (width - 7)}i' : '####HB${'#' * (width - 6)}',
    shaft('P'),
    shaft('H'),
    shaft('#'),
  ]);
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
  return buildGrid(rows.map((row) => row.join()));
}

void main() {
  test('build room grids', () {
    const campaign = bool.fromEnvironment('CAMPAIGN');
    const seed = int.fromEnvironment('SEED', defaultValue: 17);
    const count = int.fromEnvironment('COUNT', defaultValue: 12);
    const template = String.fromEnvironment('TEMPLATE');
    const barriers = String.fromEnvironment('BARRIERS', defaultValue: 'BG');
    const decoys = int.fromEnvironment('DECOYS', defaultValue: 1);
    const lava = bool.fromEnvironment('LAVA');
    final both =
        !campaign &&
        template.isEmpty &&
        const bool.fromEnvironment('BOTH', defaultValue: true);
    final profile = template.isEmpty
        ? Level.siphon
        : Level.values.byName(template);
    final rng = Random(seed);
    if (!campaign &&
        (count < 1 ||
            (template.isEmpty &&
                (!RegExp(r'^[BG]+$').hasMatch(barriers) ||
                    decoys < 0 ||
                    decoys > barriers.length + 1)))) {
      throw ArgumentError('Invalid grid dimensions or materials');
    }
    final rooms = <Map<String, Object>>[];
    if (campaign) {
      for (final level in Level.campaign) {
        rooms.add({
          'profile': level.name,
          'number': level.number,
          'grid': level.grid,
        });
      }
    } else {
      for (var i = 0; i < count; i++) {
        final grid = template.isEmpty
            ? tunnel(rng, barriers, decoys, lava: lava)
            : variant(rng, profile);
        rooms.add({'grid': grid, if (both) 'returnGrid': reverseTrip(grid)});
      }
    }
    final report = {
      if (!campaign) ...{
        'seed': seed,
        'profile': profile.name,
        'form': profile.form.name,
      },
      'both': both,
      'rooms': rooms,
    };
    const output = String.fromEnvironment('OUTPUT');
    if (output.isNotEmpty) {
      File(output)
        ..createSync(exclusive: true)
        ..writeAsStringSync(jsonEncode(report));
    } else {
      stdout.writeln(jsonEncode(report));
    }
    stdout.writeln('Built ${rooms.length} grids');
  });
}
