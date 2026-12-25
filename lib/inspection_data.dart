import 'shaft.dart';

enum Landmark { stone, exit }

String nameOf(Attempt run, Object item) => switch (item) {
  Attempt() when run.level.lodestone => 'Lodestone Nib',
  (int x, int y) when run.magnet?.hasPart((x, y)) == true =>
    '${run.magnet!.label((x, y))} ($x, $y)',
  Body b when run.magnet?.responds(b) == true =>
    '${run.magnet!.striped(b) ? "Magnet" : "Iron"} (${b.column}, ${b.row})',
  Attempt() when run.level.gale => 'Gale Nib',
  (int x, int y) when run.gale?.tanks[item] != null =>
    '${run.gale!.tanks[item]!.vent ? "Vent" : "Air tank"} ($x, $y)',
  (int x, int y) when run.level.lodestone => 'Magnetite wall ($x, $y)',
  (int x, int y) when run.level.gale => 'Pumice wall ($x, $y)',
  Attempt() when run.level.spark => 'Spark Nib',
  Attempt() => run.frost ? 'Frost Nib' : 'Nib',
  AirCell cell => 'Air (${cell.column}, ${cell.row})',
  HeatSource() when run.isCopper(item) =>
    'Copper (${item.column}, ${item.row})',
  HeatSource() when run.isIron(item) => 'Iron (${item.column}, ${item.row})',
  HeatSource() when run.sources.length == 1 => 'Lava',
  HeatSource() when run.sources.length != 2 =>
    'Lava (${item.column}, ${item.row})',
  HeatSource() when run.sources.first.column == run.sources.last.column =>
    item == run.sources.first ? 'Upper lava' : 'Lower lava',
  HeatSource() => item == run.sources.first ? 'Left lava' : 'Right lava',
  Body(:final column, :final row)
      when run.circuit?.materialOf(item)?.slider == true =>
    '${run.circuit!.materialOf(item)!.label} ($column, $row)',
  Body(:final column, :final row) => switch (run.appearance(item)) {
    Appearance.seed => 'Porous seed ($column, $row)',
    Appearance.waxedSeed => 'Waxed seed ($column, $row)',
    Appearance.water when run.level == Level.siphon =>
      '${const ['Left', 'Middle', 'Right'][run.waters.indexOf(item)]} water',
    Appearance.braid => 'Cork braid ($column, $row)',
    Appearance.flax => 'Flax thread ($column, $row)',
    Appearance.resin => 'Resin knot ($column, $row)',
    Appearance.wick => 'Lamp wick ($column, $row)',
    Appearance.water when item.soluteUnits > 0 && item.inPlace =>
      'Brine ($column, $row)',
    Appearance.mortar => 'Salt mortar ($column, $row)',
    Appearance.water => 'Water ($column, $row)',
    Appearance.ice => 'Ice ($column, $row)',
    Appearance.rope => 'Rope ($column, $row)',
    Appearance.moss => 'Moss ($column, $row)',
    Appearance.glass when run.panes.length == 1 => 'Glass',
    Appearance.glass when run.level == Level.siphon =>
      column == run.exitLeft ? 'Left glass' : 'Right glass',
    Appearance.glass => 'Glass ($column, $row)',
    Appearance.timber when run.fuel.length == 1 => 'Timber',
    Appearance.timber when run.level == Level.firstLight =>
      '${const ['Left', 'Middle', 'Right'][column - 1]} timber',
    Appearance.timber => 'Timber ($column, $row)',
    final a =>
      '${a.name[0].toUpperCase()}${a.name.substring(1)} ($column, $row)',
  },
  Parcel(:final buoyant, :final id) => '${buoyant ? 'Smoke' : 'Ash'} $id',
  Deposit(:final column, :final row) => 'Ash pile ($column, $row)',
  (int x, int y) when run.level.spark =>
    '${run.circuit!.fixed[item]!.label} ($x, $y)',
  (int x, int y) =>
    run.slip.containsKey(item) ? 'Polished basalt ($x, $y)' : 'Stone ($x, $y)',
  Landmark.stone when run.level.lodestone => 'Magnetite wall',
  Landmark.stone => run.level.gale ? 'Pumice wall' : 'Stone',
  Landmark.exit => 'Exit',
  Spell() => 'Glyph',
  _ => throw ArgumentError.value(item),
};

