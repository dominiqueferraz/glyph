import 'dart:math' as math;

import 'progress.dart';

part 'conduction.dart';
part 'connected.dart';
part 'gravity.dart';
part 'gale.dart';
part 'lodestone.dart';
part 'frost.dart';
part 'mechanics.dart';
part 'binding.dart';
part 'navigation.dart';
part 'materials.dart';
part 'phases.dart';
part 'properties.dart';
part 'smoke.dart';
part 'spreading.dart';
part 'suspension.dart';
part 'stall.dart';
part 'spark.dart';
part 'reef.dart';
part 'desert.dart';
part 'solution.dart';

enum Property {
  flammable,
  liquid,
  meltable,
  hot,
  heavy,
  loose,
  porous,
  wet,
  saturated,
  soluble,
  solutionSaturated,
  absorbent,
  capillary,
  conductive,
  spillable,
  needsAttachment,
  needsCeiling,
  retainsLiquid,
  supportsDeposits,
  pressurized,
  refillable,
  chargeable,
  charged,
  electrical,
  wetFlammable,
  looseWet,
  looseElectrical,
  looseOrHeavy;

  static const impulses = [
    loose,
    heavy,
    looseOrHeavy,
    wet,
    looseWet,
    electrical,
    looseElectrical,
  ];
  static const bindable = [loose, heavy, looseOrHeavy];
  static const scoops = [loose];
  static const stores = [refillable, pressurized];
  static const capacitors = [chargeable, charged];

  static const heatTargets = [flammable, liquid, meltable, hot, wet];
  static final glyphTargets = Set<Property>.unmodifiable({
    ...impulses,
    ...heatTargets,
    ...stores,
    ...capacitors,
    wetFlammable,
  });
}

enum Spell {
  ahead,
  nearby,
  up,
  upRight,
  right,
  downRight,
  down,
  downLeft,
  left,
  upLeft,
  empty;

  static const directions = [
    up,
    upRight,
    right,
    downRight,
    down,
    downLeft,
    left,
    upLeft,
  ];
  static const reaches = [ahead, nearby, ...directions];

  (int, int)? get direction => switch (this) {
    up => (0, -1),
    upLeft => (-1, -1),
    upRight => (1, -1),
    downLeft => (-1, 1),
    downRight => (1, 1),
    down => (0, 1),
    left => (-1, 0),
    right => (1, 0),
    _ => null,
  };
}

enum Outcome { escaped, extinguished, stalled, loop }

/// Exact heat accounting across recovery steps and split transfers.
const quanta = 1800;

/// Physical state only. The same coefficients have the same effects for
/// every placement, regardless of the catalogue entry used to draw it.
class Body extends ThermalCell with Solution {
  Body(
    this.initialColumn,
    this.initialRow, {
    required this.property,
    required int heatLimit,
    int warmup = 0,
    this.width = 1,
    this.mass = 0,
    this.boundWater = 0,
    double solute = 0,
    this.solubility = 0,
    double binder = 1,
    this.chemicalHeat = 0,
    this.combustible = false,
    this.conductingCarbon = false,
    this.batches = 0,
    this.residue = 0,
    this.flameShare = 0,
    this.hangs = false,
    this.poreCapacity = 0,
    double? absorptionRate,
    super.conductivity,
    bool meltsToWater = false,
    this.supportsDeposits = false,
    this.sea = false,
    this.missing = 0,
    this.free = false,
    this.bulk = 1,
    this.divisible = false,
    this.contraction = 0,
    this.swelling = 0,
    this.capillaryRate = 0,
    this.seep = 0,
  }) : assert(solute.isFinite && solute >= 0),
       assert(solubility.isFinite && solubility >= 0),
       assert(
         solubility == 0 ||
             binder.isFinite && (binder * waterLatent).round() > 0,
       ),
       initialBinderUnits = solubility > 0 ? (binder * waterLatent).round() : 0,
       assert(!free || mass > 0),
       assert(poreCapacity >= 0 && poreCapacity.isFinite),
       assert(
         absorptionRate == null ||
             absorptionRate >= 0 && absorptionRate.isFinite,
       ),
       assert(capillaryRate >= 0 && capillaryRate.isFinite),
       absorptionRate = absorptionRate ?? (poreCapacity > 0 ? 1 / 16 : 0),
       assert(!divisible || bulk > 0 && bulk <= 1),
       assert(heatLimit > warmup && warmup >= 0),
       assert(
         boundWater >= 0 &&
             const [
               Property.flammable,
               Property.liquid,
               Property.meltable,
               Property.loose,
               Property.porous,
             ].contains(property),
       ),
       assert(property != Property.flammable || batches > 0 && mass > 0),
       _ice = meltsToWater,
       heatLimit = heatLimit * quanta,
       warmup = warmup * quanta {
    soluteUnits = (solute * waterLatent).round();
  }

  final double solubility;
  final int initialBinderUnits;
  late int binderUnits = initialBinderUnits;
  bool get soluble => solid && binderUnits > 0;
  @override
  int get waterUnits => property == Property.liquid
      ? (volumeFor(liquidUnits) * waterLatent).round()
      : (boundWater * waterLatent).round();

  static const waterWarmup = 4, waterLimit = 20;
  static const waterLatent = (waterLimit - waterWarmup) * quanta;
  Property property;
  final double flameShare, poreCapacity;
  // Per shared edge per beat. Drawing from a pool and passing retained
  // water to a neighbouring solid are independent processes.
  final double absorptionRate;
  bool get porous => solid && poreCapacity > 0;
  bool get saturated => porous && boundWater >= poreCapacity;
  bool get absorbent => porous && inPlace && absorptionRate > 0;
  bool get capillary => porous && capillaryRate > 0;
  // A submerged square stays at its depth as it freezes and thaws.
  // Its liquid is still finite and can be scooped like any other water.
  final bool sea;
  // Once a solid breaks free its original site becomes a separate bed.
  // Its mass, heat and identity follow the moving piece.
  Body? _vacated;
  bool get detached => _vacated != null;
  bool get rising => _fallSpeed < 0;
  final bool _ice, supportsDeposits;
  bool get meltsToWater => _ice || frozenBed;
  // Ice conducts at the melting point. Heat already absorbed is
  // latent, so it can never warm a neighbour or a surface film.
  bool get atMeltingPoint => meltsToWater && solid;
  // Net volume deficit apart from steam, in latent-heat units. Inflow
  // can make this negative when a square boils more than its initial fill.
  int missing;
  // Net energy of phase changes relative to the authored state. Ice formed
  // from starting water releases energy, even if that water was never Hot.
  int fusionHeat = 0;
  int _iceHeat = 0;
  int _occupied = 0;
  bool _region = false;
  double get displaced => _occupied / waterLatent;
  int _previousIce = 0;
  static const fusion = 8 * quanta;
  double get iceDepth => _iceHeat / fusion;
  double iceAt(double phase) =>
      (_previousIce + (_iceHeat - _previousIce) * phase) / fusion;
  bool get frozenBed => property == Property.meltable && _iceHeat > 0;
  // Two units of the water volume ledger correspond to one unit of fusion.
  int get liquidUnits =>
      property == Property.liquid ? latentCapacity - missing - 2 * _iceHeat : 0;
  // A dissolved load can keep part of a liquid bed from forming ice.
  int get freezableUnits => math.max(0, liquidUnits - soluteUnits);
  double get liquidDepth => property == Property.liquid
      ? _region
            ? volumeFor(liquidUnits)
            : math.max(0, width * (1 - gap) - iceDepth)
      : 0;
  void _sealBed() {
    assert(_iceHeat > 0 && heat == 0);
    _basin = [this];
    property = Property.meltable;
    heatLimit = _iceHeat;
    warmup = 0;
    missing = 0;
    _vaporised = returned = _received = 0;
    _previousReceived = _previousVaporised = _previousMissing = 0;
    thaw = null;
  }

  // The pool takes over the heat counters immediately. Keep the last
  // visible ice pose for the thaw animation, including during exit flight.
  ({int step, double warmth, Map<Body, double> depths})? thaw;
  int get dryingCost =>
      poreCapacity == 0 ? 0 : (boundWater * 20 * quanta).round();
  @override
  int get column => initialColumn + offset.round();
  final int initialColumn;
  @override
  final int width;
  @override
  final int initialRow;
  final bool hangs, free, divisible;
  final double contraction, seep, swelling, capillaryRate;
  // A braid is fastened to the left bank. The free strip on the right
  // narrows as it takes up water. Keep its grid address fixed.
  double get faceWidth => widthFor(boundWater);
  double widthFor(double water) =>
      swelling == 0 ? width.toDouble() : math.min(1.0, .14 + swelling * water);
  double bulk;
  double offset = 0, drift = 0;
  double get left => initialColumn + offset;
  double? _previousLeft;
  @override
  double leftAt(double blend) =>
      left + ((_previousLeft ?? left) - left) * (1 - blend);
  double get faceTop => top + gap;
  double get faceBottom => top + heightFor(boundWater);
  double heightFor(double water) {
    // Drying can leave space for less than one water quantum. Once the
    // last fold cannot draw any more, it has no residual collision face.
    final height = 1 - contraction * water;
    return height < contraction / waterLatent ? 0 : height;
  }

