import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'shaft.dart';

enum Speed {
  quarter(1, '¼×'),
  half(2, '½×'),
  normal(4, '1×'),
  doubleTime(8, '2×'),
  quadruple(16, '4×');

  const Speed(this.quarters, this.label);
  final int quarters;
  final String label;

  Speed get next => values[(index + 1) % values.length];
}

enum Landmark { stone, exit }

String nameOf(Attempt run, Object item) => switch (item) {
  Attempt() => 'Pip',
  AirCell cell => 'Air (${cell.column}, ${cell.row})',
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
    Appearance.water => 'Water ($column, $row)',
    Appearance.ice => 'Ice ($column, $row)',
    Appearance.rope => 'Rope ($column, $row)',
    Appearance.moss => 'Moss ($column, $row)',
    Appearance.glass when run.panes.length == 1 => 'Glass',
    Appearance.glass => column == run.exitLeft ? 'Left glass' : 'Right glass',
    Appearance.timber when run.fuel.length == 1 => 'Timber',
    Appearance.timber when run.level == Level.firstLight =>
      '${const ['Left', 'Middle', 'Right'][column - 1]} timber',
    Appearance.timber => 'Timber ($column, $row)',
  },
  Parcel(:final buoyant, :final id) => '${buoyant ? 'Smoke' : 'Ash'} $id',
  Deposit(:final column, :final row) => 'Ash pile ($column, $row)',
  Landmark.stone => 'Stone',
  Landmark.exit => 'Exit',
  Spell() => 'Glyph',
  _ => throw ArgumentError.value(item),
};

/// Preserve the distinction between an empty resource and a trace of it.
String amount(double value) =>
    value > 0 && value < .5 ? '<1' : '${value.round()}';

String _gain(int transfer) {
  final value = amount(transfer.abs() / quanta);
  if (transfer < 0) return '−$value';
  return value == '<1' ? value : '+$value';
}

String _exchange(ThermalCell cell) {
  final net = cell.conducted;
  if (net == 0) return 'No net exchange';
  final units = amount(net.abs() / quanta);
  return net > 0 ? '+$units from neighbours' : '−$units to neighbours';
}

String _motion(double x, double y, double vy) =>
    'Cell (${x.floor()}, ${y.floor()})   ·   vy ${(vy * 100).round()}%/s';

