import 'dart:isolate';

import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;

import 'containment.dart';
import 'engine.dart';
import 'exit_progress.dart';
import 'inscription.dart';
import 'grid_constructor.dart';

export 'engine.dart';
export 'inscription.dart';

part 'forecast.dart';
part 'fixture_mounts.dart';
part 'room_catalog.dart';
part 'campaign_constructor.dart';
part 'stars.dart';

String levelNumber(int index) => (index + 1).toString().padLeft(2, '0');

enum CoastSetting {
  beneathTheIce('Beneath the Ice'),
  frozenWreck('The Frozen Wreck'),
  volcanicShelf('The Volcanic Shelf'),
  tideCaves('The Tide Caves'),
  saltworks('The Saltworks'),
  glacier('The Hanging Glacier'),
  divide('The Thermal Divide');

  const CoastSetting(this.title);
  final String title;
}

/// Catalog entries and offline proposals supply the same simulation inputs.
sealed class RoomPlan {
  Level get profile;
  String get title;
  List<String> get grid;

  int get startCharge;
  factory RoomPlan(
    Level profile,
    List<String> rows, {
    int? startCharge,
    String title,
  }) = _Proposal;
}

final class _Proposal implements RoomPlan {
  _Proposal(
    this.profile,
    List<String> rows, {
    int? startCharge,
    this.title = 'Room preview',
  }) : startCharge = startCharge ?? profile.startCharge,
       grid = buildGrid(rows) {
    if (this.startCharge < 1 || this.startCharge > profile.capacity) {
      throw ArgumentError.value(this.startCharge, 'startCharge');
    }
    if (RegExp('[Pp]').allMatches(grid.join()).length != 1) {
      throw ArgumentError('Expected a rectangular grid with one start');
    }
  }

  @override
  final Level profile;
  @override
  final String title;
  @override
  final int startCharge;
  @override
  final List<String> grid;
}

