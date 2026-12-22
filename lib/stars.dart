part of 'shaft.dart';

enum RoomStar { escape, ingenuity, discovery, mastery }

enum Mouth {
  left('Left'),
  middle('Middle'),
  right('Right'),
  top('Top'),
  bottom('Bottom');

  const Mouth(this.label);
  final String label;
}

extension StarBook on Level {
  int get starCount => switch (this) {
    Level.drawIn ||
    Level.falseTwin ||
    Level.roundAgain ||
    Level.eyeOfTheStorm => 3,
    Level.lastSpark ||
    Level.theExchange ||
    Level.stormLadder ||
    Level.bellRope ||
    Level.lastAnchor ||
    Level.theLastGale => 4,
    Level.kindling ||
    Level.thinGlass ||
    Level(spark: true) ||
    Level(lodestone: true) ||
    Level(gale: true) => 1,
    Level.wetFuse ||
    Level.shuttle ||
    Level.breakwater ||
    Level.foundry ||
    Level.threeChimneys ||
    Level.elbow ||
    Level.cathedral ||
    Level.conservatory ||
    Level.fork ||
    Level.pendulum ||
    Level.rekindling ||
    Level.undertow ||
    Level.motherLiquor ||
    Level.icefall ||
    Level.afterglow ||
    Level.lastCrossing => 4,
    _ => 3,
  };

  // Column, row and accessible description for the star marker.
  (int, int, String)? get starTarget => switch (this) {
    Level.drawbridge => (2, 2, 'Cork starting cell'),
    Level.counterweight => (3, 10, 'Sand pit'),
    Level.conservatory => (6, 4, 'Above the rush'),
    Level.shallows => (4, 2, 'Ice beside Nib'),
    Level.afterglow => (2, 7, 'Above the lower exit'),
    _ => null,
  };

  List<Mouth> get collection => switch (this) {
    Level.threeChimneys => const [Mouth.left, Mouth.middle, Mouth.right],
    Level.skatingHall => const [Mouth.left, Mouth.top],
    Level.cathedral => const [Mouth.top, Mouth.right, Mouth.bottom, Mouth.left],
    Level.conservatory => const [Mouth.top, Mouth.left, Mouth.bottom],
    _ => const [],
  };
}

// Presence of a record awards Escape, including rooms from older saves.
class StarRecord {
  const StarRecord({
    this.ingenuity = false,
    this.discovery = false,
    this.mastery = false,
    this.exits = const {},
    this.shortExits = const {},
    this.fewest,
    this.mostHeat,
  });

  final bool ingenuity, discovery, mastery;
  final Set<Mouth> exits, shortExits;
  final int? fewest, mostHeat;

  bool earned(RoomStar star) => switch (star) {
    RoomStar.escape => true,
    RoomStar.ingenuity => ingenuity,
    RoomStar.discovery => discovery,
    RoomStar.mastery => mastery,
  };
  int get count => RoomStar.values.where(earned).length;

  Map<String, Object?> toJson() => {
    'ingenuity': ingenuity,
    'discovery': discovery,
    if (mastery) 'mastery': true,
    'exits': [for (final exit in exits) exit.name],
    'shortExits': [for (final exit in shortExits) exit.name],
    'fewest': fewest,
    'mostHeat': mostHeat,
  };

  factory StarRecord.fromJson(Level level, Map<String, dynamic> data) {
    Set<Mouth> read(String key) => {
      for (final exit in level.collection)
        if (data[key] is List && (data[key] as List).contains(exit.name)) exit,
    };
    int? best(String key, int limit) {
      final value = data[key];
      return value is int && value >= 0 && value <= limit ? value : null;
    }

    return StarRecord(
      ingenuity: level.starCount > 1 && data['ingenuity'] == true,
      discovery: level.starCount > 1 && data['discovery'] == true,
      mastery:
          level.starCount == 4 &&
          (data['mastery'] == true || data['variation'] == true),
      exits: read('exits'),
      shortExits: read('shortExits'),
      fewest: best('fewest', level.slotCount),
      mostHeat: level.spark || level.form.usesStores
          ? null
          : best('mostHeat', level.capacity),
    );
  }
}

// Count events on the simulation clock, including manual steps and pauses.
class _StarEvents {
  bool? transferredLaunch;
  bool tookReturn = false;
  bool heldCharge = false, warmedFlax = false;
  int? firstCoilRow;
  bool upperContact = false, redirected = false, redirectedAcrossJoint = false;
  bool nearbyConductor = false;
  bool scoopedLeft = false, scoopedRight = false;
  int pushes = 0, scoops = 0, transfers = 0;
  bool dropAndPush = false;
  bool waterHeatedPane = false, sandRemoved = false;
  bool tookUpperIron = false, lavaHeatedIce = false, gaveToGlass = false;
  int? nextPushAfterWait;
  bool timedPush = false;
  bool waitedWithWater = false, waitedAfterTransfer = false;
  bool droppedWater = false, usedLava = false;
  bool wall = false, pushedWall = false, moved = false, heatedTimber = false;

  // The circuit goal follows actual cell entries, even between beats.
  final _trail = <(int, int)>[];
  bool circuit = false;
  bool corkDipped = false;
  bool reachedMarker = false,
      crossedCharcoal = false,
      transferredToResin = false;