  double get density => bulk > 0 ? mass / bulk : 0;
  bool get floorFill => divisible || property == Property.liquid || frozenBed;
  @override
  bool get falling =>
      super.falling && (solid || property == Property.liquid && inPlace);
  // A standard cell has unit mass unless its material supplies a
  // different dry weight. Absorbed water moves with the host.
  double get movingMass => sea && meltsToWater
      ? .92 * (frozenBed ? iceDepth : 1)
      : (mass > 0 ? mass : width.toDouble()) * fraction + boundWater;
  int heatLimit, warmup;
  final int batches;
  double mass;
  // Pitch can accept heat as fuel but liquefies before it can ignite.
  final bool combustible, conductingCarbon;
  final double chemicalHeat, residue;
  // Water retained in the material itself, separate from a surface film.
  double boundWater;
  // A scoop, a drop landing and a wick transfer can occur at different
  // points in a beat. Retarget from the visible amount on that exact step.
  // Physics, routing and inspection continue to read the committed amount.
  double get _quantity => divisible ? bulk : boundWater;
  double? _shownFrom, _shownTo;
  int _changedAt = 0;
  double quantityAt(double sample) {
    final from = _shownFrom;
    if (from == null) return _quantity;
    final t = ((sample - _changedAt) / HeatEngine.beat).clamp(0.0, 1.0);
    return from + (_shownTo! - from) * t;
  }

  void _recordQuantity(int step) {
    final next = _quantity;
    if (_shownTo == next) return;
    _shownFrom = quantityAt(step.toDouble());
    _shownTo = next;
    _changedAt = step;
  }

  int _received = 0, reacted = 0, returned = 0;
  int _vaporised = 0;
  // The dry bed owns the warmth left behind when the last water leaves.
  int bedHeat = 0;
  int get evaporatedThisBeat => vaporised - (_previousVaporised ?? vaporised);
  int get vaporised => _vaporised;
  int get received => _received;
  int? _previousReceived, _previousVaporised, _previousMissing;
  double receivedAt(double phase) =>
      received - (received - (_previousReceived ?? received)) * (1 - phase);

  double softnessAt(double phase) =>
      ((receivedAt(phase) - warmup) / (heatLimit - warmup)).clamp(0.0, 1.0);

  set received(int value) {
    _received = value;
    // A cold neighbour can draw sensible heat, never the latent heat
    // already carried away by steam.
    if (property == Property.liquid) {
      _vaporised = math.max(_vaporised, value - warmup);
    }
  }

  @override
  int get heat => received - vaporised - bedHeat;
  // Count the ice still present, independent of previous freeze/thaw cycles.
  @override
  int get thermalEnergy => switch (property) {
    Property.liquid => heat - _iceHeat,
    Property.meltable when meltsToWater => heat - heatLimit,
    _ => heat,
  };

  @override
  int get headroom =>
      heatLimit +
      returned -
      received -
      missing +
      dryingCost +
      (property == Property.liquid ? _iceHeat : 0);
  @override
  bool get inPlace =>
      property == Property.liquid ? liquidUnits > 0 : solid && !lit;
  int get latentCapacity => heatLimit - warmup - vaporised + returned;
  bool get boiled => property == Property.liquid && liquidUnits <= 0;

  bool get full => headroom == 0;
  bool get lit => property == Property.flammable && full;
  bool get solid =>
      bulk > 0 &&
      switch (property) {
        Property.flammable => reacted < batches,
        Property.loose || Property.porous => true,
        Property.meltable => !full,
        _ => false,
      };
  double get fraction => batches == 0 ? 1 : 1 - reacted / batches;
  double get energy => fraction * (chemicalHeat + received / quanta);

  // Adjacent cells exchange water across their open sides. Keep the heat
  // ledger local, but spread the missing volume over the entire flat bed.
  late List<Body> _basin = [this];
  Iterable<Body> get basin => _basin;
  int get basinWidth => _basin.fold(0, (n, cell) => n + cell.width);
  // Steam and returning droplets keep the water conversion even if
  // their parent bed becomes an ice sheet while they are airborne.
  double volumeFor(num latent) =>
      frozenBed ? latent / waterLatent : width * latent / (heatLimit - warmup);
  // Pools hold whole quanta. Rounding a partial quantum up can overflow
  // the receiving pores or deposit more water than a bead contains.
  int _unitsWithin(double volume) =>
      (volume * (heatLimit - warmup) / width).floor();

  // Use the change of phase itself for animation. Conducted heat can
  // evaporate water without a glyph, or warm it without changing depth.
  double surfaceGap({double phase = 1}) {
    if (_region) {
      final units = missing + vaporised - returned - _occupied;
      return (units / waterLatent).clamp(0.0, 1.0);
    }
    var volume = 0.0;
    for (final cell in _basin) {
      final before = cell._previousVaporised ?? cell.vaporised;
      final latent = before + (cell.vaporised - before) * phase;
      final start = cell._previousMissing ?? cell.missing;
      final missing = phase == 1
          ? cell.missing
          : start + (cell.missing - start) * phase;
      volume += cell.volumeFor(latent - cell.returned + missing);
    }
    return (volume / basinWidth).clamp(0.0, 1.0);
  }

  bool get evaporating => evaporatedThisBeat > 0;
  double get gap => property == Property.liquid
      ? surfaceGap()
      : frozenBed
      ? 1 - iceDepth
      : divisible
      ? 1 - bulk
      : 0;
  bool get passable => floorFill
      ? gap >= HeatEngine.minimumGap
      : !solid ||
            1 - faceWidth >= HeatEngine.minimumGap ||
            1 - heightFor(boundWater) >= HeatEngine.minimumGap;
}

/// A fixed heat store or a mobile cell of lava with its own reserve.
class HeatSource extends ThermalCell {
  HeatSource(
    this.column,
    this.initialRow, {
    required int supply,
    int? initial,
    super.conductivity,
  }) : isLava = false,
       _capacity = supply * quanta,
       fullCapacity = supply * quanta,
       initialHeat = (initial ?? supply) * quanta;
  HeatSource.lava(this.column, this.initialRow, {required int supply})
    : isLava = true,
      _capacity = supply * quanta,
      fullCapacity = supply * quanta,
      initialHeat = supply * quanta;

  final bool isLava;
  final int initialHeat;
  @override
  final int column, initialRow;
  int _capacity;
  int get supply => _capacity;
  final int fullCapacity;
  double get depth => isLava && fullCapacity > 0 ? supply / fullCapacity : 1;
  // Stored heat is relative to this parcel's size. A cool crust can
  // still conduct heat and fall as a solid after losing its support.
  static const cutoff = .15;
  bool get molten => isLava && remaining > supply * cutoff;
  double get mobility =>
      molten ? (remaining / supply - cutoff) / (1 - cutoff) : 0;

  HeatSource._spill(HeatSource parent, this.column, this.initialRow, int amount)
    : isLava = true,
      initialHeat = 0,
      _capacity = amount,
      fullCapacity = parent.fullCapacity {
    conducted = parent.remaining * amount ~/ parent.supply;
    parent.conducted -= conducted;
    parent._capacity -= amount;
    parent._previousRemaining = parent.remaining;
  }
  int supplied = 0;
  int get remaining => initialHeat - supplied + conducted;
  int? _previousRemaining;
  double remainingAt(double phase) =>
      remaining - (remaining - (_previousRemaining ?? remaining)) * (1 - phase);
  @override
  int get heat => remaining;
  @override
  int get headroom => supply - remaining;
  @override
  bool get inPlace => true;
  @override
  int get width => 1;
}

sealed class GlyphAction {}

enum HeatAction implements GlyphAction { give, take, transfer }

/// Give is a single verb. The form supplies the resource, the property
/// selects a recipient and the reach limits where Nib can send it.
/// Only Give and Take involve Nib. Transfer bypasses Nib.
enum NibForm {
  flame('Flame'),
  frost('Frost'),
  spark('Spark'),
  gale('Gale'),
  lodestone('Lodestone');

  bool get usesStores => this == gale || this == lodestone;

