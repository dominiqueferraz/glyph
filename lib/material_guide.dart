import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'shaft.dart';
import 'typography.dart';

// Highlight the traits that explain each material’s behaviour. A cell can
// gain or lose others as it heats, moves, gets wet or loses its support.
const _materials = <(String, String, List<Property>)>[
  (
    'Air',
    'Steam spreads through open cells and makes them wet until it condenses or escapes.',
    [Property.wet],
  ),
  (
    'Air tank',
    'A brass cap holds compressed air until Take or Transfer draws it out.',
    [Property.pressurized, Property.refillable],
  ),
  (
    'Vent',
    'Three chevrons point up. A full vent blows for three seconds.',
    [Property.refillable],
  ),
  (
    'Porous seed',
    'Holds a quarter cell of water. When soaked it stays down until you scoop the water out.',
    [Property.loose, Property.porous],
  ),
  (
    'Waxed seed',
    'The shiny coat keeps rain out. Its mass stays at 0.5.',
    [Property.loose],
  ),
  (
    'Ash',
    'Falling grains pile up on ledges. Remove their support and they fall again.',
    [],
  ),
  (
    'Brine tank',
    'Feeds a wick above or drips down one eighth per beat.',
    [Property.wet],
  ),
  (
    'Reserve capacitor',
    'Starts empty. Aim Give at its cell.',
    [Property.chargeable],
  ),
  ('East contact', 'Charge crosses only to the right.', [Property.electrical]),
  ('West contact', 'Charge crosses only to the left.', [Property.electrical]),
  ('Oil cap', 'Brine mixes below a separate layer of oil.', [Property.wet]),
  ('Upper seat', 'A raised contact connects this rail.', [Property.heavy]),
  ('Sealed float', 'At 5/8 water the contact rises.', [Property.heavy]),
  (
    'Flooding float',
    'At 4/8 inside the shell the contact sinks.',
    [Property.heavy],
  ),
  (
    'Salt stop',
    'Unsaturated water dissolves the stop and lets the contact drop.',
    [Property.soluble],
  ),
  ('Fresh tank', 'Feeds fresh water down one eighth per beat.', [Property.wet]),
  (
    'Shallow drain',
    'Starts half full. Drains one eighth per beat.',
    [Property.wet],
  ),
  ('Reef grate', 'Passes drips straight through.', [Property.heavy]),
  ('Blind pad', 'Holds drips without passing them on.', [Property.wet]),
  ('Through pad', 'Keeps one scoop and passes excess down.', [Property.wet]),
  ('Reef wick', 'Draws brine up and keeps one scoop.', [Property.wet]),
  ('Salt braid', 'One scoop of brine joins the pads.', [Property.wet]),
  ('Fresh braid', 'Fresh water insulates until salty enough.', [Property.wet]),
  (
    'Draining pad',
    'Loses one eighth per beat to the pad below.',
    [Property.wet],
  ),
  (
    'Brine',
    'Salt lets water carry electricity. Five crystals mean saturation. Fresher water can freeze more deeply.',
    [Property.liquid, Property.electrical, Property.solutionSaturated],
  ),
  (
    'Clear insulator',
    'Glass covers the visible copper. Route around it.',
    [Property.heavy],
  ),
  (
    'Ceramic bridge',
    'An impact at 1.5 cells/s or faster breaks its conductor.',
    [Property.loose],
  ),
  (
    'Ceramic sleeve',
    'An impact at 1.5 cells/s or faster exposes copper.',
    [Property.loose],
  ),
  (
    'Hollow jumper',
    'A lighter shell moves faster under the same push.',
    [Property.loose],
  ),
  ('Pitch film', 'A sticky rail brakes the jumper.', [Property.heavy]),
  ('Water film', 'A slippery rail slows the jumper less.', [Property.heavy]),
  (
    'Petrol tray',
    'One eighth evaporates each beat. The pad closes at one quarter or less.',
    [Property.heavy],
  ),
  ('Filament', 'A passing pulse heats adjacent strips.', [Property.heavy]),
  (
    'Expansion strip',
    'Two beats after heating, the strip bridges the gap.',
    [Property.heavy],
  ),
  (
    'Solder pad',
    'A pulse through the jumper softens the joint. Hold it here for two beats to fuse.',
    [Property.heavy],
  ),
  (
    'Capacitor',
    'Starts charged. Once it releases a pulse, it can receive charge again.',
    [Property.charged, Property.chargeable, Property.electrical],
  ),
  (
    'Charcoal',
    'Conducts electricity while solid and releases heat as it burns.',
    [Property.flammable, Property.electrical],
  ),
  (
    'Coil',
    'A pulse through the coil opens its shutter.',
    [Property.electrical],
  ),
  (
    'Copper',
    'Carries heat quickly between touching cells.',
    [Property.conductive, Property.electrical, Property.heavy],
  ),
  (
    'Copper rail',
    'Carries a pulse between connected contacts.',
    [Property.electrical],
  ),
  (
    'Cork',
    'A light block that floats and can burn.',
    [Property.flammable, Property.loose],
  ),
  (
    'Cork braid',
    'Swells when wet. Remove water to shrink it.',
    [Property.absorbent, Property.wetFlammable],
  ),
  (
    'Dripstone',
    'Starts full and releases stored water in drops from its underside.',
    [Property.porous, Property.saturated, Property.absorbent],
  ),
  (
    'Flax thread',
    'Carries moisture and burns in a short burst.',
    [Property.flammable, Property.capillary],
  ),
  (
    'Glass',
    'Heat softens glass. Slag stops spreading as it cools.',
    [Property.meltable, Property.supportsDeposits],
  ),
  (
    'Granite',
    'A dense block that sinks. The same push moves it less than cork.',
    [Property.heavy, Property.loose],
  ),
  (
    'Ice',
    'Turns to water at 0 thermal energy. Loose ice rises in water.',
    [Property.meltable, Property.supportsDeposits],
  ),
  (
    'Iron',
    'Stores heat and passes it along a chain of contacts. Only warm iron counts as Hot.',
    [Property.conductive, Property.electrical, Property.heavy],
  ),
  (
    'Jumper',
    'Slide it into place to connect the pads above and below.',
    [Property.looseElectrical],
  ),
  (
    'Lamp wick',
    'Passes water between touching fibres, even uphill.',
    [Property.absorbent, Property.capillary, Property.flammable],
  ),
  (
    'Lava',
    'Flows while hot. At 15% heat or less it hardens into rock.',
    [Property.liquid, Property.hot, Property.conductive],
  ),
  (
    'Mica',
    'A fixed insulator that breaks the electrical path.',
    [Property.heavy],
  ),
  (
    'Mica sled',
    'Slides between pads without carrying current.',
    [Property.loose, Property.heavy],
  ),
  (
    'Moss',
    'Soaks up water. Heat dries it before it burns.',
    [Property.absorbent, Property.wetFlammable, Property.looseWet],
  ),
  (
    'Pitch',
    'Either heat target below can melt this support.',
    [Property.flammable, Property.meltable],
  ),
  (
    'Pumice wall',
    'Fixed rock with small air pockets in Gale.',
    [Property.heavy],
  ),
  ('Polished basalt', 'Nib brakes more slowly here.', [Property.heavy]),
  (
    'Pumice',
    'Water fills its pores and adds weight. A loose block can sink when soaked.',
    [Property.porous, Property.absorbent],
  ),
  (
    'Reed base',
    'The reed makes vertical contact here at rest.',
    [Property.electrical],
  ),
  (
    'Reed socket',
    'The reed makes vertical contact here when bent by wind.',
    [Property.electrical],
  ),
  (
    'Resin knot',
    'Burns slowly, feeding heat to touching fuel.',
    [Property.flammable, Property.needsAttachment],
  ),
  (
    'Rope',
    'Fire spreads along touching strands. A severed strand falls.',
    [Property.flammable, Property.needsCeiling],
  ),
  (
    'Rush',
    'Folds up as it absorbs water. Once fully folded it loses its exposed flammable surface.',
    [Property.absorbent, Property.flammable],
  ),
  (
    'Salt mortar',
    'Water dissolves the binder. Fresh water can dissolve more than brine.',
    [Property.soluble],
  ),
  (
    'Sand',
    'Scoop part of a pile to lower its surface.',
    [Property.loose, Property.retainsLiquid],
  ),
  ('Shutter', 'Blocks the passage until its coil fires.', [Property.heavy]),
  (
    'Slag',
    'Molten glass can melt ice or boil water. Glyphs can’t select it. A coating weighs Nib down until it drains.',
    [Property.liquid, Property.spillable, Property.hot],
  ),
  ('Smoke', 'Rises from burning fuel and carries heat away.', []),
  (
    'Sponge',
    'Floats when dry and sinks as it fills.',
    [Property.loose, Property.absorbent, Property.flammable],
  ),
  (
    'Steam',
    'Evaporated water can escape or condense into beads that fall back into a pool.',
    [],
  ),
  (
    'Steel',
    'A fixed wall that conducts electricity.',
    [Property.heavy, Property.electrical],
  ),
  ('Stone', 'A fixed wall that blocks movement.', [Property.heavy]),
  (
    'Timber',
    'Keep heating it until it catches fire and burns away.',
    [Property.flammable, Property.heavy, Property.needsAttachment],
  ),
  (
    'Water',
    'Connected pools level out. Water freezes from below as it loses heat and boils into steam with enough heat.',
    [Property.liquid, Property.wet, Property.spillable],
  ),
];

