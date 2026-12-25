part of 'engine.dart';

/// Components follow live faces, never diagonals or a shared material name.
Iterable<List<T>> _components<T extends Object>(
  Iterable<T> cells,
  Iterable<(T, T)> edges,
) sync* {
  final links = {for (final c in cells) c: <T>[]};
  for (final (a, b) in edges) {
    if (!links.containsKey(a) || !links.containsKey(b)) continue;
    links[a]!.add(b);
    links[b]!.add(a);
  }
  final seen = <T>{};
  for (final start in links.keys) {
    if (!seen.add(start)) continue;
    final group = [start];
    for (var i = 0; i < group.length; i++) {
      group.addAll(links[group[i]]!.where(seen.add));
    }
    yield group;
  }
}

extension ConnectedMatter on HeatEngine {
  // A seam retains each tile's identity for aiming, cooling and drawing.
  // Flow redistributes heat, never the amount attributed to a cast.
  Iterable<List<HeatSource>> get _lavaPools => _components(
    sources.where((s) => s.molten),
    _contacts.whereType<(HeatSource, HeatSource)>(),
  );

  void _mixLava([List<List<HeatSource>>? before]) {
    if (sources.length < 2 || !sources.any((s) => s.isLava)) return;
    for (final pool in before ?? _lavaPools) {
      if (pool.length < 2) continue;
      var heat = pool.fold(0, (n, c) => n + c.remaining);
      var capacity = pool.fold(0, (n, c) => n + c.supply);
      for (final c in pool) {
        if (capacity == 0) break;
        final amount = heat * c.supply ~/ capacity;
        c.conducted += amount - c.remaining;
        capacity -= c.supply;
        heat -= amount;
      }
    }
  }

  /// Lit timber is still a physical link until its last batch burns.
  /// Each flame heats only its immediate neighbours.
  List<ThermalCell> connectedTo(ThermalCell cell) {
    if (cell is HeatSource && cell.molten) {
      return _lavaPools.firstWhere((g) => g.contains(cell));
    }
    if (cell is Body) {
      if (cell.property == Property.liquid) return cell.basin.toList();
      if (cell.property == Property.flammable && cell.solid) {
        return _components(
          bodies.where((b) => b.solid && b.property == Property.flammable),
          _contacts.whereType<(Body, Body)>(),
        ).firstWhere((g) => g.contains(cell));
      }
    }
    return [cell];
  }

  // The bottom of a partial shelf is closed. The horizontal space over
  // it is still open. Banks are indexed by the seam's right-hand cell.
  Iterable<(Body, Body)> _waterEdges(List<Body> cells) sync* {
    final tiles = {for (final c in cells) (c.column, c.row): c};
    for (final c in cells) {
      final x = c.column, y = c.row;
      final right = tiles[(x + c.width, y)];
      if (right != null &&
          (c.top - right.top).abs() < 1e-8 &&
          !banks.containsKey((right.column, y))) {
        yield (c, right);
      }
      final lower = tiles[(x, y + 1)];
      if (lower != null &&
          c._iceHeat == 0 &&
          (c.bottom - lower.top).abs() < 1e-8 &&
          c.width == 1 &&
          lower.width == 1 &&
          !c.falling &&
          !lower.falling &&
          c.heatLimit - c.warmup == Body.waterLatent &&
          lower.heatLimit - lower.warmup == Body.waterLatent) {
        yield (c, lower);
      }
    }
  }

  void _releaseSeaBlocks() {
    var changed = false;
    for (final b in _loose.whereType<Body>()) {
      if (!b.sea || !b.solid || b.detached) continue;
      final bed = Body(
        b.column,
        b.row,
        sea: true,
        property: Property.liquid,
        heatLimit: Body.waterLimit,
        warmup: Body.waterWarmup,
        missing: Body.waterLatent,
      );
      b._vacated = bed;
      bodies.add(bed);
      _seaCells.add(bed);
      _cells.add(bed);
      changed = true;
    }
    if (changed) {
      _linkBasins();
      _contacts = _thermalContacts(_cells);
    }
  }

