import 'recognizer.dart';
import 'shaft.dart';

typedef Prompt = ({String title, String detail});

extension Lesson on Level {
  Prompt? get materialLesson => switch (this) {
    Level.corkLift => (
      title: 'Push',
      detail: 'Loose matches free pieces. Heavy includes walls. Nib recoils on contact.',
    ),
    Level.interval => (
      title: 'Wait',
      detail: 'Casting pauses while Nib keeps moving.',
    ),
    Level.kickoff => (
      title: 'Heat and water',
      detail: 'Water cools the cork. Repeated pulses can heat it faster than it cools.',
    ),
    Level.drawbridge => (
      title: 'Pull',
      detail:
          'A pull draws a loose block closer. A fixed wall draws Nib instead.',
    ),
    Level.elbow => (
      title: 'Nearby',
      detail: 'Nearby reaches Nib’s cell and its neighbours, even diagonally.',
    ),
    Level.lastGrain => (
      title: 'Pick up',
      detail: 'Loose pieces and liquid add weight to Nib. A wet object can hold loose liquid.',
    ),
    Level.rainRoom || Level.spillway => (
      title: 'Drop',
      detail: 'Released cargo keeps Nib’s speed and direction.',
    ),
    Level.cistern => (
      title: 'Liquid',
      detail: 'Water and molten lava are liquid. Water can freeze as it loses heat.',
    ),
    Level.throughStone => (
      title: 'Twin arrows',
      detail: 'The magnetic field spreads sideways through stone.',
    ),
    Level.twoTeeth || Level.wedge => (
      title: 'Stored pulses',
      detail: 'A battery or powered winding can supply a pulse.',
    ),
    Level.ironBallast => (
      title: 'Water adds weight',
      detail: 'A wet magnet is harder to lift.',
    ),
    Level.acrossTheSeam => (
      title: 'Transfer',
      detail: 'A pulse can travel directly from a battery to a winding.',
    ),
    Level.redEnds => (
      title: 'Iron',
      detail: 'A powered copper ceiling attracts iron and Nib.',
    ),
    Level.graft => (
      title: 'Induction',
      detail: 'A rising magnet slows at the violet ring and powers its matching arrow.',
    ),
    Level.backstroke => (
      title: 'Induction',
      detail: 'A falling magnet triggers the blue pickup.',
    ),
    Level.softLanding || Level.bellRope || Level.lastAnchor => (
      title: 'Stored pulses',
      detail: 'A pickup can store a pulse in a battery for later.',
    ),
    Level.firstBreath || Level.shortGust => (
      title: 'Vents',
      detail: 'A full vent blows upward until it runs out of air.',
    ),
    Level.airPocket ||
    Level.upperGallery ||
    Level.thePlummet ||
    Level.highShelf => (
      title: 'Air tanks',
      detail: 'A capped tank holds air until a glyph draws it out.',
    ),
    Level.crossDraft ||
    Level.highRegister ||
    Level.dustLine ||
    Level.crosswindCut => (
      title: 'Transfer',
      detail:
          'Air can move directly between aligned tanks, even through walls.',
    ),
    Level.wetHusk ||
    Level.twinLift ||
    Level.rainScreen ||
    Level.theDownpour => (
      title: 'Rain',
      detail:
          'Porous seeds soak up water and get heavier. Wax sheds the drops.',
    ),
    Level.seedExchange ||
    Level.catchTheGust ||
    Level.borrowedBreath ||
    Level.counterflow ||
    Level.echoChamber => (
      title: 'Reusing air',
      detail: 'A blowing vent can still supply air until it runs dry.',
    ),
    Level.ballastReturn || Level.underPressure => (
      title: 'Carried water',
      detail: 'Carried water helps Nib descend against a jet.',
    ),
    Level.splitSky ||
    Level.pipeMouth ||
    Level.rainOrgan ||
    Level.fullChorus => (
      title: 'Wet seeds',
      detail: 'A soaked seed stays down until it loses water.',
    ),
    Level.thirdStop ||
    Level.dryBank ||
    Level.reverseDrift ||
    Level.crossStitch ||
    Level.windfall => (
      title: 'Limited space',
      detail: 'Water and sand share the same limited space.',
    ),
    Level.offBeat ||
    Level.duneDivide ||
    Level.tightWeave ||
    Level.needleEye ||
    Level.forkedSpire ||
    Level.overUnder ||
    Level.rainshadow ||
    Level.theLastGale => (
      title: 'Wet braid',
      detail: 'A braid swells as it absorbs water and shrinks as it dries.',
    ),
    Level.sandLift || Level.sandglass => (
      title: 'Sand',
      detail: 'A smaller pile is easier for a jet to lift.',
    ),
    Level.stoneSkip ||
    Level.stoneSieve ||
    Level.stoneOrchard ||
    Level.theLastLedge => (
      title: 'Stone',
      detail: 'Stone falls when it loses support. A jet cannot lift it.',
    ),
    Level.windStair => (
      title: 'Aim',
      detail: 'An arrow keeps its direction when Nib turns.',
    ),
    Level.brakeDust || Level.stormLadder => (
      title: 'Recoil',
      detail: 'Nib keeps moving after a push, even while casting pauses.',
    ),
    Level.corkSpire || Level.twoSpeeds => (
      title: 'Lift',
      detail: 'The same jet lifts light cargo more easily than heavy cargo.',
    ),
    Level.threeBends => (
      title: 'Heavy',
      detail: 'Heavy matches dense blocks and fixed walls.',
    ),
    Level.openCircuit => (
      title: 'Jumpers',
      detail: 'A jumper conducts between its top and bottom contacts.',
    ),
    Level.shortBranch => (
      title: 'Petrol',
      detail: 'The contact closes as the petrol evaporates.',
    ),
    Level.passingContact => (
      title: 'Heavy jumpers',
      detail: 'A heavy jumper gains less speed from the same push.',
    ),
    Level.steelReturn => (
      title: 'Conductors',
      detail: 'Steel conducts electricity. Mica and glass insulate.',
    ),
    Level.breakBeforeMake || Level.priority => (
      title: 'Pulse routes',
      detail:
          'A pulse follows the shortest path at launch, even to an open coil.',
    ),
    Level.drawIn || Level.slackWater || Level.twinVaults || Level.quietBeat => (
      title: 'Charge',
      detail:
          'An empty capacitor waits for a charge before it can launch a pulse.',
    ),
    Level.inSeries || Level.turnstile => (
      title: 'Directional contacts',
      detail: 'Stripes show which way a pulse can cross.',
    ),
    Level.followThrough => (
      title: 'Stacked contacts',
      detail: 'Jumpers conduct through touching pads.',
    ),
    Level.firstContact || Level.afterthought || Level.slowLane => (
      title: 'Friction',
      detail: 'Water lets a jumper slide farther. Pitch slows it down.',
    ),
    Level.crosswind || Level.reefCrest || Level.twoTides => (
      title: 'Wicks',
      detail: 'Brine climbs a wick and can connect a circuit.',
    ),
    Level.shelter => (
      title: 'Mica hood',
      detail: 'The hood shields the jumper from gusts.',
    ),
    Level.undercroft => (
      title: 'Return paths',
      detail: 'Nib can revisit a passage after the room changes.',
    ),
    Level.leak || Level.wetFuse => (
      title: 'Wet + Flammable',
      detail: 'Wet fuel stops matching as soon as it dries.',
    ),
    Level.falseTwin => (
      title: 'Loose conductors',
      detail: 'A loose conductor can move and carry charge. Mica insulates.',
    ),
    Level.handoff => (
      title: 'Moving contacts',
      detail: 'A contact can open safely once the pulse has passed.',
    ),
    Level.inTheLee || Level.silverSeam => (
      title: 'Solder',
      detail:
          'A pulse softens solder. Lasting contact fuses the jumper in place.',
    ),
    Level.roundAgain || Level.ebbReturn => (
      title: 'Recharging',
      detail: 'A capacitor can accept a fresh charge after launch.',
    ),
    Level.buriedLine => (
      title: 'Insulation',
      detail: 'Glass breaks the electrical path even when copper is visible.',
    ),
    Level.softStop => (
      title: 'Ceramic bridge',
      detail: 'A hard impact breaks the conductor.',
    ),
    Level.secondSkin => (
      title: 'Ceramic sleeve',
      detail: 'A hard impact exposes the copper inside.',
    ),
    Level.emptyShell || Level.highBell => (
      title: 'Sealed float',
      detail: 'Rising water lifts the contact toward the upper rail.',
    ),
    Level.lowFlame || Level.saltPin => (
      title: 'Salt stop',
      detail: 'Fresh water dissolves the stop and releases the contact.',
    ),
    Level.hotWire => (
      title: 'Expansion',
      detail: 'A passing pulse heats the strip until it bridges the gap.',
    ),
    Level.twinPools => (
      title: 'Reef pads',
      detail: 'A through pad passes excess water down. A blind pad holds it.',
    ),
    Level.saltLace ||
    Level.ebbLine ||
    Level.rainFork ||
    Level.cutLoose ||
    Level.lastSpark ||
    Level.theExchange => (
      title: 'Brine',
      detail: 'Salty water conducts. A dry gap breaks the circuit.',
    ),
    Level.seaFan || Level.ballastBell => (
      title: 'Flooding float',
      detail: 'Water enters the vented shell and the contact sinks.',
    ),
    Level.oilSlick => (
      title: 'Separate layers',
      detail: 'Brine mixes below the oil.',
    ),
    Level.firstDrops => (
      title: 'Dripstone',
      detail: 'Ice below the stone blocks the drip.',
    ),
    Level.rainShadow => (
      title: 'Wet rush',
      detail: 'The rush folds as its pores fill.',
    ),
    Level.iceRaft => (
      title: 'Hanging ice',
      detail: 'Ice falls when it loses its support.',
    ),
    Level.bankedFire => (
      title: 'Charcoal',
      detail: 'Charcoal releases heat for longer than resin.',
    ),
    Level.saltLine => (
      title: 'Brine',
      detail: 'Dissolved salt limits how much water can freeze.',
    ),
    Level.firstWash || Level.brineLock => (
      title: 'Salt mortar',
      detail: 'Fresh water dissolves the joint faster than brine.',
    ),
    Level.whiteMortar => (
      title: 'Saturation',
      detail: 'Saturated brine can dissolve more salt after fresh water dilutes it.',
    ),
    Level.shuttle || Level.breakwater => (
      title: 'Recoil',
      detail: 'Pushing against a fixed surface sends Nib the other way.',
    ),
    Level.undertow || Level.buoyancy => (
      title: 'Sponge',
      detail: 'A filling sponge becomes Heavy before it sinks.',
    ),
    Level.ballast || Level.foothold => (
      title: 'Heavy',
      detail: 'Fixed walls and heavy pieces share the Heavy property.',
    ),
    Level.crossCurrent => (
      title: 'Loose + Wet',
      detail: 'Only wet pieces that can move match both properties.',
    ),
    Level.competingSupply => (
      title: 'Shared water',
      detail: 'Water spreads through connected openings and dissolves exposed salt.',
    ),
    Level.borrowedFire || Level.firstRime || Level.tradingPlaces => (
      title: 'Frost',
      detail: 'Giving cold can freeze water. Taking cold can thaw ice.',
    ),
    Level.coldSpark => (
      title: 'Loose ice',
      detail: 'Loose ice floats in water and falls in air.',
    ),
    Level.twoWells => (
      title: 'Granite',
      detail: 'Sinking granite pushes water up.',
    ),
    Level.fourthBeat => (
      title: 'Iron',
      detail: 'Warm iron can supply heat until it cools.',
    ),
    Level.shortPool => (
      title: 'Warm water',
      detail: 'Warm water melts ice it touches.',
    ),
    Level.firstDraw => (
      title: 'Flax thread',
      detail: 'Flax draws in water and its heat. Dry flax burns quickly.',
    ),
    Level.plug => (
      title: 'Cork braid',
      detail: 'A wet braid shrinks as it loses water.',
    ),
    Level.narrowLanding || Level.overTheCrest => (
      title: 'Lamp wick',
      detail: 'Fibres carry water uphill.',
    ),
    Level.returnFlame => (
      title: 'Resin knot',
      detail: 'Burning resin heats the fuel it touches.',
    ),
    _ => null,
  };

