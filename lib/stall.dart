part of 'engine.dart';

enum StallReason {
  depleted,
  overload,
  frozen,
  empty,
  noMatch,
  noSource,
  outOfReach,
  noHeat,
  noProgress,
  timeLimit,
}

// Overestimate possible progress. Ignore available quantities and slot
// order, so a delayed or indirect solution is never ruled out.
extension _Stalls on HeatEngine {
  bool get _movingMaterial =>
      particles.any((p) => !p.buoyant || p.vx != 0 || p.vy != 0) ||
      _loose.any(
        (b) =>
            b.falling ||
            b is Body && b.rising ||
            _clearance(b) > 1e-9 ||
            b is Body && b.drift != 0,
      ) ||
      released.any((l) => !l.settled) ||
      bodies.any((b) => b.lit && b.solid) ||
      flows.any((f) => !f.settled || f.rivulets.any((d) => d.vy != 0)) ||
      flows.isNotEmpty && _slagContacts.any((pair) => pair.$2.solid);

  bool _canMatch(ThermalCell cell, Property property, Set<ThermalCell> warm) {
    if (property == Property.hot) return warm.contains(cell);
    if (hasProperty(cell, property)) return true;
    if (cell is! Body) return false;
    if (cell.property == property) return true;
    // Moisture may arrive before the next cast. This upper bound must
    // include dry fuel, even though the live match always checks Wet.
    if (property == Property.wet) return true;
    if (property == Property.wetFlammable) {
      return cell.property == Property.flammable || cell.combustible;
    }
    // An earlier glyph can thaw ice or burn away a divider. The resulting
    // water is eligible immediately, even as a source for a later slot.
    return property == Property.liquid &&
        warm.contains(cell) &&
        (cell.meltsToWater ||
            cell.property == Property.flammable && _besidePool(cell));
  }

  // A glyph cannot create a new donor on the far side of the very
  // barrier that donor must open. Flood all possible approaches, allowing
  // any barrier that could be heated to disappear.
  Set<ThermalCell> _approachable(Set<ThermalCell> canReceive) {
    final closed = <_Cell>{
      for (final b in bodies)
        if (!canPass(b) && !b.basin.any(canReceive.contains))
          for (int i = 0; i < b.width; i++) (b.column + i, b.row),
    };
    final visited = _reachable(closed);
    // Overestimate which cells could enter range during an approach.
    final range = program.any((r) => r.range == Rule.transferRange)
        ? Rule.transferRange
        : 1;
    final options = <ThermalCell>{};
    for (final c in _cells) {
      if (!visited.any((p) => _inNeighbourhood(c, p.$1, p.$2, range))) {
        continue;
      }
      options.add(c);
      if (c is Body) options.addAll(c.basin);
    }
    return options;
  }

  // A pinned piece may receive velocity on every cast without moving.
  // Track displacement and resources instead. A spent seep can leave
  // droplets circulating, but a live source can still change the room.
  bool _settledPush(List<Object> environment, WobbleWatch watch) {
    if (_bonds.isNotEmpty ||
        casts.isNotEmpty ||
        stores?.transfers.isNotEmpty == true ||
        mist.isNotEmpty ||
        particles.isNotEmpty ||
        bodies.any((b) => b.lit || b.evaporating)) {
      watch.clear();
      return false;
    }
    return watch.observe(
      [
        ...environment,
        for (final b in bodies) (b, b.left, b.top, b.mass, b.bulk),
        for (final l in released) l.state,
        if (cargo case final held?)
          for (final l in held.loads)
            (l.property, l.mass, l.volume, l.heat, l.soluteUnits, l.divisible),
      ],
      _impulses,
      const [],
      const [],
    );
  }

  bool _repeatingImpulses(List<Object> environment) {
    final watch = _wobble;
    if (watch == null) return false;
    if (mist.isNotEmpty ||
        circuit?.pulse.isNotEmpty == true ||
        released.any((l) => l.property != Property.liquid || l.heat != 0) ||
        bodies.any(
          (b) => b.evaporating || b.lit || b.seep > 0 && b.boundWater > 0,
        )) {
      watch.clear();
      return false;
    }
    return watch.observe(
      [
        if (!frost) obstacle!,
        ...environment,
        for (final b in bodies) (b, b.mass, b.bulk),
        for (final l in released) (l, l.mass, l.volume, l.soluteUnits),
      ],
      _impulses,
      released.map((l) => (l, l.x.floor(), l.y.floor())),
      bodies.map((b) => (b.left, b.top)),
      tidal: frost,
    );
  }

