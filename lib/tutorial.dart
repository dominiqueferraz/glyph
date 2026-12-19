import 'inspection.dart' show amount, glyphHeat;
import 'recognizer.dart';
import 'shaft.dart';

typedef Prompt = ({String title, String detail});

const _pushRight = (
  action: PhysicalAction.push,
  reach: Spell.right,
  target: null,
  source: null,
);
const _twoBeats = (
  action: PhysicalAction.wait2,
  reach: null,
  target: null,
  source: null,
);

extension Lesson on Level {
  // Hints only. Every level starts with an empty program and any escape counts.
  List<Composition> get physicalExamples => switch (this) {
    Level.corkLift => const [_pushRight],
    Level.interval => const [
      (
        action: PhysicalAction.push,
        reach: Spell.left,
        target: null,
        source: null,
      ),
      _twoBeats,
    ],
    Level.drawbridge => const [
      (
        action: PhysicalAction.pull,
        reach: Spell.downRight,
        target: null,
        source: null,
      ),
    ],
    Level.lastGrain => const [
      (
        action: PhysicalAction.pickUp,
        reach: Spell.left,
        target: null,
        source: null,
      ),
    ],
    Level.spillway => const [
      (
        action: PhysicalAction.pickUp,
        reach: Spell.downLeft,
        target: null,
        source: null,
      ),
      _twoBeats,
      (action: PhysicalAction.drop, reach: null, target: null, source: null),
    ],
    _ => const [],
  };

