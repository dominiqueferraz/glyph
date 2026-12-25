import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'glyph.dart';
import 'form_intro.dart';
import 'material_guide.dart';
import 'shaft.dart';
import 'typography.dart';

class HelpAndSettings extends StatelessWidget {
  const HelpAndSettings({
    super.key,
    required this.onSettings,
    this.pause,
    this.onTips,
    this.campaign = false,
  });

  final bool campaign;
  final VoidCallback onSettings;
  final VoidCallback? pause, onTips;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Keep 48-point hit targets. Inset the outer glyphs by 12 points
      // for three buttons or 6 for two, keeping centres 36 points apart.
      if (onTips != null)
        ActionButton(
          'Tips',
          Icons.lightbulb_outline_rounded,
          onTips,
          padding: const EdgeInsetsDirectional.only(start: 24, top: 3),
        ),
      ActionButton(
        'How to Play',
        Icons.help_outline_rounded,
        () {
          pause?.call();
          showDialog<void>(context: context, builder: (_) => _Guide(campaign));
        },
        onPaper: pause == null,
        padding: EdgeInsetsDirectional.only(
          start: onTips == null ? 12 : 0,
          top: 3,
        ),
      ),
      ActionButton(
        'Settings',
        Icons.settings_outlined,
        onSettings,
        onPaper: pause == null,
        padding: EdgeInsetsDirectional.only(
          end: onTips == null ? 12 : 24,
          top: 3,
        ),
      ),
    ],
  );
}