  const NibForm(this.title);
  final String title;

  String get resource => switch (this) {
    flame => 'Heat',
    frost => 'Cold',
    spark => 'Charge',
    gale => 'Air',
    lodestone => 'Pulse',
  };

  List<HeatAction> get actions => switch (this) {
    flame || frost || gale || lodestone => HeatAction.values,
    spark => const [HeatAction.give, HeatAction.take],
  };

  // Choices are offered explicitly. A single legal choice still needs a sign.
  List<Property> targets(GlyphAction? action, {bool source = false}) {
    if (action is PhysicalAction) {
      if (!action.needsReach) return const [];
      if (action == PhysicalAction.pickUp) return Property.scoops;
      if (action == PhysicalAction.bind) return Property.bindable;
      return [
        Property.loose,
        Property.heavy,
        Property.looseOrHeavy,
        if (this == spark) ...[
          Property.electrical,
          Property.looseElectrical,
        ] else ...[
          Property.wet,
          Property.looseWet,
        ],
      ];
    }
    if (usesStores) {
      return source || action == HeatAction.take
          ? const [Property.pressurized]
          : const [Property.refillable];
    }
    if (this == spark) {
      return action == HeatAction.take
          ? const [Property.charged]
          : const [Property.chargeable];
    }
    return action == HeatAction.transfer
        ? Property.heatTargets
        : const [...Property.heatTargets, Property.wetFlammable];
  }
}

enum PhysicalAction implements GlyphAction {
  push,
  pull,
  pickUp,
  drop,
  wait1,
  wait2,
  wait3,
  bind;

  int get beats => switch (this) {
    wait1 => 1,
    wait2 => 2,
    wait3 => 3,
    _ => 0,
  };
  bool get needsReach =>
      this == push || this == pull || this == pickUp || this == bind;
}

typedef Outlet = ({int x, int y, int dx, int dy});

class Rule {
  const Rule(
    Property target,
    this.reach, {
    this.action = HeatAction.give,
    this.source,
  }) : target = target,
       assert((action == HeatAction.transfer) == (source != null)),
       assert(
         source == null ||
             source == Property.pressurized && target == Property.refillable ||
             source == Property.flammable ||
             source == Property.liquid ||
             source == Property.meltable ||
             source == Property.hot ||
             source == Property.wet,
       ),
       assert(
         target == Property.flammable ||
             target == Property.wetFlammable &&
                 (action == HeatAction.give || action == HeatAction.take) ||
             target == Property.refillable &&
                 (action == HeatAction.give ||
                     action == HeatAction.transfer &&
                         source == Property.pressurized) ||
             target == Property.pressurized && action == HeatAction.take ||
             target == Property.chargeable && action == HeatAction.give ||
             target == Property.charged && action == HeatAction.take ||
             target == Property.liquid ||
             target == Property.meltable ||
             target == Property.hot ||
             target == Property.wet ||
             action is PhysicalAction,
       );
  final Property? source;
  const Rule.standalone(PhysicalAction op)
    : assert(
        op != PhysicalAction.push &&
            op != PhysicalAction.pull &&
            op != PhysicalAction.pickUp &&
            op != PhysicalAction.bind,
      ),
      target = null,
      source = null,
      reach = Spell.empty,
      action = op;
  final Property? target;
  final Spell reach;
  final GlyphAction action;

  bool get aimedTransfer =>
      action == HeatAction.transfer && reach != Spell.nearby;

  // A three-cell line spans at most two steps, including across Nib.
  int? _arrowDistance(ThermalCell from, ThermalCell to, (int, int) direction) {
    final (dx, dy) = direction;
    for (var n = 1; n < range; n++) {
      final col = from.column + n * dx;
      if (from.row + n * dy == to.row &&
          col < to.column + to.width &&
          col + from.width > to.column) {
        return n;
      }
    }
    return null;
  }

  static const transferRange = 3;
  int get range => action == HeatAction.transfer && reach != Spell.nearby
      ? transferRange
      : 1;
}

/// One successful slot, recorded before later slots change the same cells.
class GlyphCast {
  GlyphCast(this.rule, this.donor, this.transfers);
  final Rule rule;
  final ThermalCell? donor;
  // Signed from the selected cell's perspective. The donor is separate.
  final Map<ThermalCell, int> transfers;
  late final int amount = transfers.values.fold<int>(
    0,
    (sum, n) => sum + n.abs(),
  );
  int delta(ThermalCell cell) => cell == donor ? -amount : transfers[cell] ?? 0;
  int get coreCost => switch (rule.action) {
    HeatAction.give => amount,
    HeatAction.take => -amount,
    HeatAction.transfer || PhysicalAction() => 0,
  };
}

class Parcel {
  Parcel(
    this.id,
    this.x,
    this.y,
    this.vx,
    this.vy, {
    required this.buoyant,
    required this.mass,
    this.energy = 0,
  }) : drift = vx,
       rise = vy;

  static const smokeRadius = .06;
  final double drift, rise;
  Body? _emitter;
  bool get confined => _emitter != null;
  double x, y, vx, vy;
  late double previousX = x, previousY = y;
  final int id;
  final bool buoyant;
  bool touched = false;
  Deposit? deposit;
  final double mass;
  final double energy;
}

/// All grains landing on the same supporting face become a single element.
class Deposit {
  Deposit(this.column, this.row);
  final int column, row;
  final _grains = <Parcel>[];
  int get grains => _grains.length;
  Parcel get firstGrain => _grains.first;
  double mass = 0, energy = 0;

  void absorb(Parcel grain) {
    _grains.add(grain);
    mass += grain.mass;
    energy += grain.energy;
    grain.deposit = this;
  }
}

class HeatEngine {
  HeatEngine({
    required this.x,
    required this.y,
    required this.startingHeat,
    this.frost = false,

    required this.capacity,
    required List<List<bool>> walls,
    required this.exitLeft,
    required this.exitRight,
    required List<Body> bodies,
    required this.program,
    List<HeatSource> sources = const [],
    this.sockets = const {},
    this.banks = const {},
    this.outlets = const [],
    Outlet? destination,
    this.slip = const {},
  }) : _destination = destination,
       bodies = [...bodies],
       sources = [...sources],
       walls = sources.isNotEmpty
           ? [
               for (final row in walls) [...row],
             ]
           : walls {
    if (destination != null && !outlets.contains(destination)) {
      throw ArgumentError.value(destination, 'destination');
    }
    // Mark the current occupied cells for routing, air and particles.
    // Mark thermal stores separately so a falling source vacates its cell.
    for (final cell in sources) {
      this.walls[cell.row][cell.column] = true;
    }
    _linkBasins();
  }

  late final _seaCells = bodies.where((b) => b.sea).toList();
  // Displacement in open water can use the full cell. A shallow vessel
  // may have a dry rim and a lower free surface.
  double displacedHeight(Body cell, double overlap) => overlap;

  void _linkBasins() {
    final water = bodies.where((b) => b.property == Property.liquid).toList();
    if (_seaCells.isNotEmpty) _occupancy(water);
    for (final group in _components(water, _waterEdges(water))) {
      final region = group.any((b) => b.sea || b.row != group.first.row);
      group.sort(
        (a, b) => a.row == b.row
            ? a.column.compareTo(b.column)
            : b.row.compareTo(a.row),
      );
      for (final b in group) {
        b._basin = group;
        b._region = region;
      }
      _levelPool(group.first);
      // Thawing or sealing during redistribution can rebuild the entire
      // graph. Do not overwrite the new links with the old components.
      if (group.first._basin != group) return;
    }
  }

  static const payloadLimit = .5;
  static const radius = .25, radiantReach = 1.5, acceleration = 2.25;
  static const hz = 120, beat = 24, _burnPeriod = 6;
  static const waitingY = 1.5, castingDistance = .82;
  static const crossingDepth = radius + .04;
  static const minimumGap = 2 * (radius + .03);
  static const maxPulse = 4 * quanta;
  static const flameTakePulse = 4 * quanta * beat ~/ hz;
  static const recoveryHeat = 3, recoverySeconds = 5;
  static const _recovery = recoveryHeat * quanta ~/ (recoverySeconds * hz);