  Prompt? get materialLesson => switch (this) {
    Level.corkLift => (
      title: 'Push + arrow',
      detail: 'Aim at a block or push off a wall.',
    ),
    Level.interval => (
      title: 'Push left, then Wait 2',
      detail:
          'Casting pauses for two beats. Nib keeps moving, then Push repeats.',
    ),
    Level.kickoff => (
      title: 'Give twice per beat',
      detail:
          'Water cools the cork. Aim two Give glyphs right to heat it faster.',
    ),
    Level.drawbridge => (
      title: 'Pull + arrow',
      detail: 'Draw a block closer or brake against a wall.',
    ),
    Level.elbow => (
      title: 'Nearby',
      detail: 'Circle the signs to reach Nib’s 3×3.',
    ),
    Level.lastGrain => (
      title: 'Pick up + arrow',
      detail: 'Scoop ¼ at a time. Cargo slows Nib.',
    ),
    Level.rainRoom || Level.spillway => (
      title: 'Drop',
      detail: 'Use alone to release cargo as Nib moves.',
    ),
    Level.cistern => (
      title: 'Liquid',
      detail: 'The drop selects water and molten lava. Transferring heat from water can freeze it.',
    ),
    Level.throughStone => (
      title: 'Twin arrows',
      detail: 'Give down-left for one magnet or down-right for both.',
    ),
    Level.twoTeeth => (
      title: 'Pulse bank',
      detail: 'Take from a battery. Give to the winding under the magnet.',
    ),
    Level.ironBallast => (
      title: 'Water adds weight',
      detail: 'Pick up the blue drop to lift the left magnet.',
    ),
    Level.acrossTheSeam => (
      title: 'Transfer',
      detail: 'Point from the battery to the winding.',
    ),
    Level.redEnds => (
      title: 'Iron',
      detail: 'Power the plus sign. The copper ceiling pulls plain iron up.',
    ),
    Level.wedge => (
      title: 'Recover a pulse',
      detail: 'Take from a live winding after passing the first magnet.',
    ),
    Level.graft => (
      title: 'Induction',
      detail: 'A rising magnet slows at the violet ring and powers its matching arrow.',
    ),
    Level.backstroke => (
      title: 'Downstroke',
      detail: 'The blue pickup fires on the way down. Let the magnet fall.',
    ),
    Level.softLanding => (
      title: 'Relay bank',
      detail: 'The violet pickup fills the marked battery. Take its pulse.',
    ),
    Level.bellRope => (
      title: 'Three crossings',
      detail: 'Launch by Transfer. Watch what the last scoop carries.',
    ),
    Level.lastAnchor => (
      title: 'Two descents',
      detail: 'Trigger a pickup. Follow its pulse to the lower bank.',
    ),
    Level.firstBreath => (
      title: 'Give + arrow',
      detail: 'Fill a vent below a seed. Stone is too heavy to lift.',
    ),
    Level.airPocket => (
      title: 'Take + arrow',
      detail: 'Draw air from the capped tank. Give it to a vent.',
    ),
    Level.crossDraft => (
      title: 'Transfer + arrow',
      detail: 'Aim from a full tank across Nib to a vent. No other signs.',
    ),
    Level.wetHusk => (
      title: 'Water adds weight',
      detail: 'Pick up water from the dark seed. Wax sheds drops.',
    ),
    Level.seedExchange => (
      title: 'One supply',
      detail: 'Take back air before the first vent runs dry.',
    ),
    Level.shortGust => (
      title: 'Short gust',
      detail: 'A full vent blows for three seconds.',
    ),
    Level.ballastReturn => (
      title: 'Return trip',
      detail: 'Drain the seed above the jet. Carry its water down.',
    ),
    Level.catchTheGust => (
      title: 'Catch the gust',
      detail: 'Take air from a blowing vent before it runs dry.',
    ),
    Level.twinLift => (
      title: 'Two lifts',
      detail: 'The nearer drip soaks the porous seed. Wax stays dry.',
    ),
    Level.splitSky => (
      title: 'Two exits',
      detail: 'Drain one seed on the left or two on the right.',
    ),
    Level.pipeMouth => (
      title: 'Wet pipe',
      detail: 'Lighten the seed, then send air across the gap.',
    ),
    Level.borrowedBreath => (
      title: 'Live supply',
      detail: 'Transfer from the blowing vent, then drain the seed.',
    ),
    Level.highRegister => (
      title: 'High register',
      detail: 'An arrow reaches three cells. Look beyond the wall.',
    ),
    Level.counterflow => (
      title: 'Reverse the flow',
      detail: 'Save air from the waxed seed to lift the wet one.',
    ),
    Level.echoChamber => (
      title: 'Repeat the lift',
      detail: 'Recover the air underfoot to reach all three seeds.',
    ),
    Level.rainOrgan => (
      title: 'Rain organ',
      detail: 'Send air left before the rain. The second seed is soaked.',
    ),
    Level.upperGallery => (
      title: 'Upper gallery',
      detail: 'Take air high up. On the return, transfer before taking.',
    ),
    Level.thirdStop => (
      title: 'Three scoops',
      detail: 'Make space for water before the last lift.',
    ),
    Level.offBeat => (
      title: 'Overhead braid',
      detail: 'Scoop upwards through the wet braid. Look for a second supply.',
    ),
    Level.fullChorus => (
      title: 'Full chorus',
      detail: 'Both exits need three lifts. Which side needs more scoops?',
    ),
    Level.sandLift => (
      title: 'Lighten the dune',
      detail: 'Scoop sand and lift the rest. Save air for the waxed seed.',
    ),
    Level.stoneSkip => (
      title: 'Over the edge',
      detail: 'Push the stone into the pit. Leave time to scoop.',
    ),
    Level.dustLine => (
      title: 'Dust line',
      detail: 'Look for two pairs of tanks on the same diagonal.',
    ),
    Level.windStair => (
      title: 'Wind stair',
      detail: 'Aim the other way after the turn. Look up for air.',
    ),
    Level.stoneSieve => (
      title: 'Stone sieve',
      detail: 'Clear the sand and stone. Look above the last vent.',
    ),
    Level.dryBank => (
      title: 'Dry bank',
      detail: 'Empty the scoop between braid, sand and seed.',
    ),
    Level.reverseDrift => (
      title: 'Reverse drift',
      detail: 'Find the lower tank. Empty the scoop before taking water.',
    ),
    Level.sandglass => (
      title: 'Falling sand',
      detail: 'Clear both falling piles. Save air for the return.',
    ),
    Level.brakeDust => (
      title: 'Brake dust',
      detail: 'Recoil can carry Nib back under the first seed.',
    ),
    Level.duneDivide => (
      title: 'Dune divide',
      detail: 'Drain the braid at either turn before the return crossing.',
    ),
    Level.corkSpire => (
      title: 'Cork floats',
      detail: 'Lift the cork on the left. Refill after the turn.',
    ),
    Level.twoSpeeds => (
      title: 'Light and heavy',
      detail:
          'Recover air as the cork rises. The waxed seed rises more slowly.',
    ),
    Level.thePlummet => (
      title: 'Lower supply',
      detail: 'Send the first jet left. Look up for air after the drop.',
    ),
    Level.tightWeave => (
      title: 'Wet braid',
      detail: 'Drain the braid. Transfer across the lower passage.',
    ),
    Level.crossStitch => (
      title: 'Change cargo',
      detail:
          'Drain the braid, empty the scoop and save air for the last lift.',
    ),
    Level.underPressure => (
      title: 'Against the jet',
      detail: 'Descend against the jet. Reverse your aim after the turn.',
    ),
    Level.highShelf => (
      title: 'Overhead supply',
      detail: 'Drain the braid above you to reach the high tank.',
    ),
    Level.needleEye => (
      title: 'Narrow return',
      detail: 'Transfer along the bottom row. Drain the braid at the bend.',
    ),
    Level.crosswindCut => (
      title: 'Two diagonals',
      detail: 'Transfer through the cork lift. The same angle works below.',
    ),
    Level.forkedSpire => (
      title: 'Two routes',
      detail: 'Drain the braid overhead. Compare the two dunes.',
    ),
    Level.rainScreen => (
      title: 'Early rain',
      detail: 'Transfer before rain soaks the first seed. Wax sheds the drops.',
    ),
    Level.theDownpour => (
      title: 'Washed braid',
      detail: 'Drain the braid. Wax sheds the rain below.',
    ),
    Level.windfall => (
      title: 'Falling sand',
      detail: 'Drain the seed and free the scoop before the sand lands.',
    ),
    Level.stoneOrchard => (
      title: 'Stone and seed',
      detail: 'Push the stone over the edge. The tank is beyond it.',
    ),
    Level.overUnder => (
      title: 'Lower crossing',
      detail: 'Lift the cork and drain the hanging braid before turning left.',
    ),
    Level.rainshadow => (
      title: 'Rain and braid',
      detail:
          'Catch the first lift before the rain. Drain the braid at the bend.',
    ),
    Level.threeBends => (
      title: 'Three floors',
      detail: 'Aim Push at Heavy. Leave time for the stone to fall.',
    ),
    Level.theLastLedge => (
      title: 'Air after impact',
      detail: 'Push the stone into the pit. Leave a beat to cross.',
    ),
    Level.stormLadder => (
      title: 'Three crossings',
      detail: 'Pause between pushes. Watch what the last scoop carries.',
    ),
    Level.theLastGale => (
      title: 'Two descents',
      detail: 'Drain the right braid. Leave with full air and empty hands.',
    ),
    Level.openCircuit => (
      title: 'Push · Loose',
      detail: 'Spark pushes loose pieces. Align the jumper’s contacts.',
    ),
    Level.shortBranch => (
      title: 'Capacitor',
      detail: 'The petrol tray closes as it dries. Take delays launch.',
    ),
    Level.passingContact => (
      title: 'Heavy jumper',
      detail: 'Two pushes can carry it farther.',
    ),
    Level.steelReturn => (
      title: 'Steel',
      detail: 'Steel conducts. Mica and blue glass insulate.',
    ),
    Level.breakBeforeMake => (
      title: 'Two coils',
      detail: 'An open coil still draws the shortest pulse.',
    ),
    Level.drawIn => (
      title: 'Take + reach',
      detail: 'A salty braid conducts. Take holds the charge.',
    ),
    Level.inSeries => (
      title: 'Two gaps',
      detail: 'Follow the stripes. Charge crosses only to the right.',
    ),
    Level.priority => (
      title: 'Changing routes',
      detail: 'A pulse keeps the route it started on.',
    ),
    Level.followThrough => (
      title: 'Stacked contacts',
      detail: 'Climb into range to refill. Stack the two jumpers.',
    ),

    Level.firstContact => (
      title: 'Copper reed',
      detail: 'Tap to preview the gust. Water lets the jumper slide farther.',
    ),
    Level.crosswind => (
      title: 'Two gusts',
      detail: 'Brine climbs the wick. Give while the pulse travels.',
    ),
    Level.afterthought => (
      title: 'Travel time',
      detail: 'The wet rail slides easily. Hold contact past the reed.',
    ),
    Level.shelter => (
      title: 'Mica hood',
      detail: 'The hood blocks the gust. One push moves the hollow jumper.',
    ),
    Level.undercroft => (
      title: 'A return route',
      detail: 'Try circling four squares before leaving.',
    ),
    Level.leak => (
      title: 'Wet + Flammable',
      detail: 'Join the drop and peaks to heat the wet braid alone.',
    ),
    Level.wetFuse => (
      title: 'Wet + Flammable',
      detail: 'Touch drop to peaks. Give or Take skips dry fuel.',
    ),
    Level.falseTwin => (
      title: 'Loose + Electrically conductive',
      detail: 'Add a bolt to Push or Pull to skip the mica sled.',
    ),
    Level.handoff => (
      title: 'Two reeds',
      detail: 'Pitch slows the jumper. A contact can open behind the pulse.',
    ),
    Level.inTheLee => (
      title: 'Split reed',
      detail: 'A pulse through the jumper fuses it to solder in two beats.',
    ),
    Level.roundAgain => (
      title: 'Give + reach',
      detail: 'Refill a capacitor as you circle the lower shutter.',
    ),
    Level.buriedLine => (
      title: 'Under glass',
      detail: 'Glass insulates. The hollow jumper travels farther.',
    ),
    Level.softStop => (
      title: 'Brittle bridge',
      detail: 'A hard impact breaks the bridge. Try both exits.',
    ),
    Level.secondSkin => (
      title: 'Ceramic sleeve',
      detail: 'Crack the shell to expose copper.',
    ),
    Level.emptyShell => (
      title: 'Hollow core',
      detail: 'Watch the sealed contact rise as its chamber fills.',
    ),
    Level.slowLane => (
      title: 'Two films',
      detail: 'Pitch brakes the jumper more than water.',
    ),
    Level.lowFlame => (
      title: 'Evaporation',
      detail: 'Petrol evaporates. Fresh water dissolves the stop.',
    ),
    Level.hotWire => (
      title: 'Expansion',
      detail: 'A pulse heats the filament. Watch the gap close.',
    ),
    Level.silverSeam => (
      title: 'Solder',
      detail: 'Hold a charged jumper on solder for two beats to fuse it.',
    ),
    Level.twinPools => (
      title: 'Through or blind',
      detail: 'Only the through pad passes excess water down.',
    ),
    Level.reefCrest => (
      title: 'Wick',
      detail: 'The arrow shows brine climbing from the tank.',
    ),
    Level.saltLace => (
      title: 'Salt threshold',
      detail: 'Look for a white crystal. Fresh water insulates.',
    ),
    Level.ebbLine => (
      title: 'Drain a braid',
      detail: 'Pick up brine after the pulse clears the braid.',
    ),
    Level.rainFork => (
      title: 'Catch the drip',
      detail: 'Pick up water before another pulse takes the short path.',
    ),
    Level.seaFan => (
      title: 'Wet contacts',
      detail: 'Brine crosses the grate. The vented contact sinks.',
    ),
    Level.slackWater => (
      title: 'Hold the charge',
      detail: 'Take before launch. Give when the reed can stay upright.',
    ),
    Level.twoTides => (
      title: 'Two tides',
      detail: 'Try either coil first. Watch the draining pad and wick.',
    ),
    Level.oilSlick => (
      title: 'Separate layers',
      detail: 'Brine mixes below the oil. Let the short path drain.',
    ),
    Level.highBell => (
      title: 'Sealed shell',
      detail: 'Watch the gold contact rise to the upper rail.',
    ),
    Level.ballastBell => (
      title: 'Flooded shell',
      detail: 'Water enters the vent. The contact sinks.',
    ),
    Level.saltPin => (
      title: 'Salt stop',
      detail: 'Fresh water dissolves the stop. Avoid overshooting the pad.',
    ),
    Level.twinVaults => (
      title: 'Two stores',
      detail: 'Take from one capacitor. Aim Give at the other.',
    ),
    Level.turnstile => (
      title: 'One way',
      detail: 'Follow the stripes from each store to its coil.',
    ),
    Level.ebbReturn => (
      title: 'Falling water',
      detail: 'Watch the stores separate. Time the far refill.',
    ),
    Level.cutLoose => (
      title: 'Break the path',
      detail: 'Pick up brine just after the pulse crosses.',
    ),
    Level.lastSpark => (
      title: 'One charge left',
      detail: 'Isolate the spent coil. Try carrying brine to the right exit.',
    ),
    Level.theExchange => (
      title: 'Two routes',
      detail:
          'After the split, try taking a refill back and sending it across.',
    ),
    Level.quietBeat => (
      title: 'Still air',
      detail: 'Aim Give at one of the two stores as the reeds meet.',
    ),
    Level.firstDrops => (
      title: 'Dripstone',
      detail: 'Freeze the water below the stone to stop the drip.',
    ),
    Level.rainShadow => (
      title: 'Wet rush',
      detail:
          'The rush folds as its pores fill. Leave a path through the water.',
    ),
    Level.iceRaft => (
      title: 'Hanging ice',
      detail: 'Melt the middle to free the block below.',
    ),
    Level.bankedFire => (
      title: 'Charcoal',
      detail: 'Take cold to light charcoal. It outlasts resin.',
    ),
    Level.saltLine => (
      title: 'Brine',
      detail: 'Fresh water and brine are Liquid. Salt limits how much freezes.',
    ),
    Level.firstWash => (
      title: 'Salt mortar',
      detail: 'Fresh water dissolves the joint faster than brine.',
    ),
    Level.whiteMortar => (
      title: 'Saturation',
      detail: 'Five crystals mean saturated brine. Fresh water dissolves more.',
    ),
    Level.brineLock => (
      title: 'Meltwater',
      detail: 'Water can dissolve a salt joint from the side.',
    ),
    Level.shuttle => (
      title: 'Return trip',
      detail: 'Move the water. Push off both walls to circle back.',
    ),
    Level.breakwater => (
      title: 'Two ways down',
      detail: 'Push off the ice to circle back as the channel thaws.',
    ),
    Level.undertow => (
      title: 'Two currents',
      detail: 'Try looping around either side of the sponge.',
    ),
    Level.buoyancy => (
      title: 'Sponge',
      detail: 'A filling sponge becomes Heavy before it sinks.',
    ),
    Level.ballast => (
      title: 'Heavy',
      detail:
          'Add the square to Push or Pull to select Heavy pieces and walls.',
    ),
    Level.crossCurrent => (
      title: 'Loose + Wet',
      detail: 'Add a drop to Push or Pull to skip dry cork.',
    ),
    Level.competingSupply => (
      title: 'Shared water',
      detail: 'Scoop water as you swim. Watch which joints come loose.',
    ),
    Level.borrowedFire => (
      title: 'Frost Nib',
      detail: 'Give cold to freeze. Take cold to thaw. Transfer from water can freeze it too.',
    ),
    Level.firstRime => (
      title: 'Frost Nib',
      detail: 'Give Liquid ↑ to freeze. Take Meltable Ahead to thaw at 0.',
    ),
    Level.coldSpark => (
      title: 'Connected water',
      detail: 'Thaw a route around the granite. Loose ice rises.',
    ),
    Level.twoWells => (
      title: 'Sinking granite',
      detail: 'Sinking granite pushes water up. Give cold to both wells.',
    ),
    Level.foothold => (
      title: 'Heavy · Push or Pull',
      detail: 'Aim at walls or heavy pieces. Take cold to light timber.',
    ),
    Level.fourthBeat => (
      title: 'Thin margin',
      detail: 'Transfer from the iron. Push off before the ice closes.',
    ),
    Level.tradingPlaces => (
      title: 'Open water',
      detail: 'Freeze one path. Take Meltable Ahead opens the other.',
    ),
    Level.shortPool => (
      title: 'Hot channel',
      detail: 'Cut through the ice or follow the warm water below.',
    ),
    Level.firstDraw => (
      title: 'Flax thread',
      detail: 'Flax draws water and its heat. Dry flax burns quickly.',
    ),
    Level.returnFlame => (
      title: 'Resin knot',
      detail: 'Burning resin keeps heating the fuel it touches.',
    ),
    Level.plug => (
      title: 'Cork braid',
      detail: 'Pick up water to open a gap. It stays open as Nib passes.',
    ),
    Level.overTheCrest => (
      title: 'Lamp wick',
      detail: 'Fibres draw water uphill. Let them fill before scooping sand.',
    ),
    Level.narrowLanding => (
      title: 'Falling wick',
      detail: 'Let the wick land before the water reaches it.',
    ),
    _ => null,
  };

