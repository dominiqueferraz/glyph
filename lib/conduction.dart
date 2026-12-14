part of 'engine.dart';

/// One unit of sensible heat per square raises temperature by one unit.
/// Keep passive exchange separate from the cost of a glyph.
sealed class ThermalCell {
  int get column;
  int get row;
  int get width;
  int get heat;
  int get headroom;
  bool get inPlace;
  int conducted = 0;
}

typedef _Contact = (ThermalCell, ThermalCell);

List<_Contact> _thermalContacts(List<ThermalCell> cells) {
  final grid = <_Cell, ThermalCell>{
    for (final cell in cells)
      for (var i = 0; i < cell.width; i++) (cell.column + i, cell.row): cell,
  };
  final contacts = <_Contact>[];
  final positions = grid.keys.toList()
    ..sort(
      (a, b) => a.$2 == b.$2 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2),
    );
  for (final (x, y) in positions) {
    final a = grid[(x, y)]!;
    for (final neighbour in [(x + 1, y), (x, y + 1)]) {
      final b = grid[neighbour];
      if (b != null && a != b) contacts.add((a, b));
    }
  }
  return contacts;
}

extension _Conduction on HeatEngine {
  void _conduct() {
    final changes = <ThermalCell, int>{};
    for (final (a, b) in _contacts) {
      if (!a.inPlace || !b.inPlace) continue;
      // Use the same starting temperatures for every edge, so identical
      // neighbours warm equally. Each takes 1/8 of the difference.
      final diff = a.heat * b.width - b.heat * a.width;
      if (diff == 0) continue;
      final (hot, cold) = diff > 0 ? (a, b) : (b, a);
      final share = math.max(1, diff.abs() ~/ (8 * a.width * b.width));
      // Include other pending transfers in the cap. Never cross the
      // balance point, even when rounding down to the last heat quantum.
      final outgoing = hot.heat + (changes[hot] ?? 0);
      final incoming = cold.heat + (changes[cold] ?? 0);
      final balance =
          (outgoing * cold.width - incoming * hot.width) ~/
          (hot.width + cold.width);
      final room = cold.headroom - (changes[cold] ?? 0);
      final amount = math.min(share, math.min(balance, room));
      if (amount <= 0) continue;
      changes[hot] = (changes[hot] ?? 0) - amount;
      changes[cold] = (changes[cold] ?? 0) + amount;
    }
    if (changes.isEmpty) return;
    final bodyHeat = <Body, int>{};
    changes.forEach((cell, delta) {
      cell.conducted += delta;
      if (cell is Body) bodyHeat[cell] = delta;
    });
    _applyHeat(bodyHeat);
  }
}
