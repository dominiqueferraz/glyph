part of 'engine.dart';

extension Materials on HeatEngine {
  /// Draw fresh water into an adjacent bed, carrying its share of heat.
  ({int units, int heat}) spillWater(Body pool, int limit) {
    assert(pool.sea && pool.soluteUnits == 0);
    final units = math.min(limit, pool.liquidUnits);
    if (units <= 0) return (units: 0, heat: 0);
    final heat = math.max(0, pool.heat) * units ~/ pool.liquidUnits;
    final open = pool.passable;
    pool.received -= heat;
    pool.missing += units;
    _levelPool(pool);
    if (open != pool.passable && outcome == null) _replan();
    return (units: units, heat: heat);
  }

  // A thawed square joins the same horizontal surface as its neighbours.
  // A burned divider between two pools instead contributes empty space.
  void _fillBed(Body cell, {required bool empty}) {
    final deficit = cell.frozenBed ? Body.waterLatent - 2 * cell._iceHeat : 0;
    cell._iceHeat = 0;
    cell.property = Property.liquid;
    cell.warmup = Body.waterWarmup * quanta;
    cell.heatLimit = Body.waterLimit * quanta;
    cell.received = 0;
    cell._previousReceived = 0;
    cell.missing = empty ? Body.waterLatent : deficit;
    if (deficit > 0) cell._previousMissing = deficit;
    _linkBasins();
    _restoreBedHeat(cell.basin);
  }