  bool get guided => examples.isNotEmpty;

  bool reached(Level lesson) => number >= lesson.number;
  bool get hasPhysicalGlyphs => index >= Level.corkLift.index;

  bool introducesAction(GlyphAction action) => reached(switch (action) {
    HeatAction.give => Level.kindling,
    HeatAction.take || HeatAction.transfer => Level.firstLight,
    PhysicalAction.push => Level.corkLift,
    PhysicalAction.wait1 ||
    PhysicalAction.wait2 ||
    PhysicalAction.wait3 => Level.interval,
    PhysicalAction.pull => Level.drawbridge,
    PhysicalAction.pickUp => Level.lastGrain,
    PhysicalAction.drop => Level.spillway,
  });

  bool introducesTarget(Property target) => reached(switch (target) {
    Property.flammable => Level.kindling,
    Property.meltable => Level.thinGlass,
    Property.liquid || Property.hot => Level.firstLight,
    Property.wetFlammable => Level.leak,
    Property.heavy => Level.ballast,
    Property.looseWet => Level.crossCurrent,
    Property.looseElectrical => Level.falseTwin,
    _ => throw ArgumentError.value(target),
  });

  // Suggestions only. No part of an example goes into either editor.
  List<Rule> get examples => switch (this) {
    Level.kindling => const [Rule(Property.flammable, Spell.ahead)],
    Level.thinGlass => const [Rule(Property.meltable, Spell.ahead)],
    Level.firstLight => const [
      Rule(
        Property.flammable,
        Spell.nearby,
        action: HeatAction.transfer,
        source: Property.hot,
      ),
    ],
    Level.siphon => const [
      Rule(
        Property.liquid,
        Spell.nearby,
        action: HeatAction.transfer,
        source: Property.hot,
      ),
      Rule(Property.meltable, Spell.ahead),
    ],
    _ => const [],
  };