  void observe(Attempt a) {
    final undertide = a.level == Level.afterglow;
    // The cork can bob back up before escape. The surface can also fall.
    if (a.level == Level.corkLift && !corkDipped) {
      final cork = a.art.keys.firstWhere((b) => a.art[b] == Appearance.cork);
      final centre = cork.top + .5;
      corkDipped =
          cork.solid &&
          a.waterCells.any(
            (water) =>
                water.inPlace &&
                water.column == cork.column &&
                water.faceTop <= centre &&
                centre <= water.faceBottom,
          );
    }
    if (undertide && !reachedMarker) {
      final (x, y, _) = a.level.starTarget!;
      reachedMarker = a.x.floor() == x && a.y.floor() == y;
    }
    if (a.level == Level.lastCrossing && !crossedCharcoal) {
      crossedCharcoal = a.x.floor() == 3 && a.y.floor() == 3;
    }
    if ((a.level == Level.undercroft ||
            a.level == Level.shuttle ||
            a.level == Level.breakwater ||
            a.level == Level.ballast ||
            a.level == Level.roundAgain ||
            a.level == Level.saltWheel ||
            undertide) &&
        !circuit) {
      final cell = (a.x.floor(), a.y.floor());
      if (_trail.isNotEmpty && _trail.last != cell) {
        final (x, y) = _trail.last;
        if ((x - cell.$1).abs() + (y - cell.$2).abs() != 1) _trail.clear();
      }
      if (_trail.lastOrNull != cell) {
        if (_trail.length == 4) {
          circuit =
              cell == _trail.first &&
              _trail.toSet().length == 4 &&
              (!undertide || _trail.contains((9, 1))) &&
              (a.level != Level.roundAgain || _trail.contains((4, 4)));
          _trail.removeAt(0);
        }
        _trail.add(cell);
      }
    }
    if (a.level == Level.drawbridge && !moved) {
      final cork = a.bodies.single;
      moved = cork.column != cork.initialColumn || cork.row != cork.initialRow;
    }
    if (a.step % HeatEngine.beat != 0) return;
    // The second pickup recharges the bank under the final crossing.
    // Only a successful Take after that refill counts.
    if (a.level == Level.bellRope && a.magnet!.fired.contains((5, 9))) {
      tookReturn |= a.interactions.entries.any(
        (hit) =>
            hit.key.action == HeatAction.take &&
            (hit.value.$1.floor(), hit.value.$2.floor()) == (7, 12),
      );
    }
    if (a.level == Level.stormLadder && transferredLaunch == null) {
      // A same-beat Take and Give can undo a Transfer before any air flows.
      const launch = (3, 4);
      final wind = a.gale!;
      if (!wind.tanks[launch]!.blowing) return;
      transferredLaunch =
          wind.transfers.values.any((pair) => pair.$2 == launch) &&
          !a.interactions.entries.any(
            (entry) =>
                entry.key.action == HeatAction.take &&
                (entry.value.$1.floor(), entry.value.$2.floor()) == launch,
          );
    }
    if ((a.level == Level.eyeOfTheStorm || a.level == Level.theExchange) &&
        firstCoilRow == null) {
      for (final gate in a.circuit!.coils.values) {
        if (!gate.solid) firstCoilRow ??= gate.initialRow;
      }
    }
    if (a.level == Level.theExchange) {
      final c = a.circuit!;
      upperContact |= c.pulse.firstOrNull == (7, 6);
      redirectedAcrossJoint |= redirected && c.pulse.firstOrNull == (7, 7);
      // Recover a refill and supply the other store on the same beat.
      if (!c.conducts((5, 7))) {
        var recovered = false;
        for (final e in a.interactions.entries) {
          final cell = (e.value.$1.floor(), e.value.$2.floor());
          if (e.key.action == HeatAction.take && cell == (4, 6)) {
            recovered = true;
          }
          if (recovered && e.key.action == HeatAction.give && cell == (6, 6)) {
            redirected = true;
          }
        }
      }
    }
    if (a.level == Level.drawIn &&
        a.taken > 0 &&
        a.remaining > 0 &&
        !a.circuit!.stored) {
      heldCharge = true;
    }
    if (a.level == Level.cathedral && !sandRemoved) {
      final sand = a.art.keys.singleWhere((b) => a.art[b] == Appearance.sand);
      sandRemoved = sand.mass < a.level.sandFill;
    }
    if (a.level == Level.thirstyBanks) {
      final lava = a.sources.single;
      usedLava |= a.casts.any((cast) => cast.delta(lava) != 0);
    }
    if (a.waitingRule != null) {
      if (a.level == Level.firstDraw && a.cargo != null) waitedWithWater = true;
      if ((a.level == Level.tap || a.level == Level.returnFlame) &&
          a.casts.any((c) => c.donor != null && c.amount > 0)) {
        waitedAfterTransfer = true;
      }
    }
    for (final cast in a.casts) {
      if (a.level == Level.rekindling && cast.rule.action == HeatAction.take) {
        tookUpperIron |= cast.transfers.entries.any(
          (e) => e.value < 0 && e.key is HeatSource && e.key.row == 3,
        );
      }
      if (a.level == Level.frozenSill &&
          cast.rule.target == Property.meltable &&
          cast.donor is HeatSource) {
        lavaHeatedIce |= cast.transfers.entries.any(
          (e) => e.value > 0 && a.art[e.key] == Appearance.ice,
        );
      }
      if (a.level == Level.foundry && cast.rule.action == HeatAction.give) {
        gaveToGlass |= cast.transfers.entries.any(
          (e) => e.value > 0 && a.art[e.key] == Appearance.glass,
        );
      }
      if (a.level == Level.wetFuse &&
          cast.rule.target == Property.wetFlammable) {
        warmedFlax |= cast.transfers.entries.any(
          (e) =>
              e.value > 0 && e.key.row == 2 && a.art[e.key] == Appearance.flax,
        );
      }
      if (cast.rule.action == HeatAction.transfer && cast.amount > 0) {
        transfers++;
        if (a.level == Level.lastCrossing) {
          transferredToResin |= cast.transfers.entries.any(
            (entry) => entry.value > 0 && a.art[entry.key] == Appearance.resin,
          );
        }
        final donor = cast.donor;
        if (a.level == Level.threeChimneys &&
            donor is Body &&
            donor.property == Property.liquid) {
          waterHeatedPane |= cast.transfers.entries.any(
            (entry) =>
                entry.value > 0 &&
                entry.key.column == 2 &&
                a.art[entry.key] == Appearance.glass,
          );
        }
      }
    }
    final previousPushes = pushes;
    var dropped = false;
    for (final entry in a.interactions.entries) {
      final action = entry.key.action;
      nearbyConductor |=
          entry.key.target == Property.looseElectrical &&
          entry.key.reach == Spell.nearby;
      if (action == PhysicalAction.pickUp) {
        scoops++;
        scoopedLeft |= entry.key.reach == Spell.left;
        scoopedRight |= entry.key.reach == Spell.right;
      }
      if (action == PhysicalAction.push) pushes++;
      if (action == PhysicalAction.drop) dropped = true;
      if (action == PhysicalAction.push || action == PhysicalAction.pull) {
        final (x, y) = entry.value;
        if (a.walls[y.floor()][x.floor()]) {
          wall = true;
          pushedWall |= action == PhysicalAction.push;
        }
      }
    }
    if (dropped &&
        (a.level == Level.firstWash ||
            a.level == Level.whiteMortar ||
            a.level == Level.lastSpark)) {
      droppedWater = true;
    }
    if (a.level == Level.interval && pushes > previousPushes) {
      timedPush |= a.step == nextPushAfterWait;
      nextPushAfterWait = a.waitingRule?.action == PhysicalAction.wait2
          ? a.step + 2 * HeatEngine.beat
          : null;
    }
    if (dropped && pushes > previousPushes) dropAndPush = true;
    if (a.level == Level.elbow) {
      for (final cast in a.casts) {
        for (final entry in cast.transfers.entries) {
          if (entry.value > 0 && a.art[entry.key] == Appearance.timber) {
            heatedTimber = true;
          }
        }
      }
    }
  }
}

