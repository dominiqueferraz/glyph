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
    _restoreBedHeat(cell.basin);
  }

  // Level the actual liquid, not just the drawn surface. Steam and
  // returning drops keep their original cell for mass and energy audits.
  void _levelPool(Body cell) {
    final bed = cell._basin;
    if (bed.length < 2) return;
    // A quantum must represent the same volume across the bed.
    final unit = (cell.heatLimit - cell.warmup) ~/ cell.width;
    if (bed.any((b) => b.heatLimit - b.warmup != unit * b.width)) return;
    var liquid = bed.fold<int>(0, (n, b) => n + b.latentCapacity - b.missing);
    var width = cell.basinWidth;
    var flow = 0;
    for (final (i, b) in bed.indexed) {
      final share = liquid * b.width ~/ width;
      flow += b.latentCapacity - b.missing - share;
      b.missing = b.latentCapacity - share;
      liquid -= share;
      width -= b.width;
      if (flow == 0) continue;
      // The net volume crossing this seam mixes the two temperatures.
      // Move only sensible heat, never heat already spent on steam.
      final next = bed[i + 1];
      final diff = b.heat * next.width - next.heat * b.width;
      if (diff == 0) continue;
      final hot = diff > 0 ? b : next;
      final cold = diff > 0 ? next : b;
      final balance = diff.abs() ~/ (hot.width + cold.width);
      final exchange =
          diff.abs() * flow.abs() ~/ (unit * hot.width * cold.width);
      final amount = math.min(
        math.min(balance, exchange),
        cold.warmup - cold.received + cold.vaporised,
      );
      if (amount <= 0) continue;
      hot.received -= amount;
      cold.received += amount;
      hot.conducted -= amount;
      cold.conducted += amount;
    }
    assert(flow == 0);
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
      host.solid &&
      host.poreCapacity > 0 &&
      host.inPlace &&
      host.poreCapacity > host.boundWater &&
      pool.property == Property.liquid &&
      pool.inPlace &&
      !pool.boiled;
  void _wick() {
    for (final (a, b) in _contacts) {
      if (a is! Body || b is! Body) continue;
      final (host, pool) = _canWick(a, b) ? (a, b) : (b, a);
      if (!_canWick(host, pool)) continue;
      final open = pool.passable, clear = host.passable;
      // Cap the rate in units of water, independent of the bed's width.
      final volume = math.min(1 / 16, host.poreCapacity - host.boundWater);
      final draw = math.min(
        (volume / pool.volumeFor(1)).round(),
        pool.latentCapacity - pool.missing,
      );
      host.boundWater += pool.volumeFor(draw);
      pool.missing += draw;
      _levelPool(pool);
      if (pool.gap == 1) pool.basin.forEach(_storeBedHeat);
      if ((!open && pool.passable) || clear != host.passable) _replan();
    }
  }
}