  Prompt get introduction {
    final detail = switch (this) {
      Level.kindling => 'Light the timber to open Nib’s exit.',
      Level.thinGlass => 'Melt the glass to clear Nib’s path.',
      Level.firstLight =>
        'Transfer, or use three Take Liquid Nearby slots then Give Flammable.',
      Level.siphon =>
        'Molten lava shares heat. Lower the pool, then melt the glass.',
      _ => throw StateError('No introduction for $title'),
    };
    return (
      title: switch (this) {
        Level.firstLight => 'Use the heat in lava',
        Level.siphon => 'Combine two glyphs',
        _ => 'Add a glyph',
      },
      detail: detail,
    );
  }
}

// Keep the editor, saved drawing and blocked explanation in sync.
// The lesson only suggests missing signs. It never supplies them to the parser.
enum DrawingStep {
  action,
  source,
  target,
  reach,
  unknown,
  conflict,
  overlap,
  join,
  complete,
}

// Either Siphon glyph can come first, even when the player draws the
// material before the wave. The action takes priority when present.
extension LessonChoice on List<Rule> {
  Rule? forDraft(InkLines? ink, Composition draft) {
    if (length < 2) return firstOrNull;
    for (final rule in this) {
      if (ink?.any((line) => line.symbol == rule.action.stroke) ??
          (draft.action == rule.action)) {
        return rule;
      }
    }
    for (final rule in this) {
      if (ink?.any((line) => line.symbol == rule.target.stroke) ??
          (draft.target == rule.target)) {
        return rule;
      }
    }
    return first;
  }
}