  // Every resource, heat store, particle and joint must hold exactly, so a
  // fire, seep or evaporating pool that still makes progress resets this.
  // Only Nib and loose pieces may move, each within the same bounds in three
  // successive windows. A cast or a change in what Nib carries resets it.
  bool _stillRoom(List<Object> environment) {
    final watch = _still;
    if (watch == null) return false;
    if (_bonds.isNotEmpty ||
        casts.isNotEmpty ||
        stores?.transfers.isNotEmpty == true ||
        circuit?.pulse.isNotEmpty == true ||
        released.any((l) => l.property != Property.liquid || l.heat != 0)) {
      watch.clear();
      return false;
    }
    return watch.observe(
      [
        if (frost)
          (_immersedCell, math.min(_immersion, HeatEngine.crossingBeats + 2)),
        // Passive refill alone cannot start a Flame glyph that is not
        // firing. Every heat glyph is a cast, and away from condensate
        // nothing else reads the reserve. Other forms spend it silently.
        if (form == NibForm.flame && mist.isEmpty) ...[
          (remaining - recovered, _leg),
          ...environment.skip(1),
        ] else
          ...environment,
        for (final b in bodies) (b, b.mass, b.bulk),
        // A seep can replace a falling drop with an identical one.
        for (final l in released) (l.property, l.mass, l.volume, l.soluteUnits),
        if (cargo case final held?)
          for (final l in held.loads)
            (l.property, l.mass, l.volume, l.heat, l.soluteUnits, l.divisible),
      ],
      _impulses,
      // A bobbing piece can open and close Nib's route on alternate beats.
      // Every window must meet the same barriers.
      [
        ('route', obstacle),
        for (final l in released) (l.property, l.x.floor(), l.y.floor()),
      ],
      bodies.map((b) => (b.left, b.top)),
      loaded: cargo != null,
      blocked: obstacle != null,
    );
  }