  // A drifting block can straddle rows or columns. Return the meltwater
  // where the ice actually was, rounding its total volume only once.
  void _meltLooseIce(Body ice) {
    Body? support;
    var largest = 0.0;
    var volume = 0.0;
    final depth = ice.frozenBed ? ice.iceDepth : 1.0;
    final top = ice.bottom - depth;
    for (final bed in _seaCells) {
      if (bed.property != Property.liquid) continue;
      final w =
          math.min(ice.left + 1, bed.left + 1) - math.max(ice.left, bed.left);
      final h = math.min(ice.bottom, bed.bottom) - math.max(top, bed.top);
      if (w <= 0 || h <= 0) continue;
      if (w * h > largest) {
        largest = w * h;
        support = bed;
      }
      final before = volume.round();
      volume += w * h * Body.waterLatent;
      bed.missing -= volume.round() - before;
    }
    // A floating corner can protrude into a burned-out cell with no
    // water bed. Its melt runs back into the pool supporting the block.
    final runoff = (depth * Body.waterLatent).round() - volume.round();
    assert(runoff >= 0);
    if (runoff > 0) {
      (support ?? ice._vacated!).missing -= runoff;
    }
    ice._iceHeat = 0;
    ice.bulk = 0;
    _linkBasins();
    _contacts = _thermalContacts(_cells);
  }

  /// Reserve only space actually occupied by solids or submerged bubbles.
  /// A moving block leaves its old volume available to the same body of
  /// water. Keep integer rounding at the group level for exact inventories.
  void _occupancy(List<Body> cells, [Set<List<Body>>? changed]) {
    final solids = bodies
        .where((b) => b.solid && (b.free || b.detached))
        .toList();
    double total = 0;
    for (final c in cells) {
      if (!c.sea || c.property != Property.liquid) continue;
      final start = total.round();
      for (final b in solids) {
        final w =
            math.min(b.left + b.faceWidth, c.left + 1) -
            math.max(b.left, c.left);
        final h = math.min(b.faceBottom, c.bottom) - math.max(b.faceTop, c.top);
        if (w > 0 && h > 0) {
          total += w * displacedHeight(c, h) * Body.waterLatent;
        }
      }
      var units = total.round() - start;
      for (final p in mist) {
        if (p.parent.sea &&
            p.phase == Phase.vapour &&
            p.y.floor() == c.row &&
            p.x.floor() == c.column &&
            p.y >= c.faceTop) {
          units += p.latent;
        }
      }
      units = math.min(units, Body.waterLatent - 2 * c._iceHeat);
      if (c._occupied != units) changed?.add(c._basin);
      c._occupied = units;
    }
  }

  void _refreshDisplacement() {
    if (_seaCells.isEmpty) return;
    // Measuring again before the water settles would mistake a departing
    // bubble's old volume for air and remove its neighbours for one frame.
    // Motion changes capacity, not connectivity. A shelf sealing or
    // thawing during refill can replace the remaining groups.
    final changed = <List<Body>>{};
    _occupancy(_seaCells, changed);
    for (final group in changed) {
      if (group.first._basin == group) _fillRegion(group);
    }
  }

  // A rising surface can cover an exposed shelf from the side or above.
  Iterable<Body> _reachableShelves(List<Body> region) sync* {
    for (final shelf in region.first.sea ? _seaCells : bodies) {
      if (shelf.detached || !shelf.frozenBed || shelf.iceDepth >= 1) continue;
      for (final b in region) {
        final beside =
            b.row == shelf.row &&
            (b.column - shelf.column).abs() == 1 &&
            !banks.containsKey((math.max(b.column, shelf.column), b.row));
        final above =
            b.column == shelf.column &&
            b.row == shelf.row - 1 &&
            b.iceDepth == 0;
        if (beside || above) {
          yield shelf;
          break;
        }
      }
    }
  }

