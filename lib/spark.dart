part of 'engine.dart';

// The wind repeats on the same clock as casting. A window can cross beat 0.
class Gust {
  const Gust(this.first, this.last, {this.sheltered = false})
    : assert(first >= 0 && first < period),
      assert(last >= 0 && last < period);
  static const period = 16;
  final int first, last;
  final bool sheltered;
  bool blowing(int beat) => (beat - first) % period <= (last - first) % period;

  // Travel takes one beat between seats. At a crossing boundary the shoe
  // has either fully arrived or fully departed.
  double bend(int step) {
    if (sheltered) return 0;
    final beat = step ~/ HeatEngine.beat;
    final t = step % HeatEngine.beat / HeatEngine.beat;
    final eased = t * t * (3 - 2 * t);
    final now = blowing(beat);
    if (now == blowing(beat + 1)) return now ? 1 : 0;
    return now ? 1 - eased : eased;
  }
}

typedef Reed = ({(int, int) rest, (int, int) bent, Gust gust});

enum SparkMaterial {
  reserve('A', 'Reserve capacitor', true),
  east('»', 'East contact', true),
  west('«', 'West contact', true),
  blend('ø', 'Oil cap', false),
  high('Ü', 'Upper seat', false),
  sealed('ü', 'Sealed float', false),
  flooded('ö', 'Flooding float', false),
  stop('ß', 'Salt stop', false),
  rinse('ñ', 'Fresh tank', false),
  feed('D', 'Brine tank', false),
  grate('H', 'Reef grate', false),
  blind('B', 'Blind pad', false),
  through('T', 'Through pad', false),
  wick('W', 'Reef wick', false),
  braid('S', 'Salt braid', false),
  fresh('F', 'Fresh braid', false),
  shoal('å', 'Shallow drain', false),
  drain('n', 'Draining pad', false),
  pane('a', 'Clear insulator', false),
  ceramic('b', 'Ceramic bridge', true, verticalOnly: true),
  sleeve('c', 'Ceramic sleeve', false, verticalOnly: true),
  hollow('d', 'Hollow jumper', true, verticalOnly: true),
  pitchFilm('e', 'Pitch film', true),
  waterFilm('f', 'Water film', true),
  petrol('g', 'Petrol tray', false),
  filament('h', 'Filament', true),
  strip('j', 'Expansion strip', false),
  solder('k', 'Solder pad', true),
  steel('#', 'Steel', true),
  mica('M', 'Mica', false),
  copper('K', 'Copper', true),
  capacitor('C', 'Capacitor', true),
  coil('O', 'Coil', true),
  shutter('G', 'Shutter', false),
  sled('V', 'Mica sled', false),
  rest('r', 'Reed base', true, verticalOnly: true),
  bent('R', 'Reed socket', true, verticalOnly: true),
  jumper('J', 'Jumper', true, verticalOnly: true);

  const SparkMaterial(
    this.tile,
    this.label,
    this.conducts, {
    this.verticalOnly = false,
  });
  final String tile, label;
  final bool conducts, verticalOnly;
  bool get holdsWater => switch (this) {
    blend ||
    sealed ||
    flooded ||
    stop ||
    rinse ||
    feed ||
    grate ||
    blind ||
    through ||
    wick ||
    braid ||
    fresh ||
    shoal ||
    drain => true,
    _ => false,
  };
  bool get rail =>
      this == reserve ||
      this == east ||
      this == west ||
      this == high ||
      this == copper ||
      this == capacitor ||
      this == coil ||
      this == pitchFilm ||
      this == waterFilm ||
      this == solder ||
      this == petrol ||
      this == filament ||
      this == strip;
  bool get slider =>
      this == jumper ||
      this == sled ||
      this == ceramic ||
      this == sleeve ||
      this == hollow;
  bool get fixed => this != shutter && !slider;
  static final byTile = {
    for (final material in values) material.tile: material,
  };
}

/// The electrical state of a chamber. Movement, casting and progress
/// detection all belong to the same engine as the other rooms.
class Circuit {
  Circuit(this.run, List<String> grid, {List<Gust> gusts = const []}) {
    for (final (row, line) in grid.indexed) {
      for (final (col, tile) in line.split('').indexed) {
        final material = SparkMaterial.byTile[tile];
        if (material == null) continue;
        if (run.walls[row][col]) {
          fixed[(col, row)] = material;
          if (material.holdsWater) {
            pads[(col, row)] = ReefPad(material);
          }
        } else {
          parts[run.bodies.singleWhere(
                (b) => b.initialColumn == col && b.initialRow == row,
              )] =
              material;
        }
        if (material == SparkMaterial.rest) {
          final direction = col > 0 && line[col - 1] == 'R' ? -1 : 1;
          final bent = (col + direction, row);
          if (bent.$1 >= line.length ||
              line[bent.$1] != 'R' ||
              sockets.containsKey(bent) ||
              reeds.length >= gusts.length) {
            throw StateError('Invalid reed at ($col, $row)');
          }
          final reed = (
            rest: (col, row),
            bent: bent,
            gust: gusts[reeds.length],
          );
          reeds.add(reed);
          sockets[reed.rest] = sockets[bent] = reed;
        }
        if (material.rail) rails.add((col, row));
        if (material == SparkMaterial.capacitor) {
          capacitor = (col, row);
          charged.add(capacitor);
        }
        if (material == SparkMaterial.reserve ||
            material == SparkMaterial.capacitor) {
          stores.add((col, row));
        }
        if (material == SparkMaterial.coil) {
          coils[(col, row)] = run.bodies.singleWhere(
            (b) => !b.free && b.row == row,
          );
        }
      }
    }
    if (reeds.length != gusts.length ||
        fixed.values.where((m) => m == SparkMaterial.bent).length !=
            reeds.length) {
      throw StateError('Each reed needs one socket and one gust schedule');
    }
  }

