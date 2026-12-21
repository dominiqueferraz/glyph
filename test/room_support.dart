import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

void checkRoomSupport(RoomPlan level) {
  final a = Attempt(level);
  final grid = a.grid;
  // Flood from the exterior through fixed faces only. A loose piece,
  // shutter or passing magnet cannot be a permanent support.
  final fixed = <(int, int)>{
    for (final (y, row) in a.walls.indexed)
      for (final (x, wall) in row.indexed)
        if (wall && !a.sources.any((s) => s.column == x && s.row == y)) (x, y),
  };
  final pending = fixed
      .where(
        (c) =>
            c.$1 == 0 ||
            c.$2 == 0 ||
            c.$1 == grid.first.length - 1 ||
            c.$2 == grid.length - 1,
      )
      .toList();
  final grounded = <(int, int)>{};
  while (pending.isNotEmpty) {
    final c = pending.removeLast();
    if (!fixed.contains(c) || !grounded.add(c)) continue;
    final (x, y) = c;
    pending.addAll([(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]);
  }
  expect(fixed.difference(grounded), isEmpty, reason: level.title);
  for (final source in a.sources.where(
    (s) => a.hasProperty(s, Property.needsAttachment),
  )) {
    final x = source.column, y = source.row;
    expect(
      x == 0 ||
          x == grid.first.length - 1 ||
          y == grid.length - 1 ||
          [
            (x - 1, y),
            (x + 1, y),
            (x, y - 1),
            (x, y + 1),
          ].any(grounded.contains),
      isTrue,
      reason: '${level.title} source ($x,$y)',
    );
  }
  for (final b in a.bodies.where(
    (b) => a.hasProperty(b, Property.needsAttachment),
  )) {
    expect(
      a.attached(b),
      isTrue,
      reason: '${level.title} (${b.column},${b.row})',
    );
  }
  expect(
    a.mounts.keys,
    unorderedEquals([
      ...?a.gale?.tanks.keys,
      ...?a.magnet?.parts,
      if (a.circuit case final circuit?)
        for (final entry in circuit.fixed.entries)
          if (entry.value != SparkMaterial.steel) entry.key,
      ...a.slip.keys,
      for (final source in a.sources)
        if (a.hasProperty(source, Property.needsAttachment))
          (source.column, source.row),
      for (final b in a.bodies)
        if (a.hasProperty(b, Property.needsAttachment)) (b.column, b.row),
    ]),
    reason: level.title,
  );
  for (final MapEntry(key: cell, value: face) in a.mounts.entries) {
    var end = face;
    final seen = {cell};
    while (a.mounts.containsKey(end)) {
      expect(
        seen.add(end),
        isTrue,
        reason: '${level.title}: circular mount $cell',
      );
      end = a.mounts[end]!;
    }
    final exterior =
        end.$1 < 0 ||
        end.$2 < 0 ||
        end.$1 >= grid.first.length ||
        end.$2 >= grid.length;
    expect(
      exterior || grounded.contains(end),
      isTrue,
      reason: '${level.title}: $cell ends at $end',
    );
    expect((cell.$1 - face.$1).abs() + (cell.$2 - face.$2).abs(), 1);
    if (a.magnet?.pickups.containsKey(cell) ?? false) {
      expect(cell.$2, face.$2);
      expect(a.walls[cell.$2][cell.$1], isFalse);
    }
  }
}