  final int startingHeat, capacity, exitLeft, exitRight;
  final bool frost;
  Gale? get gale => null;
  Lodestone? get magnet => null;
  PulseStores<PulseStore>? get stores => magnet ?? gale;
  Circuit? get circuit => null;
  NibForm get form => magnet != null
      ? NibForm.lodestone
      : gale != null
      ? NibForm.gale
      : frost
      ? NibForm.frost
      : circuit != null
      ? NibForm.spark
      : NibForm.flame;
  bool get needsHeat => form == NibForm.flame;
  final List<Outlet> outlets;
  final Map<(int, int), double> slip;
  Outlet? escapedThrough;
  Outlet? _destination;
  Outlet? get destination => _destination;
  // Steering may approach a shutter before it opens. Collision and escape
  // always consult the live gate, including crossings caused by recoil.
  bool aimsAt(Outlet port) => destination == null || port == destination;
  bool outletOpen(Outlet port) => true;

  void redirect(Outlet port) {
    if (!outlets.contains(port)) throw ArgumentError.value(port, 'port');
    if (outcome != null && outcome != Outcome.escaped) {
      throw StateError('Reset a failed attempt first');
    }
    if (escapedThrough case final last?) {
      // Start the return at the inside of the sill. Keep all changes to
      // matter and elapsed heat, including the previous flight.
      _flightBase = _flightSteps;
      x = previousX = last.x + .5;
      y = previousY = last.y + .5;
      velocity = vx = 0;
      outcome = null;
      escapedThrough = null;
    }
    _destination = port;
    _progress.clear();
    _replan();
  }

  int _plannedX = -1, _plannedY = -1;
  final List<Load> released = [];
  Cargo? cargo;
  int _cursor = 0, _resumeAt = 0;
  Rule? waitingRule;
  int get beatsLeft => math.max(0, (_resumeAt - step + beat - 1) ~/ beat);
  final Map<Rule, (double, double)> interactions = {};
  // Continuous steering is necessary when a velocity impulse can displace
  // Nib from the current leg, or navigation can leave through another edge.
  bool get kinetic =>
      frost || outlets.isNotEmpty || _hasFreeBlocks || _inertial;
  bool _inertial = false;
  bool _trackWaterRest = false;
  late final bool _dynamic =
      form.usesStores ||
      form == NibForm.spark ||
      frost ||
      _hasSolutions ||
      kinetic ||
      program.any((r) => r.action is PhysicalAction) ||
      bodies.any(
        (b) =>
            b.contraction > 0 ||
            b.seep > 0 ||
            b.swelling > 0 ||
            b.capillaryRate > 0,
      );
  late final bool _hasSolutions = bodies.any(
    (b) => b.solubility > 0 || b.soluteUnits > 0,
  );
  late final bool _hasFibres = bodies.any((b) => b.capillaryRate > 0);
  late final _changingFill = bodies
      .where((b) => b.divisible || b.poreCapacity > 0)
      .toList();
  void _recordFills() {
    for (final body in _changingFill) {
      body._recordQuantity(sceneStep);
    }
  }

  late final _hasFreeBlocks = bodies.any((b) => b.free);
  final List<List<bool>> walls;

  // The outer bounds can include solid ribs between separate openings.
  bool isOutlet(int column) => outlets.isNotEmpty
      ? outlets.any((p) => p.x == column && p.dy < 0 && outletOpen(p))
      : column >= 0 &&
            column < walls.first.length &&
            column >= exitLeft &&
            column < exitRight &&
            !walls.first[column];

  bool get _fitsOutlet {
    for (var col = (x - radius).floor(); col < (x + radius).ceil(); col++) {
      if (!isOutlet(col)) return false;
    }
    return true;
  }

  final List<Body> bodies;
  final List<Rule> program;
  final List<HeatSource> sources;
  late final _movingSources = sources.where((s) => !_mountedSource(s)).toList();
  late final _cells = <ThermalCell>[...bodies, ...sources];
  late List<_Contact> _contacts = _thermalContacts(_cells);
  // Only a physical fixing can suspend a cell. Ordinary contact with
  // the ceiling, a side wall or another tile never creates a joint.
  final Set<(int, int)> sockets;
  // Vertical rock faces between (x - 1, y) and (x, y).
  final Map<(int, int), double> banks;
  // Bank depths by edge and row, NaN where there is none.
  late final List<double> _bankFaces = () {
    final width = walls.first.length + 1;
    final faces = List<double>.filled(width * walls.length, double.nan);
    for (final MapEntry(key: (col, row), :value) in banks.entries) {
      if (row >= 0 && row < walls.length && col >= 0 && col < width) {
        faces[row * width + col] = value;
      }
    }
    return faces;
  }();
  Map<_Cell, _Cell>? _thermalMounts;
  late List<ThermalCell> _loose = _unsupported();
  late List<_Leg> _legs = _plan(this);
  int _leg = 0;
  final casts = <GlyphCast>[];
  // Keep the display aligned with the cast even if Nib changes cells mid-beat.
  (int, int)? nearbyCentre;
  int glyphDelta(ThermalCell cell) =>
      casts.fold(0, (sum, cast) => sum + cast.delta(cell));
  // A committed exchange remains in the inspector for the entire beat.
  // Its thread and glow end as soon as Nib moves out of reach.
  bool castInReach(GlyphCast cast) {
    final rule = cast.rule;
    final donor = cast.donor;
    if (donor != null && !_sourceInReach(rule, donor)) return false;
    return cast.transfers.keys.every(
      (cell) =>
          _inReach(rule, cell) &&
          (!rule.aimedTransfer || _distanceAlong(rule, donor!, cell) != null),
    );
  }

  Iterable<GlyphCast> get visibleCasts => casts.where(castInReach);
  int glyphActivity(ThermalCell cell) =>
      casts.fold(0, (sum, cast) => sum + cast.delta(cell).abs());
  final particles = <Parcel>[];
  final mist = <Condensate>[];
  final impacts = <SurfaceImpact>[];
  final flows = <Flow>[];
  double get carriedMass =>
      flows.fold(cargo?.mass ?? 0.0, (sum, f) => sum + f.carriedMass);
  int wallHeat = 0;
  int evaporationHeat = 0;
  int get contactHeat => flows.fold(0, (sum, f) => sum + f.returned);
  final deposits = <(int, int), Deposit>{};
  int taken = 0, given = 0;
  int get initialReserve =>
      (frost ? capacity - startingHeat : startingHeat) * quanta;
  bool get chargeFailure =>
      stallReason == StallReason.depleted ||
      stallReason == StallReason.overload;
  int boundCost = 0;
  bool _checkReserve() {
    if (reserveUnits > 0 && reserveUnits <= capacity * quanta) return false;
    stallReason = reserveUnits <= 0
        ? StallReason.depleted
        : StallReason.overload;
    outcome = Outcome.extinguished;
    return true;
  }

  final _snapped = <(Body, Object)>{};
  final _bonds = <Bond>[];
  Iterable<Bond> get bonds => _bonds;

  final _progress = ProgressMonitor();
  late final PhaseWatch? _phases =
      program.any(
        (r) =>
            r.action == PhysicalAction.push || r.action == PhysicalAction.pull,
      )
      ? PhaseWatch(hz)
      : null;
  bool get trackingRecoil => _phases?.recurring ?? false;
  int? _loopStartStep;
  int? get loopStartStep => _loopStartStep;
  final _recoil = RecoilWatch();
  final _impulses = <Object>[];
  // Mixed programs can still be preparing a transfer or waiting on a
  // delayed cast. Leave those to the obstruction and exact checks.
  late final WobbleWatch? _wobble =
      program.isNotEmpty &&
          program.every(
            (r) =>
                r.action == PhysicalAction.push ||
                r.action == PhysicalAction.pull,
          )
      ? WobbleWatch()
      : null;
  // Wait changes the phase of each impulse. Leave timed strips to the
  // phase monitor so different slots cannot masquerade as a repeat.
  late final WobbleWatch? _still =
      program.isEmpty ||
          program.any((r) {
            final action = r.action;
            return action is PhysicalAction && action.beats > 0;
          })
      ? null
      : WobbleWatch(still: true);
  // Mixed strips can settle into pure horizontal recoil long after
  // their last transfer. Keep this evidence separate from tidal motion.
  late final _obliqueContacts = <(int, int)>{};
  late final WobbleWatch? _horizontal = _horizontalWatch();

  WobbleWatch? _horizontalWatch() {
    if (frost || circuit != null) return null;
    var found = false;
    for (final rule in program) {
      if (rule.action == PhysicalAction.pull) return null;
      if (rule.action != PhysicalAction.push) continue;
      // A second aim can break the recoil much later (The Bell Rope).
      if (found || rule.reach != Spell.left && rule.reach != Spell.right) {
        return null;
      }
      found = true;
    }
    return found ? WobbleWatch() : null;
  }

  int _restSteps = 0, _quietBeats = 0;
  Body? blockedBy;
  Body? _immersedCell;
  int _immersion = 0;
  int waterContactHeat = 0;
  // A straight crossing at cruising speed takes five beats.
  static const crossingBeats = 5;
  static const contactPulse = Body.fusion ~/ 32;
  int get immersion => _immersion;
  Body? get chilling => _immersion > crossingBeats ? _immersedCell : null;