  /// Fill low rows first. Within a row a high shelf has less available
  /// space, so remove it from the common surface when it becomes exposed.
  void _fillRegion(List<Body> region) {
    const unit = Body.waterLatent;
    final next = <Body, int>{};
    var water = 0, space = 0;
    for (final b in region) {
      water += b.liquidUnits;
      space += unit - 2 * b._iceHeat - b._occupied;
    }
    // An already full volume cannot be displaced twice. As bubbles move
    // past a free surface or a block meets it, only immerse what fits.
    for (final b in region) {
      if (space >= water) break;
      final excess = math.min(water - space, b._occupied);
      b._occupied -= excess;
      space += excess;
    }
    // Condensation can raise the waterline over a previously exposed
    // shelf. Reopen its empty space before distributing the return.
    if (water > space) {
      final shelf = _reachableShelves(region).firstOrNull;
      if (shelf != null) {
        _unsealBed(shelf);
        _linkBasins();
        return;
      }
    }
    assert(water >= 0 && water <= space, 'step $step: $water vs $space');
    var first = 0;
    while (first < region.length) {
      var end = first;
      var available = 0;
      while (end < region.length && region[end].row == region[first].row) {
        final b = region[end++];
        available += unit - 2 * b._iceHeat - b._occupied;
      }
      final volume = math.min(water, available);
      water -= volume;
      var air = available - volume;
      final row = region.sublist(first, end);
      if (air > 0) {
        row.sort(
          (a, b) => (b._occupied + 2 * b._iceHeat).compareTo(
            a._occupied + 2 * a._iceHeat,
          ),
        );
      }
      for (final (i, b) in row.indexed) {
        final capacity = unit - 2 * b._iceHeat - b._occupied;
        final gap = math.min(capacity, air ~/ (row.length - i));
        next[b] = capacity - gap;
        air -= gap;
      }
      first = end;
    }
    final before = {for (final b in region) b: b.liquidUnits};
    final (:opened, :reroute) = _carryHeat(
      region,
      before,
      next,
      // Commit volume before thawing. Meltwater belongs to this bed.
      (b) => b.missing = b.latentCapacity - 2 * b._iceHeat - next[b]!,
    );
    region.forEach(_storeBedHeat);
    _restoreBedHeat(region);
    if (opened) _linkBasins();
    if ((opened || reroute) && outcome == null) _replan();
    if (opened) return;
    for (final b in region) {
      if (b.liquidUnits == 0 && b._iceHeat > 0 && b._occupied == 0) {
        b._sealBed();
        _linkBasins();
        _loose = _unsupported();
        if (outcome == null) _replan();
        return;
      }
    }
  }

  /// Sensible heat and dissolved material follow the liquid. Ice stays put.
  /// Each cell that loses water gives up the same share of its heat, and
  /// the cells that gain water receive it in proportion to their inflow.
  ({bool opened, bool reroute}) _carryHeat(
    List<Body> bed,
    Map<Body, int> before,
    Map<Body, int> after,
    void Function(Body) commit,
  ) {
    var transported = 0, moved = 0, salt = 0;
    for (final b in bed) {
      final out = before[b]! - after[b]!;
      if (out <= 0) continue;
      final h = b.heat * out ~/ before[b]!;
      b.received -= h;
      b.conducted -= h;
      transported += h;
      if (b.soluteUnits > 0) {
        salt += b._withdraw((b.volumeFor(out) * Body.waterLatent).round());
      }
      moved += out;
    }
    bed.forEach(commit);
    var opened = false, reroute = false;
    int warm(Body b, int share) {
      final h = math.min(share, b._iceHeat + b.warmup - b.heat - b.bedHeat);
      if (h <= 0) return 0;
      final frozen = b._iceHeat > 0;
      final clear = canPass(b);
      b.received += frozen ? _exchangeIce(b, h) : h;
      b.conducted += h;
      opened |= frozen && b._iceHeat == 0;
      reroute |= clear != canPass(b);
      return h;
    }

    for (final b in bed) {
      final incoming = after[b]! - before[b]!;
      if (incoming > 0 && moved > 0) {
        if (salt > 0) {
          final share = salt * incoming ~/ moved;
          b.soluteUnits += share;
          salt -= share;
        }
        transported -= warm(b, transported * incoming ~/ moved);
        moved -= incoming;
      }
    }
    // Keep residual heat in this bed even if the incoming water filled a
    // warm cell. A dry face stores its remainder until refilled.
    for (final b in bed) {
      if (transported == 0) break;
      transported -= warm(b, transported);
    }
    assert(transported == 0 && salt == 0);
    return (opened: opened, reroute: reroute);
  }
}