extension DrawingLesson on InkLines {
  GlyphAction missingAction(GlyphAction suggested) {
    if (materialSigns.length != 2) return suggested;
    if (!wetFuelSigns || joinSegment == null) return HeatAction.transfer;
    return suggested == HeatAction.take ? HeatAction.take : HeatAction.give;
  }

  DrawingStep get nextStep {
    final symbols = map((line) => line.symbol).toList();
    if (symbols.contains(null)) return DrawingStep.unknown;
    final actions = symbols.where(
      (s) => HeatAction.values.any((a) => a.stroke == s),
    );
    final materials = materialSigns.map((line) => line.symbol).toList();
    final reaches = symbols.length - actions.length - materials.length;
    final transfer = actions.firstOrNull == GlyphStroke.transfer;
    if (actions.length > 1 ||
        materials.length >
            (actions.isEmpty || transfer || wetFuelSigns ? 2 : 1) ||
        (reaches > 1 &&
            !(reaches == 2 &&
                symbols.where((s) => s == GlyphStroke.nearby).length == 2))) {
      return DrawingStep.conflict;
    }
    if (materials.length == 2) {
      final joinedFuel = wetFuelSigns && joinSegment != null;
      if (transfer || (actions.isEmpty && !joinedFuel)) {
        if (transferSigns == null) return DrawingStep.overlap;
      } else if (!joinedFuel) {
        return DrawingStep.join;
      }
    }
    if (actions.isEmpty) return DrawingStep.action;
    if (transfer &&
        !materials.contains(GlyphStroke.hot) &&
        materials.length < 2) {
      return DrawingStep.source;
    }
    if (materials.length < (transfer ? 2 : 1)) return DrawingStep.target;
    if (reaches == 0) return DrawingStep.reach;
    return Inscription.fromStrokes(this).compile() == null
        ? DrawingStep.overlap
        : DrawingStep.complete;
  }