  StallReason? stallReason;
  double x, y, vx = 0, velocity = 0;
  late double previousX = x, previousY = y;
  double exportedMass = 0, exportedEnergy = 0;
  int step = 0, recovered = 0;
  int _flightSteps = 0, _flightBase = 0;
  int get sceneStep => step + _flightSteps;
  late int remaining = startingHeat * quanta;
  Outcome? outcome;

  double get speed => math.sqrt(vx * vx + velocity * velocity);
  double get recoveredHeat => recovered / quanta;
  // Keep one thermal ledger for contact, phase changes and conservation.
  // Frost's available cold is the headroom in that ledger.
  int get reserveUnits => frost ? capacity * quanta - remaining : remaining;
  double get reserve => reserveUnits / quanta;
  double get heat => remaining / quanta;
  // Frost pays for Bind in cold, so only the other forms spend heat on it.
  double get spentHeat =>
      ((frost ? taken : given + boundCost) + evaporationHeat) / quanta;
  int get pulseCost => casts.fold(0, (sum, cast) => sum + cast.amount);
  int get coreCost => casts.fold(0, (sum, cast) => sum + cast.coreCost);
  int tickCost = 0;
  Body? get obstacle =>
      _legs.skip(_leg).map((l) => l.barrier).whereType<Body>().firstOrNull;
  bool get clear => obstacle == null && (_legs.isNotEmpty || y < 1);

  // Ambient warmth needs an open ray. Grazing a single corner
  // is legal, but the diagonal between two closed faces is sealed.
  bool _visible(double tx, double ty, Body? endpoint) {
    bool blocked(int col, int row) =>
        row >= 0 &&
        row < walls.length &&
        col >= 0 &&
        col < walls[row].length &&
        (walls[row][col] ||
            bodies.any(
              (b) =>
                  b != endpoint &&
                  b.solid &&
                  b.row == row &&
                  col >= b.column &&
                  col < b.column + b.width,
            ));
    if (endpoint != null) {
      final col = x.floor().clamp(
        endpoint.column,
        endpoint.column + endpoint.width - 1,
      );
      final dx = (col - x.floor()).sign;
      final dy = (endpoint.row - y.floor()).sign;
      // A ray ending exactly at a corner has no interval beyond that
      // corner. Check the last two faces even for distant endpoints.
      if (dx != 0 &&
          dy != 0 &&
          blocked(col, endpoint.row - dy) &&
          blocked(col - dx, endpoint.row)) {
        return false;
      }
    }
    // Split at every grid crossing. Each resulting interval lies in a
    // single cell, however short the interval near a corner.
    final cuts = [0.0, 1.0];
    void split(double a, double b) {
      for (int k = math.min(a, b).floor() + 1; k < math.max(a, b); k++) {
        cuts.add((k - a) / (b - a));
      }
    }

    split(x, tx);
    split(y, ty);
    cuts.sort();
    for (var i = 1; i < cuts.length; i++) {
      final t = (cuts[i] + cuts[i - 1]) / 2;
      final col = (x + (tx - x) * t).floor(), row = (y + (ty - y) * t).floor();
      if (cuts[i] == cuts[i - 1]) {
        if (blocked(col - (tx > x ? 1 : 0), row - (ty > y ? 0 : 1)) &&
            blocked(col - (tx > x ? 0 : 1), row - (ty > y ? 1 : 0))) {
          return false;
        }
      } else if (blocked(col, row)) {
        return false;
      }
    }
    return true;
  }

  (double, double) _face(ThermalCell cell) => (
    cell is Body
        ? x.clamp(cell.left, cell.left + cell.width).toDouble()
        : x.clamp(cell.column, cell.column + cell.width).toDouble(),
    cell is Body
        ? y.clamp(cell.top + cell.gap, cell.bottom).toDouble()
        : y.clamp(cell.top, cell.bottom).toDouble(),
  );

  // Aimed Transfer follows the current leg even when stopped at a barrier.
  (int, int)? _direction(Rule rule) {
    if (rule.aimedTransfer && rule.reach == Spell.ahead) {
      if (_leg >= _legs.length) return null;
      final leg = _legs[_leg];
      return (leg.dx, leg.dy);
    }
    return rule.reach.direction;
  }

  int? _distanceAlong(Rule rule, ThermalCell source, ThermalCell target) {
    final direction = _direction(rule);
    return direction == null
        ? null
        : rule._arrowDistance(source, target, direction);
  }

  // Glyphs sense through walls.
  bool _inNeighbourhood(ThermalCell cell, int col, int row, int range) =>
      cell.column <= col + range &&
      cell.column + cell.width > col - range &&
      (cell.row - row).abs() <= range;

  bool _inRange(ThermalCell cell, int range) =>
      _inNeighbourhood(cell, x.floor(), y.floor(), range);

  // Apply the same geometry to each endpoint and its visible pulse.
  bool _inReach(Rule rule, ThermalCell cell) {
    final direction = _direction(rule);
    if (direction == null) {
      return !rule.aimedTransfer && _inRange(cell, rule.range);
    }
    final (dx, dy) = direction;
    for (var step = 1; step <= rule.range; step++) {
      final col = x.floor() + step * dx;
      if (cell.row == y.floor() + step * dy &&
          cell.column <= col &&
          col < cell.column + cell.width) {
        return true;
      }
    }
    return false;
  }

  bool _sourceInReach(Rule rule, ThermalCell cell) {
    if (_inReach(rule, cell)) return true;
    if (!rule.aimedTransfer) return false;
    // The source and target can be opposite neighbours of Nib.
    final direction = _direction(rule);
    if (direction == null) return false;
    final (dx, dy) = direction;
    final col = x.floor() - dx;
    return cell.row == y.floor() - dy &&
        col >= cell.column &&
        col < cell.column + cell.width;
  }

  Iterable<ThermalCell> _sourcesInReach(Rule rule) =>
      _cells.where((cell) => _sourceInReach(rule, cell));

  ({ThermalCell donor, ThermalCell? aimed})? _nearestSource(
    Rule rule,
    List<ThermalCell> targets,
  ) {
    ({ThermalCell donor, ThermalCell? aimed})? best;
    var distance = double.infinity;
    var overlap = true;
    for (final cell in _sourcesInReach(rule)) {
      if (!hasProperty(cell, rule.source!) || transferableHeat(cell) <= 0) {
        continue;
      }
      if (targets.length == 1 && targets.first == cell) continue;
      ThermalCell? aimed;
      if (rule.aimedTransfer) {
        var nearest = rule.range;
        for (final target in targets) {
          if (cell == target) continue;
          final steps = _distanceAlong(rule, cell, target);
          if (steps != null && steps < nearest) {
            nearest = steps;
            aimed = target;
          }
        }
        if (aimed == null) continue;
      }
      // Prefer a separate supply so a warming pool doesn't immediately
      // displace its own donor. Matching both roles is still legal.
      final alsoTarget = hasProperty(cell, rule.target!);
      if (!overlap && alsoTarget) continue;
      final (tx, ty) = _face(cell);
      final d = _distanceSquared(tx, ty);
      if (alsoTarget != overlap || d < distance) {
        best = (donor: cell, aimed: aimed);
        overlap = alsoTarget;
        distance = d;
      }
    }
    return best;
  }

  // Reach selects cells before either endpoint is filtered by property.
  // A flooded passage is one obstruction made of independent squares.
  Iterable<ThermalCell> _within(Rule rule) sync* {
    if (rule.reach == Spell.empty) return;
    if (rule.reach == Spell.nearby ||
        rule.aimedTransfer ||
        rule.reach.direction != null) {
      yield* _cells.where((cell) => _inReach(rule, cell));
      return;
    }
    final first = obstacle;
    if (first == null) return;
    if (_inRange(first, rule.range)) yield first;
    if (!first.boiled) return;
    final rest = first.basin.where((cell) => cell != first).toList()
      ..sort((a, b) {
        final d = (a.column - first.column).abs().compareTo(
          (b.column - first.column).abs(),
        );
        return d != 0 ? d : a.column.compareTo(b.column);
      });
    yield* rest.where((cell) => _inRange(cell, rule.range));
  }

  // Transfer bypasses the core, so its target always receives heat.
  bool _cools(Rule rule) =>
      rule.action == (frost ? HeatAction.give : HeatAction.take);

