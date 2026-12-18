part of 'engine.dart';

/// Fixed windings share the resource exchange rules of air tanks.
/// A striped slider crossing a pickup trips a precharged relay once.
/// The moving slider supplies the signal, the sealed cell supplies the lift.
class Lodestone extends PulseStores<PulseStore> {
  Lodestone(super.run, this.grid) {
    for (final (y, row) in grid.indexed) {
      for (final (x, c) in row.split('').indexed) {
        final cell = (x, y);
        if (tiles.contains(c)) {
          final coil = PulseStore(
            cell,
            c != '2' && c != '7',
            c == '2' || c == '1' ? quanta : 0,
          );
          if (c == '4' || c == '5' || c == '3') {
            relays[cell] = coil;
          } else {
            tanks[cell] = coil;
          }
        }
        if (c == ':' || c == ';') pickups[cell] = c == ':';
      }
    }
  }
  static const drainRate = quanta ~/ (3 * HeatEngine.hz);
  static const tiles = '012345678';
  final List<String> grid;
  final relays = <_Cell, PulseStore>{};
  // A relay spends 2.5 units per tick. Keep the half unit in the
  // simulation state so the final partial impulse is exact.
  final _halfSpent = <_Cell>{};

  void _activate(PulseStore relay, int units) {
    _halfSpent.remove(relay.cell);
    relay.units = units;
  }

  final pickups = <_Cell, bool>{};
  final fired = <_Cell>{};
  Iterable<(int, int)> get parts => [
    ...tanks.keys,
    ...relays.keys,
    ...pickups.keys,
  ];
  bool hasPart((int, int) c) =>
      tanks.containsKey(c) || relays.containsKey(c) || pickups.containsKey(c);
  double fill((int, int) c) =>
      tanks[c]?.fill ?? relays[c]?.fill ?? (fired.contains(c) ? 1 : 0);
  bool get induced => fired.isNotEmpty;
  bool launched = false;
  Iterable<PulseStore> get coils sync* {
    yield* tanks.values;
    yield* relays.values;
  }

  Iterable<Object> get state sync* {
    yield* fired;
    for (final t in relays.values) {
      yield 2 * t.units - (_halfSpent.contains(t.cell) ? 1 : 0);
    }
  }

  String tile((int, int) c) => grid[c.$2][c.$1];
  String piece(Body b) => grid[b.initialRow][b.initialColumn];
  bool striped(Body b) => 'ji'.contains(piece(b));
  bool responds(Body b) => 'joi'.contains(piece(b));
  String label((int, int) cell) => switch (tile(cell)) {
    '8' => 'Switch',
    '7' => 'Relay bank',
    '2' => 'Pulse bank',
    '3' => 'Attractor',
    '4' => 'Rise relay',
    '5' => 'Fall relay',
    '6' => 'Wide winding',
    ':' => 'Rise pickup',
    ';' => 'Fall pickup',
    _ => 'Repeller',
  };
  bool inField((int, int) cell, int column, double centre) {
    final dx = (column - cell.$1).abs();
    return dx <= (tile(cell) == '6' ? 1 : 0) &&
        (centre - cell.$2 - .5).abs() <= 4;
  }

  @override
  void flow() {
    for (final entry in pickups.entries) {
      final cell = entry.key;
      if (fired.contains(cell)) continue;
      for (final b in run.bodies) {
        if (!striped(b) || b.column != cell.$1 || !b.solid) continue;
        final speed = b._fallSpeed;
        if (speed.abs() < .5 ||
            speed.isNegative != entry.value ||
            (b.top - cell.$2).abs() > .1) {
          continue;
        }
        b._fallSpeed *= .55;
        fired.add(cell);
        // Matching relays are precharged. A pickup only closes their switch.
        if (entry.value) {
          for (final t in tanks.values) {
            if (tile(t.cell) == '7') t.units = quanta;
          }
        }
        for (final coil in relays.values) {
          if (tile(coil.cell) == (entry.value ? '4' : '5')) {
            _activate(coil, quanta);
          }
        }
        break;
      }
    }
    for (final t in tanks.values) {
      if (tile(t.cell) != '8' || t.units == 0) continue;
      for (final r in relays.values) {
        if (tile(r.cell) == '3') {
          _activate(r, t.units);
        }
      }
      t.units = 0;
    }
    for (final coil in coils) {
      if (!coil.active) continue;
      final cell = coil.cell;
      if (transfers.values.any((p) => p.$2 == cell)) launched = true;
      final drain = relays.containsKey(cell) ? drainRate : 2 * drainRate;
      final before = 2 * coil.units - (_halfSpent.remove(cell) ? 1 : 0);
      final used = math.min(before, drain);
      final left = before - used;
      if (left.isOdd) _halfSpent.add(cell);
      final remaining = (left + 1) ~/ 2;
      exhausted += coil.units - remaining;
      coil.units = remaining;
      final pulse = used / drain / HeatEngine.hz;
      final attract = tile(cell) == '3';
      for (final b in run.bodies) {
        if (!b.solid ||
            !b.free ||
            !responds(b) ||
            !inField(cell, b.column, b.top + .5)) {
          continue;
        }
        final toward = (cell.$2 - b.top).sign;
        final direction = striped(b) && !attract ? -toward : toward;
        b._fallSpeed += direction * 2.8 * pulse / b.movingMass;
      }
      if (attract && inField(cell, run.x.floor(), run.y)) {
        run.velocity +=
            (cell.$2 + .5 - run.y).sign * 4.8 * pulse / (1 + run.carriedMass);
      }
    }
  }
}