  String correction(
    GlyphAction suggested, {
    Level? level,
  }) => switch (nextStep) {
    DrawingStep.reach when level != null && !level.reached(Level.firstLight) =>
      'Add an arch for Ahead.',
    DrawingStep.join
        when level != null && !level.introducesTarget(Property.wetFlammable) =>
      'Keep just one target.',
    DrawingStep.unknown =>
      'Redraw the plain line (stroke ${indexWhere((line) => line.symbol == null) + 1}).',
    DrawingStep.conflict
        when any((line) => line.symbol == GlyphStroke.ahead) &&
            any(
              (line) => Spell.directions.any((d) => d.stroke == line.symbol),
            ) =>
      'Keep either the arch or the arrow.',
    DrawingStep.conflict => 'Use one stroke per sign in this slot.',
    DrawingStep.join => 'Touch the drop to the peaks for wet fuel.',
    DrawingStep.overlap => 'Separate the left and right signs.',
    DrawingStep.action => switch (missingAction(suggested)) {
      HeatAction.transfer => 'Add a horizontal wave for Transfer.',
      HeatAction.take => 'Add a V for Take.',
      _ => 'Add a vertical wave for Give.',
    },
    DrawingStep.source => 'Add a triangle on the left for Hot.',
    DrawingStep.target =>
      any((line) => line.symbol == GlyphStroke.transfer)
          ? 'Add the target on the right.'
          : 'Add a target sign.',
    DrawingStep.reach => 'Add an arch, circle or arrow.',
    DrawingStep.complete => throw StateError('Complete drawing'),
  };
}

extension GlyphLesson on Rule {
  bool matchesExample(Rule example) =>
      action == example.action &&
      (source == example.source ||
          action == HeatAction.transfer &&
              {
                source,
                example.source,
              }.containsAll([Property.hot, Property.liquid])) &&
      target == example.target;

  bool reversedBy(Rule? rule) =>
      action == HeatAction.transfer &&
      rule?.action == HeatAction.transfer &&
      rule?.source == target &&
      rule?.target == source;

  String get backwards => '${target.label} → ${source!.label}';

  String get targetSign => target == Property.liquid ? 'drop' : 'peaks';

  String repairDirection(bool drawing) => drawing
      ? 'Redraw the triangle left of the $targetSign.'
      : 'Set From to Hot and To to ${target.label}.';

  String get suggestion => switch (action) {
    HeatAction.transfer =>
      '${action.label} · ${source!.label} → ${target.label}',
    _ => '${action.label} · ${target.label}',
  };

  Prompt meaning(NibForm form) {
    if (action case PhysicalAction op) {
      if (target == Property.looseWet) {
        return (
          title: '${op.label} a loose wet piece',
          detail: 'Skip fixed walls and dry pieces.',
        );
      }
      if (target == Property.looseElectrical) {
        return (
          title: '${op.label} a loose conductor',
          detail: 'Skip fixed metal and mica.',
        );
      }
      return (title: op.label, detail: op.explanationFor(form));
    }
    final material = switch (target) {
      Property.flammable => 'flammable material',
      Property.wetFlammable => 'wet fuel',
      Property.liquid => 'liquid',
      Property.meltable => 'meltable material',
      Property.hot => 'hot material',
      Property.refillable =>
        form == NibForm.lodestone ? 'a winding' : 'a tank with space',
      Property.pressurized =>
        form == NibForm.lodestone ? 'a live winding' : 'a tank with air',
      Property.chargeable => 'an empty capacitor',
      Property.charged => 'a charged capacitor',
      _ => throw StateError('Invalid heat target'),
    };
    final resource = form.resource.toLowerCase();
    final title = switch (action) {
      PhysicalAction() => action.label,
      HeatAction.give => 'Nib gives $resource to $material',
      HeatAction.take => 'Nib takes $resource from $material',
      HeatAction.transfer when form == NibForm.lodestone =>
        'Move a pulse between windings',
      HeatAction.transfer when form == NibForm.gale =>
        'Move air directly between tanks',
      HeatAction.transfer =>
        'Move heat from ${source!.label} to ${target.label}',
    };
    return (
      title: title,
      detail: switch (reach) {
        Spell.nearby when form == NibForm.spark || form.usesStores =>
          'Check Nib’s 3 × 3.',
        Spell.nearby => 'Nearby shares a pulse across matches.',
        Spell.ahead when action != HeatAction.transfer =>
          'Ahead checks the adjacent barrier.',
        Spell.ahead => transferAheadHint,
        _ when action == HeatAction.transfer =>
          '${reach.reachLabel} · Source to target ahead of Nib or across Nib.',
        _ => '${reach.reachLabel} checks the adjacent cell.',
      },
    );
  }
}

