part of 'engine.dart';

// Use the same volume quanta as a water bed. One unit of dissolved solid
// saturates one unit of water. Evaporation and freezing remove only water.
// Any excess stays as residue and can dissolve again when water returns.
mixin Solution {
  int soluteUnits = 0;
  int get waterUnits;

  double get saturation =>
      waterUnits == 0 ? 0 : math.min(1.0, soluteUnits / waterUnits);
  bool get solutionSaturated => waterUnits > 0 && soluteUnits >= waterUnits;
  int get solventUnits => math.max(0, waterUnits - soluteUnits);
  double get solute => soluteUnits / Body.waterLatent;

  // Withdraw before changing the volume. Residue stays behind in a dry bed.
  int _withdraw(int units, {int? available}) {
    if (soluteUnits == 0 || units == 0) return 0;
    final total = available ?? waterUnits;
    assert(units > 0 && units <= total);
    final amount = math.min(total, soluteUnits) * units ~/ total;
    soluteUnits -= amount;
    return amount;
  }
}

extension Dissolution on HeatEngine {
  // Only liquid faces in contact mix. A dry intervening square, a bank or
  // the underside of a shelf separates the two solutions.
  void _mixSolutions() {
    // Isolated wells have no neighbours to mix with.
    if (!bodies.any(
      (b) => b.soluteUnits > 0 && b._basin.length > 1 && b.liquidUnits > 0,
    )) {
      return;
    }
    final wet = bodies
        .where((b) => b.property == Property.liquid && b.waterUnits > 0)
        .toList();
    for (final group in _components(
      wet,
      _waterEdges(wet).where((pair) {
        final (a, b) = pair;
        return a.row == b.row
            ? math.min(a.faceBottom - a.iceDepth, b.faceBottom - b.iceDepth) >
                  math.max(a.faceTop, b.faceTop)
            : b.faceTop <= a.bottom + 1e-9;
      }),
    )) {
      if (group.length == 1) continue;
      var water = 0, salt = 0;
      for (final b in group) {
        water += b.waterUnits;
        salt += b.soluteUnits;
      }
      if (salt == 0) continue;
      // Distribute only what can dissolve. Keep excess where it settled.
      var residue = math.max(0, salt - water);
      salt -= residue;
      for (final b in group) {
        final retained = math.min(
          residue,
          math.max(0, b.soluteUnits - b.waterUnits),
        );
        final share = salt * b.waterUnits ~/ water;
        b.soluteUnits = share + retained;
        residue -= retained;
        water -= b.waterUnits;
        salt -= share;
      }
      assert(salt == 0 && residue == 0);
    }
  }

  void _dissolve() {
    if (!_hasSolutions) return;
    _mixSolutions();
    final opened = <Body>[];
    int uptake(Body solid, int water, int capacity) {
      if (!solid.soluble || capacity <= 0) return 0;
      // Scale the fresh-water rate by the unfilled fraction before
      // rounding. The last quantum can still transfer.
      final rate = math.max(
        1,
        (solid.solubility * Body.waterLatent * capacity / water).floor(),
      );
      final amount = math.min(rate, math.min(solid.binderUnits, capacity));
      solid.binderUnits -= amount;
      if (solid.binderUnits == 0) {
        solid.bulk = 0;
        opened.add(solid);
      }
      return amount;
    }

    void react(Body solid, Solution liquid) {
      liquid.soluteUnits += uptake(
        solid,
        liquid.waterUnits,
        liquid.solventUnits,
      );
    }

    for (final b in bodies) {
      if (b.soluble && b.boundWater > 0) react(b, b);
    }
    for (final (a, b) in _contacts) {
      if (a is! Body || b is! Body) continue;
      final (solid, pool) = a.soluble ? (a, b) : (b, a);
      if (!solid.soluble || pool.property != Property.liquid || !pool.inPlace) {
        continue;
      }
      if (solid.row == pool.row) {
        final bank =
            banks[(math.max(solid.column, pool.column), pool.row)] ?? 0;
        if (math.max(pool.faceTop, solid.faceTop) >=
            math.min(
              solid.faceBottom,
              pool.bottom - math.max(bank, pool.iceDepth),
            )) {
          continue;
        }
      } else if (pool.row > solid.row) {
        if (pool.faceTop > solid.faceBottom + 1e-9) continue;
      } else if (pool.iceDepth > 0 || pool.bottom < solid.faceTop - 1e-9) {
        continue;
      }
      react(solid, pool);
    }
    // All drops resting on one top face share its uptake for this beat.
    // Keep each drop recoverable and divide the salt by spare capacity.
    if (released.isNotEmpty) {
      final pours = <Body, List<Load>>{};
      for (final drop in released) {
        if (!drop.settled || drop.property != Property.liquid) continue;
        for (final b in bodies) {
          if (b.soluble &&
              drop.x >= b.left &&
              drop.x < b.left + b.faceWidth &&
              (drop.y + drop.radius - b.faceTop).abs() < 1e-8) {
            (pours[b] ??= []).add(drop);
            break;
          }
        }
      }
      for (final entry in pours.entries) {
        final drops = entry.value;
        var water = 0, capacity = 0;
        for (final drop in drops) {
          water += drop.waterUnits;
          capacity += drop.solventUnits;
        }
        var amount = uptake(entry.key, water, capacity);
        for (final drop in drops) {
          if (amount == 0) break;
          final room = drop.solventUnits;
          final share = amount * room ~/ capacity;
          drop.soluteUnits += share;
          amount -= share;
          capacity -= room;
        }
        assert(amount == 0);
      }
    }
    if (opened.isNotEmpty) {
      for (final b in opened) {
        // The support and its pores disappear together. The solution can
        // fall on another solid or drain back into the pool.
        if (b.boundWater > 0) _drip(b, b.boundWater, b.top + .5);
        _releaseAsh(b);
        final warmth = b.received;
        _openBed(b);
        if (b.property == Property.liquid) {
          b.bulk = 1;
          if (warmth > 0) _applyHeat({b: warmth});
        }
      }
      _contacts = _thermalContacts(_cells);
      _loose = _unsupported();
      if (outcome == null) _replan();
    }
  }
}
