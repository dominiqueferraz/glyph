part of 'engine.dart';

enum SparkMaterial {
  steel('#', 'Steel', true),
  mica('M', 'Mica', false),
  copper('K', 'Copper', true),
  capacitor('C', 'Capacitor', true),
  coil('O', 'Coil', true),
  shutter('G', 'Shutter', false),
  jumper('J', 'Jumper', true, verticalOnly: true);

  const SparkMaterial(
    this.tile,
    this.label,
    this.conducts, {
    this.verticalOnly = false,
  });
  final String tile, label;
  final bool conducts, verticalOnly;
  bool get rail => this == copper || this == capacitor || this == coil;
  bool get fixed => rail || this == steel || this == mica;
  static final byTile = {
    for (final material in values) material.tile: material,
  };
}

/// The electrical state of a chamber. Movement, casting and progress
/// detection all belong to the same engine as the other rooms.
class Circuit {
  Circuit(this.run, List<String> grid) {
    for (final (row, line) in grid.indexed) {
      for (final (col, tile) in line.split('').indexed) {
        final material = SparkMaterial.byTile[tile];
        if (material == null) continue;
        if (run.walls[row][col]) {
          fixed[(col, row)] = material;
        } else {
          parts[run.bodies.singleWhere(
                (b) => b.initialColumn == col && b.initialRow == row,
              )] =
              material;
        }
        if (material.rail) rails.add((col, row));
        if (material == SparkMaterial.capacitor) capacitor = (col, row);
        if (material == SparkMaterial.coil) {
          coils[(col, row)] = run.bodies.singleWhere(
            (b) => !b.free && b.row == row,
          );
        }
      }
    }
  }

  final HeatEngine run;
  late final (int, int) capacitor;
  final rails = <(int, int)>{};
  final coils = <(int, int), Body>{};
  final fixed = <(int, int), SparkMaterial>{};
  final parts = <Body, SparkMaterial>{};

  SparkMaterial? materialOf(Object item) => item is Body
      ? item.inPlace
            ? parts[item]
            : null
      : fixed[item];

  Map<(int, int), Body> get movingContacts => {
    for (final body in run.bodies)
      if (run.hasProperty(body, Property.electrical))
        (body.column, body.row): body,
  };

  late final _fixedConductors = {
    for (final cell in fixed.keys)
      if (run.hasProperty(cell, Property.electrical)) cell,
  };

  Contacts get contacts => Contacts(this, movingContacts);
  List<(int, int)> get path => contacts.route;
  int get charge => run.remaining ~/ quanta;
  bool stored = true;
  int lost = 0, spent = 0;
  List<(int, int)> pulse = [];
  bool get depleted =>
      !stored &&
      pulse.isEmpty &&
      coils.values.any((gate) => gate.solid) &&
      (charge == 0 || !run.program.any((r) => r.target == Property.chargeable));

  void advancePulse() {
    if (pulse.isNotEmpty) {
      if (!contacts.touches(pulse.first, pulse[1])) {
        lost++;
        pulse = [];
      } else {
        pulse.removeAt(0);
        if (pulse.length == 1) {
          final gate = coils[pulse.single]!;
          if (gate.solid) {
            gate.bulk = 0;
            run._replan();
          }
          spent++;
          pulse = [];
        }
      }
    }
  }

  void release() {
    if (stored && pulse.isEmpty) {
      pulse = path;
      if (pulse.isNotEmpty) {
        stored = false;
      }
    }
  }

  void give(Rule rule) {
    if (charge == 0 || rule.target != Property.chargeable) return;
    for (final cell in run._faces(rule.reach)) {
      if (!run.hasProperty(cell, rule.target)) continue;
      run.remaining -= quanta;
      run.given += quanta;
      stored = true;
      run.interactions[rule] = (cell.$1 + .5, cell.$2 + .5);
      return;
    }
  }
}

/// Electrical contact for one pose, shared by the pulse and its preview.
/// The housing of a jumper is insulated. Its two pads touch the faces
/// above and below the centre, never across a gap or around a corner.
class Contacts {
  Contacts(this.circuit, this.moving);
  final Circuit circuit;
  final Map<(int, int), Body> moving;
  bool contains((int, int) cell) =>
      circuit._fixedConductors.contains(cell) || moving.containsKey(cell);

  bool touches((int, int) a, (int, int) b) {
    if (!contains(a) || !contains(b)) return false;
    if ((a.$1 - b.$1).abs() + (a.$2 - b.$2).abs() != 1) return false;
    final first = moving[a], second = moving[b];
    if (a.$2 == b.$2) {
      if (circuit.parts[first]?.verticalOnly == true ||
          circuit.parts[second]?.verticalOnly == true) {
        return false;
      }
      return ((first?.left ?? a.$1) - (second?.left ?? b.$1)).abs() <= 1 + 1e-9;
    }
    final distance = ((first?.top ?? a.$2) - (second?.top ?? b.$2)).abs();
    return (distance - 1).abs() < 1e-9;
  }

  Iterable<(int, int)> neighbours((int, int) cell) sync* {
    final (x, y) = cell;
    for (final next in [(x, y - 1), (x + 1, y), (x, y + 1), (x - 1, y)]) {
      if (touches(cell, next)) yield next;
    }
  }

  List<(int, int)> component((int, int) start) {
    if (!contains(start)) return const [];
    final cells = {...circuit._fixedConductors, ...moving.keys};
    final edges = [
      for (final (x, y) in cells)
        for (final next in [(x + 1, y), (x, y + 1)])
          if (touches((x, y), next)) ((x, y), next),
    ];
    return _components(
      cells,
      edges,
    ).firstWhere((group) => group.contains(start));
  }

  // Already-open coils still draw a pulse. Break ties by compass order.
  late final route = _shortest();
  List<(int, int)> _shortest() {
    final queue = [circuit.capacitor];
    final previous = {circuit.capacitor: circuit.capacitor};
    for (var i = 0; i < queue.length; i++) {
      final cell = queue[i];
      if (circuit.coils.containsKey(cell)) {
        final trail = [cell];
        while (trail.last != circuit.capacitor) {
          trail.add(previous[trail.last]!);
        }
        return trail.reversed.toList();
      }
      for (final next in neighbours(cell)) {
        if (!previous.containsKey(next)) {
          previous[next] = cell;
          queue.add(next);
        }
      }
    }
    return [];
  }
}
