import 'dart:io';

import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;
import 'check_solutions.dart' show readGlyph;
import 'glyph_choices.dart' show key, tag;

// The printed solution is also the input to the repeat audit. Reject stale
// references if the underlying campaign or its strip order changes.
final changes = _readChanges().toList();

Iterable<
  ({Level level, int index, int slot, String line, List<Inscription> strip})
>
_readChanges() sync* {
  for (final line in File('docs/solution-balance.md').readAsLinesSync()) {
    if (!line.startsWith(RegExp(r'^\| \d'))) continue;
    final cells = line.split('|').map((s) => s.trim()).toList();
    final level = Level.campaign[int.parse(cells[1].split(' ').first) - 1];
    final index = int.parse(cells[2]) - 1, slot = int.parse(cells[3]) - 1;
    final original = programs[level]![index];
    final strip = cells[6].split(', ').map((s) => readGlyph(level, s)).toList();
    if (cells[1] != '${level.numberLabel} ${level.title}' ||
        tag(original[slot]) != tag(readGlyph(level, cells[4])) ||
        key(strip) != key([...original]..[slot] = readGlyph(level, cells[5]))) {
      throw FormatException('Stale solution: $line');
    }
    yield (level: level, index: index, slot: slot, line: line, strip: strip);
  }
}

Map<Level, List<List<Inscription>>> revisedPrograms() {
  final result = {
    for (final e in programs.entries) e.key: [...e.value],
  };
  for (final change in changes) {
    result[change.level]![change.index] = change.strip;
  }
  return result;
}