extension RunLesson on Attempt {
  int get unreadable => marks.indexWhere((m) => !m.isEmpty && m.parts == null);

  // Reach is independent of the suggested action. A Take from water or a
  // transfer from cold glass does not cover the lava-to-water lesson.
  Iterable<Rule> missingExamples([int? editing]) sync* {
    Rule? deferred;
    for (final example in level.examples) {
      final others = instructions.indexed
          .where((entry) => entry.$1 != editing)
          .map((entry) => entry.$2)
          .whereType<Rule>();
      if (others.any(example.matchesExample)) continue;
      // Suggest the other Siphon glyph in a fresh slot, but still follow
      // a horizontal wave if the player chooses to draw it here instead.
      if (editing != null &&
          marks[editing].isEmpty &&
          others.any(example.reversedBy)) {
        deferred = example;
      } else {
        yield example;
      }
    }
    if (deferred != null) yield deferred;
  }

  String correctionFor(int index) {
    final ink = marks[index].ink!;
    for (final op in PhysicalAction.values) {
      if (!ink.any((line) => line.symbol == op.stroke)) continue;
      if (!op.needsReach) return 'Draw ${op.label} alone.';
      if (op == PhysicalAction.pickUp) return 'Add only a reach to Pick up.';
      if (!level.introducesTarget(Property.heavy)) {
        return 'Use ${op.label} with a reach.';
      }
      if (form == NibForm.spark &&
          level.introducesTarget(Property.looseElectrical)) {
        return 'Use ${op.label} with a reach. Add Heavy or a bolt, never both.';
      }
      return 'Use ${op.label} with a reach. Heavy is optional.';
    }
    if (form.usesStores) {
      return 'Draw Give, Take or Transfer with just a reach.';
    }
    if (form == NibForm.spark) {
      return 'Draw a Give wave or Take V with just a reach.';
    }
    final lesson = missingExamples(index).toList().forDraft(ink, emptySlot);
    return ink.correction(lesson?.action ?? HeatAction.give, level: level);
  }

  // A reversed transfer is readable. Keep its actual meaning and point
  // back to that slot only while the suggested transfer is still missing.
  ({int index, Rule lesson})? get reversedTransfer {
    for (final lesson in missingExamples()) {
      final index = instructions.indexWhere(lesson.reversedBy);
      if (index >= 0) return (index: index, lesson: lesson);
    }
    return null;
  }

  int get repairSlot {
    if (unreadable >= 0) return unreadable;
    if (reversedTransfer case final repair?) return repair.index;
    for (final (index, example) in level.physicalExamples.indexed) {
      if (marks[index].parts != example) return index;
    }
    if (level.guided) {
      final wrong = instructions.indexWhere(
        (rule) => rule != null && !level.examples.any(rule.matchesExample),
      );
      if (wrong >= 0) return wrong;
    }
    final blank = instructions.indexOf(null);
    return blank < 0 ? 0 : blank;
  }

  Prompt get ready {
    if (marks.every((m) => m.isEmpty)) return level.introduction;
    final invalid = unreadable;
    if (invalid >= 0) {
      return (
        title: 'Check glyph ${invalid + 1}',
        detail: correctionFor(invalid),
      );
    }
    if (reversedTransfer case final repair?) {
      return (
        title: 'Glyph ${repair.index + 1} · ${repair.lesson.backwards}',
        detail: repair.lesson.repairDirection(marks[repair.index].ink != null),
      );
    }
    if (missingExamples().firstOrNull case final next?) {
      final second =
          level == Level.siphon &&
          program.length == 1 &&
          level.examples.any(program.single.matchesExample);
      return (
        title: second ? 'Add a second glyph' : 'Try ${next.suggestion}',
        detail: second
            ? next.suggestion
            : switch (next.action) {
                HeatAction.transfer =>
                  'Triangle left, ${next.targetSign} right.',
                _ => 'Draw a vertical wave for Give.',
              },
      );
    }
    if (program.length > 1) {
      return (
        title: 'Nib tries glyphs from left to right',
        detail: 'Nib checks each slot once per beat. Drag to reorder.',
      );
    }
    final rule = program.single;
    return (
      title: rule.meaning(form).title,
      detail: level == Level.kindling
          ? 'Hold any object to inspect it. Press play.'
          : 'Press play. The glyph repeats while it can.',
    );
  }

  Prompt get waiting {
    if (sources.any((cell) => cell.molten && cell.falling)) {
      return (
        title: 'Lava flows down',
        detail: 'It spreads while hot and hardens at 15% heat.',
      );
    }
    if (program.length > 1) {
      return (
        title: 'Nib keeps checking from left to right',
        detail: 'If a glyph can’t act, Nib skips it for free.',
      );
    }
    final rule = program.firstOrNull;
    if (rule != null && rule.aimedTransfer) {
      return (
        title: 'Line up with Nib',
        detail: rule.reach == Spell.ahead
            ? transferAheadHint
            : transferArrowHint,
      );
    }
    if (rule?.action == HeatAction.transfer) {
      return (
        title: 'Waiting for a source and target',
        detail: 'Both must be in Nib’s 3×3.',
      );
    }
    if (rule?.reach == Spell.nearby) {
      return (
        title: 'Nearby checks Nib’s 3×3',
        detail: 'Nib reaches through walls and across closed corners.',
      );
    }
    if (rule != null && rule.reach.direction != null) return rule.meaning(form);
    return (
      title: 'Ahead checks the next barrier',
      detail: 'The glyph waits until it’s adjacent.',
    );
  }

