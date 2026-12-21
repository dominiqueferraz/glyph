// Verify the physical results as well as the stars awarded for docs/04c-stars.md.
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'gale_routes.dart';
import 'glacier_routes.dart' as glacier;
import 'lesson_order.dart';
import 'lodestone_routes.dart';
import 'salt_routes.dart' as salt;
import 'tide_routes.dart' as tide;
import 'star_programs.dart';

class _Escape {
  _Escape(Level level, String code)
    : run = Attempt(
        level,
        level.form.usesStores ? airStrip(code) : starProgram(code),
      ) {
    final reason = '${level.title} · $code';
    expect(run.program, hasLength(slots), reason: reason);
    final cork = level == Level.drawbridge ? only(Appearance.cork) : null;
    final visited = <(int, int)>{};
    final wheel = <(int, int)>[];
    while (run.outcome == null && run.step < 40 * HeatEngine.hz) {
      run.advance();
      if (level == Level.afterglow &&
          run.x.floor() == 2 &&
          run.y.floor() == 7) {
        visitedLowerSeal = true;
      }
      if (level == Level.ballast || level == Level.saltWheel) {
        visited.add((run.x.floor(), run.y.floor()));
        if (level == Level.ballast) {
          circled = visited.containsAll([(3, 1), (4, 1), (4, 2), (3, 2)]);
        } else {
          final cell = (run.x.floor(), run.y.floor());
          if (cell != wheel.lastOrNull) {
            wheel.add(cell);
            if (wheel.length > 5) wheel.removeAt(0);
            circled |=
                wheel.length == 5 &&
                wheel.first == wheel.last &&
                wheel.toSet().containsAll([(6, 1), (6, 2), (7, 2), (7, 1)]);
          }
        }
      }
      if (cork != null &&
          (cork.column != cork.initialColumn || cork.row != cork.initialRow)) {
        corkMoved = true;
      }
      if (level == Level.corkLift) {
        final block = only(Appearance.cork);
        if (block.solid && block.top > lowestCorkTop) lowestCorkTop = block.top;
      }
      // Casts and interactions persist until the next beat.
      if (run.step % HeatEngine.beat != 0) continue;
      waitedLoaded |= run.cargo != null && run.waitingRule != null;
      droppedLoad |= run.interactions.keys.any(
        (r) => r.action == PhysicalAction.drop,
      );
      final actions = run.interactions.keys.map((r) => r.action).toSet();
      if (actions.containsAll([PhysicalAction.drop, PhysicalAction.push])) {
        dropAndPush = true;
      }
      for (final entry in run.interactions.entries) {
        final action = entry.key.action;
        if (action == PhysicalAction.pickUp) {
          pickups++;
          pickupDirections.add(entry.key.reach);
        }
        if (action == PhysicalAction.push) pushes++;
        if (action == PhysicalAction.push || action == PhysicalAction.pull) {
          final (x, y) = entry.value;
          if (run.walls[y.floor()][x.floor()]) targetedWall = true;
        }
      }
      for (final cast in run.casts) {
        didTransfer |=
            cast.rule.action == HeatAction.transfer && cast.amount > 0;
        if (cast.donor != null && cast.amount > 0) {
          if (run.waitingRule != null) waitedAfterTransfer = true;
          if (cast.donor is HeatSource &&
              cast.rule.target == Property.meltable) {
            heatedIce |= cast.transfers.keys.any(
              (cell) => run.art[cell] == Appearance.ice,
            );
          }
        }
        for (final entry in cast.transfers.entries) {
          if (cast.donor != null &&
              entry.value > 0 &&
              run.art[entry.key] == Appearance.resin) {
            transferredToResin = true;
          }
          if (entry.value > 0 && run.art[entry.key] == Appearance.timber) {
            heatedTimber = true;
          }
        }
      }
    }
    expectSolution(run, reason: reason);
  }