  List<ThermalCell> _matches(Rule rule) {
    final matches = <ThermalCell>[];
    for (final cell in _within(rule)) {
      if (!cell.inPlace || !hasProperty(cell, rule.target!)) continue;
      if (_cools(rule)
          ? _availableHeat(rule, cell) <= 0
          : cell.headroom <= 0 || cell is Body && cell.boiled) {
        continue;
      }
      matches.add(cell);
      if (rule.reach != Spell.nearby && !rule.aimedTransfer) break;
    }
    return matches;
  }

  double _distanceSquared(double tx, double ty) =>
      (tx - x) * (tx - x) + (ty - y) * (ty - y);

  void _cast() {
    stores?.transfers.clear();
    casts.clear();
    interactions.clear();
    _impulses.clear();
    nearbyCentre = null;
    if (step < _resumeAt) return;
    waitingRule = null;
    // Resolve each slot once. Even matching must see the previous slot's
    // changes to heat, material properties and the route ahead.
    while (_cursor < program.length) {
      final rule = program[_cursor++];
      if (_bonds.isNotEmpty) _strainBonds(advance: false);
      if (chargeFailure || needsHeat && remaining == 0) break;

      if (rule.action case PhysicalAction action) {
        if (action.beats > 0) {
          waitingRule = rule;
          _resumeAt = step + beat * action.beats;
          if (_cursor == program.length) _cursor = 0;
          return;
        }
        _act(rule, action);
      } else if (stores != null) {
        stores!.cast(rule);
      } else if (form == NibForm.spark) {
        circuit!.exchange(rule);
      } else {
        _castHeat(rule);
      }
      if (_checkReserve()) return;
      if (rule.reach == Spell.nearby && interactions.containsKey(rule)) {
        nearbyCentre = (x.floor(), y.floor());
      }
    }
    _cursor = 0;
  }

  void _castHeat(Rule rule) {
    var targets = _matches(rule);
    if (targets.isEmpty) return;
    ThermalCell? source;
    if (rule.action == HeatAction.transfer) {
      final pair = _nearestSource(rule, targets);
      if (pair == null) return;
      source = pair.donor;
      if (pair.aimed case final target?) {
        targets = [target];
      } else {
        targets.remove(source);
      }
    }
    final budget = switch (rule.action) {
      HeatAction.give => reserveUnits,
      HeatAction.take => maxPulse,
      HeatAction.transfer => transferableHeat(source!, source: rule.source),
      PhysicalAction() => throw StateError('Expected a heat transfer'),
    };
    final limit = form == NibForm.flame && rule.action == HeatAction.take
        ? flameTakePulse
        : maxPulse;
    final pulse = math.min(limit, budget);
    if (pulse <= 0) return;
    // Allocate indivisible quanta in cell order. Leaving one behind
    // every beat would let a depleted Nib survive on rounding alone.
    final base = pulse ~/ targets.length;
    final extra = pulse % targets.length;
    // A pulse draws from the molten faces that were connected when
    // it began. Evaluate solidification after that heat is shared.
    final moltenPools =
        sources.length > 1 &&
            (source is HeatSource || targets.any((c) => c is HeatSource))
        ? _lavaPools.toList()
        : null;
    final transfers = <ThermalCell, int>{};
    final bodyDeltas = <Body, int>{};
    for (final (index, cell) in targets.indexed) {
      final share = base + (index < extra ? 1 : 0);
      if (share == 0) break;
      final delta = _cools(rule)
          ? -math.min(share, _availableHeat(rule, cell))
          : math.min(share, cell.headroom);
      transfers[cell] = delta;
      switch (cell) {
        case Body():
          bodyDeltas[cell] = delta;
        case HeatSource():
          cell.supplied -= delta;
      }
    }
    final cast = GlyphCast(rule, source, transfers);
    final amount = cast.amount;
    switch (rule.action) {
      case PhysicalAction():
        return;
      case HeatAction.give || HeatAction.take:
        remaining += _cools(rule) ? amount : -amount;
        if (rule.action == HeatAction.give) {
          given += amount;
        } else {
          taken += amount;
        }
      case HeatAction.transfer:
        switch (source!) {
          case Body body:
            bodyDeltas[body] = -amount;
          case HeatSource store:
            store.supplied += amount;
        }
    }
    _applyHeat(bodyDeltas);
    _mixLava(moltenPools);
    casts.add(cast);
    if (rule.reach == Spell.nearby) nearbyCentre = (x.floor(), y.floor());
  }

  /// Check the first unavoidable barrier before starting the clock. This
  /// never spends heat, moves Nib, or skips a viable approach to a target.
  bool checkRelease() {
    if (_dynamic ||
        step != 0 ||
        outcome != null ||
        obstacle == null ||
        _movingMaterial ||
        speed != 0 ||
        remaining == 0) {
      return false;
    }
    final barrier = _lockedBarrier();
    if (barrier == null) return false;
    outcome = _blocked(barrier);
    return true;
  }

  Outcome _blocked(Body barrier) {
    blockedBy = barrier;
    stallReason = _reason(barrier);
    return Outcome.stalled;
  }

  bool _floatingIce(Body b) => b.sea && b.meltsToWater && b.detached;

  Object _bodyState(Body b, Object water) => (
    b.property,
    b._iceHeat,
    water,
    b.received,
    b.vaporised,
    b.reacted,
    b.returned,
    b.boundWater,
    b.bedHeat,
  );

  // Keep the exact inventory and membership of each connected pool.
  // The phase watch separately checks how far its water and ice move.
  Object _phaseWater(Body b) {
    if (!b.sea || b.property != Property.liquid) return b.missing;
    final first = b._basin.first;
    return (
      first,
      b == first ? b._basin.fold<int>(0, (n, c) => n + c.missing) : 0,
    );
  }

  // A liquid glyph can depend on the exact local freezing point.
  late final bool _targetsWater = program.any(
    (r) => r.target == Property.liquid || r.source == Property.liquid,
  );

  bool _buoyantSolid(Body b) => b.free && b.solid && b.density < 1;

  bool get canTrackBrine =>
      frost &&
      _hasSolutions &&
      !_targetsWater &&
      bodies.any(_buoyantSolid) &&
      bodies.any(
        (b) => b.sea && b.property == Property.liquid && b.soluteUnits > 0,
      );

  // Redistribution inside a basin is measured per cell below. Losing salt
  // to another pool or to a sponge must still restart the comparison.
  int _phaseSalt(Body b) {
    if (!b.sea || b.property != Property.liquid) return b.soluteUnits;
    if (b != b._basin.first) return 0;
    return b._basin.fold<int>(0, (n, c) => n + c.soluteUnits);
  }