  late final Desert? desert =
      fixed.values.any(
            (m) =>
                m == SparkMaterial.petrol ||
                m == SparkMaterial.strip ||
                m == SparkMaterial.solder,
          ) ||
          parts.values.any(
            (m) => m == SparkMaterial.ceramic || m == SparkMaterial.sleeve,
          )
      ? Desert(this)
      : null;

  bool conducts(Object item) {
    final material = materialOf(item);
    if (material == null) return false;
    if (material == SparkMaterial.petrol) return desert!.trays[item]! <= 2;
    if (material == SparkMaterial.strip) return desert!.expansion[item] == 3;
    if (item is Body && desert?.cracked.contains(item) == true) {
      return material == SparkMaterial.sleeve;
    }
    if (material == SparkMaterial.high && item is (int, int)) {
      return pads[(item.$1, item.$2 + 1)]!.raised;
    }
    return pads[item]?.conducts ?? material.conducts;
  }

  final pads = <(int, int), ReefPad>{};
  final List<Reed> reeds = [];
  final Map<(int, int), Reed> sockets = {};
  final HeatEngine run;
  int get windPhase => run.step ~/ HeatEngine.beat % Gust.period;
  bool seated((int, int) cell) {
    final reed = sockets[cell];
    if (reed == null) return true;
    return reed.gust.bend(run.step) == (cell == reed.rest ? 0 : 1);
  }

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

  Contacts get contacts => Contacts(this, movingContacts);
  List<(int, int)> get path => contacts.route;
  static const pulseCost = 2 * quanta;
  int get charge => run.remaining ~/ pulseCost;
  final stores = <(int, int)>[];
  final charged = <(int, int)>{};
  bool get stored => charged.isNotEmpty;
  int lost = 0, spent = 0;
  List<(int, int)> pulse = [];
  bool get depleted =>
      !stored &&
      pulse.isEmpty &&
      coils.values.any((gate) => gate.solid) &&
      (charge == 0 && run.initialReserve < pulseCost ||
          !run.program.any((r) => r.target == Property.chargeable));

  void advancePulse() {
    if (pulse.isNotEmpty) {
      if (!contacts.touches(pulse.first, pulse[1])) {
        lost++;
        pulse = [];
      } else {
        pulse.removeAt(0);
        desert?.energise(pulse.first);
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
        charged.remove(pulse.first);
      }
    }
  }

  void exchange(Rule rule) {
    if (!run.form.targets(rule.action).contains(rule.target)) return;
    final taking = rule.action == HeatAction.take;
    if (!taking && charge == 0) return;
    // Keep compass order for equal distances, starting above Nib.
    (int, int)? target;
    var nearest = double.infinity;
    for (final cell in run._faces(rule.reach)) {
      if (!run.hasProperty(cell, rule.target!)) continue;
      final distance = run._distanceSquared(cell.$1 + .5, cell.$2 + .5);
      if (distance < nearest) {
        nearest = distance;
        target = cell;
      }
    }
    if (target == null) return;
    if (taking) {
      run.remaining += pulseCost;
      run.taken += pulseCost;
      charged.remove(target);
    } else {
      run.remaining -= pulseCost;
      run.given += pulseCost;
      charged.add(target);
    }
    run.interactions[rule] = (target.$1 + .5, target.$2 + .5);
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
      (circuit.conducts(cell) && circuit.seated(cell)) ||
      moving.containsKey(cell);

  bool touches((int, int) a, (int, int) b) {
    if (!contains(a) || !contains(b)) return false;
    if ((a.$1 - b.$1).abs() + (a.$2 - b.$2).abs() != 1) return false;
    for (final cell in [a, b]) {
      final part = circuit.fixed[cell];
      if (part == SparkMaterial.east && b.$1 <= a.$1 ||
          part == SparkMaterial.west && b.$1 >= a.$1) {
        return false;
      }
    }
    final first = moving[a], second = moving[b];
    if (a.$2 == b.$2) {
      if (circuit.sockets.containsKey(a) ||
          circuit.sockets.containsKey(b) ||
          circuit.parts[first]?.verticalOnly == true ||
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
    final reached = {start};
    final queue = [start];
    for (var i = 0; i < queue.length; i++) {
      for (final next in neighbours(queue[i])) {
        if (reached.add(next)) queue.add(next);
      }
    }
    return queue;
  }

  // Already-open coils still draw a pulse. Break ties by compass order.
  late final route = _nextRoute();
  List<(int, int)> _nextRoute() {
    for (final source in circuit.stores) {
      if (circuit.stored && !circuit.charged.contains(source)) continue;
      final result = _shortest(source);
      if (result.isNotEmpty) return result;
    }
    return [];
  }

  List<(int, int)> _shortest((int, int) source) {
    final queue = [source];
    final previous = {source: source};
    for (var i = 0; i < queue.length; i++) {
      final cell = queue[i];
      if (circuit.coils.containsKey(cell)) {
        final trail = [cell];
        while (trail.last != source) {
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