  // A jumper may still move, but cannot bridge a full ring of fixed
  // mica. Without an exchange, every charge stays inside its ring.
  bool _isolatedSupply(Circuit spark) {
    if (spark.pulse.isNotEmpty ||
        spark.charged.isEmpty ||
        program.any((r) => r.action is HeatAction)) {
      return false;
    }
    for (final (x, y) in spark.charged) {
      for (final cell in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]) {
        if (spark.fixed[cell] != SparkMaterial.mica) return false;
      }
    }
    // Ignore all loose objects. An open alternative exit must stay playable.
    final gates = <_Cell>{
      for (final gate in spark.coils.values)
        if (gate.solid && !gate.free) (gate.column, gate.row),
    };
    return gates.isNotEmpty && _cutOff(gates);
  }

  // Never infer a loop from similar positions. Even if steering changes
  // tomorrow, a fixed wall cut must still separate Nib from every exit.
  bool _trappedRecoil() {
    if (_movingMaterial ||
        released.any((l) => !needsHeat || l.heat != 0) ||
        sources.isNotEmpty ||
        particles.isNotEmpty ||
        mist.isNotEmpty ||
        flows.isNotEmpty ||
        deposits.isNotEmpty ||
        banks.isNotEmpty ||
        _hasSolutions ||
        bodies.any(
          (b) => b.evaporating || b.seep > 0 || b.property == Property.liquid,
        )) {
      return false;
    }
    if (needsHeat) {
      // Without a donor or heat glyph, full, wall-mounted dry gates cannot
      // burn, melt, shrink or be carried. Ignore every other obstruction.
      if (program.any((r) => r.action is HeatAction) ||
          bodies.any((b) => b.heat != 0 || b.bedHeat != 0 || b.lit)) {
        return false;
      }
      final gates = <_Cell>{
        for (final b in bodies)
          if (attached(b) &&
              b.faceWidth == 1 &&
              b.faceTop == b.row &&
              b.faceBottom == b.row + 1 &&
              b.left == b.column &&
              !b.porous &&
              !b.divisible &&
              !b.hangs &&
              !b.detached &&
              (b.property == Property.meltable ||
                  b.property == Property.flammable) &&
              _againstWall(b))
            (b.column, b.row),
      };
      return gates.isNotEmpty && _cutOff(gates);
    }
    if (circuit case final spark?) {
      // The entire non-pose state has held through every gust phase.
      // Do not extrapolate a pulse in flight or an untried exchange.
      if (_progress.unchangedBeats < Gust.period ||
          spark.pulse.isNotEmpty ||
          program.any((r) => r.action is HeatAction)) {
        return false;
      }
    } else if (stores case final field?) {
      if (field.tanks.values.any((t) => t.active) ||
          (magnet?.relays.values.any((t) => t.active) ?? false) ||
          _canPowerMotion(field)) {
        return false;
      }
    } else {
      return false;
    }
    if (bodies.any(
          (b) =>
              (!b.free && circuit == null) ||
              !b.solid ||
              b.left != b.column ||
              b.faceTop != b.row ||
              b.faceBottom != b.row + 1 ||
              b.faceWidth != 1 ||
              b._fallSpeed != 0 ||
              b.drift != 0 ||
              b.divisible ||
              b.free && b.row + 1 < walls.length && !walls[b.row + 1][b.column],
        ) ||
        program.any((r) => r.action == PhysicalAction.pickUp)) {
      return false;
    }
    final cells = {for (final b in bodies) (b.column, b.row)};
    final reachable = _reachable(cells);
    if (reachable.isEmpty || _hasExit(reachable)) return false;
    // Overestimate by allowing casts from every reachable square. A wall
    // impulse cannot move a seed. An impulse on a seed usually can.
    for (final r in program) {
      if (r.action != PhysicalAction.push && r.action != PhysicalAction.pull) {
        continue;
      }
      for (final b in bodies) {
        if (attached(b) || !hasProperty(b, r.target!)) continue;
        final d = r.reach.direction;
        for (final (col, row) in reachable) {
          final dx = b.column - col, dy = b.row - row;
          if (dx.abs() > 1 || dy.abs() > 1 || d != null && d != (dx, dy)) {
            continue;
          }
          if (r.reach == Spell.ahead && dx != 0 && dy != 0) continue;
          // A one-cell piece pushed into a blind end has nowhere to go.
          // Off-centre contact can also kick it sideways. Require both
          // sides closed on any axis with no known impulse direction.
          if (circuit == null &&
              r.action == PhysicalAction.push &&
              _braced(b, dx, dy)) {
            continue;
          }
          return circuit == null && _pinnedRow();
        }
      }
    }
    return true;
  }

  bool _braced(Body b, int dx, int dy) {
    bool fixed(int x, int y) =>
        x < 0 ||
        y < 0 ||
        y >= walls.length ||
        x >= walls.first.length ||
        walls[y][x];
    final x = b.column, y = b.row;
    // Pickup contacts see velocity before the next collision response.
    if (magnet?.pickups.containsKey((x, y)) ?? false) return false;
    return (dx > 0 || fixed(x - 1, y)) &&
        (dx < 0 || fixed(x + 1, y)) &&
        (dy > 0 || fixed(x, y - 1)) &&
        (dy < 0 || fixed(x, y + 1));
  }

  // Allow any order and reach. Even a distant switch may drive a relay.
  // A charged bank alone cannot move anything without a way to spend it.
  bool _canPowerMotion(PulseStores<PulseStore> field) {
    if (!program.any((r) => r.action is HeatAction)) return false;
    if (field.tanks.values.any((t) => t.units > 0)) return true;
    if (remaining == 0 || !program.any((r) => r.action == HeatAction.give)) {
      return false;
    }
    final f = magnet;
    if (f == null) return true;
    return f.tanks.values.any(
      (t) =>
          t.enabled &&
          (f.tile(t.cell) == '8' ||
              bodies.any(
                (b) => f.responds(b) && f.inField(t.cell, b.column, b.top + .5),
              )),
    );
  }

  bool _againstWall(Body b) {
    final c = b.column, r = b.row;
    return c == 0 ||
        c == walls.first.length - 1 ||
        r == walls.length - 1 ||
        walls[r][c - 1] ||
        walls[r][c + 1] ||
        walls[r + 1][c] ||
        r > 0 && walls[r - 1][c];
  }

  bool _hasExit(Set<_Cell> cells) => outlets.isEmpty
      ? cells.any((p) => p.$2 == 0 && isOutlet(p.$1))
      : outlets.any((p) => aimsAt(p) && cells.contains((p.x, p.y)));

  bool _cutOff(Set<_Cell> gates) {
    final cells = _reachable(gates);
    return cells.isNotEmpty && !_hasExit(cells);
  }

  // A horizontal push through the centre of a backed piece cannot
  // lift it. The backing wall or second piece absorbs the displacement.
  // Check steering from every possible start
  // on this side, including cells reached only by recoil.
  bool _pinnedRow() {
    final b = obstacle!;
    final row = b.row;
    final dir = (b.column - x.floor()).sign;
    if (dir == 0 ||
        y != row + .5 ||
        velocity != 0 ||
        !kinetic ||
        vx.abs() > 2 ||
        program.where((r) => r.action == PhysicalAction.push).length != 1 ||
        (b.column + dir >= 0 &&
            b.column + dir < walls.first.length &&
            !walls[row][b.column + dir] &&
            !bodies.any(
              (other) => other.row == row && other.column == b.column + dir,
            )) ||
        program.any(
          (r) =>
              r.action == PhysicalAction.pull ||
              r.action == PhysicalAction.push &&
                  r.reach != Spell.ahead &&
                  r.reach.direction != (dir, 0),
        )) {
      return false;
    }
    for (
      var col = b.column - dir;
      col >= 0 && col < walls.first.length;
      col -= dir
    ) {
      if (walls[row][col]) return (col - x.floor()) * dir < 0;
      if (bodies.any((e) => e.row == row && e.column == col)) return false;
      final leg = _plan(this, from: (col, row)).firstOrNull;
      if (leg == null || leg.dx != dir || leg.barrier != b) return false;
    }
    return false;
  }

  Set<_Cell> _reachable(Set<_Cell> closed) {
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
    return visited;
  }

  bool _canShareReach(ThermalCell target, ThermalCell source, Rule rule) {
    if (rule.aimedTransfer) {
      if (rule.reach != Spell.ahead) {
        return _distanceAlong(rule, source, target) != null;
      }
      // A future turn may face a different cardinal direction.
      return const [
        (0, -1),
        (0, 1),
        (-1, 0),
        (1, 0),
      ].any((d) => rule._arrowDistance(source, target, d) != null);
    }
    final span = 2 * rule.range;
    return (target.row - source.row).abs() <= span &&
        target.column <= source.column + source.width - 1 + span &&
        source.column <= target.column + target.width - 1 + span;
  }

  Body? _lockedBarrier({bool repeating = false}) {
    // A liquid donor can power a glyph without being warm enough to
    // conduct. Keep that possibility separate from passive contact.
    final donors = <ThermalCell>{
      if (program.any((r) => r.source == Property.liquid))
        for (final b in bodies)
          if (b.property == Property.liquid && b.freezableUnits >= 2) b,
    };
    final warm = <ThermalCell>{
      for (final c in _cells)
        if (c.heat > 0 || c is Body && c.bedHeat > 0) c,
    };
    // Settled slag can still lower a pool, but must not keep the player
    // waiting at an unrelated locked gate until the entire basin cools.
    final canReceive = <ThermalCell>{
      for (final (_, pool) in _slagContacts) pool,
    };
    warm.addAll(canReceive);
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
          if (!_canMatch(cell, rule.target!, warm)) continue;
          if (rule.source == null ||
              (rule.source == Property.liquid ? warm.followedBy(donors) : warm)
                  .any(
                    (other) =>
                        other != cell &&
                        _canShareReach(cell, other, rule) &&
                        _canMatch(other, rule.source!, warm),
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
        if (!canPass(b) &&
            !canReceive.contains(b) &&
            !b.basin.any(canReceive.contains))
          b,
    };
    // A pool can warm adjacent fuel but cannot raise it to its own
    // boiling temperature by passive exchange. Until the first ignition
    // there is no flame to jump from one fuel to the next.
    // Check again after a thaw when the pool can keep exchanging heat
    // with a stationary Nib even if no glass has melted.
    final restingAfterThaw =
        _restSteps > HeatEngine.beat &&
        bodies.any((b) => b.meltsToWater && b.property == Property.liquid);
    if ((flows.isNotEmpty || restingAfterThaw) &&
        !program.any(
          (r) =>
              r.action != HeatAction.take &&
              (r.target == Property.flammable ||
                  r.target == Property.wetFlammable ||
                  r.target == Property.wet ||
                  r.target == Property.hot),
        )) {
      final fuel = bodies
          .where((b) => b.solid && b.property == Property.flammable)
          .toSet();
      if (fuel.isNotEmpty) {
        final ignition = fuel.map((b) => b.heatLimit).reduce(math.min);
        bool boundedByWater(ThermalCell c) =>
            c is Body &&
            (fuel.contains(c) ||
                c.property == Property.liquid && c.warmup <= ignition);
        if (fuel.every((b) => b.width == 1 && b.heat < ignition) &&
            !_contacts.any((pair) {
              final (a, b) = pair;
              return fuel.contains(a) && !boundedByWater(b) ||
                  fuel.contains(b) && !boundedByWater(a);
            })) {
          locked.addAll(fuel);
        }
      }
    }
    // An untouched pool can open by absorption alone.
    for (final (a, b) in _contacts) {
      if (a is! Body || b is! Body) continue;
      if (_canAbsorb(a, b)) locked.removeAll(b.basin);
      if (_canAbsorb(b, a)) locked.removeAll(a.basin);
    }
    // At rest, a closed solid gate cannot open if even pooling every
    // reachable reserve into one square falls short. Include the bed
    // and all conductive neighbours, even if they would give up less.
    final solids = bodies.where((b) => b.solid).toList();
    if (_restSteps > 0 &&
        solids.isNotEmpty &&
        obstacle!.solid &&
        _fixedApproach(solids) &&
        solids.every((b) => _insufficient(b, warm, donors))) {
      locked.addAll(solids);
    }
    // With only liquid left, a program unable to add heat cannot
    // evaporate more than the entire sensible reserve would buy. Returning
    // drops can only raise the surface. Count every remaining store, even
    // those out of reach, so a viable transfer cannot be ruled out.
    final pool = obstacle!;
    // Ahead cannot reach past a flooded passage. If all remaining
    // shelves would still flood it even after melting, mixing can only
    // keep it closed. Below boiling no passive neighbour can lower it.
    if (_restSteps > HeatEngine.beat &&
        pool.property == Property.liquid &&
        !pool.sea &&
        solids.isNotEmpty &&
        solids.every((b) => b.frozenBed && b.gap < HeatEngine.minimumGap) &&
        program.every(
          (r) => r.reach == Spell.ahead && r.target == Property.meltable,
        ) &&
        bodies
            .where((b) => b.property == Property.liquid)
            .every(
              (b) =>
                  b.width == 1 &&
                  b.gap < HeatEngine.minimumGap &&
                  b.warmup == pool.warmup &&
                  b.heat + b.bedHeat <= pool.warmup,
            ) &&
        sources.every((s) => s.heat <= pool.warmup) &&
        flows.every((f) => f.heat <= pool.warmup)) {
      locked.addAll(pool.basin);
    }
    if (pool.property == Property.liquid &&
        solids.isEmpty &&
        donors.isEmpty &&
        !program.any(
          (r) =>
              r.action == HeatAction.give &&
              (r.target == Property.liquid || r.target == Property.hot),
        )) {
      // With no way to concentrate heat, passive conduction only moves
      // energy down a temperature gradient. Count the excess above
      // boiling, including the part still held by submerged glass.
      // With every solid gone, only Hot and Liquid can still match.
      bool available(Property? p) => p == Property.liquid || p == Property.hot;
      final passive =
          flows.isNotEmpty &&
          !program.any(
            (r) =>
                r.action == HeatAction.transfer &&
                available(r.source) &&
                available(r.target!),
          ) &&
          bodies
              .where((b) => b.property == Property.liquid)
              .every((b) => b.width == 1 && b.warmup == pool.warmup);
      int usable(int heat) => passive ? math.max(0, heat - pool.warmup) : heat;
      final reserve = _cells
          .where(
            (c) =>
                c is HeatSource || c is Body && c.property == Property.liquid,
          )
          .fold<int>(
            0,
            (sum, c) => sum + usable(c.heat + (c is Body ? c.bedHeat : 0)),
          );
      final clearance = HeatEngine.minimumGap - pool.gap;
      final slag = flows.fold<int>(0, (sum, f) => sum + usable(f.heat));
      if (reserve + slag <
          clearance *
              pool.basinWidth *
              (pool.heatLimit - pool.warmup) /
              pool.width) {
        locked.addAll(pool.basin);
      }
    }
    if (locked.isEmpty || _plan(this, impassable: locked).isNotEmpty) {
      return null;
    }
    // Prefer the current barrier. Give visible progress time to develop
    // before identifying a later gate that every route must cross.
    if (locked.contains(obstacle)) return obstacle;
    // A Take can reclaim the heat just given to the pool. Traces of
    // evaporation can continue for a long time without unlocking the gate.
    if (!repeating) {
      if (_restSteps < 2 * HeatEngine.beat) return null;
      final taking = casts.any((c) => c.rule.action == HeatAction.take);
      if (!taking && pool.basin.any((b) => b.evaporating)) return null;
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

  // Pricing from Nib's current position is safe at the last gate if
  // every route needs a solid to open. A pool changing level behind Nib
  // cannot create a shorter path than the single step into the exit.
  bool _fixedApproach(List<Body> solids) {
    final atExit =
        y.floor() == 1 &&
        isOutlet(x.floor()) &&
        obstacle!.row == 0 &&
        obstacle!.spans(x);
    return atExit && _plan(this, impassable: solids.toSet()).isEmpty;
  }

  bool _insufficient(
    Body target,
    Set<ThermalCell> warm,
    Set<ThermalCell> donors,
  ) {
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
        if (!_within(rule).any(
          (cell) =>
              suppliers.contains(cell) && _canMatch(cell, rule.target!, warm),
        )) {
          continue;
        }
        if (rule.action == HeatAction.give) return false;
        for (final cell in _sourcesInReach(rule)) {
          if (rule.source == Property.liquid && donors.contains(cell) ||
              warm.contains(cell) && _canMatch(cell, rule.source!, warm)) {
            suppliers.add(cell);
          }
        }
      }
    } while (previous != suppliers.length);
    final available = suppliers.fold<int>(
      0,
      (sum, c) =>
          sum +
          c.heat +
          (c is Body
              ? c.bedHeat + (donors.contains(c) ? c.freezableUnits ~/ 2 : 0)
              : 0),
    );
    final slag = flows
        .where((f) => suppliers.whereType<Body>().any(f.touchesWater))
        .fold<int>(0, (sum, f) => sum + f.heat);
    return available + slag < target.heatLimit;
  }

  StallReason _reason(Body? barrier) {
    if (program.isEmpty) return StallReason.empty;
    if (_dynamic) return StallReason.noProgress;
    if (barrier == null) return StallReason.noProgress;
    final matching = program.where(
      (r) => r.action != HeatAction.take && hasProperty(barrier, r.target!),
    );
    if (matching.isEmpty) return StallReason.noMatch;
    if (matching.any((r) => r.action == HeatAction.give)) {
      return StallReason.noProgress;
    }
    var hasSource = false;
    for (final rule in matching) {
      for (final cell in _cells) {
        if (cell == barrier ||
            !cell.inPlace ||
            transferableHeat(cell) <= 0 ||
            !hasProperty(cell, rule.source!)) {
          continue;
        }
        hasSource = true;
        if (_canShareReach(barrier, cell, rule) &&
            (rule.aimedTransfer
                ? _sourceInReach(rule, cell) &&
                      _inReach(rule, barrier) &&
                      _distanceAlong(rule, cell, barrier) != null
                : step == 0 || _inReach(rule, cell))) {
          return StallReason.noHeat;
        }
      }
    }
    return hasSource ? StallReason.outOfReach : StallReason.noSource;
  }
}