  // The first two rooms have just one barrier. Its state survives a pause
  // or a trip to Home even after the last glow has faded.
  Prompt? get reaction {
    if (carriedMass > 0) {
      return (
        title: 'Melted glass weighs Nib down',
        detail: 'Nib rises again as the glass drains.',
      );
    }
    if (level == Level.siphon && flows.any((f) => f.toWater > 0)) {
      return (
        title: 'Hot slag warms the water',
        detail: 'As the glass cools, water can turn to steam.',
      );
    }
    if (level == Level.kindling && fuel.single.lit) {
      return (
        title: 'Three pulses lit the timber',
        detail: 'Nib gave 4 heat each time, 12 in all.',
      );
    }
    if (level == Level.thinGlass && panes.single.full) {
      return (
        title: 'The glass falls at 32 heat',
        detail: 'Hot glass and warm water can melt touching ice.',
      );
    }
    if (level == Level.firstLight && fuel.any((b) => b.lit)) {
      return (
        title: 'The timber caught fire',
        detail: 'Lava supplied the heat. Nib kept the flame.',
      );
    }
    return null;
  }

  String material(ThermalCell cell) => switch (cell) {
    HeatSource() when isCopper(cell) => 'copper',
    HeatSource() => isIron(cell) ? 'iron' : 'lava',
    Body() => appearance(cell).name,
  };

  // Capture the event on the beat, before the next scan clears transfers.
  // Keep the explanation readable through the reaction and the climb.
  Prompt get pulseLesson {
    if (casts.length > 2) {
      String row(Iterable<GlyphCast> group) => group
          .map((cast) {
            final slot = instructions.indexOf(cast.rule) + 1;
            return 'Glyph $slot · ${_pulseAmount(cast)}';
          })
          .join('   ');
      return (title: row(casts.take(2)), detail: row(casts.skip(2)));
    }
    if (casts.length == 2) {
      return (title: _summary(casts.first), detail: _summary(casts.last));
    }
    final cast = casts.single;
    final rule = cast.rule;
    final first = cast.transfers.keys.first;
    final split = cast.transfers.length > 1;
    final title = _summary(cast);
    final detail = switch (first) {
      _ when frost && rule.action == HeatAction.give =>
        'Giving cold cools the target.',
      _ when frost && rule.action == HeatAction.take =>
        'Taking cold warms the target.',
      _ when rule.action == HeatAction.take =>
        'Nib refills by cooling the target.',
      _ when split => 'Nearby splits one pulse among them.',
      HeatSource() => 'Stored heat makes this cell Hot.',
      Body()
          when first.meltsToWater &&
              first.property == Property.liquid &&
              rule.target == Property.meltable =>
        'The ice melted. Liquid now matches.',
      Body() when first.property == Property.liquid =>
        first.passable
            ? 'The water is low enough to pass.'
            : first.evaporating
            ? 'Water turns to steam. The pool falls.'
            : 'The water warms before it boils.',
      Body() when level == Level.firstLight && !first.lit =>
        'Heat spreads into the adjoining timber.',
      Body() when first.lit =>
        'The ${material(first)} caught fire at ${first.heatLimit ~/ quanta} heat.',
      Body() when first.boundWater > 0 =>
        'Heat dries the ${material(first)} before it burns.',
      Body() when first.full => 'The glass melts and falls onto the path.',
      Body() when first.warmup > 0 && first.received >= first.warmup =>
        'Glass holds ash until the pane falls at ${first.heatLimit ~/ quanta} heat.',
      Body() =>
        '${amount(first.received / quanta)} of ${first.heatLimit ~/ quanta} heat to ${first.property == Property.flammable ? "ignite" : "melt"}.',
    };
    return (title: title, detail: detail);
  }

  String _pulseAmount(GlyphCast cast) {
    final unit = cast.donor == null ? form.resource.toLowerCase() : 'heat';
    return '${glyphHeat(cast.amount)} $unit';
  }

  String _summary(GlyphCast cast) {
    final rule = cast.rule;
    final transfers = cast.transfers;
    final slot = instructions.indexOf(rule) + 1;
    final prefix = program.length > 1 ? 'Glyph $slot · ' : '';
    final first = transfers.keys.first;
    final split = transfers.length > 1;
    final cells = split
        ? '${transfers.length} cells'
        : first is Body &&
              first.meltsToWater &&
              rule.target == Property.meltable
        ? 'ice'
        : material(first);
    final quantity = _pulseAmount(cast);
    final title = switch (rule.action) {
      PhysicalAction() => rule.action.label,
      HeatAction.give => 'Nib → $cells · $quantity',
      HeatAction.take => '$cells → Nib · $quantity',
      HeatAction.transfer => '${material(cast.donor!)} → $cells · $quantity',
    };
    return '$prefix$title';
  }
}