  bool get guided => switch (this) {
    Level.kindling ||
    Level.thinGlass ||
    Level.firstLight ||
    Level.siphon => true,
    _ => false,
  };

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
    Property.loose || Property.heavy || Property.looseOrHeavy => Level.corkLift,
    Property.charged || Property.chargeable => Level.openCircuit,
    Property.pressurized || Property.refillable => Level.firstBreath,
    Property.looseWet => Level.crossCurrent,
    Property.looseElectrical => Level.falseTwin,
    _ => throw ArgumentError.value(target),
  });

  Prompt get introduction => switch (this) {
    Level.kindling => (
      title: 'Add a glyph',
      detail: 'Timber burns when it gets hot enough.',
    ),
    Level.thinGlass => (
      title: 'Add a glyph',
      detail: 'Glass softens as it heats, then melts and falls.',
    ),
    Level.firstLight => (
      title: 'Lava stores heat',
      detail: 'Heat can move between materials without draining Nib.',
    ),
    Level.siphon => (
      title: 'Boiling water',
      detail: 'The pool drops as water turns to steam.',
    ),
    _ => throw StateError('No introduction for $title'),
  };
}

enum DrawingStep {
  action,
  endpoints,
  target,
  reach,
  unknown,
  conflict,
  overlap,
  join,
  complete,
}