class StarGoal {
  const StarGoal(this.title, this.met);
  final String title;
  final bool met;
}

class StarResult {
  const StarResult(this.goals, this.record, this.previous);
  final List<StarGoal> goals;
  final StarRecord record, previous;
}

// Measured amounts pass through several float steps on their way back.
bool _near(double a, double b) => (a - b).abs() < 1e-9;

extension StarScoring on Attempt {
  int get glyphCount => marks.where((mark) => !mark.isEmpty).length;

  Mouth? get mouth {
    if (outcome != Outcome.escaped) return null;
    if (level == Level.threeChimneys) {
      return switch (x.floor()) {
        0 => Mouth.left,
        2 => Mouth.middle,
        4 => Mouth.right,
        _ => null,
      };
    }
    final exit = escapedThrough;
    if (level == Level.fork && exit != null) {
      return level.outlets.any((other) => other.y < exit.y)
          ? Mouth.bottom
          : Mouth.top;
    }
    return switch ((exit?.dx, exit?.dy)) {
      (1, 0) => Mouth.right,
      (-1, 0) => Mouth.left,
      (0, 1) => Mouth.bottom,
      (0, -1) => Mouth.top,
      _ => null,
    };
  }

  bool get _fullSand =>
      cargo?.loads.singleOrNull?.property == Property.loose && _fullLoad;

  bool get _fullLoad => _near(cargo?.mass ?? 0, HeatEngine.payloadLimit);

  // Capture the ending here, before the flight continues to move matter.
  StarResult? score(StarRecord? previous) {
    if (outcome != Outcome.escaped) return null;
    final old = previous ?? const StarRecord();
    final exit = mouth;
    final exits = {...old.exits};
    final short = {...old.shortExits};
    if (exit != null && level.collection.contains(exit)) {
      if (level != Level.skatingHall || _fullSand) exits.add(exit);
      if (level == Level.cathedral && glyphCount <= 2) short.add(exit);
    }
    final goals = starGoals(StarRecord(exits: exits, shortExits: short));
    bool earned(RoomStar star) =>
        old.earned(star) || goals.elementAtOrNull(star.index)?.met == true;
    // Keep the existing save key. Round in the same units as the meter
    // before converting a Frost result, including at half-unit boundaries.
    final score = frost ? capacity - reserve.round() : heat.round();
    final record = StarRecord(
      ingenuity: earned(RoomStar.ingenuity),
      discovery: earned(RoomStar.discovery),
      mastery: earned(RoomStar.mastery),
      exits: Set.unmodifiable(exits),
      shortExits: Set.unmodifiable(short),
      fewest: glyphCount < (old.fewest ?? level.slotCount + 1)
          ? glyphCount
          : old.fewest,
      mostHeat: level.spark || level.form.usesStores
          ? null
          : score > (old.mostHeat ?? -1)
          ? score
          : old.mostHeat,
    );
    return StarResult(goals, record, old);
  }