String properties(Attempt run, Object item) {
  final hot = item is Body && run.hasProperty(item, Property.hot)
      ? '   ·   Hot'
      : '';
  final spillable = run.hasProperty(item, Property.spillable)
      ? '   ·   Spillable'
      : '';
  final wet = item is Body && run.hasProperty(item, Property.wet)
      ? '   ·   Wet'
      : '';
  switch (item) {
    case AirCell cell:
      final moisture = run.moistureOf(cell);
      final state = moisture > 0
          ? Property.wet.label
          : run.openAir(cell.column, cell.row)
          ? 'Dry'
          : 'Occupied';
      return '$state   ·   Vapour ${amount(moisture * 100)}% of a cell\n'
          'Heat used by Pip for evaporation   ·   ${amount(run.evaporationHeat / quanta)}';
    case Attempt():
      return 'Heat ${amount(run.heat)}   ·   ${_motion(run.x, run.y, run.velocity)}\n'
          'Mass 1   ·   ${run.carriedMass > 0 ? "Slag load ${amount(run.carriedMass)}" : "Radius ${(HeatEngine.radius * 100).round()}% of a cell"}'
          '${run.evaporationHeat > 0 ? "   ·   Evaporation ${amount(run.evaporationHeat / quanta)}" : ""}';
    case HeatSource source:
      return '${source.falling ? 'Flowing   ·   ' : ''}${source.remaining > 0 ? 'Hot' : 'Cooled'}$spillable   ·   ${amount(source.remaining / quanta)} heat left\n${amount(source.supplied.abs() / quanta)} ${source.supplied < 0 ? 'received' : 'sent'} by glyph  ·  ${_exchange(source)}';
    case Body(property: Property.liquid):
      final state = item.inPlace
          ? '${item.property.label}$wet$hot$spillable'
          : 'Dry bed';
      final stored = item.bedHeat > 0
          ? ' · Bed ${amount(item.bedHeat / quanta)}'
          : '';
      return '$state   ·   ${item.passable ? "Passable" : "Blocked"}   ·   Pool ${((1 - item.gap) * 100).round()}% full · Usable ${amount(item.heat / quanta)}$stored\nHeat in ${amount((item.received - item.returned) / quanta)}/${amount((item.heatLimit - item.missing) / quanta)}   ·   ${_gain(run.glyphDelta(item))} glyph  ·  ${_exchange(item)}';
    case Body(falling: true):
      return 'Falling   ·   ${item.property.label}$hot\nHeat ${amount(item.heat / quanta)}';
    case Body(property: Property.meltable):
      final flow = run.flows.where((f) => f.parent == item).firstOrNull;
      if (flow != null) {
        final state = flow.settled
            ? 'Settled'
            : flow.coating
            ? 'Coating Pip'
            : 'Falling';
        final qualifier = run.hasProperty(flow, Property.spillable)
            ? '   ·   Spillable'
            : '';
        final hot = run.hasProperty(flow, Property.hot) ? '   ·   Hot' : '';
        final transfers = [
          if (flow.returned > 0) '${amount(flow.returned / quanta)} to Pip',
          if (flow.toIce > 0) '${amount(flow.toIce / quanta)} to ice',
          if (flow.toWater > 0) '${amount(flow.toWater / quanta)} to water',
        ];
        final detail = transfers.isEmpty
            ? '${(flow.liquid * 100).round()}% molten'
            : transfers.join(' · ');
        return '$state$hot$qualifier   ·   ${amount(flow.heat / quanta)} heat left\n$detail';
      }
      return '${item.property.label}$wet$hot   ·   ${item.full ? "Melted" : "Solid"}   ·   Heat in ${amount(item.received / quanta)}/${item.heatLimit ~/ quanta}\n${_gain(run.glyphDelta(item))} glyph  ·  ${_exchange(item)}';
    case Body() when item.poreCapacity > 0 && item.boundWater > 0:
      return 'Flammable$wet$hot   ·   Pores ${amount(100 * item.boundWater / item.poreCapacity)}% full\n'
          'Drying needs ${amount(item.dryingCost / quanta)} heat   ·   ${_gain(run.glyphDelta(item))} glyph';
    case Body():
      final state = !item.solid
          ? 'Spent'
          : item.lit
          ? 'Burning'
          : 'Unlit';
      final support = !run.hasProperty(item, Property.needsCeiling)
          ? ''
          : run.attached(item)
          ? ' · Hanging'
          : ' · Loose';
      return '$state$support$wet$hot   ·   Heat in ${amount(item.received / quanta)}/${item.heatLimit ~/ quanta}   ·   ${(item.fraction * 100).round()}% fuel\n'
          'Mass ${amount(item.fraction * item.mass)}   ·   Energy ${amount(item.energy)}   ·   ${_gain(run.glyphDelta(item))} glyph  ·  ${_exchange(item)}';
    case Deposit():
      final surface = run.bodies
          .where(
            (b) =>
                b.column == item.column &&
                b.top == item.row + 1 &&
                run.hasProperty(b, Property.supportsDeposits),
          )
          .firstOrNull;
      final resting = surface == null
          ? 'Settled'
          : 'On ${run.appearance(surface).name}';
      return '$resting   ·   ${item.grains} ${item.grains == 1 ? 'grain' : 'grains'}\n'
          'Mass ${amount(item.mass)}   ·   Heat ${amount(item.energy)}';
    case Parcel():
      final state = !run.particles.contains(item)
          ? 'Exported'
          : item.buoyant
          ? 'Rising'
          : item.touched
          ? 'Hit Pip'
          : 'Falling';
      return '$state   ·   ${_motion(item.x, item.y, item.vy)}\n'
          'Mass ${amount(item.mass)}   ·   Heat ${amount(item.energy)}   ·   vx ${(item.vx * 100).round()}%/s';
    case Landmark.stone:
      return 'Solid   ·   Fixed   ·   Seed ${run.level.seed}\n${run.grid.first.length} × ${run.grid.length} cells   ·   Restitution 65%';
    case Landmark.exit:
      final openings = RegExp(r'[^#]+').allMatches(run.grid.first);
      final columns = openings.length == 1
          ? '${run.exitLeft}–${run.exitRight}'
          : openings.map((span) => span.start).join(', ');
      return 'x $columns   ·   y 0   ·   ${run.clear ? 'Clear' : 'Blocked'}\n'
          'Exported   ·   Mass ${amount(run.exportedMass)}   ·   Heat ${amount(run.exportedEnergy)}';
    case Spell():
      final glyphs = run.marks.map((m) => m.label).join('   /   ');
      if (run.marks.length > 1) {
        return '$glyphs\n${amount(run.pulseCost / quanta)} transferred this tick';
      }
      if (item == Spell.empty) return '$glyphs\nNo instruction';
      final range = item == Spell.nearby
          ? '3 × 3'
          : run.program.single.range == 1
          ? 'adjacent'
          : '3 cells';
      return '$glyphs   ·   Reach $range\n'
          '${run.casts.isEmpty ? 'No transfer' : run.casts.single.transfers.entries.map((e) => '${nameOf(run, e.key).split(' ').first} ${_gain(e.value)}').join('   ')}';
    default:
      throw ArgumentError.value(item);
  }
}

