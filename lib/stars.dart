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
    Level.kindling || Level.thinGlass => 1,
    Level.pendulum || Level.rekindling => 4,
    _ => 3,
  };

  // Column, row and accessible description for the replay marker.
  (int, int, String)? get starTarget => switch (this) {
    Level.interval => (5, 4, 'Far right of the pool'),
    Level.drawbridge => (2, 2, 'Cork starting cell'),
    Level.counterweight => (3, 10, 'Sand pit'),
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
      mastery: level.starCount == 4 && data['mastery'] == true,
      exits: read('exits'),
      shortExits: read('shortExits'),
      fewest: best('fewest', level.slotCount),
      mostHeat: best('mostHeat', level.capacity),
    );
  }
}

// Count events on the simulation clock, including manual steps and pauses.
class _StarEvents {
  int pushes = 0, scoops = 0, transfers = 0;
  bool dropAndPush = false;
  bool wall = false, moved = false, heatedTimber = false;

  void observe(Attempt a) {
    if (a.level == Level.drawbridge && !moved) {
      final cork = a.bodies.single;
      moved = cork.column != cork.initialColumn || cork.row != cork.initialRow;
    }
    if (a.step % HeatEngine.beat != 0) return;
    for (final cast in a.casts) {
      if (cast.rule.action == HeatAction.transfer && cast.amount > 0) {
        transfers++;
      }
    }
    final previousPushes = pushes;
    var dropped = false;
    for (final entry in a.interactions.entries) {
      final action = entry.key.action;
      if (action == PhysicalAction.pickUp) scoops++;
      if (action == PhysicalAction.push) pushes++;
      if (action == PhysicalAction.drop) dropped = true;
      if (action == PhysicalAction.push || action == PhysicalAction.pull) {
        final (x, y) = entry.value;
        if (a.walls[y.floor()][x.floor()]) wall = true;
      }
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
  const StarGoal(this.title, this.met, [this.detail = '']);
  final String title, detail;
  final bool met;
}

class StarResult {
  const StarResult(this.goals, this.record);
  final List<StarGoal> goals;
  final StarRecord record;
}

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
      cargo?.loads.singleOrNull?.property == Property.loose &&
      cargo?.mass == HeatEngine.payloadLimit;

  String? get replayCounter => switch (level) {
    Level.tap || Level.returnFlame => 'Transfers × ${_events.transfers}',
    Level.corkLift || Level.pump => 'Push × ${_events.pushes}',
    Level.spillway ||
    Level.firstDraw ||
    Level.hopper ||
    Level.wetFuse ||
    Level.pendulum => 'Scoops × ${_events.scoops}',
    _ => null,
  };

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
    final record = StarRecord(
      ingenuity: old.ingenuity || goals.elementAtOrNull(1)?.met == true,
      discovery: old.discovery || goals.elementAtOrNull(2)?.met == true,
      mastery: old.mastery || goals.elementAtOrNull(3)?.met == true,
      exits: Set.unmodifiable(exits),
      shortExits: Set.unmodifiable(short),
      fewest: glyphCount < (old.fewest ?? level.slotCount + 1)
          ? glyphCount
          : old.fewest,
      mostHeat: heat.round() > (old.mostHeat ?? -1)
          ? heat.round()
          : old.mostHeat,
    );
    return StarResult(goals, record);
  }