enum Level implements RoomPlan {
  kindling('Kindling', 24, seed: 17),
  thinGlass('Thin Glass', 48, seed: 83),
  firstLight('First Light', 10, seed: 17),
  siphon('The Siphon', 64, seed: 83),
  frozenSill('The Frozen Sill', 36, seed: 83),
  otherDiamond('The Other Diamond', 12, seed: 17, lavaHeat: 36),
  foundry('The Foundry', 11, seed: 83),
  coldShoulder('Cold Shoulder', 56, seed: 17),
  longFuse('The Long Fuse', 44, seed: 83),
  cistern('The Cistern', 55, seed: 17),
  thirstyBanks('The Thirsty Banks', 28, seed: 83),
  firebreak('The Firebreak', 15, seed: 17),
  heatThief('The Heat Thief', 55, seed: 83, ironHeat: 8),
  threeChimneys('Three Chimneys', 42, seed: 17),
  corkLift('The Cork Lift', 15, seed: 17),
  interval('The Interval', 15, seed: 83),
  kickoff('The Kickoff', 30, seed: 17),
  drawbridge('The Drawbridge', 18, seed: 83),
  elbow('The Elbow', 36, seed: 83),
  lastGrain('The Last Grain', 18, seed: 17),
  drySpan('The Dry Span', 26, seed: 83),
  spillway('The Spillway', 10, seed: 83),
  counterweight('The Counterweight', 42, seed: 17, slots: 6, sandFill: .54),
  undercroft('The Undercroft', 16, seed: 83, slots: 6),
  rainRoom('The Rain Room', 18, seed: 17, slots: 6, sandFill: .58),
  skatingHall('The Skating Hall', 20, seed: 83, slots: 6),
  copperTree('The Copper Tree', 56, seed: 17, slots: 6, ironHeat: 6),
  cathedral('The Cathedral', 30, seed: 83, ironHeat: 20, slots: 6),
  plug('The Plug', 24, seed: 17, slots: 6),
  leak('The Leak', 32, seed: 83, slots: 6),
  thawLine('The Thaw Line', 14, seed: 17, slots: 6),
  drip('The Drip', 2, seed: 83, slots: 6),
  shuttle('The Shuttle', 30, seed: 17, slots: 6),
  overTheCrest('Over the Crest', 24, seed: 83, slots: 6),
  wrongBank('The Wrong Bank', 26, seed: 17, slots: 6),
  copperFork('The Copper Fork', 64, seed: 83, slots: 6),
  narrowLanding('The Narrow Landing', 64, seed: 17, slots: 6),
  conservatory('The Conservatory', 96, seed: 83, slots: 6),
  firstDraw('First Draw', 8, seed: 17, slots: 6),
  tap('The Tap', 2, seed: 17, slots: 6, ironHeat: 21),
  hopper('The Hopper', 6, seed: 17, slots: 6),
  lowTide('Low Tide', 4, seed: 17, slots: 6),
  pump('The Pump', 12, seed: 17, slots: 6),
  returnFlame('Return Flame', 9, seed: 17, slots: 6),
  chimney('The Chimney', 12, seed: 17, slots: 6, ironHeat: 20),
  wetFuse('The Wet Fuse', 18, seed: 17, slots: 6),
  fork('The Fork', 12, seed: 17, slots: 6),
  dryWell('The Dry Well', 10, seed: 17, slots: 6, ironHeat: 21),
  pendulum('The Pendulum', 16, seed: 17, slots: 8, ironHeat: 24),
  rekindling('Rekindling', 13, seed: 17, slots: 8, ironHeat: 8),
  firstRime('First Rime', 0, seed: 17, slots: 8, frost: true),
  coldSpark('A Cold Spark', 6, seed: 17, slots: 8, frost: true),
  twoWells('The Two Wells', 2, seed: 17, slots: 8, frost: true),
  foothold('A Foothold', 0, seed: 17, slots: 8, frost: true),
  fourthBeat(
    'The Last Degree',
    0,
    seed: 17,
    slots: 8,
    frost: true,
    ironHeat: 20,
  ),
  letItSink('Let It Sink', 6, seed: 17, slots: 8, frost: true),
  tradingPlaces('Trading Places', 0, seed: 17, slots: 8, frost: true),
  shortPool('The Short Pool', 2, seed: 17, slots: 8, frost: true),
  borrowedFire(
    'Borrowed Fire',
    0,
    seed: 17,
    slots: 8,
    frost: true,
    ironHeat: 18,
  ),
  breakwater('Breakwater', 2, seed: 17, slots: 8, frost: true, ironHeat: 9),
  buoyancy('Buoyancy', 0, seed: 17, slots: 8, frost: true),
  ballast('Ballast', 4, seed: 17, slots: 8, frost: true),
  competingSupply('A Competing Supply', 0, seed: 17, slots: 8, frost: true),
  crossCurrent('Cross Current', 0, seed: 17, slots: 8, frost: true),
  hotSpring('Hot Spring', 4, seed: 17, slots: 8, frost: true),
  slipstream('Slipstream', 0, seed: 17, slots: 8, frost: true),
  twinBells('Silt Fork', 0, seed: 17, slots: 8, frost: true, ironHeat: 18),
  theKeel('The Keel', 0, seed: 17, slots: 8, frost: true),
  theLoom('The Loom', 0, seed: 17, slots: 8, frost: true),
  undertow('Undertow', 4, seed: 17, slots: 8, frost: true),
  saltLine('The Salt Line', 0, seed: 17, slots: 8, frost: true, salinity: .75),
  shallows('The Shallows', 3, seed: 17, slots: 8, frost: true, salinity: .75),
  splitPan('Split Pan', 4, seed: 17, slots: 8, frost: true, salinity: .75),
  firstWash('First Wash', 0, seed: 17, slots: 8, frost: true, salinity: .5),
  saltWheel(
    'The Salt Wheel',
    0,
    seed: 17,
    slots: 8,
    frost: true,
    salinity: .875,
  ),
  whiteMortar('White Mortar', 0, seed: 17, slots: 8, frost: true, salinity: 1),
  brineLock(
    'Brine Lock',
    4,
    seed: 17,
    slots: 8,
    frost: true,
    salinity: 1,
    ironHeat: 6,
  ),
  saltMarsh('Salt Marsh', 4, seed: 17, slots: 8, frost: true, salinity: .5),
  doubleWash(
    'Brine Switchback',
    0,
    seed: 17,
    slots: 8,
    frost: true,
    salinity: 1,
  ),
  motherLiquor(
    'Mother Liquor',
    0,
    seed: 17,
    slots: 8,
    frost: true,
    salinity: 1,
  ),
  firstDrops('First Drops', 0, seed: 17, slots: 8, frost: true),
  rainShadow('Rain Shadow', 8, seed: 17, slots: 8, frost: true),
  highWater('High Water', 4, seed: 17, slots: 8, frost: true, salinity: .5),
  catchBasin('The Catch Basin', 0, seed: 17, slots: 8, frost: true),
  twinFalls('Twin Falls', 4, seed: 17, slots: 8, frost: true),
  thinNeck('Thin Neck', 4, seed: 17, slots: 8, frost: true, salinity: .75),
  iceRaft('Ice Raft', 0, seed: 17, slots: 8, frost: true),
  calving('The Calving', 0, seed: 17, slots: 8, frost: true),
  coldStorage(
    'Cold Storage',
    4,
    seed: 17,
    slots: 8,
    frost: true,
    salinity: .75,
  ),
  icefall('The Icefall', 0, seed: 17, slots: 8, frost: true),
  bankedFire('Banked Fire', 0, seed: 17, slots: 8, frost: true),
  longBurn('The Long Burn', 0, seed: 17, slots: 8, frost: true),
  fireTongue('Fire Tongue', 4, seed: 17, slots: 8, frost: true),
  flue('The Flue', 0, seed: 17, slots: 8, frost: true),
  hotCoals('Hot Coals', 0, seed: 17, slots: 8, frost: true, ironHeat: 9),
  kilnMouth('Granite Ledge', 0, seed: 17, slots: 8, frost: true, ironHeat: 18),
  cinderLake('Cinder Lake', 2, seed: 17, slots: 8, frost: true),
  emberStair('Ember Stair', 0, seed: 17, slots: 8, frost: true, salinity: .5),
  afterglow(
    'The Undertide',
    0,
    seed: 17,
    slots: 8,
    frost: true,
    salinity: .875,
  ),
  lastCrossing(
    'The Last Crossing',
    0,
    seed: 17,
    slots: 8,
    frost: true,
    ironHeat: 12,
  ),
  openCircuit('Open Circuit', 0, seed: 17, slots: 4, jumperMass: 1),
  shortBranch('The Short Branch', 1, seed: 17, slots: 4, jumperMass: 1),
  passingContact('Passing Contact', 1, seed: 17, slots: 6, jumperMass: 1.65),
  steelReturn('The Steel Return', 0, seed: 17, slots: 6, jumperMass: 1.35),
  breakBeforeMake('Break Before Make', 1, seed: 17, slots: 6, jumperMass: 1.35),
  drawIn('Draw In', 1, seed: 17, slots: 6, jumperMass: 1.35),
  inSeries('In Series', 0, seed: 17, slots: 6, jumperMass: 1.35),
  priority('Right of Way', 1, seed: 17, slots: 6, jumperMass: 1.35),
  followThrough('Follow Through', 1, seed: 17, slots: 6, jumperMass: 1.65),
  theRelay('The Relay', 1, seed: 17, slots: 6, jumperMass: 1.15),
  firstContact(
    'First Contact',
    0,
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
    gusts: [Gust(5, 13)],
  ),
  crosswind(
    'Crosswind',
    1,
    seed: 17,
    slots: 6,
    jumperMass: 1.0,
    gusts: [Gust(4, 11), Gust(14, 5)],
  ),
  afterthought(
    'Afterthought',
    0,
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
    gusts: [Gust(7, 12)],
  ),
  shelter(
    'Shelter',
    0,
    seed: 17,
    slots: 6,
    jumperMass: 1.5,
    gusts: [Gust(4, 11, sheltered: true), Gust(4, 12)],
  ),
  falseTwin(
    'False Twin',
    0,
    seed: 17,
    slots: 6,
    jumperMass: 1.5,
    gusts: [Gust(1, 9)],
  ),
  handoff(
    'The Handoff',
    0,
    seed: 17,
    slots: 6,
    jumperMass: 1,
    gusts: [Gust(3, 14), Gust(1, 10)],
  ),
  inTheLee(
    'In the Lee',
    1,
    seed: 17,
    slots: 6,
    jumperMass: 1,
    gusts: [Gust(11, 3, sheltered: true), Gust(11, 3)],
  ),
  roundAgain(
    'Round Again',
    1,
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
    gusts: [Gust(4, 12), Gust(12, 6)],
  ),
  quietBeat(
    'The Quiet Beat',
    1,
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
    gusts: [Gust(7, 9), Gust(9, 11)],
  ),
  eyeOfTheStorm(
    'Eye of the Storm',
    1,
    seed: 17,
    slots: 6,
    jumperMass: 1,
    gusts: [Gust(14, 4), Gust(7, 13)],
  ),
  buriedLine('Buried Copper', 0, seed: 17, slots: 6, jumperMass: 1.5),
  glassHook('Glass Hook', 0, seed: 17, slots: 6, jumperMass: 1.35),
  softStop('Soft Stop', 0, seed: 17, slots: 6, jumperMass: 1.35),
  secondSkin('Second Skin', 0, seed: 17, slots: 6, jumperMass: 1.35),
  emptyShell('Empty Shell', 0, seed: 17, slots: 6, jumperMass: 1.65),
  slowLane('Slow Lane', 1, seed: 17, slots: 6, jumperMass: 1.35),
  lowFlame(
    'Vanishing Film',
    0,
    seed: 17,
    slots: 6,
    gusts: [Gust(5, 15)],
    jumperMass: 1.75,
  ),
  hotWire('Hot Wire', 1, seed: 17, slots: 6, jumperMass: 1.5),
  returnSpan(
    'Return Span',
    1,
    seed: 17,
    slots: 6,
    gusts: [Gust(6, 14)],
    jumperMass: 1.35,
  ),
  silverSeam(
    'Silver Seam',
    1,
    seed: 17,
    slots: 6,
    gusts: [Gust(12, 6)],
    jumperMass: 1.65,
  ),
  seaFan('Sea Fan', 0, seed: 17, slots: 6, jumperMass: 1),
  twinPools('Twin Pools', 0, seed: 17, slots: 6, jumperMass: 1.5),
  reefCrest(
    'Reef Crest',
    0,
    gusts: [Gust(5, 15)],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  saltLace(
    'Salt Lace',
    0,
    gusts: [Gust(9, 14)],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  ebbLine(
    'Ebb Line',
    1,
    gusts: [Gust(12, 3)],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  slackWater(
    'Slack Water',
    0,
    gusts: [Gust(3, 9)],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  backwash(
    'Backwash',
    1,
    gusts: [Gust(4, 15), Gust(7, 11)],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  rainFork(
    'Rain Fork',
    1,
    gusts: [Gust(15, 4)],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  undertowReef(
    'The Rip Current',
    1,
    gusts: [Gust(10, 3)],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  twoTides(
    'Two Tides',
    1,
    gusts: [Gust(6, 14), Gust(7, 15)],
    seed: 17,
    slots: 6,
    jumperMass: 1.65,
  ),
  oilSlick('Oil Slick', 1, seed: 17, slots: 6, jumperMass: 1.35),
  highBell('High Bell', 0, seed: 17, slots: 6, jumperMass: 1.75),
  ballastBell(
    'Ballast Bell',
    1,
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
    gusts: [Gust(0, 3), Gust(1, 4)],
  ),
  saltPin('Salt Pin', 0, seed: 17, slots: 6, jumperMass: 1.1),
  twinVaults('Twin Vaults', 0, seed: 17, slots: 6, jumperMass: 1.35),
  turnstile(
    'Turnstile',
    1,
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
    gusts: [Gust(7, 11)],
  ),
  ebbReturn(
    'Ebb Return',
    1,
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
    gusts: [Gust(7, 4)],
  ),
  cutLoose('Cut Loose', 1, seed: 17, slots: 6, jumperMass: 1.35),
  lastSpark(
    'Last Spark',
    1,
    seed: 17,
    slots: 8,
    jumperMass: 1.35,
    gusts: [Gust(5, 12)],
  ),
  theExchange('The Final Split', 1, seed: 17, slots: 8, jumperMass: 1.35),
  firstBreath('First Breath', 1, seed: 17, slots: 1),
  airPocket('Air Pocket', 0, seed: 17, slots: 2),
  crossDraft('Cross Draft', 0, seed: 17, slots: 1),
  wetHusk('Wet Husk', 1, seed: 17, slots: 2),
  shortGust('Short Gust', 0, seed: 17, slots: 2),
  seedExchange('Seed Exchange', 1, seed: 17, slots: 2),
  ballastReturn('Ballast Return', 0, seed: 17, slots: 3),
  catchTheGust('Catch the Gust', 0, seed: 17, slots: 3),
  twinLift('Twin Lift', 0, seed: 17, slots: 4),
  splitSky('Split Sky', 0, seed: 17, slots: 4),
  pipeMouth('Pipe Mouth', 0, seed: 17, slots: 4),
  borrowedBreath('Borrowed Breath', 0, seed: 17, slots: 6),
  highRegister('High Register', 0, seed: 17, slots: 4),
  echoChamber('Echo Chamber', 1, seed: 17, slots: 3),
  counterflow('Counterflow', 0, seed: 17, slots: 3),
  rainOrgan('Rain Organ', 0, seed: 17, slots: 4),
  upperGallery('Upper Gallery', 0, seed: 17, slots: 4),
  thirdStop('Third Stop', 1, seed: 17, slots: 6),
  offBeat('Off Beat', 0, seed: 17, slots: 4),
  fullChorus('Full Chorus', 0, seed: 17, slots: 4),
  sandLift('Sand Lift', 1, seed: 17, slots: 4, sandFill: 0.96),
  stoneSkip('Stone Skip', 0, seed: 17, slots: 3, sandFill: 0.65),
  dustLine('Dust Line', 0, seed: 17, slots: 4, sandFill: 0.96),
  windStair('Wind Stair', 1, seed: 17, slots: 6, sandFill: 0.96),
  stoneSieve('Stone Sieve', 1, seed: 17, slots: 6, sandFill: 0.96),
  dryBank('Dry Bank', 0, seed: 17, slots: 6, sandFill: 0.98),
  reverseDrift('Reverse Drift', 0, seed: 17, slots: 6, sandFill: 0.98),
  sandglass('Sandglass', 0, seed: 17, slots: 6, sandFill: 0.96),
  brakeDust('Brake Dust', 1, seed: 17, slots: 6, sandFill: 0.96),
  duneDivide('Dune Divide', 1, seed: 17, slots: 6, sandFill: 0.96),
  corkSpire('Cork Spire', 1, seed: 17, slots: 4),
  twoSpeeds('Two Speeds', 0, seed: 17, slots: 6),
  thePlummet('The Plummet', 0, seed: 17, slots: 6),
  tightWeave('Tight Weave', 1, seed: 17, slots: 6),
  crossStitch('Cross Stitch', 1, seed: 17, slots: 6),
  underPressure('Under Pressure', 0, seed: 17, slots: 6),
  highShelf('High Shelf', 0, seed: 17, slots: 6),
  needleEye('Needle Eye', 0, seed: 17, slots: 6),
  crosswindCut('Crosswind Cut', 0, seed: 17, slots: 6, sandFill: 0.96),
  forkedSpire('Forked Spire', 0, seed: 17, slots: 6, sandFill: 0.96),
  rainScreen('Rain Screen', 0, seed: 17, slots: 3),
  theDownpour('The Downpour', 0, seed: 17, slots: 6),
  windfall('Windfall', 1, seed: 17, slots: 3, sandFill: 0.96),
  stoneOrchard('Stone Orchard', 0, seed: 17, slots: 4),
  overUnder('Over Under', 1, seed: 17, slots: 6, sandFill: 0.96),
  rainshadow('Rainshadow', 0, seed: 17, slots: 6),
  theLastLedge('The Last Ledge', 0, seed: 17, slots: 8, sandFill: 0.96),
  threeBends('Three Bends', 1, seed: 17, slots: 8),
  stormLadder('Storm Ladder', 0, seed: 17, slots: 8),
  theLastGale('The Last Gale', 1, seed: 17, slots: 8, sandFill: 0.96),
  throughStone('Through Stone', 1, seed: 17, slots: 1),
  twoTeeth('Two Teeth', 0, seed: 17, slots: 2),
  featherweight('Featherweight', 1, seed: 17, slots: 2),
  redEnds('Red Ends', 0, seed: 17, slots: 3),
  ironBallast('Iron Ballast', 1, seed: 17, slots: 2),
  acrossTheSeam('Across the Seam', 0, seed: 17, slots: 2),
  wedge('The Wedge', 0, seed: 17, slots: 4),
  overhead('Overhead', 0, seed: 17, slots: 3),
  runout('Runout', 1, seed: 17, slots: 4),
  twinGalleries('Twin Galleries', 0, seed: 17, slots: 4),
  heartwood('Heartwood', 1, seed: 17, slots: 2),
  rainSeed('Rain Seed', 1, seed: 17, slots: 2),
  fullShell('Full Shell', 0, seed: 17, slots: 2),
  borrowedLift('Borrowed Lift', 0, seed: 17, slots: 3),
  waxwing('Waxwing', 0, seed: 17, slots: 3),
  twoMouths('Two Mouths', 1, seed: 17, slots: 4),
  rootLoop('Root Loop', 0, seed: 17, slots: 4),
  splitBark('Split Bark', 0, seed: 17, slots: 6),
  graft('The Graft', 0, seed: 17, slots: 4),
  crownFork('Crown Fork', 0, seed: 17, slots: 4),
  fallingStar('Falling Star', 1, seed: 17, slots: 3),
  brokenRing('Broken Ring', 0, seed: 17, slots: 3),
  backstroke('Backstroke', 0, seed: 17, slots: 2),
  farBank('Far Bank', 0, seed: 17, slots: 4),
  softLanding('Soft Landing', 1, seed: 17, slots: 6),
  breakaway('Breakaway', 0, seed: 17, slots: 6),
  oldFooting('Old Footing', 0, seed: 17, slots: 6),
  narrowWindow('Narrow Window', 0, seed: 17, slots: 4),
  splitPulse('Split Pulse', 0, seed: 17, slots: 6),
  fault('The Fault', 0, seed: 17, slots: 6),
  copperTwin('Copper Twin', 0, seed: 17, slots: 4),
  blindShaft('Blind Shaft', 0, seed: 17, slots: 6),
  longSlide('Long Slide', 0, seed: 17, slots: 4),
  heavyRain('Heavy Rain', 0, seed: 17, slots: 6),
  emptyHusk('The Empty Husk', 1, seed: 17, slots: 6),
  switchYard('Switch Yard', 0, seed: 17, slots: 6),
  secondPass('Second Pass', 1, seed: 17, slots: 3),
  falseFloor('False Floor', 1, seed: 17, slots: 4),
  longWayUp('The Long Way Up', 0, seed: 17, slots: 6),
  twoWaysHome('Two Ways Home', 0, seed: 17, slots: 6),
  acrossThePool('Across the Pool', 0, seed: 17, slots: 4),
  clearWater('Clear Water', 0, seed: 17, slots: 3),
  warmSpan('Warm Span', 1, seed: 17, slots: 3),
  floodLine('Flood Line', 1, seed: 17, slots: 4),
  saltTongue('Salt Tongue', 0, seed: 17, slots: 6),
  lastPin('The Last Pin', 0, seed: 17, slots: 6),
  iceSeat('Ice Seat', 0, seed: 17, slots: 8),
  underpass('The Underpass', 0, seed: 17, slots: 8),
  bellRope('The Bell Rope', 0, seed: 17, slots: 8),
  lastAnchor('The Last Anchor', 1, seed: 17, slots: 8);

  const Level(
    this.title,
    this.startingHeat, {
    required this.seed,
    this.ironHeat = 28,
    this.lavaHeat = 30,
    this.sandFill = .6,
    this.salinity = 0,
    this.slots = 4,
    this.frost = false,
    this.jumperMass,
    this.gusts = const [],
  });
  Map<(int, int), double> get banks => _banks(grid, frost, spark);
  @override
  final String title;
  final int startingHeat, ironHeat, lavaHeat;
  final double sandFill, salinity;
  @override
  Level get profile => this;
  @override
  List<String> get grid => _roomGrids[this]!;
  final int seed;
  final bool frost;
  final List<Gust> gusts;
  final double? jumperMass;
  bool get gale => index >= firstBreath.index && index <= theLastGale.index;
  bool get lodestone => index > theLastGale.index;
  bool get exchange => spark && index >= oilSlick.index;
  bool get desert => index >= buriedLine.index && index <= silverSeam.index;
  bool get reef => index >= seaFan.index && index <= twoTides.index;
  bool get spark => jumperMass != null;
  CoastSetting? get coast => switch (this) {
    firstRime || coldSpark || twoWells => CoastSetting.beneathTheIce,
    foothold || fourthBeat || letItSink => CoastSetting.frozenWreck,
    tradingPlaces ||
    shortPool ||
    borrowedFire ||
    breakwater => CoastSetting.volcanicShelf,
    buoyancy ||
    ballast ||
    competingSupply ||
    crossCurrent ||
    hotSpring ||
    slipstream ||
    twinBells ||
    theKeel ||
    theLoom ||
    undertow => CoastSetting.tideCaves,
    saltLine ||
    shallows ||
    splitPan ||
    firstWash ||
    saltWheel ||
    whiteMortar ||
    brineLock ||
    saltMarsh ||
    doubleWash ||
    motherLiquor => CoastSetting.saltworks,
    firstDrops ||
    rainShadow ||
    highWater ||
    catchBasin ||
    twinFalls ||
    thinNeck ||
    iceRaft ||
    calving ||
    coldStorage ||
    icefall => CoastSetting.glacier,
    bankedFire ||
    longBurn ||
    fireTongue ||
    flue ||
    hotCoals ||
    kilnMouth ||
    cinderLake ||
    emberStair ||
    afterglow ||
    lastCrossing => CoastSetting.divide,
    _ => null,
  };

  bool get salt => coast == CoastSetting.saltworks;
  bool get hasSolution =>
      salt ||
      salinity > 0 ||
      grid.any((row) => row.contains('m') || row.contains('E'));
  bool get tide => coast == CoastSetting.tideCaves;
  // Starting stock and maximum are room parameters. Frost stores the
  // complementary heat internally so every transfer conserves energy.
  @override
  int get startCharge => switch (this) {
    _ when spark => startingHeat * 2 + 1,
    airPocket ||
    crossDraft ||
    catchTheGust ||
    splitSky ||
    wedge ||
    pipeMouth ||
    borrowedBreath ||
    breakaway ||
    waxwing ||
    twinGalleries ||
    clearWater ||
    counterflow ||
    twoTeeth => 1,
    echoChamber ||
    threeBends ||
    rainshadow ||
    firstBreath ||
    wetHusk ||
    shortGust ||
    thirdStop ||
    offBeat ||
    fullChorus ||
    stoneSkip ||
    dustLine ||
    stoneSieve ||
    dryBank ||
    twoSpeeds ||
    highShelf ||
    forkedSpire ||
    stoneOrchard ||
    theLastLedge ||
    acrossTheSeam ||
    graft ||
    crownFork ||
    fallingStar ||
    brokenRing ||
    backstroke ||
    farBank ||
    narrowWindow ||
    splitPulse ||
    switchYard ||
    secondPass ||
    falseFloor ||
    acrossThePool ||
    crossStitch ||
    rootLoop ||
    iceSeat ||
    stormLadder => 2,
    seedExchange ||
    highRegister ||
    sandLift ||
    theDownpour ||
    overhead ||
    runout ||
    twoMouths ||
    fault ||
    emptyHusk ||
    twoWaysHome ||
    warmSpan ||
    saltTongue ||
    bellRope ||
    ballastReturn ||
    blindShaft ||
    corkSpire => 3,
    underPressure ||
    twinLift ||
    reverseDrift ||
    brakeDust ||
    duneDivide ||
    thePlummet ||
    tightWeave ||
    throughStone ||
    rainSeed ||
    heavyRain => 4,
    theLastGale ||
    upperGallery ||
    windStair ||
    needleEye ||
    rainScreen ||
    windfall ||
    overUnder ||
    oldFooting ||
    floodLine ||
    longSlide => 5,
    softLanding || lastPin || underpass => 6,
    undertow => 8,
    redEnds || ironBallast || heartwood => 9,
    featherweight || lastAnchor => 10,
    coldSpark => 20,
    firstRime || longBurn => 16,
    twoWells => 29,
    slipstream || firstDrops || rainShadow || splitPan || cinderLake => 24,
    flue => 26,
    kilnMouth => 48,
    competingSupply || brineLock => 32,
    fourthBeat ||
    letItSink ||
    firstWash ||
    shortPool ||
    doubleWash ||
    bankedFire ||
    twinFalls ||
    calving ||
    fireTongue => 40,
    tradingPlaces => 45,
    crossCurrent => 43,
    buoyancy || saltLine || catchBasin => 48,
    borrowedFire ||
    ballast ||
    foothold ||
    shallows ||
    hotCoals ||
    twinBells ||
    emberStair => 56,
    hotSpring => 64,
    thinNeck => 66,
    afterglow => 65,
    breakwater || saltMarsh || lastCrossing => 72,
    saltWheel => 80,
    coldStorage => 36,
    icefall || whiteMortar => 69,
    iceRaft => 17,
    motherLiquor => 28,
    theKeel => 47,
    highWater => 16,
    fullShell => 1,
    borrowedLift => 8,
    splitBark => 1,
    copperTwin => 2,
    longWayUp => 7,
    theLoom => 11,
    rainOrgan => 1,
    sandglass => 1,
    crosswindCut => 3,
    _ => startingHeat,
  };
  static const coldCapacity = 128;
  int get capacity => switch (this) {
    highWater => 53,
    fullShell => 5,
    borrowedLift => 12,
    splitBark => 5,
    copperTwin => 6,
    longWayUp => 15,
    theLoom => 37,
    rainOrgan => 6,
    sandglass => 6,
    crosswindCut => 7,
    waxwing => 5,
    twinGalleries => 6,
    breakaway || clearWater => 5,
    blindShaft => 9,
    floodLine => 11,
    lastPin => 10,
    iceSeat => 6,
    tradingPlaces || twoWells => startCharge,
    firstLight => 48,
    frozenSill ||
    pendulum ||
    rekindling ||
    cathedral ||
    foundry ||
    threeChimneys ||
    fork => startingHeat + 24,
    coldShoulder => 74,
    shallows => startCharge + 3,
    afterglow => 77,
    icefall => 69,
    breakwater ||
    brineLock ||
    buoyancy ||
    calving ||
    fireTongue ||
    firstDrops ||
    firstRime ||
    firstWash ||
    saltLine ||
    saltMarsh ||
    shortPool ||
    slipstream ||
    twinFalls => startCharge + 5,
    undertow => 21,
    whiteMortar => startCharge,
    borrowedFire || twinBells || cinderLake => startCharge + 6,
    crossCurrent => 51,
    catchBasin ||
    coldStorage ||
    foothold ||
    hotSpring ||
    doubleWash ||
    splitPan => startCharge + 7,
    theKeel => 47,
    motherLiquor => 47,
    kilnMouth => startCharge + 14,
    ballast => startCharge + 8,
    flue => startCharge + 15,
    letItSink || rainShadow => startCharge + 10,
    iceRaft => 83,
    emberStair => startCharge + 12,
    saltWheel => startCharge + 13,
    bankedFire => startCharge + 14,
    coldSpark || fourthBeat => startCharge + 15,
    competingSupply => startCharge + 21,
    hotCoals => startCharge + 23,
    lastCrossing => startCharge + 24,
    thinNeck => 100,
    longBurn => startCharge + 48,
    _ when frost => coldCapacity,
    _ when spark => startCharge + 2,
    _ when gale || lodestone => startCharge + 3,
    _ => startingHeat,
  };
  NibForm get form => lodestone
      ? NibForm.lodestone
      : gale
      ? NibForm.gale
      : frost
      ? NibForm.frost
      : spark
      ? NibForm.spark
      : NibForm.flame;

  // Lowest demonstrated escape cost, checked by tool/room_scores.dart.
  int get complexity => switch (this) {
    kindling ||
    thinGlass ||
    firstLight ||
    corkLift ||
    interval ||
    drawbridge ||
    lastGrain ||
    undercroft ||
    elbow ||
    borrowedFire ||
    openCircuit ||
    inSeries ||
    secondSkin ||
    twinPools ||
    firstBreath ||
    crossDraft ||
    throughStone ||
    redEnds ||
    acrossTheSeam => 2,
    cistern ||
    heatThief ||
    conservatory ||
    skatingHall ||
    longFuse ||
    tap ||
    firstRime ||
    competingSupply ||
    twinFalls ||
    iceRaft ||
    shelter ||
    foundry ||
    wrongBank ||
    softStop ||
    highBell => 3,
    spillway ||
    otherDiamond ||
    siphon ||
    kickoff ||
    counterweight ||
    plug ||
    leak ||
    shuttle ||
    rainRoom ||
    overTheCrest ||
    firstDraw ||
    wetFuse ||
    cathedral ||
    drip ||
    coldShoulder ||
    copperTree ||
    drySpan ||
    thawLine ||
    firebreak ||
    frozenSill ||
    lowTide ||
    chimney ||
    buoyancy ||
    ballast ||
    coldSpark ||
    hotSpring ||
    breakwater ||
    saltLine ||
    shallows ||
    letItSink ||
    firstWash ||
    tradingPlaces ||
    undertow ||
    firstDrops ||
    shortPool ||
    brineLock ||
    theKeel ||
    motherLiquor ||
    catchBasin ||
    calving ||
    longBurn ||
    emberStair ||
    icefall ||
    hotCoals ||
    cinderLake ||
    afterglow ||
    steelReturn ||
    firstContact ||
    afterthought ||
    falseTwin ||
    handoff ||
    twinVaults ||
    turnstile ||
    hotWire ||
    ballastBell ||
    emptyShell ||
    saltLace ||
    lowFlame ||
    undertowReef ||
    airPocket ||
    wetHusk ||
    shortGust ||
    seedExchange ||
    twoTeeth ||
    ironBallast ||
    overhead ||
    heartwood ||
    rainSeed ||
    fullShell ||
    borrowedLift ||
    waxwing ||
    rootLoop ||
    fallingStar ||
    brokenRing ||
    backstroke ||
    fault ||
    longSlide ||
    clearWater ||
    crossCurrent ||
    saltPin ||
    featherweight ||
    thirstyBanks ||
    warmSpan => 4,
    threeChimneys ||
    hopper ||
    returnFlame ||
    rainShadow ||
    flue ||
    kilnMouth ||
    roundAgain ||
    drawIn ||
    oilSlick ||
    twinLift ||
    softLanding ||
    graft ||
    twoWells ||
    thinNeck ||
    lastCrossing ||
    reefCrest ||
    buriedLine ||
    splitPan ||
    crownFork => 5,
    runout ||
    narrowWindow ||
    copperFork ||
    fork ||
    dryWell ||
    foothold ||
    fourthBeat ||
    slipstream ||
    saltWheel ||
    coldStorage ||
    highWater ||
    fireTongue ||
    doubleWash ||
    theLoom ||
    glassHook ||
    seaFan ||
    inTheLee ||
    followThrough ||
    shortBranch ||
    cutLoose ||
    ballastReturn ||
    catchTheGust ||
    splitSky ||
    echoChamber ||
    counterflow ||
    upperGallery ||
    stoneSkip ||
    dustLine ||
    rainScreen ||
    windfall ||
    stoneOrchard ||
    copperTwin ||
    switchYard ||
    secondPass ||
    acrossThePool ||
    whiteMortar ||
    twinGalleries ||
    crossStitch ||
    saltMarsh ||
    farBank => 6,
    sandLift ||
    narrowLanding ||
    bankedFire ||
    crosswind ||
    priority ||
    backwash ||
    silverSeam ||
    passingContact ||
    returnSpan ||
    theExchange ||
    sandglass ||
    wedge ||
    splitBark ||
    breakaway ||
    blindShaft ||
    offBeat ||
    twoWaysHome ||
    fullChorus ||
    ebbReturn ||
    twoMouths => 7,
    twinBells ||
    pump ||
    slowLane ||
    ebbLine ||
    pipeMouth ||
    twoTides ||
    lastSpark ||
    highRegister ||
    rainOrgan ||
    thirdStop ||
    stoneSieve ||
    brakeDust ||
    corkSpire ||
    oldFooting ||
    emptyHusk ||
    floodLine ||
    splitPulse ||
    falseFloor => 8,
    highShelf ||
    rainFork ||
    windStair ||
    dryBank ||
    reverseDrift ||
    duneDivide ||
    twoSpeeds ||
    tightWeave ||
    forkedSpire ||
    overUnder ||
    heavyRain ||
    longWayUp ||
    lastPin ||
    iceSeat ||
    quietBeat ||
    slackWater ||
    theRelay ||
    lastAnchor => 9,
    breakBeforeMake ||
    eyeOfTheStorm ||
    borrowedBreath ||
    underPressure ||
    needleEye ||
    crosswindCut ||
    rainshadow ||
    theLastGale ||
    theDownpour ||
    saltTongue => 10,
    rekindling || thePlummet || stormLadder || bellRope => 11,
    pendulum || underpass => 12,
    theLastLedge || threeBends => 13,
  };

  // Flame alternates short lessons with applications. Sorting only by the
  // cheapest escape would group every single-glyph shortcut at the start.
  static final List<Level> campaign = List.unmodifiable([
    kindling,
    thinGlass,
    firstLight,
    corkLift,
    otherDiamond,
    interval,
    cistern,
    drawbridge,
    siphon,
    lastGrain,
    kickoff,
    spillway,
    heatThief,
    undercroft,
    counterweight,
    plug,
    leak,
    elbow,
    shuttle,
    rainRoom,
    overTheCrest,
    conservatory,
    firstDraw,
    skatingHall,
    wetFuse,
    cathedral,
    foundry,
    drip,
    coldShoulder,
    copperTree,
    drySpan,
    wrongBank,
    copperFork,
    narrowLanding,
    longFuse,
    thawLine,
    thirstyBanks,
    firebreak,
    frozenSill,
    tap,
    lowTide,
    threeChimneys,
    hopper,
    returnFlame,
    chimney,
    fork,
    dryWell,
    pump,
    rekindling,
    pendulum,
    // Interleave Frost locations to break up repeated freeze and thaw strips.
    borrowedFire,
    firstRime,
    buoyancy,
    ballast,
    coldSpark,
    twoWells,
    foothold,
    hotSpring,
    fourthBeat,
    breakwater,
    saltLine,
    shallows,
    letItSink,
    firstWash,
    crossCurrent,
    tradingPlaces,
    competingSupply,
    slipstream,
    highWater,
    undertow,
    firstDrops,
    rainShadow,
    shortPool,
    splitPan,
    saltWheel,
    whiteMortar,
    brineLock,
    theKeel,
    saltMarsh,
    motherLiquor,
    iceRaft,
    catchBasin,
    twinBells,
    bankedFire,
    twinFalls,
    coldStorage,
    thinNeck,
    calving,
    longBurn,
    icefall,
    fireTongue,
    hotCoals,
    theLoom,
    flue,
    doubleWash,
    kilnMouth,
    cinderLake,
    emberStair,
    afterglow,
    lastCrossing,
    // Spark alternates introductions, practice and combinations across locations.
    openCircuit,
    steelReturn,
    buriedLine,
    inSeries,
    softStop,
    secondSkin,
    firstContact,
    afterthought,
    shelter,
    falseTwin,
    handoff,
    twinVaults,
    twinPools,
    roundAgain,
    turnstile,
    highBell,
    hotWire,
    seaFan,
    ballastBell,
    emptyShell,
    glassHook,
    saltLace,
    drawIn,
    reefCrest,
    inTheLee,
    returnSpan,
    crosswind,
    saltPin,
    lowFlame,
    followThrough,
    shortBranch,
    priority,
    undertowReef,
    oilSlick,
    slowLane,
    cutLoose,
    backwash,
    theRelay,
    silverSeam,
    breakBeforeMake,
    quietBeat,
    passingContact,
    ebbLine,
    twoTides,
    slackWater,
    eyeOfTheStorm,
    rainFork,
    ebbReturn,
    lastSpark,
    theExchange,
    ...values.skip(firstBreath.index),
  ]);
  static final _ranks = {
    for (final (i, level) in campaign.indexed) level: i + 1,
  };
  int get number => _ranks[this]!;
  String get numberLabel => levelNumber(number - 1);
  final int slots;
  int get slotCount => this == kindling || this == thinGlass ? 1 : slots;
  List<Outlet> get outlets => gridOutlets(grid);
  int get exitLeft => _exitLeft(grid);
  int get exitRight => _exitRight(grid);
}

int _exitLeft(List<String> grid) => grid.first.indexOf(RegExp('[BG.]'));

int _exitRight(List<String> grid) =>
    grid.first.lastIndexOf(RegExp('[BG.]')) + 1;

Map<(int, int), double> _banks(List<String> grid, bool frost, bool spark) =>
    frost || spark ? const {} : containerWalls(grid);

List<Outlet> gridOutlets(List<String> grid) => [
  for (final (y, line) in grid.indexed)
    for (final (x, tile) in line.split('').indexed)
      if ('^<>v↑←→↓'.contains(tile))
        (
          x: x,
          y: y,
          dx: '<←'.contains(tile)
              ? -1
              : '>→'.contains(tile)
              ? 1
              : 0,
          dy: '^↑'.contains(tile)
              ? -1
              : 'v↓'.contains(tile)
              ? 1
              : 0,
        ),
];

extension PropertyLabel on Property {
  String get label => switch (this) {
    Property.flammable => 'Flammable',
    Property.liquid => 'Liquid',
    Property.meltable => 'Meltable',
    Property.hot => 'Hot',
    Property.heavy => 'Heavy',
    Property.loose => 'Loose',
    Property.looseOrHeavy => 'Loose or Heavy',
    Property.porous => 'Porous',
    Property.wet => 'Wet',
    Property.wetFlammable => 'Wet + Flammable',
    Property.looseWet => 'Loose + Wet',
    Property.looseElectrical => 'Loose + Electrically conductive',
    Property.saturated => 'Saturated',
    Property.soluble => 'Soluble',
    Property.solutionSaturated => 'Solution saturated',
    Property.absorbent => 'Absorbent',
    Property.capillary => 'Capillary',
    Property.conductive => 'Thermally conductive',
    Property.pressurized => 'Pressurized',
    Property.refillable => 'Refillable',
    Property.chargeable => 'Chargeable',
    Property.charged => 'Charged',
    Property.electrical => 'Electrically conductive',
    Property.spillable => 'Spillable',
    Property.needsAttachment => 'Needs attachment',
    Property.needsCeiling => 'Needs ceiling',
    Property.retainsLiquid => 'Retains liquid',
    Property.supportsDeposits => 'Supports deposits',
  };
}

extension ActionLabel on GlyphAction {
  String get label => switch (this) {
    HeatAction.give => 'Give',
    HeatAction.take => 'Take',
    HeatAction.transfer => 'Transfer',
    PhysicalAction.bind => 'Bind',
    PhysicalAction.push => 'Push',
    PhysicalAction.pull => 'Pull',
    PhysicalAction.pickUp => 'Pick up',
    PhysicalAction.drop => 'Drop',
    PhysicalAction a => 'Wait ${a.beats}',
  };
}

extension PhysicalHint on PhysicalAction {
  String explanationFor(NibForm form) => explanation;

  String get explanation => switch (this) {
    PhysicalAction.bind =>
      'Join a solid to a touching block or wall. Heavier loads snap sooner. Costs ${Binding.cost} reserve unit and one slot.',
    PhysicalAction.push => 'Push a matching object away. Nib recoils.',
    PhysicalAction.pull =>
      'Draw a loose object closer or pull Nib toward a wall.',
    PhysicalAction.pickUp =>
      'Scoop loose pieces or liquid. Weight and space limit what fits.',
    PhysicalAction.drop =>
      'Release at Nib’s velocity. Sand and braids wait for Nib to pass.',
    _ => 'Pause casting while Nib keeps moving.',
  };
}

extension InscriptionLabel on Inscription {
  String get label {
    if (isEmpty) return 'Empty slot';
    if (parts?.program == null) return 'Unreadable';
    if (parts?.action case PhysicalAction action) {
      return [
        action.label,
        if (parts?.target case final target?) target.label,
        if (action.needsReach) reach.reachLabel,
      ].join(', ');
    }
    final target = parts?.target;
    if (target == null || reach == Spell.empty) return 'Unreadable';
    final from = parts!.source;
    final endpoints = from == null
        ? target.label
        : '${from.label} → ${target.label}';
    return '${parts!.action!.label}, $endpoints, ${reach.reachLabel}';
  }
}

const transferDistance = '${Rule.transferRange} cells';

const transferAheadHint =
    'Ahead turns with Nib. Line up the source and target ahead or on opposite sides of Nib.';

const transferArrowHint =
    'Follow the arrow from source to target ahead of Nib or across Nib between opposite neighbours.';

extension SpellLabel on Spell {
  String get reachLabel => switch (this) {
    Spell.ahead => 'Ahead',
    Spell.up => 'Up',
    Spell.upRight => 'Up right',
    Spell.upLeft => 'Up left',
    Spell.downRight => 'Down right',
    Spell.downLeft => 'Down left',
    Spell.down => 'Down',
    Spell.left => 'Left',
    Spell.right => 'Right',
    Spell.nearby => 'Nearby',
    Spell.empty => 'Reach',
  };
}

enum Appearance {
  timber,
  water,
  glass,
  rope,
  moss,
  ice,
  cork,
  sand,
  rush,
  granite,
  pitch,
  pumice,
  mortar,
  sponge,
  braid,
  wick,
  flax,
  resin,
  dripstone,
  charcoal,
  seed,
  waxedSeed,
  jumper,
  shutter,
}

const timberMass = 21.0;

/// Decode the board once. Only physical quantities and geometry are passed
/// to the simulation. Names and artwork remain on the room side.
class Attempt extends HeatEngine {
  factory Attempt(RoomPlan plan, [List<Inscription>? glyphs, Outlet? target]) =>
      Attempt._build(plan, glyphs, false, target);

  /// Uncapped physics for offline searches and historical regressions only.
  factory Attempt.diagnostic(
    RoomPlan plan, [
    List<Inscription>? glyphs,
    Outlet? target,
  ]) => Attempt._build(plan, glyphs, true, target);

  final bool _diagnostic;
  factory Attempt._build(
    RoomPlan plan,
    List<Inscription>? glyphs,
    bool diagnostic, [
    Outlet? target,
  ]) {
    final level = plan.profile;
    final grid = plan.grid;
    final slots = level.slotCount;
    final supplied = glyphs ?? const <Inscription>[];
    if (supplied.length > slots) {
      throw ArgumentError('At most $slots glyphs fit');
    }
    final marks = List<Inscription>.unmodifiable([
      ...supplied,
      for (int i = supplied.length; i < slots; i++) const Inscription.empty(),
    ]);
    final art = <Body, Appearance>{};
    final sources = <HeatSource>[];
    late double x, y;
    final dryBeds = level.frost && grid.any((row) => row.contains('_'));
    void emptyBed(int col, int row) {
      art[Body(
            col,
            row,
            property: Property.liquid,
            sea: true,
            heatLimit: Body.waterLimit,
            warmup: Body.waterWarmup,
            missing: Body.waterLatent,
          )] =
          Appearance.water;
    }

    for (final (row, line) in grid.indexed) {
      for (var col = 0; col < line.length; col++) {
        if (level.form.usesStores && 'oji'.contains(line[col])) {
          final wax = line[col] == 'j';
          art[Body(
            col,
            row,
            property: wax ? Property.loose : Property.porous,
            free: true,
            mass: .5,
            heatLimit: 12,
            poreCapacity: wax ? 0 : .25,
            boundWater: line[col] == 'i' ? .25 : 0,
          )] = wax
              ? Appearance.waxedSeed
              : Appearance.seed;
          continue;
        }
        if (level.spark && line[col] != 'P') {
          final part = SparkMaterial.byTile[line[col]];
          final jumper = part?.slider ?? false;
          if (jumper || line[col] == 'G') {
            art[Body(
              col,
              row,
              property: Property.loose,
              heatLimit: 1,
              free: jumper,
              mass: part == SparkMaterial.hollow
                  ? .75
                  : jumper
                  ? level.jumperMass!
                  : 1,
            )] = jumper
                ? Appearance.jumper
                : Appearance.shutter;
          }
          continue;
        }
        // An empty water bed can extend under the dry start and sand.
        // Occupancy accounts for the space the sand still fills.
        if (dryBeds && (line[col] == 'P' || line[col] == 'S')) {
          emptyBed(col, row);
        }
        switch (line[col]) {
          case 'P':
            x = col + .5;
            y = row + .5;
          case 'K':
            sources.add(
              HeatSource(col, row, supply: 32, initial: 0, conductivity: 4),
            );
          case 'C' || 'N' || 'U' || 'u' || 'q':
            final tile = line[col];
            // A submerged solid initially fills this entire square. Keep
            // its empty bed so water can follow the block when it moves.
            if (level.frost && tile != 'u') emptyBed(col, row);
            if (tile == 'q') {
              // Unanchored pumice floats until water fills its pores.
              art[Body(
                    col,
                    row,
                    property: Property.porous,
                    free: true,
                    mass: .25,
                    heatLimit: 12,
                    poreCapacity: 1,
                    absorptionRate: .125,
                  )] =
                  Appearance.pumice;
              break;
            }
            if (tile == 'U' || tile == 'u') {
              art[Body(
                    col,
                    row,
                    property: Property.flammable,
                    batches: 8,
                    chemicalHeat: 4,
                    residue: .05,
                    free: true,
                    mass: .25,
                    heatLimit: 12,
                    poreCapacity: 1,
                    absorptionRate: .125,
                  )] =
                  Appearance.sponge;
              break;
            }
            final light = tile == 'C';
            art[Body(
              col,
              row,
              property: light ? Property.flammable : Property.loose,
              batches: light ? 12 : 0,
              chemicalHeat: light ? 8 : 0,
              residue: light ? .05 : 0,
              free: true,
              mass: light ? .38 : 2.0,
              heatLimit: 24,
              supportsDeposits: true,
            )] = light
                ? Appearance.cork
                : Appearance.granite;
          case 'S':
            art[Body(
                  col,
                  row,
                  property: Property.loose,
                  heatLimit: 12,
                  divisible: true,
                  free: true,
                  mass: level.sandFill,
                  bulk: level.sandFill,
                )] =
                Appearance.sand;
          case 'Y' || 'y':
            art[Body(
                  col,
                  row,
                  property: Property.flammable,
                  mass: 1,
                  batches: 12,
                  chemicalHeat: 8,
                  residue: .05,
                  heatLimit: 12,
                  poreCapacity: .75,
                  swelling: 1.1,
                  boundWater: line[col] == 'Y' ? .5 : 0,
                )] =
                Appearance.braid;
          case 'J':
            art[Body(
                  col,
                  row,
                  property: Property.flammable,
                  mass: 1,
                  batches: 12,
                  chemicalHeat: 8,
                  residue: .05,
                  heatLimit: 12,
                  poreCapacity: .125,
                  capillaryRate: 1 / 32,
                )] =
                Appearance.wick;
          case 'm' || 'E':
            art[Body(
                  col,
                  row,
                  sea: level.frost,
                  property: Property.porous,
                  heatLimit: 12,
                  poreCapacity: line[col] == 'm' ? .5 : 0,
                  solubility: 1 / 8,
                  binder: 5 / 16,
                )] =
                Appearance.mortar;
          case 'V':
            art[Body(
                  col,
                  row,
                  sea: level.frost,
                  property: Property.porous,
                  heatLimit: 12,
                  poreCapacity: .75,
                  boundWater: .75,
                  seep: 1 / 16,
                )] =
                Appearance.dripstone;
          case 'a':
            art[Body(
                  col,
                  row,
                  sea: level.frost,
                  property: Property.flammable,
                  conductingCarbon: true,
                  heatLimit: 4,
                  mass: 1,
                  batches: 48,
                  chemicalHeat: 32,
                  residue: .025,
                  flameShare: .7,
                )] =
                Appearance.charcoal;
          case 'A' || 'Q':
            final folds = line[col] == 'A';
            art[Body(
              col,
              row,
              sea: level.frost,
              property: folds ? Property.flammable : Property.porous,
              mass: folds ? 1 : 0,
              batches: folds ? 12 : 0,
              chemicalHeat: folds ? 8 : 0,
              residue: folds ? .05 : 0,
              heatLimit: 12,
              poreCapacity: folds ? .25 : .5,
              contraction: folds ? 4 : 0,
              seep: folds ? 0 : 1 / 32,
            )] = folds
                ? Appearance.rush
                : Appearance.pumice;
          case 'T':
            art[Body(
                  col,
                  row,
                  property: Property.meltable,
                  combustible: true,
                  heatLimit: 4,
                  mass: 1.2,
                  supportsDeposits: true,
                )] =
                Appearance.pitch;
          case 'L':
            sources.add(HeatSource.lava(col, row, supply: level.lavaHeat));
          case 'H' || 'F':
            sources.add(
              HeatSource(
                col,
                row,
                supply: 28,
                initial: line[col] == 'H' ? level.ironHeat : 0,
                conductivity: 2,
              ),
            );
          case 'X' || 'O':
            final flax = line[col] == 'X';
            art[Body(
              col,
              row,
              sea: level.frost,
              property: Property.flammable,
              heatLimit: flax ? 4 : 8,
              mass: flax ? 1 : 2,
              batches: flax ? 2 : 32,
              chemicalHeat: flax ? 4 : 40,
              residue: .05,
              flameShare: .7,
              poreCapacity: flax ? .125 : 0,
              capillaryRate: flax ? 1 / 32 : 0,
            )] = flax
                ? Appearance.flax
                : Appearance.resin;
          case 'R' || 'M' || 'D':
            final rope = line[col] == 'R';
            art[Body(
              col,
              row,
              property: Property.flammable,
              heatLimit: rope ? 4 : 8,
              mass: rope ? 2 : 5,
              hangs: rope,
              batches: rope ? 8 : 12,
              chemicalHeat: 24,
              residue: .05,
              flameShare: .7,
              poreCapacity: rope ? 0 : 1,
              boundWater: line[col] == 'D' ? .4 : 0,
            )] = rope
                ? Appearance.rope
                : Appearance.moss;
          case 'I' || 'i' || '↑' || '←' || '→' || '↓':
            art[Body(
                  col,
                  row,
                  property: Property.meltable,
                  heatLimit: 8,
                  meltsToWater: true,
                  sea: line[col] != 'I',
                  supportsDeposits: true,
                )] =
                Appearance.ice;
          case 'B':
            art[Body(
                  col,
                  row,
                  property: Property.flammable,
                  heatLimit: 12,
                  mass: timberMass,
                  sea: level.frost,
                  batches: 24,
                  chemicalHeat: 24,
                  residue: .1,
                )] =
                Appearance.timber;
          case 'G':
            art[Body(
                  col,
                  row,
                  property: Property.meltable,
                  warmup: 24,
                  heatLimit: 32,
                  supportsDeposits: true,
                  mass: 3,
                )] =
                Appearance.glass;
          case 'b' || 'h' || 'w' || 'W' || 's' || '_' || '~' || 'p':
            if (line[col] == 'p') {
              x = col + .5;
              y = row + .5;
            }
            art[Body(
                  col,
                  row,
                  property: Property.liquid,
                  sea:
                      level.frost ||
                      plan is CampaignRoom &&
                          (plan.seedBed?.contains(col, row) ?? false),
                  warmup: Body.waterWarmup,
                  heatLimit: Body.waterLimit,
                  solute: switch (line[col]) {
                    'b' => level.salinity,
                    'h' => level.salinity / 2,
                    _ => 0,
                  },
                  missing: switch (line[col]) {
                    'h' || 'w' => Body.waterLatent ~/ 2,
                    's' => Body.waterLatent * 2 ~/ 3,
                    '_' => Body.waterLatent,
                    _ => 0,
                  },
                )] =
                Appearance.water;
        }
      }
    }
    return Attempt._(
      diagnostic,
      plan,
      level,
      grid,
      art,
      x,
      y,
      sources,
      marks,
      target,
      [for (final mark in marks) mark.compile(form: level.form)],
    );
  }

  Attempt._(
    this._diagnostic,
    this.plan,
    this.level,
    this.grid,
    this.art,
    double x,
    double y,
    List<HeatSource> sources,
    this.marks,
    Outlet? target,
    this.instructions,
  ) : super(
        x: x,
        y: y,
        sources: sources,
        program: instructions.whereType<Rule>().toList(),
        startingHeat: level.frost
            ? level.capacity - plan.startCharge
            : plan.startCharge,
        frost: level.frost,
        capacity: level.capacity,
        outlets: gridOutlets(grid),
        destination: target ?? (plan is CampaignRoom ? plan.forward : null),
        slip: {
          for (final (y, line) in grid.indexed)
            for (var x = 0; x < line.length; x++)
              if (line[x] == 'Z') (x, y): .14,
        },
        exitLeft: _exitLeft(grid),
        exitRight: _exitRight(grid),
        walls: [
          for (final row in grid)
            [
              for (final cell in row.split(''))
                level.spark
                    ? SparkMaterial.byTile[cell]?.fixed ?? false
                    : '#HFKZ'.contains(cell) ||
                          level.gale && Gale.tiles.contains(cell) ||
                          level.lodestone && Lodestone.tiles.contains(cell),
            ],
        ],
        bodies: art.keys.toList(),
        sockets: {
          for (final (y, row) in grid.indexed)
            for (var x = 0; x < row.length; x++)
              if (level.spark ? row[x] == 'G' : socketTiles.contains(row[x]))
                (x, y),
        },
        banks: plan is CampaignRoom && plan.seedBed != null
            ? plan.seedBed!.banks(grid)
            : _banks(grid, level.frost, level.spark),
      ) {
    validateLayout(level.title);
    _fixtures = _fixtureMounts(level, grid);
  }

  @override
  late final Lodestone? magnet = level.lodestone ? Lodestone(this, grid) : null;
  @override
  late final Gale? gale = level.gale ? Gale(this, grid) : null;

  @override
  late final Circuit? circuit = level.spark
      ? Circuit(this, grid, gusts: level.gusts)
      : null;

  @override
  void advance() {
    // A manual step can also reveal a live result held during playback.
    if (_heldFailure != null && !_deferLoops) {
      outcome = _heldFailure;
      _heldFailure = null;
      return;
    }
    if (step == 0 && checkRelease()) {
      if (!_deferStalls) return;
      _heldFailure = outcome;
      outcome = null;
    }
    if (outcome != null) return;
    super.advance();
    if (seedBed case final bed?) {
      final lip = bed.lip(this);
      const limit = SeedBed.sillUnits;
      final excess = lip.basin.fold<int>(
        0,
        (sum, b) =>
            sum +
            b.liquidUnits -
            (b.row == bed.row
                ? (limit - (b.displaced * Body.waterLatent).round()).clamp(
                    0,
                    limit,
                  )
                : 0),
      );
      if (excess > 0) {
        final spill = spillWater(lip, excess);
        soilWater += spill.units;
        soilHeat += spill.heat;
        if (soilWater >= SeedBed.germination) _spillStep ??= step;
      }
      bed.checkContainment(this);
    }
    _events.observe(this);
    // Winning on the final tick counts. Never advance a deferred loop
    // beyond the same deadline, even during its preview.
    if (!_diagnostic && step - _routeStart >= playStepLimit) {
      if (outcome == null) {
        outcome = _heldFailure ?? Outcome.stalled;
        if (_heldFailure == null) stallReason = StallReason.timeLimit;
      }
      _heldFailure = null;
      return;
    }
    // A locked route can still have motion, casts and heat exchanges.
    // Physical failures such as freezing must still stop the simulation.
    if ((_deferLoops && outcome == Outcome.loop) ||
        (_deferStalls && _canPlayStall(outcome))) {
      _heldFailure ??= outcome;
      outcome = null;
    }
  }

  // A single seed goes over the lip. Keep its progress on this attempt
  // through pauses and return trips, using the same clock as the cork.
  late final SeedBed? seedBed = switch (plan) {
    CampaignRoom room => room.seedBed,
    _ => null,
  };
  @override
  double displacedHeight(Body cell, double overlap) {
    final bed = seedBed;
    if (bed == null || !bed.contains(cell.column, cell.row)) return overlap;
    // Before contact the surface is half the volume. Once the full-width
    // plug touches it, the opposite cell receives everything that no
    // longer fits below the plug, up to the sill.
    final water =
        cell.basin.fold<int>(0, (sum, b) => sum + b.liquidUnits) /
        Body.waterLatent;
    final under = 1 - overlap;
    final depth = (water - under).clamp(0.0, 1 - SeedBed.lipGap);
    return (depth - under).clamp(0.0, overlap);
  }

  int soilWater = 0, soilHeat = 0;
  int? _spillStep;
  double get shootProgress {
    final start = _spillStep;
    return start == null
        ? 0
        : ((step - start) / (4 * HeatEngine.hz)).clamp(0.0, 1.0);
  }

  int _routeStart = 0;
  CubePassage? get crossedPassage => switch (plan) {
    CampaignRoom room => room.passage(escapedThrough),
    _ => null,
  };

  @override
  bool outletOpen(Outlet port) {
    final room = plan;
    if (room is! CampaignRoom) return true;
    final link = room.passage(port)!;
    return link.open(link.gate == CubeGate.shoot && HollowOpening.rooted(this));
  }

  @override
  void redirect(Outlet port) {
    if (outcome == Outcome.escaped) _routeStart = step;
    super.redirect(port);
    // A forecast made at spawn cannot describe a mid-room change of course.
    cancelForecast();
    _forecast = Future.value(null);
    _prediction = null;
    _canRefresh = false;
    _heldFailure = null;
    _loopVisibleSince = null;
  }

  late final Map<(int, int), (int, int)> _fixtures;

  // Re-read live joints on a support change. Mounted store devices have
  // dedicated brackets, including the sideways arms on induction rings.
  Map<(int, int), (int, int)> get mounts {
    if (level.form.usesStores) return _fixtures;
    final live = thermalMounts;
    if (_fixtures.isEmpty) return live;
    if (live.isEmpty) return _fixtures;
    return Map.unmodifiable({..._fixtures, ...live});
  }

  final _events = _StarEvents();
  final RoomPlan plan;
  final Level level;
  // An edit creates a new attempt. Pausing and resuming the same timeline
  // can reuse the pending or completed forecast.
  Future<FailureForecast?>? _forecast;
  bool _canRefresh = false;
  Future<FailureForecast?> get forecast => _forecast ??= _predict();
  final _worker = ForecastWorker();
  void cancelForecast() => _worker.cancel();

  Future<FailureForecast?> _predict() async {
    final firstPass = _diagnostic && _forecast == null && !trackingRecoil;
    final result = await forecastFailure(this, worker: _worker);
    _canRefresh = firstPass && result == null;
    return _prediction = result;
  }

  FailureForecast? _prediction;
  Outcome? _heldFailure;
  bool _deferLoops = false;
  bool _deferStalls = false;

  bool _canPlayStall(Outcome? result) =>
      result == Outcome.stalled &&
      stallReason != StallReason.frozen &&
      stallReason != StallReason.timeLimit &&
      !(circuit?.depleted ?? false);

  Duration _played = Duration.zero;
  Duration? _loopVisibleSince;
  static const loopPreview = Duration(seconds: 3);

  // Count only active playback, independent of speed. Keep the clock on the
  // attempt so leaving and reopening a paused room preserves the delay.
  void playFrame(
    Duration elapsed,
    Duration minimumPlayback,
    void Function() simulate, {
    bool untilLoop = false,
  }) {
    _played += elapsed;
    final waiting = _played < minimumPlayback;
    final held = _heldFailure;
    if (held != null) {
      final waitForLoop = untilLoop && held == Outcome.loop;
      if (waitForLoop ? _previewFinished : !waiting) {
        advance();
        return;
      }
      if (held != Outcome.loop && !_canPlayStall(held)) return;
    }

    _deferStalls = waiting;
    _deferLoops = waiting || untilLoop;
    try {
      simulate();
    } finally {
      _deferStalls = false;
      _deferLoops = false;
    }
    // A short worker budget can expire before the first sustained
    // recoil. Recheck once if actual playback supplies that evidence.
    if (_canRefresh &&
        outcome == null &&
        _heldFailure == null &&
        trackingRecoil &&
        step < forecastSteps) {
      _canRefresh = false;
      _forecast = _predict();
    }
    final result = _prediction;
    if (untilLoop &&
        outcome == null &&
        (_heldFailure == Outcome.loop || result?.outcome == Outcome.loop)) {
      // Use simulation steps to find the start, then active playback time
      // so that speed changes and pauses preserve the viewing interval.
      final start = result?.loopStartStep ?? loopStartStep;
      if (start != null && step < start) return;
      _loopVisibleSince ??= _played;
      if (_previewFinished && result != null) _stopAtForecast(result);
      return;
    }
    if (waiting) {
      if (outcome != null && outcome != Outcome.escaped) {
        _heldFailure = outcome;
        outcome = null;
      }
      return;
    }
    // The delay is measured from release. A later cast or contact in the
    // forecast must not extend it. A live outcome always takes precedence.
    if (outcome == null && result != null) _stopAtForecast(result);
  }

  bool get _previewFinished =>
      _loopVisibleSince != null && _played - _loopVisibleSince! >= loopPreview;

  bool _stoppedAtForecast = false;
  bool get stoppedAtForecast => _stoppedAtForecast;
  Property? _forecastProperty;
  Property? get blockedProperty => _forecastProperty ?? blockedBy?.property;

  // A barrier can thaw before the predicted failure. Preserve its future
  // property for the explanation without changing the material on screen.
  void _stopAtForecast(FailureForecast result) {
    _stoppedAtForecast = true;
    outcome = result.outcome;
    stallReason = result.reason;
    // A predicted failure can refer to a water bed that only appears
    // later, when a wall detaches. Keep the forecast property in that case.
    if (result.barrier case final index?) {
      blockedBy = bodies.elementAtOrNull(index);
    }
    _forecastProperty = result.property;
  }

  final Map<Body, Appearance> art;
  final List<String> grid;
  final List<Inscription> marks;
  // Each slot owns a distinct rule, even when two glyphs read identically.
  final List<Rule?> instructions;
  Spell get spell => marks.first.reach;
  bool isCopper(HeatSource source) =>
      !source.isLava && grid[source.initialRow][source.column] == 'K';
  bool isIron(HeatSource source) => !source.isLava && !isCopper(source);
  late final fuel = bodies.where((b) => art[b] == Appearance.timber).toList();
  late final panes = bodies.where((b) => art[b] == Appearance.glass).toList();
  Iterable<Body> get waterCells =>
      bodies.where((b) => b.property == Property.liquid);
  List<Body> get waters => waterCells.toList();
  Appearance appearance(Body b) => b.property == Property.liquid
      ? Appearance.water
      : b.frozenBed || (b.detached && b.property == Property.meltable)
      ? Appearance.ice
      : art[b]!;
}
