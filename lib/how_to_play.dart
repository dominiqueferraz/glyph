import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'glyph.dart';
import 'material_guide.dart';
import 'shaft.dart';
import 'typography.dart';

class HelpAndSettings extends StatelessWidget {
  const HelpAndSettings({super.key, required this.onSettings, this.pause});

  final VoidCallback onSettings;
  final VoidCallback? pause;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ActionButton('How to Play', Icons.help_outline_rounded, () {
        pause?.call();
        showDialog<void>(context: context, builder: (_) => const _Guide());
      }, onPaper: pause == null),
      ActionButton(
        'Settings',
        Icons.settings_outlined,
        onSettings,
        onPaper: pause == null,
      ),
    ],
  );
}

class _Guide extends StatelessWidget {
  const _Guide();

  Widget section(String title, List<Widget> children) => ExpansionTile(
    title: Text(title, style: GameText.section),
    iconColor: rust,
    collapsedIconColor: basalt,
    tilePadding: EdgeInsets.zero,
    childrenPadding: const EdgeInsets.only(bottom: 12),
    expandedCrossAxisAlignment: CrossAxisAlignment.start,
    children: children,
  );

  Widget note(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(text, style: GameText.body.copyWith(color: basalt)),
  );

  Widget entry(Widget sign, String title, String description) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: SizedBox.square(dimension: 36, child: Center(child: sign)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: GameText.action.copyWith(color: basalt)),
              Text(description, style: GameText.body.copyWith(color: basalt)),
            ],
          ),
        ),
      ],
    ),
  );

  Widget action(GlyphAction op, String description) => entry(
    Mark(
      Spell.ahead,
      layer: 0,
      parts: (action: op, source: null, target: null, reach: null),
    ),
    op.label,
    description,
  );

  Widget target(Property property, String description) => entry(
    Mark(Spell.ahead, layer: 1, slot: property),
    property.label,
    description,
  );

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: paper,
    surfaceTintColor: Colors.transparent,
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
    clipBehavior: Clip.antiAlias,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460, maxHeight: 680),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 10, 10, 10),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    namesRoute: true,
                    child: const Text('How to Play', style: GameText.title),
                  ),
                ),
                ActionButton(
                  'Close',
                  Icons.close_rounded,
                  () => Navigator.pop(context),
                  onPaper: true,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xffdac6ad)),
          Expanded(
            child: Scrollbar(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: contents(),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  List<Widget> contents() {
    return [
      entry(
        const Icon(Icons.touch_app_outlined, color: rust),
        'Find a path to the light',
        'Nib moves automatically. Hold any object to inspect it, even while editing. Use the list to find hidden objects.',
      ),
      entry(
        const Mark(Spell.ahead),
        'Write a glyph',
        'Tap a slot. Draw each sign separately or pick the parts in Assemble. Tap the check to save.',
      ),
      entry(
        const Icon(Icons.play_arrow_rounded, color: rust),
        'Release Nib',
        'Tap Play to start. A glyph glows when it works. Hold an object to pause and see what changed.',
      ),
      const Divider(color: Color(0xffdac6ad)),
      section('Controls and timing', [
        note(
          'Hold a stroke to erase it. Undo reverses one edit. The editor eraser clears the draft. The bottom-left eraser clears this room’s glyphs and restarts the climb. Tap the cross to cancel. Saving a change restarts the climb.',
        ),
        note(
          'Nib checks the path as the room changes. Every 200 ms, a beat starts. A glyph skips its turn if it finds no match in reach. Speed changes how fast you watch.',
        ),
        note(
          'The brackets enclose one program. Nib reads slots from left to right, top row first. Each glyph sees the effects of earlier ones on that beat. Empty slots are skipped.',
        ),
        note(
          'In Settings, Glyph lines show what each cast touches. Debug mode lets you select objects and advance by one physics step or to the next beat.',
        ),
        note(
          'Return to the room list to pause a climb. Resume keeps the room and its glyphs until you quit the app.',
        ),
        note(
          'In The Undercroft, a four-cell circuit can lead to escape if the room changes on each pass. A trapped loop repeats the same state without progress. Change a glyph to break the cycle. A blocked path means Nib cannot make further progress.',
        ),
        note(
          'Escape earns a star. Tap the stars to review goals. Earn them across runs. A dip or a visit counts even if the piece moves again before escape. You keep earned stars and personal bests across retries. Reset levels in Settings clears progress.',
        ),
      ]),
      section('Glyphs', [
        note(
          'Assemble shows the signs taught by this room and earlier lessons. The action says what to do. A target matches a property, so different objects can respond to the same sign. Reach sets where to look.',
        ),
        action(
          HeatAction.give,
          'Flame sends heat to the target. Frost gives cold to cool or freeze the target. Spark charges an empty capacitor.',
        ),
        action(
          HeatAction.take,
          'Flame draws heat into Nib. Frost takes cold to warm or thaw the target. Spark takes charge from a full capacitor before launch.',
        ),
        action(
          HeatAction.transfer,
          'In Gale, move air from tank to tank with just a reach. In Flame and Frost, move heat between two cells, even through walls. Draw the source on the left and the target on the right. Keep their signs apart. Nib’s reserve stays unchanged.',
        ),
        target(
          Property.flammable,
          'Three peaks select fuel. Heat it until it ignites.',
        ),
        target(
          Property.meltable,
          'A diamond selects a material that melts as it warms.',
        ),
        target(Property.liquid, 'A drop selects liquid.'),
        target(
          Property.hot,
          'A triangle selects any material with thermal energy above 0.',
        ),
        note(
          'In Flame and Frost rooms, Transfer from Liquid can freeze water as the target warms. Freezing a full cell of water at 0 releases 8 heat. A full ice cell starts at −8 and becomes water at 0. Only warmer water is Hot. Heating a full cell of water from 0 takes 4 heat to start boiling and 16 more to evaporate.',
        ),
        target(
          Property.wetFlammable,
          'Join the drop and peaks for Give or Take. This skips dry fuel. Keep the other signs separate.',
        ),
        note(
          'For Spark, choose just the charge action and reach. Give selects Chargeable and Take selects Charged automatically.',
        ),
      ]),
      section('Reach', [
        entry(
          const Mark(Spell.ahead, layer: 2),
          'Ahead',
          'Draw an arch above the other signs. Give and Take aim at the adjacent barrier. For Transfer, $transferAheadHint',
        ),
        entry(
          const Mark(Spell.nearby, layer: 2),
          'Nearby',
          'Circle the signs to search Nib’s 3 × 3 square. Arrows and Nearby reach across closed corners. Heat is shared across matches. Physical actions, charge and compressed air use the nearest match.',
        ),
        note(
          'Draw an arrow in one stroke. Return to the tip between wings. Give and Take aim at a neighbour. The arrow stays fixed when Nib turns.',
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final reach in Spell.directions)
              Semantics(
                label: reach.reachLabel,
                child: Mark(reach, layer: 2, size: 32),
              ),
          ],
        ),
        note(transferArrowHint),
      ]),
      section('Flame', [
        note(
          'Keep the flame alight. Give spends heat from the meter. Nib recovers 3 heat every 5 seconds up to the room’s starting amount. Reaching zero extinguishes Nib.',
        ),
        note(
          'Each Flame Take slot draws up to 0.8 heat per beat (4 per second). Give and Transfer move up to 4 per beat. Supply and space limit each pulse.',
        ),
        note(
          'Touching conductors exchange heat before casting. Heat flows from warmer cells to cooler ones. Ice absorbs heat until it melts at 0.',
        ),
        note(
          'Free liquid falls first and spreads through open sides. Lava hardens at 15% heat. Cooled glass stops draining and falls away.',
        ),
        note(
          'Fuel must dry before it ignites. Water adds mass and takes heat to evaporate. Touching wet fibres can replenish it. Inspect the stored water to see whether drying is keeping up.',
        ),
      ]),
      section('Frost', [
        note(
          'Nib starts with 8 cold. Give spends cold and Take restores it. A pause mark shows when storage limits a cast. A full pulse can freeze half a cell after the water cools.',
        ),
        note(
          'Cross a water cell in five beats or less to avoid chilling it. Each extra beat draws out ¼ heat. Ice grows from below and can trap Nib. Watch the ring of crystals.',
        ),
        note(
          'Removing heat from liquid can freeze the source as it warms the target. Thawing ice opens space again. Loose pieces rise or sink with their density.',
        ),
        note(
          'Dissolved salt travels with the water. Saturated brine cannot dissolve more salt. Fresh meltwater dilutes it and restores capacity.',
        ),
      ]),
      section('Spark', [
        note(
          'Complete a conducting path from the capacitor to a coil. Only shared edges count. A jumper connects through its top and bottom pads. Hold a cell to trace the circuit and the shortest route.',
        ),
        note(
          'After casting, a charged capacitor launches along the shortest connected route if no pulse is travelling. Each beat crosses one edge. A broken contact loses the pulse. Reaching the coil opens its shutter.',
        ),
        note(
          'An open coil still attracts pulses. Routes of equal length are checked up, right, down, then left. A pulse keeps its original route.',
        ),
        note(
          'Before release, tap a reed to preview its 16-beat gust cycle. Hold it to inspect the schedule. The shoe takes one beat to change contacts.',
        ),
      ]),
      section('The Glass Desert', [
        note(
          'Glass insulates covered copper. At 1.5 cells/s or faster, an impact breaks a ceramic bridge or exposes the copper inside a sleeve. Hollow jumpers move faster. Pitch brakes more than water.',
        ),
        note(
          'A petrol tray closes at 2/8 as it evaporates. A pulse heats a filament and closes adjacent strips two beats later. A jumper carrying a pulse over solder fuses there after two beats of contact.',
        ),
      ]),
      section('The Electric Reef', [
        note(
          'A pad conducts at 2/8 water and 25% salt saturation or more. Look for the gold rim. Hold a pad for readings. Pick up removes up to 2/8 with its dissolved salt.',
        ),
        note(
          'Each beat moves 1/8. Grates pass drips straight through. Blind pads hold them. Through pads retain 2/8 and pass excess down. Wicks draw brine up. Tanks insulate.',
        ),
      ]),
      section('The Drowned Exchange', [
        note(
          'Brine blends with fresh water under the oil. Oil stays separate. A sealed contact rises at 5/8 water. A vented one sinks at 4/8 inside. Fresh water dissolves salt stops faster than brine.',
        ),
        note(
          'Stripes point the only way a pulse can cross. Hold a contact to see what it can reach.',
        ),
        note(
          'A reserve capacitor starts empty. Aim Give or Take at one store at a time. If both can launch, the upper store goes first, then the left on a tie.',
        ),
      ]),
      section('Lodestone', [
        note(
          'Give powers a winding. Take recovers a pulse from a battery or winding. Transfer moves it along the arrow. Use just a reach.',
        ),
        note(
          'White arrows repel striped magnets. Twin arrows cover three columns through stone. A plus sign powers the copper ceiling, which attracts iron and Nib. Pick up water to lighten a magnet.',
        ),
        note(
          'A magnet crossing a pickup slows and fires it once. Violet responds on the rise, blue on the fall. Matching arrows switch on. A violet battery stores a pulse for later.',
        ),
      ]),
      section('Gale', [
        note(
          'Use one action and a reach. Give fills a tank. Take stores its air in Nib. Transfer follows the arrow from one tank to another without using Nib’s reserve. An aimed Transfer can reach three cells ahead. Nearby chooses the closest match.',
        ),
        note(
          'The wind meter reads 100 when full. A capped tank holds air. A full vent blows upward for three seconds. The first solid block catches the current. Stone stays down. A dry seed rises.',
        ),
        note(
          'Pick up water from a porous seed to lighten it. Wax sheds water. Carried water helps Nib descend against a jet.',
        ),
      ]),
      section('The Black Dunes', [
        note(
          'Each scoop lightens a dune. Lift the rest with air or Drop and scoop again. Save air for the next gate. Empty the scoop before switching between sand and water.',
        ),
      ]),
      section('The High Vents and The Storm Canopy', [
        note(
          'Lift cork with a jet. Pick up water from the braid to open a shaft. Watch the rain above porous seeds. The last two rooms each have four stars. To launch by Transfer, let the first jet blow before taking its air back. For the last Mastery star, exit right with 100 air and an empty scoop.',
        ),
      ]),
      section('Physical actions', [
        note(
          'Momentum is mass times velocity. An impulse moves Nib and the target in opposite directions. A lighter piece changes speed more. A fixed wall stays put and Nib takes the recoil.',
        ),
        for (final op in PhysicalAction.values)
          action(
            op,
            op == PhysicalAction.drop
                ? 'Release cargo at Nib’s current velocity. Use this sign alone.'
                : op.explanation,
          ),
        note(
          'Use Wait alone. Casting resumes at the following slot, or starts over if Wait was last.',
        ),
        note('Cargo adds mass, so the same impulse changes Nib’s speed less.'),
        target(Property.heavy, 'Select heavy pieces and fixed walls.'),
        target(
          Property.looseWet,
          'Add the drop to move wet pieces and skip fixed walls.',
        ),
        target(
          Property.looseElectrical,
          PhysicalAction.pull.explanationFor(NibForm.spark),
        ),
      ]),
      section('Materials and properties', [const GuideCatalog()]),
    ];
  }
}
