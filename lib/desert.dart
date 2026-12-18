part of 'engine.dart';

/// Mechanical and thermal changes belong to the attempt. A pulse keeps
/// its original route even if it creates a shorter one on the way.
class Desert {
  Desert(this.circuit) {
    for (final entry in circuit.fixed.entries) {
      if (entry.value == SparkMaterial.petrol) trays[entry.key] = 8;
      if (entry.value == SparkMaterial.strip) expansion[entry.key] = 0;
    }
  }

  final Circuit circuit;
  static const fractureSpeed = 1.5;
  final cracked = <Body>{};
  final trays = <(int, int), int>{};
  final expansion = <(int, int), int>{};
  final cooling = <Body, int>{};
  final fused = <Body>{};

  Iterable<Object> get state sync* {
    yield* trays.values;
    yield* expansion.values;
    yield* cracked;
    yield* fused;
    for (final entry in cooling.entries) {
      yield (entry.key, entry.value);
    }
  }

  void impact(Body body) {
    final part = circuit.parts[body];
    if ((part == SparkMaterial.ceramic || part == SparkMaterial.sleeve) &&
        body.drift.abs() >= fractureSpeed) {
      cracked.add(body);
    }
  }

  void energise((int, int) cell) {
    final (x, y) = cell;
    if (circuit.fixed[cell] == SparkMaterial.filament) {
      for (final neighbour in [
        (x - 1, y),
        (x + 1, y),
        (x, y - 1),
        (x, y + 1),
      ]) {
        if (expansion[neighbour] == 0) expansion[neighbour] = 1;
      }
    }
    final shoe = circuit.movingContacts[cell];
    if (shoe != null &&
        circuit.fixed[(x, y + 1)] == SparkMaterial.solder &&
        !fused.contains(shoe)) {
      cooling[shoe] = 2;
    }
  }

  void advance() {
    trays.updateAll((_, amount) => math.max(0, amount - 1));
    expansion.updateAll((_, heat) => heat == 0 ? 0 : math.min(3, heat + 1));
    for (final body in cooling.keys.toList()) {
      if (circuit.fixed[(body.column, body.row + 1)] != SparkMaterial.solder) {
        cooling.remove(body);
      } else if (cooling[body] == 1) {
        cooling.remove(body);
        fused.add(body);
        body.drift = 0;
        body._fallSpeed = 0;
        body.offset = (body.column - body.initialColumn).toDouble();
      } else {
        cooling[body] = 1;
      }
    }
  }
}
