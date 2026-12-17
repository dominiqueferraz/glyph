import 'shaft.dart';

enum Landmark { stone, exit }

String nameOf(Attempt run, Object item) => switch (item) {
  Attempt() => run.frost ? 'Frost Pip' : 'Pip',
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
  Body(:final column, :final row) => switch (run.appearance(item)) {
    Appearance.water when run.level == Level.siphon =>
      '${const ['Left', 'Middle', 'Right'][run.waters.indexOf(item)]} water',
    Appearance.braid => 'Cork braid ($column, $row)',
    Appearance.flax => 'Flax thread ($column, $row)',
    Appearance.resin => 'Resin knot ($column, $row)',
    Appearance.wick => 'Lamp wick ($column, $row)',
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
  (int x, int y) => 'Polished basalt ($x, $y)',
  Landmark.stone => 'Stone',
  Landmark.exit => 'Exit',
  Spell() => 'Glyph',
  _ => throw ArgumentError.value(item),
};

/// Preserve the distinction between an empty resource and a trace of it.
String amount(double value) =>
    value > 0 && value < .5 ? '<1' : '${value.round()}';

// The overview is rebuilt during playback. Compute the longer breakdown
// only while the user has the details sheet open.
typedef Readings = Map<String, String>;

class Inspection {
  const Inspection(this.state, this.metrics, [this.details]);

  final String state;
  final Readings metrics;
  final Map<String, Readings> Function()? details;
}

String _heat(int value) => amount(value / quanta);

String _change(int value) {
  if (value == 0) return '0';
  return '${value < 0 ? '−' : '+'}${_heat(value.abs())}';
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

Inspection inspectItem(Attempt run, Object item) {
  String stateOf(Object subject, String state) => [
    state,
    for (final property in [
      Property.wet,
      Property.saturated,
      Property.hot,
      Property.spillable,
    ])
      if (run.hasProperty(subject, property)) property.label,
  ].join(' · ');

  Map<String, Readings> exchange(ThermalCell cell) => {
    'Heat this tick': {
      'Net from glyphs': _change(run.glyphDelta(cell)),
      for (final cast in run.casts)
        if (cast.delta(cell) != 0)
          'Glyph ${run.instructions.indexOf(cast.rule) + 1}': _change(
            cast.delta(cell),
          ),
    },
    'Net heat since start': {
      'Contact with neighbours': _change(cell.conducted),
      if (cell is HeatSource) 'Glyphs': _change(-cell.supplied),
    },
  };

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
        () => {
          'Pip since start': {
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
          'Heat': '${amount(run.heat)}/${run.capacity}',
          'Cell': _cell(run.x, run.y),
          if (run.immersion > 0) 'Beats in water cell': '${run.immersion}',
          'Speed': '${_percent(run.speed)}/s',
        },
        () => {
          'Motion · % of a cell per second': _motion(run.vx, run.velocity),
          'Body': {
            'Mass': '1',
            'Slag load': amount(run.carriedMass - (run.cargo?.mass ?? 0)),
            'Cargo': run.cargo?.mass.toStringAsFixed(2) ?? '0',
            'Radius': '${_percent(HeatEngine.radius)} of a cell',
          },
          'Heat since start': {
            'Spent': amount(run.spentHeat),
            'Evaporation': _heat(run.evaporationHeat),
            'Recovered': amount(run.recoveredHeat),
            'Taken by glyph': _heat(run.taken),
            if (run.frost) 'From water contact': _heat(run.waterContactHeat),
            'Returned by slag': _heat(run.contactHeat),
          },
        },
      );
    case HeatSource source:
      final pool = run.connectedTo(source);
      return Inspection(
        stateOf(
          source,
          source.falling
              ? source.isLava
                    ? 'Flowing'
                    : 'Falling'
              : source.heat == 0
              ? 'Cooled'
              : 'In place',
        ),
        {
          'Heat left': _heat(source.remaining),
          'Capacity': _heat(source.supply),
          'Glyph net': _change(run.glyphDelta(source)),
        },
        () => {
          if (pool.length > 1)
            'Lava pool': {
              'Connected squares': '${pool.length}',
              'Heat left': _heat(pool.fold<int>(0, (n, s) => n + s.heat)),
            },
          'Source': {
            'Cell': _cell(source.column, source.row),
            'Initial heat': _heat(source.initialHeat),
            if (source.conductive) 'Conductivity': '${source.conductivity}×',
          },
          ...exchange(source),
        },
      );
    case Body body:
      final flow = run.flows.where((f) => f.parent == body).firstOrNull;
      if (flow != null) {
        final state = flow.settled
            ? 'Settled'
            : flow.coating
            ? 'Coating Pip'
            : 'Falling';
        return Inspection(
          stateOf(flow, state),
          {
            'Heat left': _heat(flow.heat),
            'Molten': _percent(flow.liquid),
            'Cell': _cell(flow.x, flow.y),
          },
          () => {
            'Heat released': {
              'To Pip': _heat(flow.returned),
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
          else
            'Flammable',
          if (run.hasProperty(body, Property.needsCeiling))
            loose ? Property.loose.label : 'Hanging',
        ] else if (body.property == Property.meltable) ...[
          if (body.full) 'Melted' else 'Meltable',
        ],
        if (porous) Property.porous.label,
      ].join(' · ');
      final received =
          '${_heat(body.received - body.returned)}/${_heat(body.heatLimit - body.missing)}';
      return Inspection(
        stateOf(body, state),
        {
          if (body.property == Property.loose) ...{
            'Mass': body.mass.toStringAsFixed(2),
            'Volume': body.bulk.toStringAsFixed(2),
          } else if (porous) ...{
            'Pores': _percent(body.boundWater / body.poreCapacity),
            if (fuel)
              if (drying)
                'Heat to dry': _heat(body.dryingCost)
              else
                'Heat in': received
            else if (body.free)
              'Mass': body.movingMass.toStringAsFixed(2)
            else if (body.swelling > 0)
              'Side gap': _percent(1 - body.faceWidth)
            else if (body.capillary)
              'Flow': 'Along fibres'
            else
              'Passable': body.passable ? 'Yes' : 'No',
          } else ...{
            'Heat in': received,
            if (body.iceDepth > 0) 'Ice': _percent(body.iceDepth),
            if (water && body.iceDepth > 0)
              'Liquid': _percent(body.liquidDepth)
            else if (water)
              'Pool': _percent(body.liquidDepth)
            else if (fuel)
              'Fuel': _percent(body.fraction)
            else
              'To melt': _heat(body.headroom),
          },
          'Glyph net': _change(run.glyphDelta(body)),
        },
        () => {
          if (water)
            'Connected water': {
              'Squares': '${body.basin.length}',
              'Liquid volume': _volume(
                body.basin.fold<double>(0, (n, c) => n + c.liquidDepth),
              ),
              if (body.displaced > 0) 'Displaced here': _volume(body.displaced),
            },
          if (fuel && body.solid)
            'Fuel': {
              'Connected squares': '${run.connectedTo(body).length}',
              'Burning':
                  '${run.connectedTo(body).whereType<Body>().where((b) => b.lit).length}',
            },
          if (porous)
            'Water': {
              'Pore capacity': _volume(body.poreCapacity),
              'Pool uptake per beat': body.absorbent
                  ? _volume(body.absorptionRate)
                  : 'None',
              'Fibre flow per beat': body.capillary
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
              'Mass': amount(body.fraction * body.mass),
              'Energy': amount(body.energy),
            },
            if (drying) 'Heat in': received,
            if (water) 'Stored in bed': _heat(body.bedHeat),
            if (!water && !fuel) 'State': body.full ? 'Melted' : 'Solid',
            if (body.conductive) 'Conductivity': '${body.conductivity}×',
            'Usable heat': _heat(body.heat),
          },
          ...exchange(body),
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
        'Heat': amount(item.energy),
      });
    case Parcel():
      final state = switch (item) {
        _ when !run.particles.contains(item) => 'Exported',
        Parcel(buoyant: true, vy: < 0) => 'Rising',
        Parcel(buoyant: true, vx: 0) => 'Trapped',
        Parcel(buoyant: true) => 'Drifting',
        Parcel(touched: true) => 'Hit Pip',
        _ => 'Falling',
      };
      return Inspection(state, {
        'Cell': _cell(item.x, item.y),
        'Mass': amount(item.mass),
        'Heat': amount(item.energy),
      }, () => {'Motion · % of a cell per second': _motion(item.vx, item.vy)});
    case (int x, int y):
      return Inspection('Solid · Fixed · Heavy', {
        'Cell': '$x, $y',
        'Braking': _percent(run.slip[(x, y)]!),
      });
    case Landmark.stone:
      return Inspection('Solid · Fixed · Heavy', {
        'Grid': '${run.grid.first.length} × ${run.grid.length}',
        'Seed': '${run.level.seed}',
        'Restitution': '65%',
      });
    case Landmark.exit:
      if (run.outlets.isNotEmpty) {
        return Inspection(
          run.clear ? 'Clear' : 'Blocked',
          {
            'Openings': '${run.outlets.length}',
            'Mass out': amount(run.exportedMass),
            'Heat out': amount(run.exportedEnergy),
          },
          () => {
            'Exits': {
              for (final p in run.outlets)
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
      final openings = RegExp(r'[^#]+').allMatches(run.grid.first);
      final columns = openings.length == 1
          ? '${run.exitLeft}–${run.exitRight}'
          : openings.map((span) => span.start).join(', ');
      return Inspection(
        run.clear ? 'Clear' : 'Blocked',
        {
          'Columns': columns,
          'Mass out': amount(run.exportedMass),
          'Heat out': amount(run.exportedEnergy),
        },
        () => {
          'Opening': {'Row': '0'},
        },
      );
    case Spell():
      return Inspection(
        'This tick',
        {
          'Slots': '${run.marks.length}',
          'Casts': '${run.casts.length + run.interactions.length}',
          'Heat moved': _heat(run.pulseCost),
        },
        () => {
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
    if (rule != null && rule.action is PhysicalAction) ...{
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
        'This tick': run.coreLimited.contains(rule)
            ? rule.action == HeatAction.take
                  ? 'Storage full'
                  : 'Storage empty'
            : 'No transfer'
      else ...{
        if (cast.donor case final donor?)
          nameOf(run, donor): _change(-cast.amount)
        else
          'Pip': _change(-cast.coreCost),
        for (final entry in cast.transfers.entries)
          nameOf(run, entry.key): _change(entry.value),
      },
    },
  };
}
