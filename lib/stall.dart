part of 'engine.dart';

enum StallReason { empty, noMatch, noSource, noHeat, noProgress }

// Overestimate possible progress. Ignore distances, available quantities
// and slot order, so a delayed or indirect solution is never ruled out.
extension _Stalls on HeatEngine {
  bool get _movingMaterial =>
      particles.isNotEmpty ||
      bodies.any((b) => b.lit && b.solid) ||
      flows.any((f) => !f.settled || f.rivulets.any((d) => d.vy != 0));

  bool _canMatch(ThermalCell cell, Property property, Set<ThermalCell> warm) =>
      property == Property.hot
      ? warm.contains(cell)
      : cell is Body && cell.property == property;

  // A glyph cannot create a new donor on the far side of the very
  // barrier that donor must open. Flood all possible approaches, allowing
  // any barrier that could be heated to disappear. A Transfer donor that
  // already holds heat still works from anywhere.
  Set<ThermalCell> _approachable(Set<ThermalCell> canReceive) {
    final closed = <_Cell>{
      for (final b in bodies)
        if (!b.passable && !b.basin.any(canReceive.contains))
          for (int i = 0; i < b.width; i++) (b.column + i, b.row),
    };
    final pending = [(x.floor(), y.floor())];
    final visited = <_Cell>{};
    while (pending.isNotEmpty) {
      final cell = pending.removeLast();
      final (col, row) = cell;
      if (row < 0 ||
          row >= walls.length ||
          col < 0 ||
          col >= walls[row].length ||
          walls[row][col] ||
          closed.contains(cell) ||
          !visited.add(cell)) {
        continue;
      }
      pending.addAll([
        (col - 1, row),
        (col + 1, row),
        (col, row - 1),
        (col, row + 1),
      ]);
    }
    // Nearby reaches exactly one square around each possible position.
    // Ahead can fire sooner, but the next route obstruction must still
    // border that reachable region. Include its entire shared surface.
    final options = <ThermalCell>{};
    for (final c in _cells) {
      if (!visited.any(
        (p) =>
            p.$1 >= c.column - 1 &&
            p.$1 <= c.column + c.width &&
            (c.row - p.$2).abs() <= 1,
      )) {
        continue;
      }
      options.add(c);
      if (c is Body) options.addAll(c.basin);
    }
    return options;
  }

  Body? _lockedBarrier() {
    final warm = <ThermalCell>{
      for (final c in _cells)
        if (c.heat > 0 || c is Body && c.bedHeat > 0) c,
    };
    final canReceive = <ThermalCell>{};
    bool changed;
    do {
      changed = false;
      final previousCount = canReceive.length;
      for (final (a, b) in _contacts) {
        if (warm.contains(a)) canReceive.add(b);
        if (warm.contains(b)) canReceive.add(a);
      }
      final options = step == 0 ? _approachable(canReceive) : _cells;
      for (final rule in program) {
        if (rule.reach == Spell.empty || rule.action == HeatAction.take) {
          continue;
        }
        for (final cell in options) {
          if (!_canMatch(cell, rule.target, warm)) continue;
          if (rule.source == null ||
              warm.any(
                (other) =>
                    other != cell && _canMatch(other, rule.source!, warm),
              )) {
            canReceive.add(cell);
          }
        }
      }
      // Reaching an already warm barrier can expand the next frontier.
      if (canReceive.length != previousCount) changed = true;
      for (final cell in canReceive) {
        changed |= warm.add(cell);
      }
    } while (changed);

    final locked = {
      for (final b in bodies)
        if (!b.passable &&
            !canReceive.contains(b) &&
            !b.basin.any(canReceive.contains))
          b,
    };
    // At rest, a closed solid gate cannot open if even pooling every
    // reachable reserve into one square falls short. Include the bed
    // and all conductive neighbours, even if they would give up less.
    final solids = bodies.where((b) => b.solid).toList();
    if (_restSteps > 0 &&
        solids.isNotEmpty &&
        obstacle!.solid &&
        _fixedApproach(solids) &&
        solids.every((b) => _insufficient(b, warm))) {
      locked.addAll(solids);
    }
    if (locked.isEmpty || _plan(this, impassable: locked).isNotEmpty) {
      return null;
    }
    // Prefer the current barrier. Give visible progress time to develop
    // before identifying a later gate that every route must cross.
    if (locked.contains(obstacle)) return obstacle;
    if (_restSteps < 2 * HeatEngine.beat ||
        obstacle!.basin.any((b) => b.evaporating)) {
      return null;
    }
    // A disconnected cell may have the same property as a real gate.
    // Report the first unavoidable obstruction on the intended route.
    return _legs
            .skip(_leg)
            .map((leg) => leg.barrier)
            .whereType<Body>()
            .where(locked.contains)
            .firstOrNull ??
        locked.first;
  }

  // Pricing from Pip's current position is safe at the last gate if
  // every route needs a solid to open. A pool changing level behind Pip
  // cannot create a shorter path than the single step into the exit.
  bool _fixedApproach(List<Body> solids) {
    final atExit =
        y.floor() == 1 &&
        x >= exitLeft &&
        x < exitRight &&
        obstacle!.row == 0 &&
        obstacle!.spans(x);
    return atExit && _plan(this, impassable: solids.toSet()).isEmpty;
  }

  bool _insufficient(Body target, Set<ThermalCell> warm) {
    final suppliers = <ThermalCell>{target};
    int previous;
    do {
      previous = suppliers.length;
      for (final (a, b) in _contacts) {
        if (suppliers.contains(a)) suppliers.add(b);
        if (suppliers.contains(b)) suppliers.add(a);
      }
      for (final rule in program) {
        if (rule.action == HeatAction.take) continue;
        if (!_within(rule.reach).any(
          (cell) =>
              suppliers.contains(cell) && _canMatch(cell, rule.target, warm),
        )) {
          continue;
        }
        if (rule.action == HeatAction.give) return false;
        suppliers.addAll(warm.where((c) => _canMatch(c, rule.source!, warm)));
      }
    } while (previous != suppliers.length);
    final available = suppliers.fold<int>(
      0,
      (sum, c) => sum + c.heat + (c is Body ? c.bedHeat : 0),
    );
    return available < target.heatLimit;
  }

  StallReason _reason(Body? barrier) {
    if (program.isEmpty) return StallReason.empty;
    if (barrier == null) return StallReason.noProgress;
    final matching = program.where(
      (r) => r.action != HeatAction.take && hasProperty(barrier, r.target),
    );
    if (matching.isEmpty) return StallReason.noMatch;
    if (matching.every(
      (r) =>
          r.source != null &&
          !_cells.any(
            (c) =>
                c != barrier &&
                c.inPlace &&
                c.heat > 0 &&
                hasProperty(c, r.source!),
          ),
    )) {
      return StallReason.noSource;
    }
    if (matching.every((r) => r.action == HeatAction.transfer)) {
      return StallReason.noHeat;
    }
    return StallReason.noProgress;
  }
}