String airReading(int units) {
  if (units == 0) return '0';
  if (units == quanta) return '100';
  return '${(100 * units / quanta).round().clamp(1, 99)}';
}

/// Preserve the distinction between an empty resource and a trace of it.
String amount(double value) =>
    value > 0 && value < .5 ? '<1' : '${value.round()}';

// The overview is rebuilt during playback. Compute the longer breakdown
// only while the user has the details sheet open.
typedef Readings = Map<String, String>;

class Inspection {
  Inspection(String state, this.metrics, {this.details, this.heat})
    : states = [state];
  const Inspection.states(this.states, this.metrics, {this.details, this.heat});

  final List<String> states;
  String get state => states.join(', ');
  final Readings metrics;
  final Map<String, Readings> Function()? details, heat;
}

String _heat(int value) => amount(value / quanta);

// A Flame Take pulse is smaller than one whole unit. Keep the overview
// rounded and show tenths in the glyph breakdown.
String glyphHeat(int value) {
  final units = value / quanta;
  if (units == 0) return '0';
  if (units < .05) return '<0.1';
  final text = units.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

String _energy(double units) {
  if (units >= 0) return amount(units);
  if (units > -.5) return '>−1';
  return '−${amount(-units)}';
}

String _change(int value, {bool glyph = false}) {
  if (value == 0) return '0';
  return '${value < 0 ? '−' : '+'}${glyph ? glyphHeat(value.abs()) : _heat(value.abs())}';
}

String _cell(num x, num y) => '(${x.floor()}, ${y.floor()})';
String _percent(double value) => '${amount(value * 100)}%';

// Keep small water measures legible even below one percent of a cell.
String _volume(double value) {
  if (value == 0) return '0';
  if (value >= 1) return '${amount(value)} ${value == 1 ? 'cell' : 'cells'}';
  final parts = (1 / value).round();
  return 1 / parts == value ? '1/$parts cell' : _percent(value);
}

Readings _motion(double vx, double vy) => {
  'Horizontal': '${(vx * 100).round()}%/s',
  'Vertical': '${(vy * 100).round()}%/s',
};

/// Resolve the original selection again each step, including when a grain
/// lands in a pile or a pile loses its support.
Object? trackedItem(Object? selection) => switch (selection) {
  Parcel(:final deposit?) => deposit,
  Deposit pile => pile.firstGrain.deposit ?? pile.firstGrain,
  _ => selection,
};

Inspection inspectItem(Attempt run, Object item, {bool allProperties = false}) {
  const overview = [
    Property.loose,
    Property.heavy,
    Property.pressurized,
    Property.refillable,
    Property.liquid,
    Property.flammable,
    Property.electrical,
    Property.wet,
    Property.wetFlammable,
    Property.looseWet,
    Property.looseElectrical,
    Property.saturated,
    Property.soluble,
    Property.solutionSaturated,
    Property.hot,
    Property.spillable,
  ];
  List<String> stateOf(Object subject, List<String> states) => {
    ...states,
    if (subject is Body && run.bondFor(subject) != null) 'Bound',
    for (final property in allProperties ? Property.values : overview)
      if (property != Property.looseOrHeavy &&
          run.hasProperty(subject, property))
        property.label,
  }.toList();

  if (run.magnet case final field?) {
    if (item is Attempt) {
      return Inspection(run.speed == 0 ? 'At rest' : 'Moving', {
        'Capacity': '${run.capacity}',
        if (run.bonds.isNotEmpty) 'Bonds': '${run.bonds.length}',
        'Pulse': amount(run.reserve),
        'Cargo': run.carriedMass.toStringAsFixed(2),
        'Cell': _cell(run.x, run.y),
      });
    }
    if (item case (int x, int y) when field.hasPart((x, y))) {
      return Inspection.states(stateOf(item, [field.label((x, y))]), {
        'Cell': _cell(x, y),
        if (field.pickups.containsKey(item))
          'Signal': field.fired.contains(item) ? 'Sent' : 'Ready'
        else
          'Pulse': '${airReading((field.fill((x, y)) * quanta).round())}%',
      });
    }
    if (item is Body && field.responds(item)) {
      return Inspection.states(
        stateOf(item, [field.striped(item) ? 'Permanent magnet' : 'Iron']),
        {
          'Mass': item.movingMass.toStringAsFixed(2),
          'Water': _volume(item.boundWater),
          'Cell': _cell(item.column, item.row),
        },
      );
    }
  }
  if (run.gale case final wind?) {
    if (item is Attempt) {
      return Inspection(run.speed == 0 ? 'At rest' : 'Moving', {
        'Capacity': '${run.capacity}',
        if (run.bonds.isNotEmpty) 'Bonds': '${run.bonds.length}',
        'Air': amount(run.reserve),
        'Cargo': run.carriedMass.toStringAsFixed(2),
        'Cell': _cell(run.x, run.y),
      });
    }
    if (wind.tanks[item] case final tank?) {
      return Inspection.states(
        stateOf(item, [
          tank.vent ? 'Vent' : 'Sealed',
          if (tank.blowing) 'Blowing',
        ]),
        {
          'Air': '${airReading(tank.air)}%',
          if (tank.vent) 'Lift left': '${(tank.fill * 3).toStringAsFixed(2)} s',
        },
      );
    }
    if (item is Body &&
        (run.appearance(item) == Appearance.seed ||
            run.appearance(item) == Appearance.waxedSeed)) {
      return Inspection.states(
        stateOf(item, [item.porous ? 'Porous' : 'Waxed']),
        {
          'Mass': item.movingMass.toStringAsFixed(2),
          'Water': _volume(item.boundWater),
          'Cell': _cell(item.column, item.row),
        },
      );
    }
  }
  if (run.circuit case final circuit?) {
    if (item is Attempt) {
      return Inspection(run.speed == 0 ? 'At rest' : 'Moving', {
        'Capacity': '${run.capacity}',
        if (run.bonds.isNotEmpty) 'Bonds': '${run.bonds.length}',
        'Charge': amount(run.reserve),
        'Speed': '${_percent(run.speed)}/s',
        'Cell': _cell(run.x, run.y),
      });
    }
    if (circuit.materialOf(item) case final material?) {
      final cell = item is Body ? (item.column, item.row) : item as (int, int);
      return Inspection.states(
        stateOf(item, [
          'Solid',
          if (item is! Body || run.attached(item)) 'Fixed',
          if (circuit.sockets.containsKey(cell)) 'Flexible',
          if (material.verticalOnly &&
              circuit.contacts.touches(cell, (cell.$1, cell.$2 - 1)) &&
              circuit.contacts.touches(cell, (cell.$1, cell.$2 + 1)))
            'Bridging',
          if (circuit.desert?.cracked.contains(item) == true) 'Cracked',
          if (circuit.desert?.fused.contains(item) == true) 'Fused',
          if (circuit.desert?.cooling.containsKey(item) == true) 'Soft',
          if (run.hasProperty(cell, Property.wet)) 'Wet',
          if (!run.hasProperty(item, Property.electrical)) 'Insulated',
          if (material.verticalOnly) 'Vertical pads',

          for (final p in [
            Property.loose,
            Property.porous,
            Property.capillary,
            Property.soluble,
            Property.heavy,
            Property.electrical,
            Property.chargeable,
            Property.charged,
          ])
            if (run.hasProperty(item, p)) p.label,
        ]),
        {
          'Cell': '${cell.$1}, ${cell.$2}',
          if (circuit.sockets[cell] case final reed?) ...{
            'Contact': circuit.seated(cell) ? 'Touching' : 'Separated',
            'Wind beat': '${circuit.windPhase + 1} / ${Gust.period}',
            'Gust': reed.gust.sheltered
                ? 'Blocked'
                : reed.gust.first > reed.gust.last
                ? '${reed.gust.first + 1}–${Gust.period}, 1–${reed.gust.last + 1}'
                : '${reed.gust.first + 1}–${reed.gust.last + 1}',
          },
          if (material == SparkMaterial.east || material == SparkMaterial.west)
            'Pulse': material == SparkMaterial.east
                ? 'Right only'
                : 'Left only',
          if (material == SparkMaterial.high)
            'Seat': circuit.conducts(cell) ? 'Bridging' : 'Empty',
          if (material == SparkMaterial.coil)
            'Shutter': circuit.coils[cell]!.solid ? 'Closed' : 'Open',
          if (item is Body) 'Mass': item.mass.toStringAsFixed(2),
          if (circuit.desert?.trays[cell] case final amount?)
            'Petrol': '$amount/8 (closes at 2/8)',
          if (circuit.desert?.expansion[cell] case final heat?)
            'Strip': switch (heat) {
              0 => 'Cold',
              3 => 'Bridging',
              _ => 'Expanding',
            },
          if (material == SparkMaterial.ceramic ||
              material == SparkMaterial.sleeve)
            'Cracks at': '1.5 cells/s',
          if (circuit.desert?.cooling[item] case final beats?)
            'Cooling': '$beats beats',
          if (circuit.pads[cell] case final pad?) ...{
            if (pad.material == SparkMaterial.blend) 'Oil': '2/8 (separate)',
            if (pad.cylinder) 'Contact': pad.raised ? 'Raised' : 'Lowered',
            if (pad.material == SparkMaterial.sealed) 'Lifts at': '5/8 water',
            if (pad.material == SparkMaterial.flooded) 'Sinks at': '4/8 water',
            if (pad.material == SparkMaterial.stop)
              'Solid salt':
                  '${(pad.stopUnits / ReefPad.drip).toStringAsFixed(1)}/8',
            'Water': '${pad.waterUnits ~/ ReefPad.drip}/8',
            'Salt': '${(100 * pad.saturation).toStringAsFixed(1)}%',
            if (pad.exposed) 'Conducts at': '≥ 2/8 water and ≥ 25% salt',
          },
          if (run.hasProperty(item, Property.electrical))
            'Reachable cells': '${circuit.contacts.component(cell).length}',
        },
      );
    }
  }

  Map<String, Readings> exchange(ThermalCell cell) {
    // Two slots can undo each other. Total before rounding any individual cast.
    var added = 0, removed = 0;
    final slots = <String, String>{};
    for (final cast in run.casts) {
      final change = cast.delta(cell);
      if (change == 0) continue;
      if (change > 0) {
        added += change;
      } else {
        removed -= change;
      }
      slots['Glyph ${run.instructions.indexOf(cast.rule) + 1}'] = _change(
        change,
        glyph: true,
      );
    }
    return {
      'Glyphs this beat': {
        'Heat added': glyphHeat(added),
        'Heat removed': glyphHeat(removed),
        'Net change': _change(added - removed, glyph: true),
      },
      if (slots.isNotEmpty) 'By glyph this beat': slots,
      'Net heat since start': {
        'Contact with neighbours': _change(cell.conducted),
        if (cell is HeatSource) 'Glyphs': _change(-cell.supplied),
      },
    };
  }

  switch (item) {
    case AirCell cell:
      final moisture = run.moistureOf(cell);
      final state = moisture > 0
          ? 'Wet'
          : run.openAir(cell.column, cell.row)
          ? 'Dry'
          : 'Occupied';
      return Inspection(
        state,
        {
          'Vapour': _percent(moisture),
          'Column': '${cell.column}',
          'Row': '${cell.row}',
        },
        heat: () => {
          'Nib since start': {
            'Heat spent evaporating water': _heat(run.evaporationHeat),
          },
        },
      );
    case Attempt():
      return Inspection(
        run.stallReason == StallReason.frozen
            ? 'Frozen in place'
            : run.chilling != null
            ? 'Freezing'
            : run.cargo != null
            ? 'Carrying ${run.cargo!.mass.toStringAsFixed(2)}'
            : run.carriedMass > 0
            ? 'Carrying slag'
            : run.speed == 0
            ? 'At rest'
            : 'Moving',
        {
          if (run.frost)
            'Cold now': amount(run.reserve)
          else
            'Heat now': amount(run.heat),
          'Capacity': '${run.capacity}',
          if (run.bonds.isNotEmpty) 'Bonds': '${run.bonds.length}',
          'Speed': '${_percent(run.speed)}/s',
        },
        details: () => {
          'Position': {
            'Cell': _cell(run.x, run.y),
            if (run.immersion > 0)
              'Beats in this water cell': '${run.immersion}',
          },
          'Motion (% of a cell per second)': _motion(run.vx, run.velocity),
          'Body': {
            'Mass': '1',
            'Slag mass': amount(run.carriedMass - (run.cargo?.mass ?? 0)),
            'Cargo mass': run.cargo?.mass.toStringAsFixed(2) ?? '0',
            'Radius': '${_percent(HeatEngine.radius)} of a cell',
          },
        },
        heat: () => {
          if (run.frost)
            'Cold since start': {
              'Give glyphs': _heat(run.given),
              'Take glyphs': _heat(run.taken),
              'Spent in water': _heat(run.waterContactHeat),
              if (run.boundCost > 0) 'Bind': _heat(run.boundCost),
              'Recovery': amount(run.recoveredHeat),
            },
          'Heat gained since start': {
            if (!run.frost) 'Recovery': amount(run.recoveredHeat),
            if (!run.frost) 'Take glyphs': glyphHeat(run.taken),
            if (run.frost) 'Giving cold': _heat(run.given),
            if (run.frost) 'Water contact': _heat(run.waterContactHeat),
            'From slag': _heat(run.contactHeat),
          },
          'Heat spent since start': {
            if (run.frost)
              'Taking cold': _heat(run.taken)
            else
              'Give glyphs': _heat(run.given),
            if (!run.frost && run.boundCost > 0) 'Bind': _heat(run.boundCost),
            'Evaporation': _heat(run.evaporationHeat),
            'Total spent': amount(run.spentHeat),
          },
        },
      );
    case HeatSource source:
      final pool = run.connectedTo(source);
      return Inspection.states(
        stateOf(source, [
          source.falling
              ? source.molten
                    ? 'Flowing'
                    : 'Falling'
              : source.isLava && !source.molten
              ? 'Solid rock'
              : source.heat == 0
              ? 'Cooled'
              : 'In place',
        ]),
        {
          'Thermal energy': _energy(source.heat / quanta),
          'Capacity': _heat(source.supply),
          if (source.isLava) 'Hardens at': _percent(HeatSource.cutoff),
          'Starting energy': _energy(source.initialHeat / quanta),
        },
        details: () => {
          if (pool.length > 1)
            'Lava pool': {
              'Connected squares': '${pool.length}',
              'Total energy': _energy(
                pool.fold<int>(0, (n, s) => n + s.heat) / quanta,
              ),
            },
          'Source': {
            'Cell': _cell(source.column, source.row),
            if (source.conductive) 'Conductivity': '${source.conductivity}×',
          },
        },
        heat: () => exchange(source),
      );
    case Body body:
      final flow = run.flows.where((f) => f.parent == body).firstOrNull;
      if (flow != null) {
        final state = flow.settled
            ? 'Settled'
            : flow.coating
            ? 'Coating Nib'
            : 'Falling';
        return Inspection.states(
          stateOf(flow, [state]),
          {
            'Thermal energy': _energy(flow.heat / quanta),
            'Still molten': _percent(flow.mobile ? flow.liquid : 0),
            'Cell': _cell(flow.x, flow.y),
          },
          heat: () => {
            'Heat released': {
              'To Nib': _heat(flow.returned),
              'To ice': _heat(flow.toIce),
              'To water': _heat(flow.toWater),
            },
            ...exchange(body),
          },
        );
      }
      final water = body.property == Property.liquid;
      final fuel = body.property == Property.flammable;
      final loose = run.hasProperty(body, Property.loose);
      final porous = run.hasProperty(body, Property.porous);
      final drying = porous && body.boundWater > 0;
      final state = [
        if (loose && !body.hangs) Property.loose.label,
        if (body.divisible) 'Divisible',
        if (run.hasProperty(body, Property.heavy)) 'Heavy',
        if (body.falling) 'Falling',
        if (body.rising) 'Rising',
        if (water) ...[
          if (body.iceDepth > 0) 'Partly frozen',
          if (body.inPlace) 'Liquid' else 'Dry bed',
          if (run.canPass(body)) 'Passable' else 'Blocked',
        ] else if (fuel) ...[
          if (!body.solid)
            'Spent'
          else if (body.lit)
            'Burning'
          else if (run.hasProperty(body, Property.flammable))
            'Flammable',
          if (run.hasProperty(body, Property.needsCeiling))
            loose ? Property.loose.label : 'Hanging',
        ] else if (body.property == Property.meltable) ...[
          if (body.full) 'Melted' else 'Meltable',
        ],
        if (porous) Property.porous.label,
      ];
      final ice = body.property == Property.meltable && body.meltsToWater;
      final current = _energy(body.thermalEnergy / quanta);
      final limit = _heat(body.heatLimit);
      return Inspection.states(
        stateOf(body, state),
        {
          'Thermal energy': current,
          if (water || ice && body.heat > 0)
            'Available heat': _energy(run.transferableHeat(body) / quanta),
          if (body.soluble)
            'Binder left': _volume(body.binderUnits / Body.waterLatent),
          if (body.soluteUnits > 0 && body.waterUnits == 0)
            'Dry residue': _volume(body.solute)
          else if (body.soluteUnits > 0 ||
              run.level.hasSolution && water && body.inPlace)
            'Solution saturation': _percent(body.saturation),
          if (body.soluble)
            'Dissolved': _percent(
              1 - body.binderUnits / body.initialBinderUnits,
            )
          else if (body.property == Property.loose) ...{
            'Mass': body.mass.toStringAsFixed(2),
            'Volume': body.bulk.toStringAsFixed(2),
          } else if (porous) ...{
            'Pores filled': _percent(body.boundWater / body.poreCapacity),
            if (body.seep > 0) 'Drip per beat': _volume(body.seep),
            if (fuel) ...{
              if (drying)
                'Heat to dry': _heat(body.dryingCost)
              else
                'Ignites at': limit,
            },
            if (body.free)
              'Mass': body.movingMass.toStringAsFixed(2)
            else if (body.swelling > 0)
              'Side gap': _percent(1 - body.faceWidth)
            else if (body.capillary)
              'Flow': 'Along fibres'
            else
              'Passable': body.passable ? 'Yes' : 'No',
          } else ...{
            if (water) ...{
              'Water depth': _percent(body.liquidDepth),
              'Ice depth': _percent(body.iceDepth),
              if (body.iceDepth > 0)
                'Heat to thaw': _energy(body.iceDepth * Body.fusion / quanta),
            } else if (fuel) ...{
              'Ignites at': limit,
              'Fuel left': _percent(body.fraction),
            } else ...{
              'Melts at': ice ? '0' : limit,
              'Heat needed': _energy(body.headroom / quanta),
            },
          },
        },
        details: () => {
          if (body.soluble ||
              body.soluteUnits > 0 ||
              run.level.hasSolution && water)
            'Solution': {
              if (body.soluble)
                'Dissolves per beat in fresh water': _volume(body.solubility),
              if (body.waterUnits > 0)
                'Can dissolve': _volume(body.solventUnits / Body.waterLatent),
              if (water)
                'Freezable': _volume(body.volumeFor(body.freezableUnits)),
            },
          if (water)
            'Connected water': {
              'Connected squares': '${body.basin.length}',
              'Liquid volume': _volume(
                body.basin.fold<double>(0, (n, c) => n + c.liquidDepth),
              ),
              if (body.displaced > 0)
                'Water displaced here': _volume(body.displaced),
            },
          if (fuel && body.solid)
            'Fuel': {
              'Connected squares': '${run.connectedTo(body).length}',
              'Burning squares':
                  '${run.connectedTo(body).whereType<Body>().where((b) => b.lit).length}',
            },
          if (porous)
            'Water': {
              'Pore capacity': _volume(body.poreCapacity),
              'Absorbed per beat': body.absorbent
                  ? _volume(body.absorptionRate)
                  : 'None',
              'Through fibres per beat': body.capillary
                  ? _volume(body.capillaryRate)
                  : 'None',
            },
          'Material': {
            'Cell': _cell(body.column, body.row),
            if (body.solid)
              'Attachment': loose ? Property.loose.label : 'Fixed',
            if (fuel) ...{
              'State': !body.solid
                  ? 'Spent'
                  : body.lit
                  ? 'Burning'
                  : 'Unlit',
              'Mass': body.free
                  ? body.movingMass.toStringAsFixed(2)
                  : amount(body.movingMass),
              'Fuel energy': _energy(body.energy),
            },
            if (body.property == Property.meltable)
              'State': body.full ? 'Melted' : 'Solid',
            if (body.conductive) 'Conductivity': '${body.conductivity}×',
          },
        },
        heat: () => {
          ...exchange(body),
          if (water)
            'Water and ice': {
              'Heat stored in the bed': _heat(body.bedHeat),
              'Heat used for evaporation': _heat(body.vaporised),
              if (body.inPlace)
                (body.iceDepth > 0
                    ? 'Heat to thaw and evaporate'
                    : 'Heat to evaporate'): _heat(
                  body.headroom,
                ),
            },
          if (porous)
            'Material': {
              'Thermal energy': current,
              if (fuel) 'Ignites at': limit,
              if (drying) 'Heat to dry': _heat(body.dryingCost),
            },
        },
      );
    case Deposit():
      final surface = [...run.bodies, ...run.sources]
          .where(
            (b) =>
                b.column == item.column &&
                b.top == item.row + 1 &&
                run.hasProperty(b, Property.supportsDeposits),
          )
          .firstOrNull;
      final resting = switch (surface) {
        Body() => 'On ${run.appearance(surface).name}',
        HeatSource() when run.isCopper(surface) => 'On copper',
        HeatSource() => run.isIron(surface) ? 'On iron' : 'On lava',
        null => 'Settled',
      };
      return Inspection(resting, {
        'Grains': '${item.grains}',
        'Mass': amount(item.mass),
        'Thermal energy': _energy(item.energy),
      });
    case Parcel():
      final state = switch (item) {
        _ when !run.particles.contains(item) => 'Exported',
        Parcel(buoyant: true, vy: < 0) => 'Rising',
        Parcel(buoyant: true, vx: 0) => 'Trapped',
        Parcel(buoyant: true) => 'Drifting',
        Parcel(touched: true) => 'Hit Nib',
        _ => 'Falling',
      };
      return Inspection(
        state,
        {
          'Cell': _cell(item.x, item.y),
          'Mass': amount(item.mass),
          'Thermal energy': _energy(item.energy),
        },
        details: () => {
          'Motion (% of a cell per second)': _motion(item.vx, item.vy),
        },
      );
    case (int x, int y):
      return Inspection.states(
        const ['Solid', 'Fixed', 'Heavy'],
        {
          'Cell': '$x, $y',
          if (run.slip[(x, y)] case final slip?) 'Braking': _percent(slip),
        },
      );
    case Landmark.stone:
      return Inspection.states(
        const ['Solid', 'Fixed', 'Heavy'],
        {
          'Grid': '${run.grid.first.length} × ${run.grid.length}',
          'Seed': '${run.level.seed}',
          'Restitution': '65%',
        },
      );
    case Landmark.exit:
      if (run.outlets.isNotEmpty) {
        return Inspection(
          run.clear ? 'Clear' : 'Blocked',
          {
            'Openings': '${run.outlets.length}',
            if (run.plan is CampaignRoom)
              'Open': '${run.outlets.where(run.outletOpen).length}',
            'Mass escaped': amount(run.exportedMass),
            'Heat escaped': amount(run.exportedEnergy),
          },
          details: () => {
            'Exits': {
              for (final p in run.outlets)
                if (run.plan case CampaignRoom room)
                  room.passage(p)!.label: run.outletOpen(p) ? 'Open' : 'Blocked'
                else
                  '${p.x}, ${p.y}': p.dx < 0
                      ? 'Left'
                      : p.dx > 0
                      ? 'Right'
                      : p.dy > 0
                      ? 'Down'
                      : 'Up',
            },
          },
        );
      }
      final columns = [
        for (var x = 0; x < run.grid.first.length; x++)
          if (run.isOutlet(x)) x,
      ].join(', ');
      return Inspection(
        run.clear ? 'Clear' : 'Blocked',
        {
          'Columns': columns,
          'Mass escaped': amount(run.exportedMass),
          'Heat escaped': amount(run.exportedEnergy),
        },
        details: () => {
          'Opening': {'Row': '0'},
        },
      );
    case Spell():
      return Inspection(
        'This tick',
        {
          'Slots': '${run.marks.length}',
          'Casts': '${run.casts.length + run.interactions.length}',
          if (run.magnet != null)
            'Pulse': amount(run.reserve)
          else if (run.gale != null)
            'Air': amount(run.reserve)
          else if (run.circuit != null) ...{
            'Charge taken':
                '${(Circuit.pulseCost ~/ quanta) * run.interactions.keys.where((r) => r.action == HeatAction.take).length}',
            'Charge given':
                '${(Circuit.pulseCost ~/ quanta) * run.interactions.keys.where((r) => r.action == HeatAction.give).length}',
          } else if (run.frost) ...{
            'Cold moved': _heat(
              run.casts
                  .where((c) => c.donor == null)
                  .fold<int>(0, (n, c) => n + c.amount),
            ),
            'Heat transferred': _heat(
              run.casts
                  .where((c) => c.donor != null)
                  .fold<int>(0, (n, c) => n + c.amount),
            ),
          } else
            'Heat moved': glyphHeat(run.pulseCost),
        },
        details: () => {
          for (final (index, mark) in run.marks.indexed)
            'Glyph ${index + 1}': _slot(run, index, mark),
        },
      );
    default:
      throw ArgumentError.value(item);
  }
}

Readings _slot(Attempt run, int index, Inscription mark) {
  final rule = run.instructions[index];
  final cast = run.casts.where((c) => c.rule == rule).firstOrNull;
  return {
    'Instruction': mark.label,
    if (rule != null &&
        (rule.action is PhysicalAction ||
            run.level.form.usesStores ||
            rule.target == Property.chargeable ||
            rule.target == Property.charged)) ...{
      'This tick': run.waitingRule == rule
          ? '${run.beatsLeft} beats left'
          : run.interactions.containsKey(rule)
          ? 'Active'
          : 'Idle',
    } else if (rule != null) ...{
      'Reach': rule.reach == Spell.nearby
          ? '3 × 3'
          : rule.range == 1
          ? 'Adjacent'
          : '${rule.range} cells',
      if (cast == null)
        'This tick': 'No transfer'
      else ...{
        if (cast.donor case final donor?)
          nameOf(run, donor): _change(-cast.amount, glyph: true)
        else
          (run.frost ? 'Nib’s cold' : 'Nib'): _change(
            -cast.coreCost,
            glyph: true,
          ),
        for (final entry in cast.transfers.entries)
          nameOf(run, entry.key): _change(
            run.frost && cast.donor == null ? -entry.value : entry.value,
            glyph: true,
          ),
      },
    },
  };
}