  final Attempt run;
  bool didTransfer = false;
  final pickupDirections = <Spell>{};
  int pushes = 0, pickups = 0;
  bool waitedAfterTransfer = false,
      heatedIce = false,
      waitedLoaded = false,
      droppedLoad = false;
  bool dropAndPush = false;
  bool circled = false, visitedLowerSeal = false, transferredToResin = false;
  double lowestCorkTop = 0;
  bool targetedWall = false, corkMoved = false, heatedTimber = false;

  int get slots => run.marks.where((m) => !m.isEmpty).length;
  int get heat => run.heat.round();
  (int, int) get exit => (run.escapedThrough!.dx, run.escapedThrough!.dy);
  Body only(Appearance kind) =>
      run.art.keys.singleWhere((b) => run.art[b] == kind);
  Body at(int x, int y) => run.art.keys.singleWhere(
    (b) => b.initialColumn == x && b.initialRow == y,
  );
  bool spared(Body b) => b.solid && !b.lit && b.reacted == 0;
  bool get fullSand =>
      run.cargo?.loads.singleOrNull?.property == Property.loose &&
      run.cargo?.mass == HeatEngine.payloadLimit;
}

void main() {
  const up = (0, -1), down = (0, 1), left = (-1, 0), right = (1, 0);
  final covered = <Level>[];
  void room(Level level, void Function(_Escape Function(String)) check) {
    covered.add(level);
    test('${level.index + 1} ${level.title} star routes', () {
      StarRecord? record;
      final variation = variations[level];
      if (variation != null) {
        final first = _Escape(level, variation);
        final result = first.run.score(null)!;
        expect(result.goals, hasLength(4));
        expect(result.goals.last.met, isTrue);
        expect(result.record.mastery, isTrue);
        record = result.record;
      }
      check((program) {
        final escape = _Escape(level, program);
        final result = escape.run.score(record)!;
        expect(result.goals, hasLength(level.starCount));
        if (variation != null) {
          expect(result.goals.last.met, isFalse, reason: program);
          expect(result.record.mastery, isTrue);
        }
        record = result.record;
        return escape;
      });
      expect(record!.count, level.starCount);
    });
  }

  // Each bonus must also have a successful escape that misses it.
  void pair(
    Level level,
    String first,
    String second,
    bool Function(_Escape) ingenuity,
    bool Function(_Escape) discovery,
  ) {
    room(level, (play) {
      final runs = [play(first), play(second)];
      for (final e in runs) {
        final score = e.run.score(null)!.record;
        expect(score.ingenuity, ingenuity(e));
        expect(score.discovery, discovery(e));
      }
      expect(runs.map(ingenuity), [true, false], reason: 'Ingenuity');
      expect(runs.map(discovery), [false, true], reason: 'Discovery');
    });
  }

  room(Level.kindling, (play) {
    play('B');
  });
  room(Level.thinGlass, (play) {
    play('M');
  });
  pair(
    Level.firstLight,
    'ALx ALx ALx GF',
    'Fx',
    (e) => e.run.fuel.where(e.spared).length == 2,
    (e) => e.run.fuel.every((b) => !b.solid),
  );
  pair(
    Level.siphon,
    'THLc M',
    'THLc Mx',
    (e) => e.run.panes.any((b) => b.solid),
    (e) => e.run.panes.where((b) => b.full).length == 2,
  );
  pair(
    Level.frozenSill,
    'M THLc AHx',
    'Tx W',
    (e) => e.run.heat.round() >= e.run.startingHeat,
    (e) => e.heatedIce,
  );
  pair(
    Level.otherDiamond,
    'T B',
    'Tx B',
    (e) => e.only(Appearance.ice).solid,
    (e) => e.only(Appearance.glass).solid,
  );
  pair(
    Level.foundry,
    'Fx T',
    'AHx Fx M',
    (e) => e.run.program.every((r) => r.action == HeatAction.transfer),
    (e) => e.run.given > 0,
  );
  pair(
    Level.coldShoulder,
    'AHr B M',
    'THFl M',
    (e) => e.spared(e.at(1, 6)),
    (e) => e.spared(e.at(2, 5)),
  );
  pair(
    Level.longFuse,
    'Tx M',
    'Bx Bx M',
    (e) => e.slots <= 2,
    (e) => e.at(3, 4).solid,
  );
  pair(
    Level.cistern,
    'B M',
    'Bx W M',
    (e) => e.slots <= 2,
    (e) => !e.at(2, 6).solid && e.run.waters.length == 6,
  );
  pair(
    Level.thirstyBanks,
    'THLc B',
    'W B B',
    (e) => e.run.sources.single.remaining == 0,
    (e) => e.run.sources.single.remaining == e.run.sources.single.supply,
  );
  test('partially draining the lava earns neither bonus', () {
    final a = _Escape(Level.thirstyBanks, 'W B B THLx').run;
    expect(
      a.sources.single.remaining,
      inExclusiveRange(0, a.sources.single.supply),
    );
    expect(a.score(null)!.record.count, 1);
  });
  pair(
    Level.firebreak,
    'Tx B',
    'Fx B',
    (e) => e.only(Appearance.moss).boundWater > 0,
    (e) => e.only(Appearance.glass).solid,
  );
  pair(
    Level.heatThief,
    'M AHd',
    'M W',
    (e) => e.only(Appearance.ice).solid,
    (e) => e.run.waters.length == 6,
  );
  room(Level.threeChimneys, (play) {
    final runs = [play('M AHx B'), play('Tx Mx B'), play('Tx M Bx')];
    expect(runs.map((e) => e.slots <= 3), everyElement(isTrue));
    expect(runs.map((e) => e.run.x.floor()), [4, 2, 0]);
  });

  pair(Level.corkLift, 'PA', 'PAl PAr', (e) => !e.targetedWall, (e) {
    expect(e.run.level.starTarget, isNull);
    expect(e.only(Appearance.cork).top, lessThan(2.5));
    return e.lowestCorkTop >= 2.5;
  });
  pair(
    Level.interval,
    'Pl',
    'PAl 2',
    (e) => e.slots == 1,
    (e) => e.pushes > 1 && e.run.program.last.action == PhysicalAction.wait2,
  );
  pair(
    Level.kickoff,
    'B Cr',
    'Br Br Cr',
    (e) => e.slots == 2,
    (e) => e.spared(e.only(Appearance.timber)),
  );
  pair(Level.drawbridge, 'LA 3', 'PAe LAc', (e) => !e.targetedWall, (e) {
    final cork = e.only(Appearance.cork);
    return e.corkMoved &&
        cork.column == cork.initialColumn &&
        cork.row == cork.initialRow;
  });
  pair(
    Level.elbow,
    'Bz',
    '3 M',
    (e) => e.slots == 1,
    (e) => !e.heatedTimber && !e.only(Appearance.timber).solid,
  );
  pair(
    Level.lastGrain,
    'Cl',
    'Bq',
    (e) => e.fullSand,
    (e) => e.only(Appearance.sand).mass == .6,
  );
  pair(
    Level.drySpan,
    'Cd B',
    'LAr Mx 3 Cd',
    (e) => e.slots == 2,
    (e) => e.run.fuel.where(e.spared).length == 2,
  );
  pair(
    Level.spillway,
    'D Cz',
    'Cz 3 D',
    (e) => e.slots <= 2,
    (e) =>
        e.run.waters.single.liquidDepth > 0 &&
        e.only(Appearance.rush).boundWater > 0,
  );
  pair(
    Level.counterweight,
    'Cr Be',
    'Cr PAl 2 LAl D Bc',
    (e) => e.exit == up && e.slots <= 2,
    (e) {
      final sand = e.run.released.singleOrNull;
      return e.exit == right &&
          sand != null &&
          sand.property == Property.loose &&
          sand.mass == .25 &&
          sand.x.floor() == 3 &&
          sand.y.floor() == 10;
    },
  );
  pair(
    Level.undercroft,
    'Mx PAx',
    'PAl 3 Mx',
    (e) => e.exit == left && e.slots == 2,
    (e) => e.exit == down && e.spared(e.only(Appearance.timber)),
  );
  pair(
    Level.rainRoom,
    'Cd Bd',
    'Br Cr',
    (e) => e.exit == down && e.slots <= 2,
    (e) => e.exit == right && e.only(Appearance.rush).boundWater == 0,
  );
  room(Level.skatingHall, (play) {
    final runs = [play('Cz D'), play('Cd 1 PAl B'), play('Cd Bu M')];
    expect(runs.map((e) => e.slots <= 2), [true, false, false]);
    expect(runs.where((e) => e.fullSand).map((e) => e.exit), [left, up]);
  });
  pair(
    Level.copperTree,
    'Mc Cr',
    'Ml Cd',
    (e) => e.exit == right && e.only(Appearance.ice).solid,
    (e) => e.exit == down && !e.only(Appearance.ice).solid,
  );
  room(Level.cathedral, (play) {
    final runs = [
      play('THMx AHe Mu'),
      play('Cl Bl'),
      play('Cr Br'),
      play('Cz D Cd'),
    ];
    expect(runs.where((e) => e.slots <= 2).map((e) => e.exit), [left, right]);
    expect(runs.map((e) => e.exit), [up, left, right, down]);
  });
  pair(
    Level.plug,
    'Cu D',
    'Cq D Cr',
    (e) => e.exit == up && e.slots <= 2,
    (e) => e.exit == down && e.only(Appearance.rush).boundWater > 0,
  );
  pair(
    Level.leak,
    'GWx Cd',
    'Bu 1 Cr',
    (e) => e.slots == 2,
    (e) => e.exit == right && e.slots <= 3,
  );
  pair(
    Level.thawLine,
    'Cu D Mu',
    'Mz Cr',
    (e) => e.only(Appearance.ice).solid,
    (e) => e.exit == down && e.spared(e.only(Appearance.timber)),
  );
  pair(
    Level.drip,
    'D Cd',
    'Cd PAr 1 D Cl',
    (e) => e.slots <= 2,
    (e) => e.exit == left && e.only(Appearance.pumice).boundWater == 0,
  );
  pair(
    Level.shuttle,
    'Bq Cl',
    'Cr PAl 3 D PAr 3',
    (e) => e.exit == left && e.slots <= 2,
    (e) =>
        e.exit == down &&
        e.run.bodies
                .where(
                  (b) =>
                      b.contraction > 0 &&
                      1 - b.heightFor(b.boundWater) >= HeatEngine.minimumGap,
                )
                .length ==
            2,
  );
  pair(
    Level.overTheCrest,
    'Md 2 3 2 Cr',
    'Bl Cx',
    (e) => e.spared(e.only(Appearance.timber)),
    (e) => e.only(Appearance.ice).solid,
  );
  pair(
    Level.wrongBank,
    'Cu D Bu',
    'Bl Bl',
    (e) => e.spared(e.only(Appearance.timber)),
    (e) => e.exit == left && e.slots <= 2,
  );
  pair(
    Level.copperFork,
    'Mc 2 D Cd Cd Bd',
    'Br Cr THMr',
    (e) => e.spared(e.only(Appearance.timber)),
    (e) => e.run.bodies.where((b) => b.meltsToWater && b.solid).length == 2,
  );
  pair(
    Level.narrowLanding,
    'C M B D',
    'Cr Mr Bu D Cl',
    (e) => e.slots <= 4,
    (e) => e.pickupDirections.containsAll([Spell.left, Spell.right]),
  );
  room(Level.conservatory, (play) {
    final runs = [play('Cu Mu'), play('Bl LAl Cl'), play('Cu PAl 2 D Md')];
    expect(runs.map((e) => e.slots <= 2), [true, false, false]);
    expect(runs.map((e) => e.exit), [up, left, down]);
  });
  pair(
    Level.firstDraw,
    'Cl D',
    'Cl 2 D',
    (e) => e.slots <= 2,
    (e) => e.waitedLoaded,
  );
  pair(
    Level.tap,
    'THM THM THF',
    'THM THM THF 2',
    (e) => e.slots <= 3,
    (e) => e.waitedAfterTransfer,
  );
  pair(
    Level.hopper,
    'Cl Cz D',
    'Cl Cz 2 D',
    (e) => e.slots <= 3,
    (e) => e.at(3, 1).solid,
  );
  pair(
    Level.lowTide,
    'D Cc',
    'Cd LAr 3 D',
    (e) => e.slots <= 2,
    (e) => e.run.cargo?.mass == .25,
  );
  pair(
    Level.pump,
    'Cz PAr PAr 3 3 D',
    'Cz 3 3 D PAr PAr',
    (e) => !e.dropAndPush,
    (e) => e.dropAndPush,
  );
  pair(
    Level.returnFlame,
    'Be Be TFFr',
    'Be Be TFFr 2',
    (e) => e.slots <= 3,
    (e) => e.waitedAfterTransfer,
  );
  pair(
    Level.chimney,
    'Bd Bd THMx',
    'Bd Bd THMx THMx Bl',
    (e) => e.spared(e.only(Appearance.timber)),
    (e) => e.run.sources.single.remaining == 0,
  );
  pair(
    Level.wetFuse,
    'THM THM Cr D 1 THFr',
    'THM THM Bd',
    (e) => e.run.waters.single.liquidDepth == 0,
    (e) => e.pickups == 0,
  );
  pair(
    Level.fork,
    'Br Br AFx THF',
    'Br Br TFFc TFFx',
    (e) => e.run.escapedThrough!.y == 2,
    (e) => e.run.escapedThrough!.y == 6 && e.spared(e.at(3, 3)),
  );
  pair(
    Level.dryWell,
    'THM Cl D',
    'THMx THMx Cl D',
    (e) => e.slots <= 3,
    (e) => e.only(Appearance.moss).boundWater > 0,
  );
  room(Level.pendulum, (play) {
    final compact = play('Cx Mx PAr D 2 THMx');
    final drained = play('Cx Mx PAr D 2 THMx AHx');
    expect(drained.run.sources.single.remaining, 0);
    expect(drained.run.score(null)!.record.discovery, isFalse);
    final careful = play('Cz Mx PAr PAr 3 3 D THMx');
    final continuous = play('D Cz PAr THMx THMx LAr Mx');
    expect([compact.slots, careful.slots, continuous.slots], [6, 8, 7]);
    expect([compact.pickups, careful.pickups, continuous.pickups], [23, 10, 3]);
    expect(compact.run.score(null)!.goals.map((g) => g.met), [
      true,
      true,
      true,
      false,
    ]);
    expect(careful.run.score(null)!.goals.map((g) => g.met), [
      true,
      false,
      true,
      false,
    ]);
    expect(continuous.run.score(null)!.goals.map((g) => g.met), [
      true,
      false,
      false,
      true,
    ]);
  });
  room(Level.rekindling, (play) {
    final direct = play('Bd Bd THMx Cr Cc D AHe B');
    final indirect = play('Bd Bd THMx Cr Cc D Be');
    final refilled = play('Bd Bd THMx Cr Cc D KHc Be');
    expect(direct.spared(direct.at(7, 1)), isTrue);
    expect(indirect.at(2, 7).solid || indirect.at(7, 1).solid, isFalse);
    expect(refilled.run.taken, 10 * quanta);
    expect(direct.run.score(null)!.goals.map((g) => g.met), [
      true,
      true,
      false,
      false,
    ]);
    expect(indirect.run.score(null)!.goals.map((g) => g.met), [
      true,
      false,
      true,
      false,
    ]);
    expect(refilled.run.score(null)!.goals.map((g) => g.met), [
      true,
      false,
      true,
      true,
    ]);
  });
  pair(
    Level.firstRime,
    'TLMr TLMr',
    'GLu AMr Cx',
    (e) => e.slots == 2,
    (e) => e.run.cargo != null,
  );
  pair(
    Level.coldSpark,
    'AM TLMu',
    'GLc AM',
    (e) => e.run.given == 0,
    (e) => e.at(4, 3).solid && !e.at(4, 3).frozenBed,
  );
  pair(
    Level.twoWells,
    'GLz GLc AMu AMu',
    'Cl Cr D',
    (e) => e.pickups == 0,
    (e) => e.run.reserve.round() >= 20,
  );
  pair(
    Level.foothold,
    'GLu JH AFr AFr',
    'GLu GLl AF AFr',
    (e) => !e.at(4, 5).solid,
    (e) => e.at(4, 5).solid,
  );
  pair(
    Level.fourthBeat,
    'Jx AMr PAl',
    'THMx 3 THMx AF AMr',
    (e) => e.slots <= 4,
    (e) => e.pushes == 0,
  );
  pair(
    Level.letItSink,
    'AM TLFr',
    'GLl PHr AM',
    (e) => e.slots == 2,
    (e) => e.only(Appearance.granite).column >= 5,
  );
  pair(
    Level.tradingPlaces,
    'GLz TLFu',
    'GLu AMr',
    (e) => e.exit == up,
    (e) => e.exit == right,
  );
  pair(
    Level.shortPool,
    'GLl AFr',
    'AF TLFr',
    (e) => e.at(3, 9).iceDepth == 1,
    (e) => e.at(3, 9).liquidDepth > 0,
  );
  pair(
    Level.borrowedFire,
    'GLl AM',
    'TLM',
    (e) => e.run.reserve.round() <= e.run.level.startCharge - 12,
    (e) => e.run.given == 0,
  );
  pair(
    Level.breakwater,
    'GLl Jx AMr',
    'Je AM',
    (e) => e.exit == right && e.run.reserve.round() <= 52,
    (e) => e.exit == down,
  );
  void frostPair(
    Level level,
    bool Function(_Escape) ingenuity,
    bool Function(_Escape) discovery,
  ) {
    const routes = {...tide.routes, ...salt.routes, ...glacier.routes};
    final (first, second, _) = routes[level]!;
    pair(level, first, second, ingenuity, discovery);
  }

  frostPair(
    Level.buoyancy,
    (e) => e.run.reserve.round() <= e.run.level.startCharge - 12,
    (e) => e.at(3, 1).iceDepth > 0,
  );
  frostPair(Level.ballast, (e) => e.circled, (e) => e.pushes == 0);
  frostPair(
    Level.competingSupply,
    (e) => !e.only(Appearance.rush).detached,
    (e) => e.only(Appearance.rush).detached,
  );
  frostPair(Level.crossCurrent, (e) => e.exit == down, (e) => e.exit == right);
  frostPair(Level.hotSpring, (e) => e.run.given == 0, (e) => e.run.given > 0);
  frostPair(
    Level.slipstream,
    (e) => e.run.cargo?.mass == HeatEngine.payloadLimit,
    (e) => e.pickups == 0,
  );
  frostPair(Level.twinBells, (e) => e.exit == right, (e) => e.exit == left);
  frostPair(Level.theKeel, (e) => e.exit == up, (e) => e.exit == right);
  frostPair(
    Level.theLoom,
    (e) => e.at(2, 2).iceDepth == 1,
    (e) => e.run.cargo?.mass == HeatEngine.payloadLimit,
  );
  frostPair(Level.undertow, (e) => e.exit == down, (e) => e.exit == right);
  frostPair(
    Level.saltLine,
    (e) => e.at(5, 2).iceDepth > 0,
    (e) => e.at(5, 1).iceDepth > 0,
  );
  frostPair(
    Level.shallows,
    (e) => e.run.cargo?.mass == HeatEngine.payloadLimit,
    (e) => e.pickups == 0,
  );
  frostPair(Level.splitPan, (e) => e.exit == left, (e) => e.exit == right);
  frostPair(
    Level.firstWash,
    (e) => e.droppedLoad,
    (e) => e.run.cargo?.mass == HeatEngine.payloadLimit,
  );
  frostPair(
    Level.saltWheel,
    (e) => e.circled,
    (e) => e.run.reserve.round() <= e.run.level.startCharge - 12,
  );
  frostPair(
    Level.whiteMortar,
    (e) => e.droppedLoad,
    (e) => e.run.cargo?.mass == HeatEngine.payloadLimit,
  );
  frostPair(
    Level.brineLock,
    (e) => e.at(3, 1).frozenBed,
    (e) => e.at(4, 1).frozenBed,
  );
  frostPair(
    Level.saltMarsh,
    (e) => e.at(5, 2).iceDepth > 0,
    (e) => e.run.cargo?.mass == HeatEngine.payloadLimit,
  );
  frostPair(Level.doubleWash, (e) => e.fullSand, (e) => e.pickups == 0);
  frostPair(Level.motherLiquor, (e) => e.exit == left, (e) => e.exit == right);
  frostPair(
    Level.firstDrops,
    (e) => e.slots <= 2,
    (e) => e.run.cargo?.mass == HeatEngine.payloadLimit,
  );
  frostPair(
    Level.rainShadow,
    (e) => e.run.reserve.round() <= e.run.level.startCharge - 12,
    (e) => e.at(2, 4).iceDepth == 0 && e.at(2, 4).liquidDepth > 0,
  );
  frostPair(
    Level.highWater,
    (e) => e.run.cargo?.mass == HeatEngine.payloadLimit,
    (e) => e.pickups == 0,
  );
  frostPair(
    Level.catchBasin,
    (e) => e.didTransfer,
    (e) => e.run.reserve.round() <= e.run.level.startCharge - 12,
  );
  frostPair(
    Level.twinFalls,
    (e) => e.run.program.every((r) => r.action == HeatAction.transfer),
    (e) => e.run.boundCost > 0,
  );
  frostPair(Level.thinNeck, (e) => e.exit == down, (e) => e.exit == right);
  frostPair(
    Level.iceRaft,
    (e) => e.at(4, 2).solid && !e.at(4, 2).frozenBed,
    (e) => e.at(4, 3).detached,
  );
  frostPair(Level.calving, (e) => e.exit == down, (e) => e.exit == right);
  frostPair(
    Level.coldStorage,
    (e) => e.run.cargo?.mass == HeatEngine.payloadLimit,
    (e) => e.pickups == 0,
  );
  frostPair(Level.icefall, (e) => e.exit == left, (e) => e.exit == right);
  frostPair(
    Level.bankedFire,
    (e) => e.run.boundCost == quanta,
    (e) => e.run.boundCost == 2 * quanta,
  );
  frostPair(Level.longBurn, (e) => e.exit == left, (e) => e.exit == right);
  frostPair(
    Level.fireTongue,
    (e) => e.only(Appearance.charcoal).reacted > 0,
    (e) => e.spared(e.only(Appearance.charcoal)),
  );
  frostPair(
    Level.flue,
    (e) => e.run.program.every((r) => r.action == HeatAction.transfer),
    (e) => e.run.given > 0,
  );
  frostPair(
    Level.hotCoals,
    (e) => e.only(Appearance.charcoal).reacted > 0,
    (e) => e.spared(e.only(Appearance.charcoal)),
  );
  frostPair(Level.kilnMouth, (e) => e.didTransfer, (e) => !e.didTransfer);
  frostPair(Level.cinderLake, (e) => e.exit == down, (e) => e.exit == right);
  frostPair(
    Level.emberStair,
    (e) => e.spared(e.only(Appearance.charcoal)),
    (e) => e.only(Appearance.charcoal).reacted > 0,
  );
  frostPair(
    Level.afterglow,
    (e) => e.exit == down,
    (e) => e.slots <= 2 && e.exit == right,
  );
  frostPair(
    Level.lastCrossing,
    (e) =>
        e.spared(e.only(Appearance.charcoal)) &&
        e.spared(e.only(Appearance.resin)),
    (e) => e.transferredToResin,
  );
  for (final route in sparkRoutes.entries) {
    if (sparkMastery[route.key] case final mastery?) {
      room(route.key, (play) {
        final l = route.key;
        expect(l.slotCount, 8);
        final strips = [route.value, sparkAlternatives[l]!.first, mastery];
        for (final (i, code) in strips.indexed) {
          final result = play(code).run.score(null)!.record;
          expect(
            [result.ingenuity, result.discovery, result.mastery],
            [i == 0, i == 1, i == 2],
            reason: code,
          );
        }
        final full = starProgram(mastery);
        expect(full, hasLength(8));
        for (var i = 0; i < full.length; i++) {
          final a = Attempt(l, [...full]..removeAt(i));
          while (a.outcome == null && a.step < forecastSteps) {
            a.advance();
          }
          expect(
            a.score(null)?.record.mastery,
            isNot(true),
            reason: 'Removed slot ${i + 1}',
          );
        }
      });
      continue;
    }
    if (route.key == Level.roundAgain || route.key == Level.falseTwin) {
      final turn = route.key == Level.roundAgain;
      room(route.key, (play) {
        final fast = play(turn ? route.value : '3 PIx').run.score(null)!.record;
        final alternate = play(turn ? 'Pl PHl Qx PHx Pl PHz' : route.value).run
            .score(null)!
            .record;
        expect([fast.ingenuity, fast.discovery], [true, false]);
        expect([alternate.ingenuity, alternate.discovery], [false, true]);
      });
      continue;
    }
    if (route.key == Level.eyeOfTheStorm) {
      room(route.key, (play) {
        final lower = play(route.value).run.score(null)!.record;
        final upper = play('We Pr Qc 1 Pl Qz').run.score(null)!.record;
        expect([lower.ingenuity, lower.discovery], [true, false]);
        expect([upper.ingenuity, upper.discovery], [false, true]);
      });
      continue;
    }
    if (route.key == Level.drawIn) {
      pair(
        route.key,
        route.value,
        'Wx 2 Lr Qx',
        (e) => e.run.glyphCount <= 3,
        (e) => e.run.taken > 0,
      );
      continue;
    }
    room(route.key, (play) {
      play(route.value);
    });
  }
  test('the middle pane needs both a water transfer and a completed melt', () {
    for (final code in ['Tx M B', 'Tx TWM M Bx']) {
      final e = _Escape(Level.threeChimneys, code);
      expect(e.at(2, 4).full, code == 'Tx M B');
      expect(e.run.score(null)!.record.mastery, isFalse);
    }
  });

  test('timing and position matter even on successful left exits', () {
    for (final (level, code, mass) in [
      (Level.cathedral, 'Cl Bl 1 D Cd', .1),
      (Level.cathedral, 'Cl Bl', .6),
      (Level.conservatory, 'Bl LAl Cl 1 D', .35),
    ]) {
      final e = _Escape(level, code);
      expect(e.exit, left);
      expect(e.only(Appearance.sand).mass, closeTo(mass, 1e-9));
      expect(e.run.score(null)!.record.mastery, isFalse);
    }
  });

  for (final e in {...galeRoutes, ...lodestoneRoutes}.entries) {
    room(e.key, (play) {
      for (final code in e.value) {
        play(code);
      }
    });
  }
  test('the star routes cover the playable book in order', () {
    expect(covered, orderedEquals(Level.values));
    expect(covered.fold<int>(0, (n, level) => n + level.starCount), 488);
  });
}
