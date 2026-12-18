part of 'engine.dart';

extension ThermalExchange on HeatEngine {
  // Contact is local to the submerged square. One crossing is safe.
  // A longer stay removes a quarter heat per beat. An active cast can
  // open a way out or melt the shelf before this contact resolves.
  void _chillWater() {
    final cell = bodies
        .where(
          (b) =>
              b.property == Property.liquid &&
              b.column == x.floor() &&
              b.row == y.floor() &&
              y >= b.faceTop &&
              y < b.bottom - b.iceDepth,
        )
        .firstOrNull;
    if (_immersedCell != cell || cell == null) _immersion = 0;
    _immersedCell = cell;
    if (cell == null || ++_immersion <= HeatEngine.crossingBeats) return;
    final amount = math.min(HeatEngine.contactPulse, _freezable(cell));
    if (amount > 0) {
      final stored = math.min(amount, capacity * quanta - remaining);
      remaining += stored;
      waterContactHeat += stored;
      exportedEnergy += (amount - stored) / quanta;
      _applyHeat({cell: -amount});
    }
    if (_immersion > HeatEngine.crossingBeats + 1 &&
        cell.iceDepth > 0 &&
        cell.bottom - cell.iceDepth <=
            y + HeatEngine.radius + 1 / Body.fusion) {
      blockedBy = cell;
      stallReason = StallReason.frozen;
      outcome = Outcome.stalled;
    }
  }

  // A directed Liquid transfer can release the energy of freezing in
  // either thermal form. Hot still requires a positive signed reading.
  int transferableHeat(ThermalCell cell, {Property? source}) {
    if (!cell.inPlace) return 0;
    if (source == Property.hot) return math.max(0, cell.thermalEnergy);
    if (cell is Body && cell.property == Property.liquid) {
      return _freezable(cell);
    }
    return cell.heat;
  }

  int _availableHeat(Rule rule, ThermalCell cell) {
    if (!frost || rule.target != Property.liquid || cell is! Body) {
      return cell.heat;
    }
    return _freezable(cell);
  }

  int _freezable(Body cell) {
    if (cell.property != Property.liquid ||
        cell.width != 1 ||
        cell.heatLimit - cell.warmup != Body.waterLatent ||
        cell.falling ||
        cell.bedHeat != 0) {
      return cell.heat;
    }
    var roof = cell.top;
    void stopAt(double left, double right, double bottom) {
      if (left < cell.left + 1 && right > cell.left) {
        roof = math.max(roof, bottom);
      }
    }

    const r = HeatEngine.radius;
    if (y - r < cell.bottom) stopAt(x - r, x + r, y + r);
    for (final b in bodies) {
      if (b.solid && b.faceTop < cell.bottom) {
        stopAt(b.left, b.left + b.faceWidth, b.faceBottom);
      }
    }
    for (final load in released) {
      if (load.y - load.radius < cell.bottom) {
        stopAt(
          load.x - load.radius,
          load.x + load.radius,
          load.y + load.radius,
        );
      }
    }
    final clear = ((cell.bottom - roof) * Body.fusion).floor() - cell._iceHeat;
    return cell.heat + math.max(0, math.min(cell.freezableUnits ~/ 2, clear));
  }

  // Ice occupies part of the same bed. Freezing changes neither total
  // fill nor surface height. Return only the sensible part of the pulse.
  int _exchangeIce(Body bed, int change) {
    final delta = change < 0
        ? math.max(0, -change - bed.heat)
        : -math.min(bed._iceHeat, change);
    if (delta == 0) return change;
    bed._iceHeat += delta;
    bed.fusionHeat -= delta;
    if (delta > 0) bed.thaw = null;
    assert(bed.liquidUnits >= 0);
    return change + delta;
  }

  // Water returning to an exposed shelf restores a liquid surface.
  void _unsealBed(Body bed) {
    final volume = bed._iceHeat * 2;
    bed._iceHeat -= bed.received;
    bed.fusionHeat += bed.received;
    bed.property = Property.liquid;
    bed.received = 0;
    bed.warmup = Body.waterWarmup * quanta;
    bed.heatLimit = Body.waterLimit * quanta;
    bed.missing = Body.waterLatent - volume;
    _loose = _unsupported();
  }

  // Work out the same rounded shares as _levelPool. An ice shelf that
  // reaches the common waterline splits the bed. Return any excess water
  // to its neighbours before recomputing the two independent surfaces.
  bool _exposeShelf(List<Body> bed) {
    var volume = bed.fold<int>(0, (n, b) => n + b.latentCapacity - b.missing);
    var width = bed.first.basinWidth;
    for (final cell in bed) {
      final share = volume * cell.width ~/ width;
      volume -= share;
      width -= cell.width;
      if (cell._iceHeat == 0 || 2 * cell._iceHeat < share) continue;
      var excess = cell.liquidUnits;
      for (final other in bed) {
        if (excess == 0) break;
        if (cell == other) continue;
        final space = other.missing + other.vaporised - other.returned;
        final moved = math.min(excess, math.max(0, space));
        other.soluteUnits += cell._withdraw(moved, available: excess);
        other.missing -= moved;
        excess -= moved;
      }
      assert(excess == 0);
      cell._sealBed();
      _linkBasins();
      _loose = _unsupported();
      if (outcome == null) _replan();
      return true;
    }
    return false;
  }
}
