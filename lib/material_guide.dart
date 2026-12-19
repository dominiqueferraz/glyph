import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'shaft.dart';
import 'glyph.dart';
import 'gale_art.dart';
import 'lodestone_art.dart';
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
    'A capped tank stores air. Take or Transfer can draw it out.',
    [Property.pressurized, Property.refillable],
  ),
  (
    'Vent',
    'A full vent blows upward. It can supply air while it blows.',
    [Property.pressurized, Property.refillable],
  ),
  (
    'Porous seed',
    'Absorbs rain. A soaked seed is too heavy for the jet.',
    [
      Property.wet,
      Property.heavy,
      Property.looseWet,
      Property.loose,
      Property.porous,
    ],
  ),
  (
    'Waxed seed',
    'Its shiny coat sheds rain and keeps the seed light.',
    [Property.loose],
  ),
  (
    'Ash',
    'Falling grains pile up on ledges. Remove their support and they fall again.',
    [],
  ),
  (
    'Brine tank',
    'Feeds a wick above or drips down on each beat.',
    [Property.wet],
  ),
  (
    'Reserve capacitor',
    'Starts empty and can store a charge for later.',
    [Property.charged, Property.chargeable],
  ),
  (
    'Battery',
    'Stores a magnetic pulse for later use.',
    [Property.pressurized, Property.refillable],
  ),
  (
    'Winding',
    'A stored pulse powers a magnetic field.',
    [Property.pressurized, Property.refillable],
  ),
  (
    'Magnet',
    'A striped block that moves in a magnetic field. Water adds weight.',
    [Property.wet, Property.heavy, Property.looseWet, Property.loose],
  ),
  ('East contact', 'Charge crosses only to the right.', [Property.electrical]),
  ('West contact', 'Charge crosses only to the left.', [Property.electrical]),
  ('Oil cap', 'Brine mixes below a separate layer of oil.', [Property.wet]),
  ('Upper seat', 'A raised contact connects this rail.', [Property.heavy]),
  ('Sealed float', 'Rising water lifts the sealed contact.', [Property.heavy]),
  (
    'Flooding float',
    'The contact sinks as water enters the shell.',
    [Property.heavy],
  ),
  (
    'Salt stop',
    'Unsaturated water dissolves the stop and lets the contact drop.',
    [Property.soluble],
  ),
  ('Fresh tank', 'Feeds fresh water down on each beat.', [Property.wet]),
  ('Shallow drain', 'Drains gradually on each beat.', [Property.wet]),
  ('Reef grate', 'Passes drips straight through.', [Property.heavy]),
  ('Blind pad', 'Holds drips without passing them on.', [Property.wet]),
  (
    'Through pad',
    'Holds some water and passes the excess down.',
    [Property.wet],
  ),
  ('Reef wick', 'Draws brine upward and holds it.', [Property.wet]),
  ('Salt braid', 'Brine connects the pads.', [Property.wet]),
  ('Fresh braid', 'Fresh water insulates until salty enough.', [Property.wet]),
  ('Draining pad', 'Drips into the pad below.', [Property.wet]),
  (
    'Brine',
    'Salt lets water carry electricity. Crystals show how salty it is. Fresher water can freeze more deeply.',
    [
      Property.loose,
      Property.wet,
      Property.hot,
      Property.liquid,
      Property.electrical,
      Property.solutionSaturated,
    ],
  ),
  (
    'Clear insulator',
    'Glass covers the copper and interrupts the circuit.',
    [Property.heavy],
  ),
  (
    'Ceramic bridge',
    'A hard impact breaks its conductor.',
    [Property.heavy, Property.looseElectrical, Property.loose],
  ),
  (
    'Ceramic sleeve',
    'A hard impact exposes copper.',
    [Property.heavy, Property.looseElectrical, Property.loose],
  ),
  (
    'Hollow jumper',
    'A lighter shell moves faster under the same push.',
    [Property.heavy, Property.looseElectrical, Property.loose],
  ),
  ('Pitch film', 'A sticky rail brakes the jumper.', [Property.heavy]),
  ('Water film', 'A slippery rail slows the jumper less.', [Property.heavy]),
  ('Petrol tray', 'The pad closes as the petrol evaporates.', [Property.heavy]),
  ('Filament', 'A passing pulse heats adjacent strips.', [Property.heavy]),
  (
    'Expansion strip',
    'The heated strip expands to bridge the gap.',
    [Property.heavy],
  ),
  (
    'Solder pad',
    'A pulse through the jumper softens the joint. Lasting contact fuses the jumper in place.',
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
    [Property.heavy, Property.flammable, Property.electrical],
  ),
  (
    'Coil',
    'A pulse through the coil opens its shutter.',
    [Property.electrical],
  ),
  (
    'Copper',
    'Carries heat quickly between touching cells. Matches Hot when warm.',
    [Property.hot, Property.conductive, Property.electrical, Property.heavy],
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
    'Swells when wet. Pick up can draw the loose liquid while the braid stays fixed.',
    [
      Property.wet,
      Property.heavy,
      Property.flammable,
      Property.absorbent,
      Property.wetFlammable,
    ],
  ),
  (
    'Dripstone',
    'Starts full and releases stored water in drops from its underside.',
    [Property.wet, Property.porous, Property.saturated, Property.absorbent],
  ),
  (
    'Flax thread',
    'Carries moisture and burns in a short burst.',
    [
      Property.wet,
      Property.heavy,
      Property.wetFlammable,
      Property.flammable,
      Property.capillary,
    ],
  ),
  (
    'Glass',
    'Heat softens glass. Slag stops spreading as it cools.',
    [Property.meltable, Property.heavy, Property.supportsDeposits],
  ),
  (
    'Granite',
    'A dense block that sinks. The same push moves it less than cork.',
    [Property.heavy, Property.loose],
  ),
  (
    'Ice',
    'Melts into water as it warms. Loose ice rises in water.',
    [
      Property.loose,
      Property.meltable,
      Property.heavy,
      Property.supportsDeposits,
    ],
  ),
  (
    'Iron',
    'Stores heat and passes it along a chain of contacts. Only warm iron counts as Hot.',
    [Property.hot, Property.conductive, Property.electrical, Property.heavy],
  ),
  (
    'Jumper',
    'A movable conductor that connects pads above and below.',
    [Property.heavy, Property.loose, Property.looseElectrical],
  ),
  (
    'Lamp wick',
    'Passes water between touching fibres, even uphill.',
    [
      Property.wet,
      Property.heavy,
      Property.wetFlammable,
      Property.absorbent,
      Property.capillary,
      Property.flammable,
    ],
  ),
  (
    'Lava',
    'Flows while hot. Hardens into rock as it cools. Nib can’t carry molten rock.',
    [Property.loose, Property.liquid, Property.hot, Property.conductive],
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
    [
      Property.loose,
      Property.wet,
      Property.heavy,
      Property.flammable,
      Property.absorbent,
      Property.wetFlammable,
      Property.looseWet,
    ],
  ),
  (
    'Pitch',
    'A combustible support that melts when heated.',
    [Property.heavy, Property.flammable, Property.meltable],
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
    [
      Property.wet,
      Property.heavy,
      Property.looseWet,
      Property.loose,
      Property.porous,
      Property.absorbent,
    ],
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
    [
      Property.loose,
      Property.heavy,
      Property.flammable,
      Property.needsAttachment,
    ],
  ),
  (
    'Rope',
    'Fire spreads along touching strands. A severed strand falls.',
    [Property.loose, Property.heavy, Property.flammable, Property.needsCeiling],
  ),
  (
    'Rush',
    'Folds up as it absorbs water. Once fully folded it loses its exposed flammable surface.',
    [
      Property.wet,
      Property.heavy,
      Property.wetFlammable,
      Property.absorbent,
      Property.flammable,
    ],
  ),
  (
    'Salt mortar',
    'Water dissolves the binder. Fresh water can dissolve more than brine.',
    [Property.soluble],
  ),
  (
    'Sand',
    'Loose grains fall into gaps. Scooping lowers the pile.',
    [Property.loose, Property.retainsLiquid],
  ),
  ('Shutter', 'Blocks the passage until its coil fires.', [Property.heavy]),
  (
    'Slag',
    'Molten glass can melt ice or boil water. Glyphs can’t select it. A coating weighs Nib down until it drains.',
    [],
  ),
  ('Smoke', 'Rises from burning fuel and carries heat away.', []),
  (
    'Sponge',
    'Floats when dry and sinks as it fills.',
    [
      Property.wet,
      Property.heavy,
      Property.looseWet,
      Property.wetFlammable,
      Property.loose,
      Property.absorbent,
      Property.flammable,
    ],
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
    'Wood that catches fire and burns away when heated.',
    [
      Property.loose,
      Property.flammable,
      Property.heavy,
      Property.needsAttachment,
    ],
  ),
  (
    'Water',
    'Pools level out. Warm water matches Hot. Frozen water becomes ice.',
    [
      Property.loose,
      Property.liquid,
      Property.hot,
      Property.wet,
      Property.spillable,
    ],
  ),
];