  List<StarGoal> starGoals(StarRecord progress) {
    final n = glyphCount, h = heat.round(), exit = mouth;
    final glyphs = '$n glyph${n == 1 ? '' : 's'}';
    final route = exit == null ? '' : '${exit.label} · ';
    final goals = [
      StarGoal(
        'Pip escaped',
        outcome == Outcome.escaped,
        '$route$glyphs · $h heat',
      ),
    ];
    void bonus(String title, bool met, [String detail = '']) =>
        goals.add(StarGoal(title, met, detail));
    void compact(int limit) => bonus(
      limit == 1 ? 'Use 1 glyph' : 'Use at most $limit glyphs',
      n <= limit,
    );
    void keep(int minimum) => bonus('Keep $minimum heat', h >= minimum);
    void reserve(int min, String material) {
      final left =
          (sources.fold<int>(0, (sum, s) => sum + s.remaining) / quanta)
              .round();
      bonus(
        'Leave $min heat in the $material',
        left >= min,
        '$left heat remaining',
      );
    }

    Body only(Appearance kind) => art.keys.singleWhere((b) => art[b] == kind);
    Body at(int col, int row) => bodies.singleWhere(
      (b) => b.initialColumn == col && b.initialRow == row,
    );
    bool spared(Body b) => b.solid && !b.lit && b.reacted == 0;
    void collect(String title, Set<Mouth> set, int target) {
      final names = [
        for (final side in level.collection)
          '${side.label} ${set.contains(side) ? '✓' : '○'}',
      ];
      bonus(
        title,
        set.length >= target,
        '${set.length.clamp(0, target)} of $target · ${names.join('  ')}',
      );
    }

    switch (level) {
      case Level.kindling || Level.thinGlass:
        break;
      case Level.firstLight:
        final left = fuel.where(spared).length;
        bonus('Leave two timbers standing', left == 2, '$left standing');
        bonus('Burn all three timbers', fuel.every((b) => !b.solid));
      case Level.siphon:
        keep(20);
        final melted = panes.where((p) => p.full).length;
        bonus('Melt both panes', melted == 2, '$melted of 2 melted');
      case Level.frozenSill:
        keep(35);
        reserve(50, 'lava');
      case Level.otherDiamond:
        bonus('Keep the ice solid', only(Appearance.ice).solid);
        bonus('Leave the glass intact', only(Appearance.glass).solid);
      case Level.foundry:
        bonus(
          'Use only Transfer',
          program.length == n &&
              program.every((r) => r.action == HeatAction.transfer),
        );
        reserve(40, 'iron');
      case Level.coldShoulder:
        bonus('Spare the lower timber', spared(at(1, 6)));
        bonus('Spare the upper timber', spared(at(2, 5)));
      case Level.longFuse:
        compact(2);
        bonus('Leave the lower pane intact', at(3, 4).solid);
      case Level.cistern:
        compact(2);
        bonus(
          'Burn the divider and join the pools',
          !at(2, 6).solid && waters.length == 6,
        );
      case Level.thirstyBanks:
        keep(20);
        bonus(
          'Leave the lava at full heat',
          sources.single.remaining == 30 * quanta,
          '${(sources.single.remaining / quanta).round()} of 30 heat',
        );
      case Level.firebreak:
        bonus('Leave the moss wet', only(Appearance.moss).boundWater > 0);
        bonus('Leave the glass intact', only(Appearance.glass).solid);
      case Level.heatThief:
        bonus('Keep the ice solid', only(Appearance.ice).solid);
        bonus(
          'Flood the crossing and keep 20 heat',
          waters.length == 6 && h >= 20,
        );
      case Level.threeChimneys:
        compact(3);
        collect('Use all three chimneys', progress.exits, 3);
      case Level.corkLift:
        bonus('Push exactly once', _events.pushes == 1, replayCounter!);
        bonus('Lower the cork by one cell', only(Appearance.cork).row == 3);
      case Level.interval:
        compact(1);
        bonus(
          'Leave the cork at the far right of the pool',
          only(Appearance.cork).column == 5,
        );
      case Level.kickoff:
        compact(1);
        bonus('Spare the timber', spared(only(Appearance.timber)));
      case Level.drawbridge:
        bonus('Never Push or Pull a wall', !_events.wall);
        final cork = only(Appearance.cork);
        bonus(
          'Move the cork and return it to its starting cell',
          _events.moved &&
              cork.column == cork.initialColumn &&
              cork.row == cork.initialRow,
        );
      case Level.elbow:
        compact(1);
        bonus(
          'Burn the timber without casting heat on it',
          !_events.heatedTimber && !only(Appearance.timber).solid,
        );
      case Level.lastGrain:
        bonus('Carry out a full load of sand', _fullSand);
        bonus(
          'Leave all the sand in the pile',
          only(Appearance.sand).mass == .6,
        );
      case Level.drySpan:
        compact(1);
        bonus('Spare both timbers', fuel.where(spared).length == 2);
      case Level.spillway:
        compact(2);
        bonus(
          'Soak the rush with just one scoop',
          _events.scoops == 1 && only(Appearance.rush).boundWater == .25,
          replayCounter!,
        );
      case Level.counterweight:
        bonus(
          'Exit at the top with at most 2 glyphs',
          exit == Mouth.top && n <= 2,
        );
        final sand = released.singleOrNull;
        bonus(
          'Leave one scoop of sand in the pit and exit right',
          exit == Mouth.right &&
              sand != null &&
              sand.property == Property.loose &&
              sand.mass == .25 &&
              sand.x.floor() == 3 &&
              sand.y.floor() == 10,
        );
      case Level.undercroft:
        bonus('Exit left with 1 glyph', exit == Mouth.left && n == 1);
        bonus(
          'Take the bottom exit with the timber intact',
          exit == Mouth.bottom && spared(only(Appearance.timber)),
        );
      case Level.rainRoom:
        bonus(
          'Take the bottom exit with at most 2 glyphs',
          exit == Mouth.bottom && n <= 2,
        );
        bonus(
          'Exit right with the rush dry',
          exit == Mouth.right && only(Appearance.rush).boundWater == 0,
        );
      case Level.skatingHall:
        compact(1);
        collect(
          'Carry a full load of sand through each exit',
          progress.exits,
          2,
        );
      case Level.copperTree:
        bonus(
          'Exit right with the ice solid',
          exit == Mouth.right && only(Appearance.ice).solid,
        );
        bonus(
          'Take the bottom exit with 45 heat',
          exit == Mouth.bottom && h >= 45,
        );
      case Level.cathedral:
        collect(
          'Reach two exits with at most 2 glyphs each',
          progress.shortExits,
          2,
        );
        collect('Escape through all four exits', progress.exits, 4);
      case Level.plug:
        bonus(
          'Exit at the top with at most 2 glyphs',
          exit == Mouth.top && n <= 2,
        );
        bonus(
          'Take the bottom exit with 24 heat',
          exit == Mouth.bottom && h >= 24,
        );
      case Level.leak:
        compact(1);
        bonus(
          'Exit right with at most 2 glyphs',
          exit == Mouth.right && n <= 2,
        );
      case Level.thawLine:
        bonus('Keep the ice solid', only(Appearance.ice).solid);
        bonus('Spare the timber', spared(only(Appearance.timber)));
      case Level.drip:
        compact(1);
        bonus('Exit left with 28 heat', exit == Mouth.left && h >= 28);
      case Level.shuttle:
        bonus('Exit left with at most 2 glyphs', exit == Mouth.left && n <= 2);
        bonus(
          'Open both rushes and exit below',
          exit == Mouth.bottom &&
              bodies.where((b) => b.contraction > 0 && b.passable).length == 2,
        );
      case Level.overTheCrest:
        bonus('Spare the timber', spared(only(Appearance.timber)));
        bonus('Keep the ice solid', only(Appearance.ice).solid);
      case Level.wrongBank:
        keep(26);
        bonus('Exit left with 1 glyph', exit == Mouth.left && n == 1);
      case Level.copperFork:
        bonus('Spare the timber', spared(only(Appearance.timber)));
        bonus(
          'Keep both ice cells solid',
          art.keys.where((b) => art[b] == Appearance.ice && b.solid).length ==
              2,
        );
      case Level.narrowLanding:
        bonus('Exit at the top with 1 glyph', exit == Mouth.top && n == 1);
        bonus(
          'Take the bottom exit with 64 heat',
          exit == Mouth.bottom && h >= 64,
        );
      case Level.conservatory:
        compact(2);
        collect('Escape through all three exits', progress.exits, 3);
      case Level.firstDraw:
        compact(2);
        bonus('Take at most 4 scoops', _events.scoops <= 4, replayCounter!);
      case Level.tap:
        compact(3);
        bonus(
          'Make at most 14 transfers',
          _events.transfers <= 14,
          replayCounter!,
        );
      case Level.hopper:
        compact(3);
        bonus('Take at most 6 scoops', _events.scoops <= 6, replayCounter!);
      case Level.lowTide:
        compact(2);
        bonus(
          'Carry water out',
          cargo?.loads.any((l) => l.property == Property.liquid) == true,
        );
      case Level.pump:
        bonus('Use at most 12 pushes', _events.pushes <= 12, replayCounter!);
        bonus('Drop and push on the same beat', _events.dropAndPush);
      case Level.returnFlame:
        compact(3);
        bonus(
          'Make at most 2 transfers',
          _events.transfers <= 2,
          replayCounter!,
        );
      case Level.chimney:
        reserve(8, 'iron');
        bonus('Empty the iron', sources.single.remaining == 0);
      case Level.wetFuse:
        keep(8);
        bonus('Escape without scooping', _events.scoops == 0, replayCounter!);
      case Level.fork:
        bonus('Take the upper exit', exit == Mouth.top);
        bonus(
          'Take the lower exit and spare the upper beam',
          exit == Mouth.bottom && spared(at(3, 3)),
        );
      case Level.dryWell:
        compact(5);
        bonus('Leave water in the moss', only(Appearance.moss).boundWater > 0);
      case Level.pendulum:
        compact(6);
        bonus('Take at most 8 scoops', _events.scoops <= 8, replayCounter!);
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
        bonus('Burn both resin knots', burned == 2, '$burned of 2 burned');
        bonus(
          'Take at least 10 heat',
          taken >= 10 * quanta,
          '${taken ~/ quanta} heat taken',
        );
    }
    return goals;
  }
}