class Inspector extends StatelessWidget {
  const Inspector({
    super.key,
    required this.run,
    required this.item,
    required this.onSelect,
    required this.onStep,
    required this.pause,
    required this.onClose,
  });
  final Attempt run;
  final Object item;
  final ValueChanged<Object> onSelect;
  final ValueChanged<bool> onStep;
  final VoidCallback pause, onClose;

  Future<void> choose(BuildContext context) async {
    pause();
    final options = <Object>[
      run,
      run.spell,
      ...run.bodies,
      Landmark.stone,
      Landmark.exit,
      ...run.sources,
      ...run.wetAir.keys,
      ...run.deposits.values,
      ...run.particles,
    ];
    final next = await showModalBottomSheet<Object>(
      context: context,
      backgroundColor: paper,
      builder: (context) => SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: options.length,
          itemBuilder: (context, i) {
            final entry = options[i];
            return ListTile(
              onTap: () => Navigator.pop(context, entry),
              title: Text(
                entry is AirCell
                    ? '${nameOf(run, entry)} · Wet'
                    : nameOf(run, entry),
                style: const TextStyle(color: basalt),
              ),
              trailing: entry == item
                  ? const Icon(Icons.check, color: teal)
                  : null,
            );
          },
        ),
      ),
    );
    if (next != null && context.mounted) onSelect(next);
  }

  @override
  Widget build(BuildContext context) {
    final tick = run.step ~/ HeatEngine.beat;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => choose(context),
                  style: TextButton.styleFrom(
                    foregroundColor: amber,
                    minimumSize: const Size(48, 48),
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                  ),
                  child: FittedBox(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          nameOf(run, item),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Icon(Icons.expand_more),
                      ],
                    ),
                  ),
                ),
              ),
              Flexible(
                child: FittedBox(
                  child: Text(
                    'Tick $tick  ·  ${(run.step * 1000 / HeatEngine.hz).round()} ms',
                    style: const TextStyle(color: paper),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Close debug mode',
                onPressed: onClose,
                icon: const Icon(Icons.close, color: paper),
              ),
            ],
          ),
          SizedBox(
            height: 44,
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                properties(run, item),
                style: const TextStyle(
                  height: 1.5,
                  fontSize: 14,
                  color: paper,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final beat in [false, true])
                Expanded(
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: amber,
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: run.outcome != null ? null : () => onStep(beat),
                    icon: Icon(
                      beat
                          ? Icons.skip_next_rounded
                          : Icons.navigate_next_rounded,
                    ),
                    label: FittedBox(child: Text(beat ? 'Next tick' : 'Step')),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
