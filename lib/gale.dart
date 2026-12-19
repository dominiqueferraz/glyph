part of 'engine.dart';

/// The same fixed-point transfer works for both compressed air and a pulse.
class PulseStore {
  PulseStore(this.cell, this.enabled, this.units);
  final (int, int) cell;
  final bool enabled;
  int units;
  bool get active => enabled && units > 0;
  double get fill => units / quanta;
}

class AirTank extends PulseStore {
  AirTank(super.cell, super.enabled, super.units);
  bool get vent => enabled;
  bool get blowing => active;
  int get air => units;
  set air(int value) => units = value;
}

class Gale extends PulseStores<AirTank> {
  Gale(super.run, List<String> grid) {
    for (final (y, row) in grid.indexed) {
      for (final (x, c) in row.split('').indexed) {
        if (tiles.contains(c)) {
          tanks[(x, y)] = AirTank(
            (x, y),
            c == '0' || c == '1',
            c == '1' || c == '2' ? quanta : 0,
          );
        }
      }
    }
  }
  // 0 and 1 are open vents. 2 is a capped supply.
  static const tiles = '012';
  static const force = 2.8;
  static const drain = quanta ~/ (3 * HeatEngine.hz);
  // The first solid face catches the wind and shelters everything above it.
  double top(AirTank tank) {
    final (x, y) = tank.cell;
    double edge = 0;
    for (var r = y - 1; r >= 0; r--) {
      if (run.walls[r][x]) {
        edge = r + 1.0;
        break;
      }
    }
    for (final b in run.bodies) {
      if (b.solid && b.column == x && b.faceBottom <= y + 1e-8) {
        edge = math.max(edge, b.faceBottom);
      }
    }
    return edge;
  }

  @override
  void flow() {
    for (final t in tanks.values) {
      if (!t.blowing) continue;
      final (col, row) = t.cell;
      final edge = top(t);
      final used = math.min(t.air, drain);
      final impulse = force * used / drain / HeatEngine.hz;
      t.air -= used;
      exhausted += used;
      bool exposed(double x, double y) =>
          x.floor() == col && y >= edge && y < row;
      if (exposed(run.x, run.y)) {
        run.velocity -= impulse / (1 + run.carriedMass);
      }
      for (final b in run.bodies) {
        if (b.free && b.solid && b.column == col && b.faceBottom == edge) {
          b._fallSpeed -= impulse / b.movingMass;
        }
      }
      // Small drops fall through the jet. A held scoop adds weight to Nib.
      for (final l in run.released) {
        if (exposed(l.x, l.y) && l.mass > 0 && l.property != Property.liquid) {
          l.vy -= impulse / l.mass;
        }
      }
    }
  }
}

abstract class PulseStores<T extends PulseStore> {
  PulseStores(this.run);
  void flow();
  final HeatEngine run;
  final tanks = <(int, int), T>{};
  final transfers = <Rule, ((int, int), (int, int))>{};
  int exhausted = 0;

  // Aimed Transfer can start just behind Nib, but the pair must fit in
  // the same three-cell span as a heat transfer.
  bool _aligned(_Cell from, _Cell to, _Cell direction) {
    for (var i = 1; i < Rule.transferRange; i++) {
      if (to == (from.$1 + i * direction.$1, from.$2 + i * direction.$2)) {
        return true;
      }
    }
    return false;
  }

  void cast(Rule rule) {
    final x = run.x.floor(), y = run.y.floor();
    if (!run.form.targets(rule.action).contains(rule.target) ||
        rule.action == HeatAction.transfer &&
            rule.source != Property.pressurized) {
      return;
    }
    final direction = run._direction(rule);
    final cells = rule.aimedTransfer
        ? [
            if (direction != null)
              for (final i in [-1, for (var n = 1; n <= rule.range; n++) n])
                (x + direction.$1 * i, y + direction.$2 * i),
          ]
        : run._faces(rule.reach).toList();
    if (!rule.aimedTransfer) {
      cells.sort((a, b) {
        final d = run
            ._distanceSquared(a.$1 + .5, a.$2 + .5)
            .compareTo(run._distanceSquared(b.$1 + .5, b.$2 + .5));
        return d != 0
            ? d
            : a.$2 != b.$2
            ? a.$2 - b.$2
            : a.$1 - b.$1;
      });
    }
    for (final cell in cells) {
      final t = tanks[cell];
      if (t == null) continue;
      if (rule.action == HeatAction.give) {
        final n = math.min(run.remaining, quanta - t.units);
        if (n <= 0) continue;
        t.units += n;
        run.remaining -= n;
      } else if (rule.action == HeatAction.take) {
        final n = math.min(t.units, run.capacity * quanta - run.remaining);
        if (n <= 0) continue;
        t.units -= n;
        run.remaining += n;
      } else {
        if (t.units == 0) continue;
        T? receiver;
        for (final dest in cells) {
          final other = tanks[dest];
          if (other == null || other == t || other.units == quanta) continue;
          if (direction != null && !_aligned(cell, dest, direction)) continue;
          receiver = other;
          break;
        }
        if (receiver == null) continue;
        final n = math.min(t.units, quanta - receiver.units);
        t.units -= n;
        receiver.units += n;
        transfers[rule] = (cell, receiver.cell);
      }
      run.interactions[rule] = (cell.$1 + .5, cell.$2 + .5);
      return;
    }
  }
}
