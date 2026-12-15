part of 'engine.dart';

extension _Materials on HeatEngine {
  // A thawed square joins the same horizontal surface as its neighbours.
  // A burned divider between two pools instead contributes empty space.
  void _fillBed(Body cell, {required bool empty}) {
    cell.property = Property.liquid;
    cell.warmup = 4 * quanta;
    cell.heatLimit = 20 * quanta;
    cell.received = 0;
    cell._previousReceived = 0;
    cell.missing = empty ? 16 * quanta : 0;
    _linkBasins();
    final bed = cell._basin;
    final deficit = bed.fold<int>(0, (sum, b) => sum + b.missing);
    for (final (i, b) in bed.indexed) {
      b.missing = deficit ~/ bed.length + (i < deficit % bed.length ? 1 : 0);
    }
  }

  void _openBed(Body fuel) {
    bool water(int x) => bodies.any(
      (b) =>
          b.row == fuel.row && b.column == x && b.property == Property.liquid,
    );
    final x = fuel.column, y = fuel.row;
    final onBed = y + 1 == walls.length || _fixedWall(x, y + 1);
    if (onBed &&
        (water(x - 1) && !banks.containsKey((x, y)) ||
            water(x + 1) && !banks.containsKey((x + 1, y)))) {
      _fillBed(fuel, empty: true);
    }
  }

  // Only the fraction released to a touching fuel leaves the plume.
  // Deliver it in the same batches as combustion, without a glyph.
  int _spreadFire(Body fuel) {
    if (fuel.flameShare == 0) return 0;
    final targets = <Body>[];
    for (final (a, b) in _contacts) {
      final other = a == fuel
          ? b
          : b == fuel
          ? a
          : null;
      if (other is Body &&
          other.property == Property.flammable &&
          other.inPlace) {
        targets.add(other);
      }
    }
    if (targets.isEmpty) return 0;
    final share =
        (fuel.flameShare *
                fuel.chemicalHeat *
                quanta /
                (targets.length * fuel.batches))
            .floor();
    final changes = {
      for (final other in targets) other: math.min(share, other.headroom),
    };
    _applyHeat(changes);
    return changes.values.fold<int>(0, (sum, n) => sum + n);
  }

  bool _canWick(Body host, Body pool) =>
      host.inPlace &&
      host.poreCapacity > host.boundWater &&
      pool.property == Property.liquid &&
      pool.inPlace &&
      !pool.boiled;
  void _wick() {
    for (final (a, b) in _contacts) {
      if (a is! Body || b is! Body) continue;
      final (moss, pool) = _canWick(a, b) ? (a, b) : (b, a);
      if (!_canWick(moss, pool)) continue;
      final open = pool.passable;
      final space = ((moss.poreCapacity - moss.boundWater) * 16 * quanta)
          .round();
      final draw = math.min(
        space,
        math.min(
          quanta,
          pool.heatLimit -
              pool.warmup -
              pool.missing -
              pool.vaporised +
              pool.returned,
        ),
      );
      moss.boundWater += draw / (16 * quanta);
      pool.missing += draw;
      if (!open && pool.passable) _replan();
    }
  }
}