class _Guide extends StatelessWidget {
  const _Guide(this.campaign);
  final bool campaign;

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
      child: DefaultTabController(
        length: 3,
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
            Builder(
              builder: (context) {
                final large =
                    MediaQuery.textScalerOf(context).scale(14) > 16 ||
                    MediaQuery.sizeOf(context).width < 350;
                return TabBar(
                  isScrollable: large,
                  tabAlignment: large ? TabAlignment.start : TabAlignment.fill,
                  labelPadding: EdgeInsets.symmetric(
                    horizontal: large ? 10 : 2,
                  ),
                  indicatorColor: rust,
                  labelColor: rust,
                  unselectedLabelColor: basalt,
                  labelStyle: GameText.caption,
                  tabs: const [
                    Tab(text: 'Play'),
                    Tab(text: 'Materials'),
                    Tab(text: 'Properties'),
                  ],
                );
              },
            ),
            Expanded(
              child: TabBarView(
                children: [
                  SingleChildScrollView(
                    key: const PageStorageKey('play'),
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: contents(context),
                    ),
                  ),
                  const GuideCatalog(),
                  const GuideCatalog(properties: true),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  List<Widget> contents(BuildContext context) {
    return [
      entry(
        const Icon(Icons.touch_app_outlined, color: rust),
        campaign ? 'Choose a passage' : 'Find a path to the light',
        campaign
            ? 'Tap an open passage to send Nib through it. Tap a locked one to inspect it. Release heads south.'
            : 'Nib moves automatically. Hold any object to inspect it, even while editing. Use the list to find hidden objects.',
      ),
      entry(
        const Mark(Spell.ahead),
        'Write a glyph',
        'Tap a slot. Follow the examples above the pad or pick the parts in Assemble. Lift after each sign. Tap the check to save.',
      ),
      entry(
        const Icon(Icons.play_arrow_rounded, color: rust),
        'Release Nib',
        'Reach an exit in 30 seconds at normal speed. A glyph glows when it works. Hold an object to pause and see what changed.',
      ),
      const Divider(color: Color(0xffdac6ad)),
      section('Controls and timing', [
        note(
          'Drag a glyph to another slot. Glyphs in the way shift forward to the next gap, wrapping to the first slot. Moving a glyph restarts the climb.',
        ),
        if (!campaign)
          note(
            'Tap the stars to see the goals. Turn on Tip mode in Settings, then tap the lightbulb and choose a star for a hint.',
          ),
        note(
          'Hold a stroke to erase it. Undo reverses one edit. The editor eraser clears the draft. The bottom-left eraser clears the current glyphs and restarts the climb. Tap the cross to cancel. Saving a change restarts the climb.',
        ),
        note(
          'Nib checks the path as objects change. On each beat, a glyph skips its turn if nothing matches in reach. Playback speed only changes how fast you watch.',
        ),
        note(
          'The brackets enclose one program. Nib reads slots from left to right, top row first. Each glyph sees the effects of earlier ones on that beat. Two copies of a glyph can both fire in the same beat. Empty slots are skipped.',
        ),
        note(
          'In Settings, Glyph lines show what each cast touches. Debug mode lets you select objects and advance by one physics step or to the next beat.',
        ),
        note(
          'Leaving a climb pauses it. Tap Resume to continue before quitting the app.',
        ),
        note(
          'After 10 seconds with less than 10% progress toward an exit, a stall can be shown early if the replay confirms Nib will miss the deadline. Choose when predicted failures appear in Settings. Until Loop shows 3s of repeated motion and waits 5s for other failures. Change a glyph to break a loop or open a blocked path.',
        ),
      ]),
      section('Glyphs', [
        note(
          'The action says what to do. A target matches a property, so different objects can respond to the same sign. Reach sets where to look.',
        ),
        action(
          HeatAction.give,
          'Flame sends heat to the target. Frost gives cold to cool or freeze the target. Spark spends 2 charge to fill an empty capacitor.',
        ),
        action(
          HeatAction.take,
          'Flame draws heat into Nib. Frost takes cold to warm or thaw the target. Spark takes 2 charge from a full capacitor before launch.',
        ),
        action(
          HeatAction.transfer,
          'Move air between tanks, send a pulse to a winding or move heat between cells. Draw the source on the left and the target on the right. Keep their signs apart. Nib’s reserve stays unchanged.',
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
          Property.wet,
          'The double loop selects wet cells, including damp solids.',
        ),
        target(Property.hot, 'A triangle selects materials with stored heat.'),
        note(
          'Transfer draws heat from a liquid to warm another material. The source can freeze. Heated water boils away as steam.',
        ),
        target(
          Property.wetFlammable,
          'Touch Wet to the peaks for Give or Take. This skips dry fuel. Keep the other signs separate.',
        ),
        target(
          Property.chargeable,
          'Spark can Give 2 charge to an empty capacitor.',
        ),
        target(
          Property.charged,
          'Spark can Take 2 charge from a full capacitor.',
        ),
        target(
          Property.pressurized,
          'Take from a tank with air or a device holding a pulse. Use this as the source for Transfer.',
        ),
        target(
          Property.refillable,
          'Give or Transfer to a tank or winding with room to spare.',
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
          'Circle the signs to search Nib’s cell and its neighbours, including diagonals. Nearby shares heat across matches. Physical actions, charge and air use the nearest match.',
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
      section('Reserves', [
        note(
          'Read the current amount and limit above the bar. Give spends the resource. Take restores it. Transfer moves it directly between objects.',
        ),
        note(
          'Nib recovers slowly up to the starting amount. Reaching zero or exceeding capacity ends the run immediately.',
        ),
        Wrap(
          children: [
            for (final form in NibForm.values)
              TextButton(
                onPressed: () => FormIntro.show(context, form),
                child: Text('${form.title} Nib'),
              ),
          ],
        ),
      ]),
      section('Flame', [
        note(
          'Give spends heat. Nib slowly recovers heat while the flame is lit. An empty meter means the flame goes out.',
        ),
        note(
          'Take draws heat more slowly than Give or Transfer. Repeated glyphs can heat a target faster than water cools it.',
        ),
        note(
          'Before casting, heat flows from warmer conductors to cooler ones touching them. Ice can melt as it warms.',
        ),
        note(
          'Liquid falls and spreads through open sides. Lava hardens as it cools. Cooled glass stops draining and falls away.',
        ),
        note(
          'Fuel must dry before it ignites. Water adds mass and takes heat to evaporate. Touching wet fibres can replenish it. Inspect the stored water to see whether drying is keeping up.',
        ),
      ]),
      section('Frost', [
        note(
          'Give spends cold and Take restores it. Water cools before it freezes.',
        ),
        note(
          'Lingering in water chills it. Ice grows from below and can trap Nib. The crystal ring warns of freezing.',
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
          'Tap a reed before release to preview the gusts. Hold it to inspect the schedule. The shoe briefly loses contact as it moves.',
        ),
      ]),
      section('Lodestone', [
        note(
          'Give powers a winding. Take recovers a pulse from a battery or winding. Transfer moves it along the arrow.',
        ),
        note(
          'White arrows repel striped magnets. Twin arrows spread the field sideways through stone. A plus sign powers the copper ceiling, which attracts iron and Nib. Pick up water to lighten a magnet.',
        ),
        note(
          'A magnet crossing a pickup slows and fires it once. Violet responds on the rise, blue on the fall. Matching arrows switch on. A violet battery stores a pulse for later.',
        ),
      ]),
      section('Gale', [
        note(
          'Give fills a tank. Take stores its air in Nib. Transfer follows the arrow from one tank to another without using Nib’s reserve. Nearby chooses the closest match.',
        ),
        note(
          'A capped tank holds air. A full vent blows upward until empty. The first solid block catches the current. A dry seed rises. Stone stays down.',
        ),
        note(
          'Pick up water from a porous seed to lighten it. Wax sheds water. Carried water helps Nib descend against a jet.',
        ),
      ]),
      section('Physical actions', [
        note(
          'Bind spends ${Binding.cost} unit of the current resource. It holds one cargo slot until the joint breaks. Aim at touching solids. A block takes priority over a wall. Heavier loads snap sooner. Separate the pieces before binding them again.',
        ),
        note(
          'Momentum is mass times velocity. An impulse moves Nib and the target in opposite directions. A lighter piece changes speed more. A fixed wall stays put and Nib takes the recoil.',
        ),
        for (final op in PhysicalAction.values.where((op) => op.beats == 0))
          action(
            op,
            op == PhysicalAction.drop
                ? 'Release cargo at Nib’s current velocity. Use this sign alone.'
                : op.explanation,
          ),
        entry(
          const Mark(
            Spell.ahead,
            layer: 0,
            parts: (
              action: PhysicalAction.wait1,
              source: null,
              target: null,
              reach: null,
            ),
          ),
          'Wait',
          'Wait pauses casting while Nib keeps moving. Casting resumes at the next slot or wraps back to the start.',
        ),
        note('Cargo adds mass, so the same impulse changes Nib’s speed less.'),
        target(
          Property.loose,
          'Draw an open curve for Loose. Push and Pull move whole objects with their contents. Pick up collects pieces or liquid.',
        ),
        note(
          'Wet describes the host. The liquid it holds is Loose. Pick up can draw water or brine while the host stays in place.',
        ),
        target(
          Property.looseOrHeavy,
          'Push or Pull the first match, including walls. After 10s at rest on a floor, water resists glancing hits.',
        ),
        target(
          Property.heavy,
          'Select heavy pieces and fixed walls. Bolts show attachments.',
        ),
        target(
          Property.looseWet,
          'Push or Pull only pieces that are both loose and wet.',
        ),
        target(
          Property.electrical,
          'In Spark, Push or Pull against a conductor. Fixed conductors give recoil.',
        ),
        target(
          Property.looseElectrical,
          'In Spark, Push or Pull only loose conductors.',
        ),
      ]),
    ];
  }
}