  Outcome? _checkProgress() {
    if (_phases case final phases?) {
      // Recoil inside an exit can still carry the trailing edge through.
      if (outlets.any((p) => p.x == x.floor() && p.y == y.floor())) {
        phases.clear();
      } else {
        phases.move(x, y, x - previousX, y - previousY);
      }
    }
    _wobble?.move(x, y, x - previousX, y - previousY);
    _still?.move(x, y, x - previousX, y - previousY);
    if (_horizontal case final watch?) {
      // Sideways aim is not proof of sideways recoil. Even a small
      // vertical component can unlock a later cast (Twin Lift).
      if (y != previousY || velocity != 0 || y != y.floor() + .5) {
        watch.clear();
      } else {
        watch.move(x, y, x - previousX, 0);
      }
    }
    final boundary = step % beat == 0;
    if (boundary) _quietBeats = casts.isEmpty ? _quietBeats + 1 : 0;
    final resting = speed == 0 && obstacle != null && !_movingMaterial;
    _restSteps = resting ? _restSteps + 1 : 0;

    // Two misses are a reason to check, never evidence on their own.
    // During motion the next gate must be impossible even at point blank.
    final quiet = boundary && _quietBeats >= 2;
    final waiting =
        resting && _restSteps > beat && (_restSteps - 1) % beat == 0;
    if (!_dynamic &&
        (quiet || waiting) &&
        obstacle != null &&
        !_movingMaterial) {
      final barrier = _lockedBarrier();
      if (barrier != null) return _blocked(barrier);
    }
    // Every future schedule repeats on the cast boundary (24 is a
    // multiple of the burn period). Never retain intermediate poses.
    if (!boundary) return null;
    if (circuit?.depleted ?? false) return Outcome.stalled;
    // Check once after the first wind cycle, allowing the opening casts to play.
    if (step == Gust.period * beat &&
        circuit != null &&
        _isolatedSupply(circuit!)) {
      stallReason = StallReason.noProgress;
      return Outcome.stalled;
    }
    final windPhase = circuit?.reeds.isNotEmpty == true
        ? circuit!.windPhase
        : 0;
    // Share the resource and environment snapshot with the wobble
    // check. Only the exact monitor needs the full kinematic state.
    final environment = <Object>[
      // PhaseWatch substitutes the recovery-adjusted reading at index zero.
      (remaining, _leg),
      for (final bond in _bonds) bond.state,
      ..._snapped,
      if (magnet case final field?) ...field.state,
      if (stores case final wind?)
        for (final tank in wind.tanks.values) tank.units,
      if (circuit case final spark?) ...[
        ...spark.charged,
        ...spark.pulse,
        ...?spark.desert?.state,
        for (final pad in spark.pads.values)
          (pad.waterUnits, pad.soluteUnits, pad.stopUnits),
      ],
      for (final source in sources)
        (source.remaining, source.supply, source._drop, source._fallSpeed),
    ];
    final solutionStart = environment.length;
    if (_hasSolutions) {
      for (final b in bodies) {
        environment.add((b.soluteUnits, b.binderUnits));
      }
    }
    final bodyStart = environment.length;
    for (final b in bodies) {
      environment.add(_bodyState(b, b.missing));
    }
    final bodyEnd = environment.length;
    environment.addAll([
      for (final p in mist)
        (
          p.parent,
          p.x,
          p.y,
          p.vy,
          p.rise,
          p.hold,
          p.phase,
          p.latent,
          p.originalLatent,
          p.evaporation?.y,
          p.spread(step),
          p.contactSteps,
          p.evaporation == null
              ? null
              : math.min(beat, step - p.evaporation!.step),
        ),
      for (final f in flows)
        (
          f.parent,
          f.x,
          f.y,
          f.impactOffset,
          f.speed,
          f.liquid,
          f.drain,
          f.caught,
          f.settled,
          f.returned,
          f.conducted,
        ),
      for (final f in flows)
        for (final d in f.rivulets) (d.x, d.y, d.vy, d.radius),
      for (final p in particles)
        (p.id, p.buoyant, p.x, p.y, p.vx, p.vy, p.touched, p.mass, p.energy),
      for (final pile in deposits.values)
        (pile.column, pile.row, pile.grains, pile.mass, pile.energy),
      (exportedMass, exportedEnergy),
    ]);
    final failure = _progress.observe(
      step: step,
      phase: (_cursor, beatsLeft, windPhase),
      trackWorld: circuit != null,
      changed: casts.isNotEmpty || interactions.isNotEmpty,
      state: [
        (x, y, vx, velocity),
        if (frost) (_immersedCell, math.min(_immersion, crossingBeats + 2)),
        ...environment,
        if (cargo case final held?)
          for (final load in held.loads) ('carried', load.state),
        for (final load in released) ...[
          load.state,
          // The first skid introduces a new state field, so repeats cannot
          // straddle it. Until then the clock alone is not progress.
          if (_trackWaterRest && load.property == Property.liquid)
            load._restTicks,
        ],
        for (final b in bodies) (b.offset, b.drift, b.mass, b.bulk),
        for (final leg in _legs) (leg.dx, leg.dy, leg.end, leg.barrier),
        for (final b in bodies) (b._drop, b._fallSpeed),
      ],
    );
    if (failure == null &&
        kinetic &&
        _horizontal != null &&
        _settledPush(environment, _horizontal)) {
      _loopStartStep = step - _horizontal.beatsSinceFirstHit * beat;
      blockedBy = obstacle;
      stallReason = StallReason.noProgress;
      return Outcome.loop;
    }
    if (failure == null && kinetic && _phases != null) {
      final brine = canTrackBrine;
      final tides = brine || frost && bodies.any(_floatingIce);
      if (_bonds.isNotEmpty ||
          casts.isNotEmpty ||
          stores?.transfers.isNotEmpty == true ||
          mist.isNotEmpty ||
          particles.isNotEmpty ||
          bodies.any((b) => b.lit || b.evaporating)) {
        _phases.clear();
      } else if (_phases.observe(
        step,
        [
          // Frost stores cold as missing heat. Cancel only passive refill
          // in the phase comparison. Exact state keeps the actual reserve.
          if (frost) ...[
            (remaining + recovered, _leg),
            if (tides) ...[
              ...environment.getRange(1, brine ? solutionStart : bodyStart),
              if (brine)
                for (final b in bodies) (_phaseSalt(b), b.binderUnits),
              for (final b in bodies) _bodyState(b, _phaseWater(b)),
              ...environment.skip(bodyEnd),
            ] else
              ...environment.skip(1),
          ] else
            ...environment,
          for (final b in bodies)
            (
              b,
              b.left,
              tides && (_floatingIce(b) || brine && _buoyantSolid(b))
                  ? null
                  : b.top,
              b.mass,
              b.bulk,
            ),
          // Frost seeps can replace a droplet with a physically identical one.
          for (final l in released)
            if (frost && l.property == Property.liquid)
              l.state
            else
              (
                l,
                l.property,
                l.mass,
                l.volume,
                l.heat,
                l.soluteUnits,
                l.x,
                l.y,
              ),
          if (cargo case final held?)
            for (final l in held.loads)
              (
                l.property,
                l.mass,
                l.volume,
                l.heat,
                l.soluteUnits,
                l.divisible,
              ),
        ],
        allowAnchoredWaves: brine,
        ripples: [
          if (tides)
            for (final b in bodies)
              if (_floatingIce(b) || brine && _buoyantSolid(b))
                b.top
              else if (b.sea && b.property == Property.liquid) ...[
                b.missing / Body.waterLatent,
                if (brine) b.soluteUnits / Body.waterLatent,
              ],
        ],
        canConfirm: !frost || reserveUnits >= initialReserve,
        immersion: frost
            ? (_immersedCell, math.min(_immersion, crossingBeats + 2))
            : null,
      )) {
        _loopStartStep = _phases.start;
        blockedBy = obstacle;
        stallReason = StallReason.noProgress;
        return Outcome.loop;
      }
    }
    if (failure == null && kinetic) {
      if (_bonds.isNotEmpty ||
          (obstacle == null && !frost) ||
          casts.isNotEmpty ||
          cargo != null) {
        _recoil.clear();
        _wobble?.clear();
      } else {
        final contacts = [
          for (final entry in interactions.entries) (entry.key, entry.value),
        ];
        final trapped =
            !frost &&
            _recoil.observe(x, y, vx, velocity, contacts) &&
            _trappedRecoil();
        if (trapped ||
            _repeatingImpulses(
              frost && _wobble != null
                  ? [
                      remaining,
                      _immersedCell ?? false,
                      math.min(_immersion, crossingBeats + 2),
                      for (final s in sources)
                        (s.remaining, s.supply, s._drop, s._fallSpeed),
                      for (final b in bodies)
                        (
                          b.property,
                          b._iceHeat,
                          b.received,
                          b.vaporised,
                          b.reacted,
                          b.returned,
                          b.bedHeat,
                          b.boundWater,
                          b.binderUnits,
                          b.soluteUnits,
                          b.property == Property.liquid
                              ? (b.missing * 32 / Body.waterLatent).round()
                              : b.missing,
                        ),
                      bodies.fold<int>(0, (sum, b) => sum + b.missing),
                      exportedEnergy,
                      exportedMass,
                    ]
                  : environment,
            )) {
          final age = trapped
              ? _recoil.beatsSinceFirstHit
              : _wobble!.beatsSinceFirstHit;
          _loopStartStep = step - age * beat;
          blockedBy = obstacle;
          stallReason = StallReason.noProgress;
          return Outcome.loop;
        }
      }
    }
    if (failure == null && kinetic && _stillRoom(environment)) {
      _loopStartStep = step - _still!.beatsSinceFirstHit * beat;
      blockedBy = obstacle;
      stallReason = StallReason.noProgress;
      return Outcome.loop;
    }
    if (failure != null) {
      // A whole sequence can now undo itself in one pass. Prefer the
      // specific unreachable gate over a generic loop message.
      if (!_dynamic && obstacle != null && !_movingMaterial) {
        final barrier = _lockedBarrier(repeating: true);
        if (barrier != null) return _blocked(barrier);
      }
      if (failure == ProgressFailure.loop) {
        _loopStartStep = _progress.repeatedStep;
      }
      blockedBy = obstacle;
      stallReason = _reason(blockedBy);
    }
    return switch (failure) {
      ProgressFailure.stalled => Outcome.stalled,
      ProgressFailure.loop => Outcome.loop,
      null => null,
    };
  }