String _explain(Property property) => switch (property) {
  Property.flammable => 'Can catch fire with enough heat.',
  Property.liquid => 'A fluid that can give or receive heat within its limits.',
  Property.meltable => 'Changes from solid as it absorbs heat.',
  Property.hot => 'Stores heat. Cooling can remove this property.',
  Property.heavy => 'Fixed in place or heavier than Nib can carry.',
  Property.looseOrHeavy =>
    'Push or Pull can match either a loose piece or a heavy surface.',
  Property.loose => 'A free piece or liquid. Pick up can collect loose pieces and scoop liquid from a wet object.',
  Property.porous => 'Has space inside to hold water.',
  Property.wet => 'Liquid clings to the surface or fills the pores. The liquid is Loose even when its host is fixed.',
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
  Property.pressurized => 'Holds compressed air or a magnetic pulse.',
  Property.refillable => 'Has room for air or a magnetic pulse.',
  Property.chargeable => 'Empty and ready to receive charge.',
  Property.charged => 'Holds charge ready to release.',
  Property.electrical => 'Can carry electricity through connected contacts.',
  Property.wetFlammable => 'Matches only while both wet and able to burn.',
  Property.looseWet => 'Matches only loose objects carrying moisture.',
  Property.looseElectrical =>
    'Matches only loose objects that conduct electricity.',
};

