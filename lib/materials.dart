part of 'engine.dart';

extension _Materials on HeatEngine {
  // A thawed square joins the same horizontal surface as its neighbours.
  // A burned divider between two pools instead contributes empty space.
  void _fillBed(Body cell, {required bool empty}) {
    cell.property = Property.liquid;
    cell.warmup = Body.waterWarmup * quanta;
    cell.heatLimit = Body.waterLimit * quanta;
    cell.received = 0;
    cell._previousReceived = 0;
    cell.missing = empty ? Body.waterLatent : 0;
    _linkBasins();
    final bed = cell._basin;
    // Steam is already charged to its own tile. Divide only the unfilled
    // volume, capping each share at what is left after evaporation.
    // Only equal volumes can trade one quantum of deficit. Other cells
    // still share the surface but keep their own volume accounting.
    final order =
        bed
            .where((b) => b.heatLimit - b.warmup == Body.waterLatent * b.width)
            .toList()
          ..sort((a, b) {
            final byCapacity = a.latentCapacity.compareTo(b.latentCapacity);
            return byCapacity != 0 ? byCapacity : a.column.compareTo(b.column);
          });
    var deficit = order.fold<int>(0, (sum, b) => sum + b.missing);
    for (final (i, b) in order.indexed) {
      final count = order.length - i;
      b.missing = math.min(b.latentCapacity, (deficit + count - 1) ~/ count);
      deficit -= b.missing;
      assert(b.missing >= 0);
    }
    assert(deficit == 0);
    _restoreBedHeat(bed);
  }

  void _storeBedHeat(Body b) {
    if (b.property == Property.liquid && b.heat > 0 && b.gap == 1) {
      b.bedHeat += b.heat;
    }
  }

  // Only the refilled fraction can recover heat held in the dry bed.
  void _restoreBedHeat(Iterable<Body> bed) {
    for (final b in bed) {
      if (b.bedHeat <= 0) continue;
      final room = math.max(0, (b.warmup * (1 - b.gap)).floor() - b.heat);
      b.bedHeat -= math.min(room, b.bedHeat);
    }
  }

  bool _besidePool(Body fuel) {
    bool water(int x) => bodies.any(
      (b) =>
          b.row == fuel.row && b.column == x && b.property == Property.liquid,
    );
    final x = fuel.column, y = fuel.row;
    final onBed = y + 1 == walls.length || _fixedWall(x, y + 1);
    return onBed &&
        (water(x - 1) && !banks.containsKey((x, y)) ||
            water(x + 1) && !banks.containsKey((x + 1, y)));
  }

  void _openBed(Body fuel) {
    if (_besidePool(fuel)) _fillBed(fuel, empty: true);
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
      host.property == Property.flammable &&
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
      // Cap the rate in units of water, independent of the bed's width.
      final volume = math.min(1 / 16, moss.poreCapacity - moss.boundWater);
      final draw = math.min(
        (volume / pool.volumeFor(1)).round(),
        pool.latentCapacity - pool.missing,
      );
      moss.boundWater += pool.volumeFor(draw);
      pool.missing += draw;
      if (pool.gap == 1) pool.basin.forEach(_storeBedHeat);
      if (!open && pool.passable) _replan();
    }
  }
}