  // Level the actual liquid, not just the drawn surface. Steam and
  // returning drops keep their original cell for mass and energy audits.
  void _levelPool(Body cell) {
    final bed = cell._basin;
    // Steam may return after a Transfer has exposed an ice shelf and
    // split the pool. Reopen the neighbouring space before levelling.
    if (!cell._region &&
        bed.fold<int>(0, (n, b) => n + b.missing + b.vaporised - b.returned) <
            0) {
      final shelf = _reachableShelves(bed).firstOrNull;
      if (shelf != null) {
        _unsealBed(shelf);
        _linkBasins();
        return;
      }
    }
    if (cell._region) {
      _fillRegion(bed);
      return;
    }
    if (bed.any((b) => b._iceHeat > 0) && _exposeShelf(bed)) return;
    if (bed.length < 2) return;
    // A quantum must represent the same volume across the bed.
    final unit = (cell.heatLimit - cell.warmup) ~/ cell.width;
    if (bed.any((b) => b.heatLimit - b.warmup != unit * b.width)) return;
    final before = {for (final b in bed) b: b.latentCapacity - b.missing};
    var liquid = before.values.fold(0, (n, units) => n + units);
    var width = cell.basinWidth;
    final after = <Body, int>{};
    for (final b in bed) {
      final share = liquid * b.width ~/ width;
      after[b] = share;
      liquid -= share;
      width -= b.width;
    }
    // Heat travels with the water that crosses each seam, as in a region.
    final (:opened, :reroute) = _carryHeat(
      bed,
      before,
      after,
      (b) => b.missing = b.latentCapacity - after[b]!,
    );
    if (opened) _linkBasins();
    if ((opened || reroute) && outcome == null) _replan();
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
    // The sea can fill a breach from above or below the timber.
    if (fuel.detached) return;
    if (fuel.sea || _besidePool(fuel)) _fillBed(fuel, empty: true);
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
      if (other is Body && hasProperty(other, Property.flammable)) {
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

  bool _canAbsorb(Body host, Body pool) =>
      host.absorbent &&
      !host.saturated &&
      hasProperty(pool, Property.liquid) &&
      !pool.boiled;

  // The drawing follows the same live contacts as the water transfer.
  // A wick can leave a neighbour behind or land beside a new one.
  int wickConnections(Body wick) {
    var mask = 0;
    for (final (a, b) in _contacts) {
      final neighbour = a == wick
          ? b
          : b == wick
          ? a
          : null;
      if (neighbour is! Body ||
          (!neighbour.porous &&
              !neighbour.meltsToWater &&
              neighbour.property != Property.liquid)) {
        continue;
      }
      mask |= neighbour.column > wick.column
          ? 1
          : neighbour.row > wick.row
          ? 2
          : neighbour.column < wick.column
          ? 4
          : 8;
    }
    return mask;
  }

  // Check the whole proposed intake, including earlier transfers this beat.
  bool _wouldSwellIntoNib(Body host, double volume) =>
      host.swelling > 0 &&
      _overlapsNib(
        host.left + host.faceWidth,
        host.faceTop,
        host.left + host.widthFor(host.boundWater + volume),
        host.faceBottom,
      );

  // Pool draws and dropped scoops share their warmth with the host.
  // Heat above its dry limit must not bypass drying or overshoot ignition.
  void _soak(Body host, double volume, int heat) {
    host.boundWater += volume;
    final stored = math.min(heat, host.heatLimit - host.received);
    host.received += stored;
    if (heat > stored) _dry(host, heat - stored);
  }

  // Draw along connected wick cells, even uphill. Reserve each donor's
  // starting water so a pulse advances at most one seam per beat. At a
  // dry end the receiving pores keep the water until Nib scoops it out.
  void _feedFibres() {
    if (!_hasFibres) return;
    final available = {
      for (final b in bodies)
        if (b.capillary) b: b.boundWater,
    };
    final pending = <Body, double>{};
    final incomingSalt = <Body, int>{};
    for (final (a, b) in _contacts) {
      if (a is! Body || b is! Body || !a.porous || !b.porous) {
        continue;
      }
      final both = a.capillary && b.capillary;
      final (from, to) = b.capillary && (!both || b.boundWater > a.boundWater)
          ? (b, a)
          : (a, b);
      if (!from.capillary || !to.inPlace) continue;
      final room = to.poreCapacity - to.boundWater - (pending[to] ?? 0);
      final limit = both ? (from.boundWater - to.boundWater) / 2 : room;
      // Quantise at the same resolution as a water bed. Tiny tails
      // otherwise keep a balanced line from ever reaching a fixed state.
      final volume = math.min(
        math.min(available[from]!, from.capillaryRate),
        math.min(room, limit),
      );
      final amount = (volume * Body.waterLatent).floor() / Body.waterLatent;
      if (amount <= 0) continue;
      final intake = (pending[to] ?? 0) + amount;
      if (_wouldSwellIntoNib(to, intake)) continue;
      if (from.soluteUnits > 0) {
        final salt = from._withdraw(
          (amount * Body.waterLatent).round(),
          available: (available[from]! * Body.waterLatent).round(),
        );
        incomingSalt[to] = (incomingSalt[to] ?? 0) + salt;
      }
      available[from] = available[from]! - amount;
      pending[to] = intake;
    }
    var reroute = false;
    for (final b in {...available.keys, ...pending.keys}) {
      final before = b.passable;
      b.soluteUnits += incomingSalt[b] ?? 0;
      b.boundWater = (available[b] ?? b.boundWater) + (pending[b] ?? 0);
      reroute |= before != b.passable;
    }
    if (reroute) _replan();
  }

  void _absorbFromPools() {
    for (final (a, b) in _contacts) {
      if (a is! Body || b is! Body) continue;
      final (host, pool) = _canAbsorb(a, b) ? (a, b) : (b, a);
      if (!_canAbsorb(host, pool)) continue;
      final open = pool.passable, clear = host.passable;
      // Cap the rate in units of water, independent of the bed's width.
      final volume = math.min(
        host.absorptionRate,
        host.poreCapacity - host.boundWater,
      );
      final draw = math.min(pool._unitsWithin(volume), pool.liquidUnits);
      if (draw <= 0) continue;
      final intake = pool.volumeFor(draw);
      if (_wouldSwellIntoNib(host, intake)) continue;
      // Liquid water carries its share of sensible heat into the pores,
      // as a scoop does. Retained water then shares the host's warmth.
      final heat = math.max(0, pool.heat) * draw ~/ pool.liquidUnits;
      pool.received -= heat;
      host.soluteUnits += pool._withdraw((intake * Body.waterLatent).round());
      _soak(host, intake, heat);
      pool.missing += draw;
      _levelPool(pool);
      if (pool.gap == 1) pool.basin.forEach(_storeBedHeat);
      if ((!open && pool.passable) || clear != host.passable) _replan();
    }
  }
}