const _targets = {
  ...Property.impulses,
  ...Property.heatTargets,
  ...Property.stores,
  ...Property.capacitors,
  Property.wetFlammable,
};

class GuideCatalog extends StatefulWidget {
  const GuideCatalog({super.key, this.properties = false});
  final bool properties;

  @override
  State<GuideCatalog> createState() => _GuideCatalogState();
}

class _GuideCatalogState extends State<GuideCatalog>
    with AutomaticKeepAliveClientMixin {
  final filter = TextEditingController();
  static final materials = _materials.toList()
    ..sort((a, b) => a.$1.compareTo(b.$1));
  static final traits = Property.values.toList()
    ..sort((a, b) => a.label.compareTo(b.label));

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    filter.dispose();
    super.dispose();
  }

  Widget badge(Property p) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xffe0e7d9),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_targets.contains(p)) ...[
            ExcludeSemantics(
              child: Mark(Spell.ahead, layer: 1, slot: p, size: 21),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              p.label,
              style: GameText.caption.copyWith(color: basalt),
            ),
          ),
        ],
      ),
    ),
  );

  Widget? sample(String name) {
    const sprites = {
      'Timber': 'wood',
      'Glass': 'glass',
      'Ice': 'ice',
      'Rope': 'rope',
      'Lava': 'lava',
      'Water': 'water',
      'Moss': 'moss',
      'Iron': 'iron',
      'Ash': 'ash',
    };
    if (sprites[name] case final sprite?) {
      return Image.asset(
        'concepts/sprites/png/$sprite.png',
        excludeFromSemantics: true,
      );
    }
    const tiles = {
      'Sand': 'S',
      'Cork': 'C',
      'Granite': 'N',
      'Pumice': 'Q',
      'Rush': 'A',
      'Pitch': 'T',
      'Charcoal': 'a',
      'Lamp wick': 'J',
      'Cork braid': 'Y',
      'Resin knot': 'O',
      'Flax thread': 'X',
      'Salt mortar': 'm',
      'Dripstone': 'V',
      'Sponge': 'U',
      'Copper': 'K',
    };
    final painter = switch (name) {
      'Waxed seed' || 'Porous seed' => SeedFace(name == 'Waxed seed', false),
      'Air tank' || 'Vent' => TankFace(AirTank((0, 0), name == 'Vent', quanta)),
      'Battery' => const MagneticFace('2', 1),
      'Winding' => const MagneticFace('1', 1),
      'Magnet' => const MagneticFace('j', 0),
      _ => tiles[name] == null ? null : Specimen.cell([tiles[name]!], 0, 0),
    };
    return painter == null ? null : CustomPaint(painter: painter);
  }

  Widget entry(
    String name,
    String body,
    List<Property> properties, {
    Property? trait,
  }) {
    final art = widget.properties ? null : sample(name);
    final targets = properties.where(_targets.contains);
    final other = properties.where((p) => !_targets.contains(p));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (trait != null && _targets.contains(trait)) ...[
              ExcludeSemantics(
                child: Mark(Spell.ahead, layer: 1, slot: trait, size: 36),
              ),
              const SizedBox(width: 10),
            ] else if (art != null) ...[
              SizedBox.square(dimension: 38, child: art),
              const SizedBox(width: 10),
            ],
            Expanded(child: Text(name, style: GameText.section)),
          ],
        ),
        const SizedBox(height: 4),
        Text(body, style: GameText.body.copyWith(color: basalt)),
        if (targets.isNotEmpty) ...[
          const SizedBox(height: 8),
          Semantics(
            container: true,
            label: 'Glyph targets',
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: targets.map(badge).toList(),
            ),
          ),
        ],
        if (other.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              other.map((p) => p.label).join(' · '),
              style: GameText.detail.copyWith(color: basalt),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final query = filter.text.trim().toLowerCase();
    bool matches(String value) => value.toLowerCase().contains(query);
    final items = [
      if (widget.properties) ...[
        for (final p in traits)
          if (matches(p.label)) entry(p.label, _explain(p), const [], trait: p),
      ] else
        for (final (name, body, props) in materials)
          if (matches(name) || props.any((p) => matches(p.label)))
            entry(name, body, props),
    ];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            controller: filter,
            autocorrect: false,
            keyboardAppearance: Brightness.light,
            style: GameText.body.copyWith(color: basalt),
            cursorColor: teal,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: widget.properties
                  ? 'Find a property'
                  : 'Material or property',
              hintStyle: GameText.detail.copyWith(color: basalt),
              prefixIcon: const Icon(Icons.search, color: basalt),
              suffixIcon: filter.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.cancel, color: basalt),
                      onPressed: () => setState(filter.clear),
                    ),
              filled: true,
              fillColor: const Color(0xfff4e6d4),
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            key: ValueKey(query),
            primary: false,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            itemCount: items.length + 1,
            separatorBuilder: (_, _) =>
                const Divider(height: 26, color: Color(0xffdac6ad)),
            itemBuilder: (_, i) => i > 0
                ? items[i - 1]
                : Text(
                    items.isEmpty
                        ? 'No matches'
                        : widget.properties
                        ? 'Hold a cell to check its current properties.'
                        : 'Green labels show possible glyph targets. Hold a cell to check what matches now.',
                    style: GameText.detail.copyWith(color: basalt),
                  ),
          ),
        ),
      ],
    );
  }
}