String _explain(Property property) => switch (property) {
  Property.flammable => 'Can catch fire with enough heat.',
  Property.liquid => 'A fluid that can give or receive heat within its limits.',
  Property.meltable => 'Changes from solid as it absorbs heat.',
  Property.hot =>
    'Has thermal energy above zero. Cooling can remove this property.',
  Property.heavy => 'Fixed in place or heavier than Nib can carry.',
  Property.loose =>
    'Free from its attachments. Its weight affects how fast it moves.',
  Property.porous => 'Has space inside to hold water.',
  Property.wet => 'Contains water or has moisture on its surface.',
  Property.saturated => 'All the pores are full of water.',
  Property.soluble => 'Water can dissolve the binder holding it together.',
  Property.solutionSaturated =>
    'The water has dissolved as much salt as it can hold.',
  Property.absorbent => 'Draws water from a touching pool until full.',
  Property.capillary =>
    'Can pass moisture between porous neighbours against gravity.',
  Property.conductive => 'Can exchange heat through direct contact.',
  Property.spillable => 'Can flow out of its current position.',
  Property.needsAttachment =>
    'Comes loose when its last connection to a support breaks.',
  Property.needsCeiling => 'Hangs from a support above it.',
  Property.retainsLiquid => 'Forms a barrier that can hold liquid back.',
  Property.supportsDeposits => 'Solid particles can collect on top of it.',
  Property.pressurized => 'Contains compressed air.',
  Property.refillable => 'Has room for air.',
  Property.chargeable => 'Empty and ready to receive charge.',
  Property.charged => 'Holds charge ready to release.',
  Property.electrical => 'Can carry electricity through connected contacts.',
  Property.wetFlammable => 'Matches only while both wet and able to burn.',
  Property.looseWet => 'Matches only loose objects carrying moisture.',
  Property.looseElectrical =>
    'Matches only loose objects that conduct electricity.',
};

class GuideCatalog extends StatelessWidget {
  const GuideCatalog({super.key});

  static final traits = Property.values.toList()
    ..sort((a, b) => a.label.compareTo(b.label));

  @override
  Widget build(BuildContext context) {
    Widget entry(String title, String body, [String? labels]) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GameText.action.copyWith(color: basalt)),
          Text(body, style: GameText.body.copyWith(color: basalt)),
          if (labels != null && labels.isNotEmpty)
            Text(labels, style: GameText.detail.copyWith(color: teal)),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Key properties can change during play. Hold a cell to check its current properties.',
          style: GameText.body.copyWith(color: basalt),
        ),
        for (final (title, description, traits) in _materials)
          entry(title, description, traits.map((p) => p.label).join(' · ')),
        Semantics(
          header: true,
          child: Text('Properties', style: GameText.section),
        ),
        for (final trait in traits) entry(trait.label, _explain(trait)),
      ],
    );
  }
}