  // The exit locks the puzzle clock. Existing material keeps moving under
  // the same fixed-step rules, without another cast, recovery or Nib contact.
  void advanceFlightTo(int elapsedSteps) {
    if (outcome != Outcome.escaped) return;
    while (_flightSteps < _flightBase + elapsedSteps) {
      if (_bonds.isNotEmpty || _snapped.isNotEmpty) _strainBonds();
      _moveMatter();
      _moveParcels();
      _moveFluids();
      _flightSteps++;
      _recordFills();
      _burnFuel();
      if (sceneStep % beat == 0) {
        _spreadLiquids();
        _snapshotBodies();
        _conductSlag();
      }
    }
  }

  void _snapshotBodies() {
    for (final flow in flows) {
      flow._previousConducted = flow.conducted;
    }
    for (final body in bodies) {
      body._previousIce = body._iceHeat;
      body._previousReceived = body.received;
      body._previousVaporised = body.vaporised;
      body._previousMissing = body.property == Property.liquid
          ? body.missing
          : null;
    }
  }

  void _burnFuel() {
    if (sceneStep % _burnPeriod != 0) return;
    // Fire spread ignites neighbours for the next batch, in either direction.
    final burning = [
      for (final b in bodies)
        if (b.lit && b.solid) b,
    ];
    var opened = false;
    for (final b in burning) {
      _burn(b);
      if (b.passable) {
        opened = true;
        _releaseAsh(b);
        _openBed(b);
      }
    }
    if (opened) {
      _loose = _unsupported();
      if (outcome == null) _replan();
    }
  }

  void advance() {
    if (outcome != null) return;
    if (step == 0) {
      if (_checkReserve()) return;
      _recordFills();
    }
    previousX = x;
    previousY = y;
    stores?.flow();
    _move();
    _resolveMotion();
    if (_bonds.isNotEmpty || _snapped.isNotEmpty) _strainBonds();
    _moveMatter();
    _moveParcels();
    _moveFluids();
    if (_checkReserve()) return;
    step++;
    final gain = needsHeat
        ? math.min(_recovery, math.max(0, initialReserve - remaining))
        : 0;
    remaining += gain;
    recovered += gain;
    _burnFuel();
    if (step % beat == 0) {
      // A surface can lose heat by conduction and receive a glyph on
      // the same tick. Interpolate their net effect from one snapshot.
      _spreadLiquids();
      _snapshotBodies();
      for (final source in sources) {
        source._previousRemaining = source.remaining;
      }
      final before = remaining;
      _feedFibres();
      _absorbFromPools();
      _dissolve();
      _drainPores();
      _conduct();
      _mixLava();
      _conductSlag();
      _warmCondensate();
      circuit?.desert?.advance();
      circuit?.flow();
      circuit?.advancePulse();
      if (_checkReserve()) return;
      if (!needsHeat && reserveUnits < initialReserve) {
        final n = math.min(initialReserve - reserveUnits, quanta ~/ 50);
        recovered += n;
        remaining += frost ? -n : n;
      }
      _cast();
      if (!chargeFailure) circuit?.release();
      if (frost && !chargeFailure) _chillWater();
      if (_bonds.isNotEmpty) _strainBonds(advance: false);
      tickCost = before - remaining;
    }
    _recordFills();
    if (chargeFailure || _checkReserve()) return;
    if (outlets.isEmpty
        ? y + radius <= 0 && clear && _fitsOutlet
        : _crossedExit()) {
      outcome = Outcome.escaped;
    } else {
      outcome ??= _checkProgress();
    }
    if (outcome != null) _progress.clear();
  }

  // Brake before the next corner without crossing the waypoint.
  double _approach(double distance, double speed) {
    if (distance * speed < 0 &&
        distance.abs() > 1e-9 &&
        speed.abs() > acceleration / hz) {
      return speed - speed.sign * acceleration / hz;
    }
    if (distance.abs() < 1e-9) return distance * hz;
    final limit = math.min(1.0, math.sqrt(2 * acceleration * distance.abs()));
    final next = math.min(limit, speed * distance.sign + acceleration / hz);
    return distance.sign * math.min(distance.abs() * hz, next);
  }

  // Each smoke/ash pair stays identifiable when several timbers burn together.
  int _burnBatch = 0;

  // Each 50 ms of combustion converts a fraction of stored and chemical
  // energy into a buoyant plume and loose residue with the same specific heat.
  void _burn(Body body) {
    final i = body.reacted++;
    final id = ++_burnBatch;
    final mass = body.mass / body.batches;
    final energy =
        (body.chemicalHeat + body.received / quanta) / body.batches -
        _spreadFire(body) / quanta;
    final side = i.isEven ? -1.0 : 1.0;
    final centre = body.column + .5;
    _emitSmoke(
      body,
      Parcel(
        id,
        centre + .15 * math.sin(i * 2.4),
        body.top,
        side * .12,
        -1.2 - .22 * math.cos(i * .76),
        buoyant: true,
        mass: mass * (1 - body.residue),
        energy: energy * (1 - body.residue),
      ),
    );
    particles.add(
      Parcel(
        id,
        centre + side * (.024 + .028 * ((i ~/ 2) % 5)),
        body.bottom,
        side * .055,
        .3,
        buoyant: false,
        mass: mass * body.residue,
        energy: energy * body.residue,
      ),
    );
  }

  // Ice and glass can lose support between physics steps. Return the
  // original grains to motion, keeping their identities, heat and mass.
  void _releaseAsh(ThermalCell support) {
    if (deposits.isEmpty) return;
    for (int x = support.column; x < support.column + support.width; x++) {
      final pile = deposits.remove((x, support.row - 1));
      if (pile == null) continue;
      for (final p in pile._grains) {
        p.deposit = null;
        p.previousX = p.x = p.x.clamp(x + .03, x + .97);
        p.previousY = p.y = support.top - .03;
        p.vx = p.vy = 0;
        particles.add(p);
      }
    }
  }

  bool _supportsDeposits(int column, int row) =>
      row >= walls.length ||
      row >= 0 &&
          (walls[row][column] ||
              bodies.any(
                (b) =>
                    hasProperty(b, Property.supportsDeposits) &&
                    b.top == row &&
                    column >= b.column &&
                    column < b.column + b.width,
              ));

  bool depositSupported(Deposit pile) =>
      !_supportsDeposits(pile.column, pile.row) &&
      _supportsDeposits(pile.column, pile.row + 1);

  void _moveParcels() {
    if (particles.isEmpty) return;
    final faces = _ParcelFaces(this);
    particles.removeWhere((p) {
      p.previousX = p.x;
      p.previousY = p.y;
      if (p.buoyant) {
        _moveSmoke(p, faces);
        if (p.y > -1) return false;
        exportedMass += p.mass;
        exportedEnergy += p.energy;
        return true;
      }
      p.vy = Gravity.fall(p.vy, limit: 2.1);
      p.x += p.vx / hz;
      p.y += p.vy / hz;
      final dx = p.x - x, dy = p.y - y;
      final d = math.sqrt(dx * dx + dy * dy);
      if (outcome == null && d < radius + .03) {
        p.touched = true;
        final rx = p.vx - vx, ry = p.vy - velocity;
        final relative = math.sqrt(rx * rx + ry * ry);
        // If both centres coincide, oppose the incoming relative motion.
        final nx = d > 1e-12
            ? dx / d
            : relative > 1e-12
            ? -rx / relative
            : 0.0;
        final ny = d > 1e-12
            ? dy / d
            : relative > 1e-12
            ? -ry / relative
            : -1.0;
        p.x = x + nx * (radius + .03);
        p.y = y + ny * (radius + .03);
        final approach = rx * nx + ry * ny;
        if (approach < 0) {
          final impulse = -1.04 * approach / (1 + p.mass);
          p.vx += impulse * nx;
          p.vy += impulse * ny;
          velocity -= impulse * ny * p.mass;
          if (vx != 0) vx -= impulse * nx * p.mass;
        }
      }
      // Resolve sideways contact in the grain's own corridor before
      // testing the ledge below. Separate shafts can share a row.
      final y0 = p.previousY.floor().clamp(0, walls.length - 1);
      var left = p.previousX.floor().clamp(0, walls[y0].length - 1);
      var right = left + 1;
      while (left > 0 && !faces.supported(left - 1, y0)) {
        left--;
      }
      while (right < walls[y0].length && !faces.supported(right, y0)) {
        right++;
      }
      if (p.x < left + .03 || p.x > right - .03) {
        p.x = p.x.clamp(left + .03, right - .03);
        p.vx *= -.35;
      }
      final below = (p.y + .03).floor();
      final column = p.x.floor();
      if (below >= 1 && faces.supported(column, below)) {
        deposits
            .putIfAbsent((column, below - 1), () => Deposit(column, below - 1))
            .absorb(p);
        return true;
      }
      return false;
    });
  }
}