extension DrawingLesson on InkLines {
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
    // Either endpoint can be drawn first. Its property does not decide its side.
    if (transfer && materials.length < 2) return DrawingStep.endpoints;
    if (materials.isEmpty) return DrawingStep.target;
    if (reaches == 0) return DrawingStep.reach;
    return Inscription.fromStrokes(this).compile() == null
        ? DrawingStep.overlap
        : DrawingStep.complete;
  }

  String correction({Level? level}) => switch (nextStep) {
    DrawingStep.reach when level != null && !level.reached(Level.firstLight) =>
      'Add an arch for Ahead.',
    DrawingStep.join
        when level != null && !level.introducesTarget(Property.wetFlammable) =>
      'Keep just one target.',
    DrawingStep.unknown => 'Redraw the plain line.',
    DrawingStep.conflict
        when any((line) => line.symbol == GlyphStroke.ahead) &&
            any(
              (line) => Spell.directions.any((d) => d.stroke == line.symbol),
            ) =>
      'Keep either the arch or the arrow.',
    DrawingStep.conflict => 'Use one stroke per sign in this slot.',
    DrawingStep.join => 'Touch the drop to the peaks for wet fuel.',
    DrawingStep.overlap => 'Separate the left and right signs.',
    DrawingStep.action => 'An action tells Nib what to do.',
    DrawingStep.endpoints =>
      'Transfer reads the source on the left and the target on the right.',
    DrawingStep.target => 'Add a target sign.',
    DrawingStep.reach => 'Add an arch, circle or arrow.',
    DrawingStep.complete => throw StateError('Complete drawing'),
  };
}