  List<StarGoal> starGoals(StarRecord progress) {
    final n = glyphCount, exit = mouth;
    // Compare reserve goals in the whole units shown above the meter.
    final reading = reserve.round();
    final goals = [StarGoal('Nib escaped', outcome == Outcome.escaped)];
    void bonus(String title, bool met) => goals.add(StarGoal(title, met));
    void compact(int limit) => bonus(
      limit == 1 ? 'Use 1 glyph' : 'Use at most $limit glyphs',
      n <= limit,
    );
    void coldLimit() {
      final limit = level.startCharge - 12;
      bonus('Finish with $limit cold or less', reading <= limit);
    }

    Body only(Appearance kind) => art.keys.singleWhere((b) => art[b] == kind);
    // A detached ice block leaves a second bed at its original coordinates.
    // Goals follow the authored body, even after it moves.
    Body at(int col, int row) => art.keys.singleWhere(
      (b) => b.initialColumn == col && b.initialRow == row,
    );
    bool spared(Body b) => b.solid && !b.lit && b.reacted == 0;

    switch (level) {
      case Level.kindling ||
          Level.thinGlass ||
          Level.openCircuit ||
          Level.shortBranch ||
          Level.passingContact ||
          Level.steelReturn ||
          Level.breakBeforeMake ||
          Level.inSeries ||
          Level.priority ||
          Level.followThrough ||
          Level.theRelay ||
          Level.firstContact ||
          Level.crosswind ||
          Level.afterthought ||
          Level.shelter ||
          Level.handoff ||
          Level.inTheLee ||
          Level.buriedLine ||
          Level.glassHook ||
          Level.softStop ||
          Level.secondSkin ||
          Level.emptyShell ||
          Level.slowLane ||
          Level.lowFlame ||
          Level.hotWire ||
          Level.returnSpan ||
          Level.silverSeam ||
          Level.seaFan ||
          Level.twinPools ||
          Level.reefCrest ||
          Level.saltLace ||
          Level.ebbLine ||
          Level.slackWater ||
          Level.backwash ||
          Level.rainFork ||
          Level.undertowReef ||
          Level.oilSlick ||
          Level.highBell ||
          Level.ballastBell ||
          Level.saltPin ||
          Level.twinVaults ||
          Level.turnstile ||
          Level.ebbReturn ||
          Level.cutLoose ||
          Level.twoTides ||
          Level.firstBreath ||
          Level.airPocket ||
          Level.crossDraft ||
          Level.wetHusk ||
          Level.seedExchange ||
          Level.shortGust ||
          Level.ballastReturn ||
          Level.catchTheGust ||
          Level.twinLift ||
          Level.splitSky ||
          Level.pipeMouth ||
          Level.borrowedBreath ||
          Level.highRegister ||
          Level.counterflow ||
          Level.echoChamber ||
          Level.rainOrgan ||
          Level.upperGallery ||
          Level.thirdStop ||
          Level.offBeat ||
          Level.fullChorus ||
          Level.sandLift ||
          Level.stoneSkip ||
          Level.dustLine ||
          Level.windStair ||
          Level.stoneSieve ||
          Level.dryBank ||
          Level.reverseDrift ||
          Level.sandglass ||
          Level.brakeDust ||
          Level.duneDivide ||
          Level.corkSpire ||
          Level.twoSpeeds ||
          Level.thePlummet ||
          Level.tightWeave ||
          Level.crossStitch ||
          Level.underPressure ||
          Level.highShelf ||
          Level.needleEye ||
          Level.crosswindCut ||
          Level.forkedSpire ||
          Level.rainScreen ||
          Level.theDownpour ||
          Level.windfall ||
          Level.stoneOrchard ||
          Level.overUnder ||
          Level.rainshadow ||
          Level.threeBends ||
          Level.theLastLedge ||
          Level.quietBeat:
        break;
      case Level.bellRope:
        compact(6);
        bonus(
          'Take the returning pulse and exit empty-handed',
          _events.tookReturn && cargo == null,
        );
        bonus(
          'Transfer, take the returning pulse and carry water',
          magnet!.launched &&
              _events.tookReturn &&
              cargo?.loads.singleOrNull?.property == Property.liquid,
        );
      case Level.lastAnchor:
        compact(5);
        bonus(
          'Take the left exit',
          (escapedThrough?.x ?? double.infinity) < level.grid.first.length / 2,
        );
        bonus(
          'Brake on the right and leave empty-handed',
          (escapedThrough?.x ?? -1) > level.grid.first.length / 2 &&
              magnet!.induced &&
              cargo == null,
        );
      case Level.throughStone ||
          Level.twoTeeth ||
          Level.featherweight ||
          Level.overhead ||
          Level.ironBallast ||
          Level.acrossTheSeam ||
          Level.wedge ||
          Level.redEnds ||
          Level.runout ||
          Level.twinGalleries ||
          Level.heartwood ||
          Level.rainSeed ||
          Level.fullShell ||
          Level.waxwing ||
          Level.borrowedLift ||
          Level.twoMouths ||
          Level.rootLoop ||
          Level.splitBark ||
          Level.graft ||
          Level.crownFork ||
          Level.fallingStar ||
          Level.brokenRing ||
          Level.backstroke ||
          Level.farBank ||
          Level.softLanding ||
          Level.breakaway ||
          Level.oldFooting ||
          Level.narrowWindow ||
          Level.splitPulse ||
          Level.fault ||
          Level.copperTwin ||
          Level.longSlide ||
          Level.blindShaft ||
          Level.heavyRain ||
          Level.emptyHusk ||
          Level.switchYard ||
          Level.secondPass ||
          Level.falseFloor ||
          Level.longWayUp ||
          Level.twoWaysHome ||
          Level.acrossThePool ||
          Level.clearWater ||
          Level.warmSpan ||
          Level.floodLine ||
          Level.saltTongue ||
          Level.lastPin ||
          Level.iceSeat ||
          Level.underpass:
        break;
      case Level.stormLadder:
        compact(6);
        bonus(
          'Launch by Transfer and leave empty-handed',
          _events.transferredLaunch == true && cargo == null,
        );
        bonus(
          'Launch by Transfer and carry water out',
          _events.transferredLaunch == true &&
              cargo?.loads.singleOrNull?.property == Property.liquid,
        );
      case Level.theLastGale:
        compact(6);
        bonus('Take the left descent', escapedThrough?.x == 9);
        bonus(
          'Exit right empty-handed with at least 3 air',
          escapedThrough?.x == 11 && cargo == null && reading >= 3,
        );
      case Level.lastSpark:
        compact(4);
        bonus('Drop the brine', _events.droppedWater);
        bonus(
          'Carry brine through the right exit',
          x.floor() == 5 && cargo != null,
        );
      case Level.theExchange:
        bonus('Cross the upper contact', _events.upperContact);
        bonus('Open the lower shutter first', _events.firstCoilRow == 4);
        bonus(
          'Redirect through the lower joint without wasting a pulse',
          _events.redirectedAcrossJoint &&
              circuit!.spent == 2 &&
              circuit!.lost == 0,
        );
      case Level.falseTwin:
        compact(2);
        bonus('Move the conductor with Nearby', _events.nearbyConductor);
      case Level.roundAgain:
        compact(3);
        bonus('Circle back through the shutter', _events.circuit);
      case Level.eyeOfTheStorm:
        bonus('Open the lower shutter first', _events.firstCoilRow == 4);
        bonus('Open the upper shutter first', _events.firstCoilRow == 1);
      case Level.drawIn:
        bonus('Open both gates in three glyphs or fewer', n <= 3);
        bonus('Hold a charge across beats', _events.heldCharge);
      case Level.firstLight:
        final left = fuel.where(spared).length;
        bonus('Spare two timbers', left == 2);
        bonus('Burn all three timbers', fuel.every((b) => !b.solid));
      case Level.siphon:
        bonus('Leave a pane standing', panes.any((p) => p.solid));
        final melted = panes.where((p) => p.full).length;
        bonus('Melt both panes', melted == 2);
      case Level.frozenSill:
        bonus('Recover the starting heat', heat.round() >= startingHeat);
        bonus('Transfer lava heat to ice', _events.lavaHeatedIce);
      case Level.otherDiamond:
        bonus('Keep the ice solid', only(Appearance.ice).solid);
        bonus('Leave the glass intact', only(Appearance.glass).solid);
      case Level.foundry:
        bonus(
          'Use only Transfer',
          program.length == n &&
              program.every((r) => r.action == HeatAction.transfer),
        );
        bonus(
          'Give to glass and use Transfer',
          _events.gaveToGlass && _events.transfers > 0,
        );
        bonus(
          'Escape without Transfer',
          !program.any((r) => r.action == HeatAction.transfer),
        );
      case Level.coldShoulder:
        bonus('Spare the lower timber', spared(at(1, 6)));
        bonus('Spare the upper timber', spared(at(2, 5)));
      case Level.longFuse:
        compact(2);
        bonus('Spare the lower pane', at(3, 4).solid);
      case Level.cistern:
        compact(2);
        bonus(
          'Burn divider to join pools',
          !at(2, 6).solid && waters.length == 6,
        );
      case Level.thirstyBanks:
        bonus('Drain all heat from the lava', sources.single.remaining == 0);
        bonus('No glyph may move heat to or from lava', !_events.usedLava);
      case Level.firebreak:
        bonus('Leave the moss wet', only(Appearance.moss).boundWater > 0);
        bonus('Leave the glass intact', only(Appearance.glass).solid);
      case Level.heatThief:
        bonus('Keep the ice solid', only(Appearance.ice).solid);
        bonus('Spread water across six cells', waters.length == 6);
      case Level.threeChimneys:
        compact(3);
        bonus('Use all three chimneys', progress.exits.length >= 3);
        bonus(
          'Melt middle pane with water',
          _events.waterHeatedPane && at(2, 4).full,
        );
      case Level.corkLift:
        bonus('Avoid pushing walls', !_events.pushedWall);
        bonus('Lower the cork’s centre to the waterline', _events.corkDipped);
      case Level.interval:
        compact(1);
        bonus('Wait 2 beats between pushes', _events.timedPush);
      case Level.kickoff:
        compact(2);
        bonus('Spare the timber', spared(only(Appearance.timber)));
      case Level.drawbridge:
        bonus('Never Push or Pull a wall', !_events.wall);
        final cork = only(Appearance.cork);
        bonus(
          'Return the cork to its starting cell',
          _events.moved &&
              cork.column == cork.initialColumn &&
              cork.row == cork.initialRow,
        );
      case Level.elbow:
        compact(1);
        bonus(
          'Burn the timber indirectly',
          !_events.heatedTimber && !only(Appearance.timber).solid,
        );
        bonus(
          'Melt glass, spare timber',
          only(Appearance.glass).full && spared(only(Appearance.timber)),
        );
      case Level.lastGrain:
        bonus('Exit with a full sand load', _fullSand);
        bonus(
          'Finish with the full sand pile',
          _near(only(Appearance.sand).mass, level.sandFill),
        );
      case Level.drySpan:
        compact(2);
        bonus('Spare both timbers', fuel.where(spared).length == 2);
      case Level.spillway:
        compact(2);
        bonus(
          'Leave the rush wet and water in the pool',
          only(Appearance.rush).boundWater > 0 && waters.single.liquidDepth > 0,
        );
      case Level.counterweight:
        bonus('Exit top with up to 2 glyphs', exit == Mouth.top && n <= 2);
        final sand = released.where(
          (s) =>
              s.property == Property.loose &&
              s.x.floor() == 3 &&
              s.y.floor() == 10,
        );
        bonus(
          'Leave sand in pit, exit right',
          exit == Mouth.right && sand.isNotEmpty,
        );
      case Level.undercroft:
        bonus('Circle four squares', _events.circuit);
        bonus(
          'Spare timber, exit below',
          exit == Mouth.bottom && spared(only(Appearance.timber)),
        );
      case Level.rainRoom:
        bonus('Exit below with up to 2 glyphs', exit == Mouth.bottom && n <= 2);
        bonus(
          'Exit right with the rush dry',
          exit == Mouth.right && only(Appearance.rush).boundWater == 0,
        );
      case Level.skatingHall:
        compact(2);
        bonus(
          'Carry full sand loads through both exits',
          progress.exits.length >= 2,
        );
      case Level.copperTree:
        bonus(
          'Exit right with the ice solid',
          exit == Mouth.right && only(Appearance.ice).solid,
        );
        bonus(
          'Melt the ice, exit below',
          exit == Mouth.bottom && !only(Appearance.ice).solid,
        );
      case Level.cathedral:
        bonus(
          'Use two exits in ≤2 glyphs each',
          progress.shortExits.length >= 2,
        );
        bonus('Use all four exits', progress.exits.length >= 4);
        final sand = only(Appearance.sand);
        bonus(
          'Refill the starting pile and exit left',
          exit == Mouth.left &&
              _events.sandRemoved &&
              sand.column == sand.initialColumn &&
              sand.row == sand.initialRow &&
              _near(sand.mass, level.sandFill),
        );
      case Level.plug:
        bonus('Exit top with up to 2 glyphs', exit == Mouth.top && n <= 2);
        bonus(
          'Exit below with the rush wet',
          exit == Mouth.bottom && only(Appearance.rush).boundWater > 0,
        );
      case Level.leak:
        compact(2);
        bonus('Exit right with up to 3 glyphs', exit == Mouth.right && n <= 3);
      case Level.thawLine:
        bonus('Keep the ice solid', only(Appearance.ice).solid);
        bonus(
          'Spare timber, exit below',
          exit == Mouth.bottom && spared(only(Appearance.timber)),
        );
      case Level.drip:
        compact(2);
        bonus(
          'Exit left with dry pumice',
          exit == Mouth.left && only(Appearance.pumice).boundWater == 0,
        );
      case Level.shuttle:
        bonus('Exit left with up to 2 glyphs', exit == Mouth.left && n <= 2);
        bonus(
          'Open both rushes, exit below',
          exit == Mouth.bottom &&
              bodies.where((b) => b.contraction > 0 && b.passable).length == 2,
        );
        bonus('Circle four squares', _events.circuit);
      case Level.overTheCrest:
        bonus('Spare the timber', spared(only(Appearance.timber)));
        bonus('Keep the ice solid', only(Appearance.ice).solid);
      case Level.wrongBank:
        bonus('Spare the timber', spared(only(Appearance.timber)));
        bonus('Exit left with up to 2 glyphs', exit == Mouth.left && n <= 2);
      case Level.copperFork:
        bonus('Spare the timber', spared(only(Appearance.timber)));
        bonus(
          'Keep both ice cells solid',
          art.keys.where((b) => art[b] == Appearance.ice && b.solid).length ==
              2,
        );
      case Level.narrowLanding:
        compact(4);
        bonus(
          'Scoop with both ← and →',
          _events.scoopedLeft && _events.scoopedRight,
        );
      case Level.conservatory:
        compact(2);
        bonus('Use all three exits', progress.exits.length >= 3);
        final sand = only(Appearance.sand);
        final (col, row, _) = level.starTarget!;
        bonus(
          'All sand above rush, exit left',
          exit == Mouth.left &&
              sand.column == col &&
              sand.row == row &&
              _near(sand.mass, level.sandFill),
        );
      case Level.firstDraw:
        compact(2);
        bonus('Start Wait while carrying water', _events.waitedWithWater);
      case Level.tap:
        compact(3);
        bonus(
          'Transfer heat and start Wait in one beat',
          _events.waitedAfterTransfer,
        );
      case Level.hopper:
        compact(3);
        bonus(
          'Leave sand higher than the granite',
          art.keys.any(
            (b) =>
                art[b] == Appearance.sand &&
                b.solid &&
                b.row < only(Appearance.granite).row,
          ),
        );
      case Level.lowTide:
        compact(2);
        bonus(
          'Carry water out',
          cargo?.loads.any((l) => l.property == Property.liquid) == true,
        );
      case Level.pump:
        bonus('Never Push and Drop on the same beat', !_events.dropAndPush);
        bonus('Drop and push in one beat', _events.dropAndPush);
      case Level.returnFlame:
        compact(3);
        bonus(
          'Transfer heat and start Wait in one beat',
          _events.waitedAfterTransfer,
        );
      case Level.chimney:
        bonus('Spare the timber', spared(only(Appearance.timber)));
        bonus('Leave the iron with no heat', sources.single.remaining == 0);
      case Level.wetFuse:
        bonus('Leave no liquid in the pool', waters.single.liquidDepth == 0);
        bonus('Escape without scooping', _events.scoops == 0);
        bonus(
          'Heat flax with Wet + Flammable before it falls',
          _events.warmedFlax,
        );
      case Level.fork:
        bonus('Take the upper exit', exit == Mouth.top);
        bonus(
          'Lower exit, spare upper beam',
          exit == Mouth.bottom && spared(at(3, 3)),
        );
        final burned = [at(5, 2), at(5, 6)].where((b) => !b.solid).length;
        bonus('Burn both exit timbers', burned == 2);
      case Level.dryWell:
        compact(3);
        bonus('Leave water in the moss', only(Appearance.moss).boundWater > 0);
      case Level.pendulum:
        compact(6);
        bonus('Leave the iron hot', sources.single.remaining > 0);
        bonus(
          'Escape without Wait',
          program
              .map((rule) => rule.action)
              .whereType<PhysicalAction>()
              .every((action) => action.beats == 0),
        );
      case Level.rekindling:
        bonus('Leave the upper resin intact', spared(at(7, 1)));
        final burned = art.keys
            .where((b) => art[b] == Appearance.resin && !b.solid)
            .length;
        bonus('Burn both resin knots', burned == 2);
        bonus('Take heat from the upper iron', _events.tookUpperIron);
      case Level.firstRime:
        compact(2);
        bonus('Carry water out', cargo != null);
      case Level.coldSpark:
        bonus('Escape without Give', given == 0);
        bonus(
          'Leave the inner shelf intact',
          at(4, 3).solid && !at(4, 3).frozenBed,
        );
      case Level.twoWells:
        bonus('Escape without a scoop', _events.scoops == 0);
        bonus('Keep at least 20 cold', reading >= 20);
      case Level.foothold:
        bonus('Burn through the beam', !at(4, 5).solid);
        bonus('Leave the beam standing', at(4, 5).solid);
      case Level.fourthBeat:
        compact(4);
        bonus('Escape without pushing', _events.pushes == 0);
      case Level.letItSink:
        compact(2);
        bonus(
          'Leave granite right of centre',
          only(Appearance.granite).column >= 5,
        );
      case Level.tradingPlaces:
        bonus('Take the upper exit', exit == Mouth.top);
        bonus('Take the right exit', exit == Mouth.right);
      case Level.shortPool:
        bonus('Freeze the starting square solid', at(3, 9).frozenBed);
        bonus('Leave liquid in the starting square', at(3, 9).liquidDepth > 0);
      case Level.borrowedFire:
        coldLimit();
        bonus('Escape without Give', given == 0);
      case Level.buoyancy:
        coldLimit();
        bonus('Leave ice above the start', at(3, 1).iceDepth > 0);
      case Level.ballast:
        bonus('Circle four squares', _events.circuit);
        bonus('Escape without pushing', _events.pushes == 0);
      case Level.competingSupply:
        bonus('Keep the rush attached', !only(Appearance.rush).detached);
        bonus('Free the rush', only(Appearance.rush).detached);
      case Level.crossCurrent:
        bonus('Take the lower exit', exit == Mouth.bottom);
        bonus('Take the right exit', exit == Mouth.right);
      case Level.hotSpring:
        bonus('Escape without Give', given == 0);
        bonus('Spend cold with Give', given > 0);
      case Level.slipstream:
        bonus('Carry a full load out', _fullLoad);
        bonus('Escape without a scoop', _events.scoops == 0);
      case Level.twinBells:
        bonus('Take the right exit', exit == Mouth.right);
        bonus('Take the left exit', exit == Mouth.left);
      case Level.theKeel:
        bonus('Take the upper exit', exit == Mouth.top);
        bonus('Take the right exit', exit == Mouth.right);
      case Level.theLoom:
        bonus(
          'Freeze the cell below the first sponge solid',
          at(2, 2).iceDepth == 1,
        );
        bonus('Carry a full load out', _fullLoad);
      case Level.undertow:
        bonus('Take the lower exit', exit == Mouth.bottom);
        bonus('Take the right exit', exit == Mouth.right);
        bonus('Take the upper exit', exit == Mouth.top);
      case Level.saltLine:
        bonus('Leave ice at the start', at(5, 2).iceDepth > 0);
        bonus('Leave ice above the start', at(5, 1).iceDepth > 0);
      case Level.shallows:
        bonus('Carry a full load out', _fullLoad);
        bonus('Escape without a scoop', _events.scoops == 0);
      case Level.splitPan:
        bonus('Take the left exit', exit == Mouth.left);
        bonus('Take the right exit', exit == Mouth.right);
      case Level.firstWash:
        bonus('Drop water before escaping', _events.droppedWater);
        bonus('Carry a full load out', _fullLoad);
      case Level.saltWheel:
        bonus('Circle four squares', _events.circuit);
        coldLimit();
      case Level.whiteMortar:
        bonus('Drop water before escaping', _events.droppedWater);
        bonus('Carry a full load out', _fullLoad);
      case Level.brineLock:
        bonus('Freeze the upper left square', at(3, 1).frozenBed);
        bonus('Freeze the upper right square', at(4, 1).frozenBed);
      case Level.saltMarsh:
        bonus('Leave ice in the salt passage', at(5, 2).iceDepth > 0);
        bonus('Carry a full load out', _fullLoad);
      case Level.doubleWash:
        bonus('Carry a full load out', _fullLoad);
        bonus('Escape without a scoop', _events.scoops == 0);
      case Level.motherLiquor:
        bonus('Take the left exit', exit == Mouth.left);
        bonus('Take the right exit', exit == Mouth.right);
        bonus('Take the lower exit', exit == Mouth.bottom);
      case Level.firstDrops:
        compact(2);
        bonus('Carry a full load out', _fullLoad);
      case Level.rainShadow:
        coldLimit();
        bonus(
          'Leave water but no ice in the shortcut',
          at(2, 4).iceDepth == 0 && at(2, 4).liquidDepth > 0,
        );
      case Level.highWater:
        bonus('Carry a full load out', _fullLoad);
        bonus('Escape without a scoop', _events.scoops == 0);
      case Level.catchBasin:
        bonus('Move heat between cells', _events.transfers > 0);
        coldLimit();
      case Level.twinFalls:
        bonus(
          'Use only Transfer',
          program.every((r) => r.action == HeatAction.transfer),
        );
        bonus('Use Bind', boundCost > 0);
      case Level.thinNeck:
        bonus('Take the lower exit', exit == Mouth.bottom);
        bonus('Take the right exit', exit == Mouth.right);
      case Level.iceRaft:
        bonus(
          'Keep the hanging ice intact',
          at(4, 2).solid && !at(4, 2).frozenBed,
        );
        bonus('Free the bottom block', at(4, 3).detached);
      case Level.calving:
        bonus('Take the lower exit', exit == Mouth.bottom);
        bonus('Take the right exit', exit == Mouth.right);
      case Level.coldStorage:
        bonus('Carry a full load out', _fullLoad);
        bonus('Escape without scooping', _events.scoops == 0);
      case Level.icefall:
        bonus('Take the left exit', exit == Mouth.left);
        bonus('Take the right exit', exit == Mouth.right);
        bonus('Take the lower exit', exit == Mouth.bottom);
      case Level.bankedFire:
        bonus('Bind just once', boundCost == quanta);
        bonus('Spend cold on two bonds', boundCost == 2 * quanta);
      case Level.longBurn:
        bonus('Take the left exit', exit == Mouth.left);
        bonus('Take the right exit', exit == Mouth.right);
      case Level.fireTongue:
        bonus(
          'Burn at least some charcoal',
          only(Appearance.charcoal).reacted > 0,
        );
        bonus('Spare the charcoal', spared(only(Appearance.charcoal)));
      case Level.flue:
        bonus(
          'Use only Transfer',
          program.every((r) => r.action == HeatAction.transfer),
        );
        bonus('Spend cold with Give', given > 0);
      case Level.hotCoals:
        bonus(
          'Burn at least some charcoal',
          only(Appearance.charcoal).reacted > 0,
        );
        bonus('Spare the charcoal', spared(only(Appearance.charcoal)));
      case Level.kilnMouth:
        bonus('Move heat between cells', _events.transfers > 0);
        bonus(
          'Escape without Transfer',
          !program.any((r) => r.action == HeatAction.transfer),
        );
      case Level.cinderLake:
        bonus('Take the lower exit', exit == Mouth.bottom);
        bonus('Take the right exit', exit == Mouth.right);
      case Level.emberStair:
        bonus('Spare the charcoal', spared(only(Appearance.charcoal)));
        bonus('Ignite the charcoal', only(Appearance.charcoal).reacted > 0);
      case Level.afterglow:
        bonus('Take the lower exit', exit == Mouth.bottom);
        bonus('Exit right in two slots', n <= 2 && exit == Mouth.right);
        bonus('Exit right using Bind', boundCost > 0 && exit == Mouth.right);
      case Level.lastCrossing:
        bonus(
          'Spare both fuels',
          spared(only(Appearance.charcoal)) && spared(only(Appearance.resin)),
        );
        bonus('Transfer heat to resin', _events.transferredToResin);
        bonus(
          'Burn charcoal and carry a full load out',
          only(Appearance.charcoal).reacted > 0 && _fullLoad,
        );
      case Level.breakwater:
        bonus(
          'Exit right with 52 cold or less',
          exit == Mouth.right && reading <= 52,
        );
        bonus('Take the lower exit', exit == Mouth.bottom);
        bonus(
          'Exit right with Bind and over 52 cold',
          exit == Mouth.right && boundCost > 0 && reading > 52,
        );
    }
    return goals;
  }
}