extension GlyphLesson on Rule {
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
      return (
        title: op.beats > 0 ? 'Wait' : op.label,
        detail: op.explanationFor(form),
      );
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
        form == NibForm.lodestone
            ? 'a powered winding or battery'
            : 'a tank with air',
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
        'Move a pulse to a winding',
      HeatAction.transfer when form == NibForm.gale =>
        'Move air directly between tanks',
      HeatAction.transfer =>
        'Move heat from ${source!.label} to ${target!.label}',
    };
    return (
      title: title,
      detail: switch (reach) {
        Spell.nearby when form == NibForm.spark || form.usesStores =>
          'Nearby selects the closest match.',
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
  int get unreadable {
    for (final (index, mark) in marks.indexed) {
      if (!mark.isEmpty && instructions[index] == null) return index;
    }
    return -1;
  }

  String correctionFor(int index) {
    final ink = marks[index].ink;
    if (ink == null) return 'Choose a target that matches the action.';
    for (final op in PhysicalAction.values) {
      if (!ink.any((line) => line.symbol == op.stroke)) continue;
      if (op.beats > 0) return 'Wait uses its own slot.';
      if (!op.needsReach) return 'Drop uses its own slot.';
      return 'Add a target property and a reach to ${op.label}.';
    }
    if (form.usesStores) {
      return 'Use a store property and a reach. Transfer needs both ends.';
    }
    if (form == NibForm.spark) {
      return 'Add the capacitor property and a reach.';
    }
    return ink.correction(level: level);
  }

  int get repairSlot {
    if (unreadable >= 0) return unreadable;
    if (level.guided && program.length == 1) {
      return instructions.indexOf(program.single);
    }
    final blank = instructions.indexOf(null);
    return blank < 0 ? 0 : blank;
  }

  Prompt get ready {
    if (marks.every((m) => m.isEmpty)) return level.introduction;
    final invalid = unreadable;
    if (invalid >= 0) {
      return (title: 'Check the drawing', detail: correctionFor(invalid));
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
        detail: 'It spreads while hot and hardens as it cools.',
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
        detail: 'Both must be in Nib’s cell or its neighbours.',
      );
    }
    if (rule?.reach == Spell.nearby) {
      return (
        title: 'Nearby includes diagonal neighbours',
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
        title: 'The timber caught fire',
        detail: 'Burning timber turns to ash and clears the path.',
      );
    }
    if (level == Level.thinGlass && panes.single.full) {
      return (
        title: 'The hot glass melts and falls',
        detail: 'Hot glass and warm water can melt touching ice.',
      );
    }
    if (level == Level.firstLight && fuel.any((b) => b.lit)) {
      return (
        title: 'The timber caught fire',
        detail: 'Fire spreads between touching pieces of timber.',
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
      return (
        title: 'Glyphs act in order',
        detail: 'Each glyph sees the changes made by earlier glyphs.',
      );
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
      _ when split => 'Nearby shares the pulse across matches.',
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
      Body() when first.lit => 'The ${material(first)} caught fire.',
      Body() when first.boundWater > 0 =>
        'Heat dries the ${material(first)} before it burns.',
      Body() when first.full => 'The glass melts and falls onto the path.',
      Body() when first.warmup > 0 && first.received >= first.warmup =>
        'The pane supports ash until it melts.',
      Body() when first.property == Property.flammable =>
        'The ${material(first)} heats up before it catches fire.',
      Body() => 'The ${material(first)} warms until it melts.',
    };
    return (title: title, detail: detail);
  }

  String _summary(GlyphCast cast) {
    final first = cast.transfers.keys.first;
    final target = cast.transfers.length > 1
        ? 'nearby matches'
        : first is Body &&
              first.meltsToWater &&
              cast.rule.target == Property.meltable
        ? 'ice'
        : material(first);
    final resource = form.resource.toLowerCase();
    return switch (cast.rule.action) {
      PhysicalAction() => cast.rule.action.label,
      HeatAction.give => 'Nib gives $resource to $target',
      HeatAction.take => 'Nib takes $resource from $target',
      HeatAction.transfer =>
        '${material(cast.donor!)} supplies heat to $target',
    };
  }
}
