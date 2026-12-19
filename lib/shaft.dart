import 'package:flutter/foundation.dart'
    show compute, debugPrint, visibleForTesting;

import 'containment.dart';
import 'engine.dart';
import 'inscription.dart';

export 'engine.dart';
export 'inscription.dart';

part 'forecast.dart';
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

enum Level {
  kindling('Kindling', 24, [
    '##B##',
    '##.##',
    '#...#',
    '#.P.#',
    '....#',
    '#....',
    '##..#',
  ], seed: 17),
  thinGlass('Thin Glass', 48, [
    '###G#',
    '###..',
    '##...',
    '##..#',
    '#...#',
    '.P.##',
    '...##',
  ], seed: 83),
  firstLight('First Light', 10, [
    '#BBB#',
    '#...#',
    '#L.L#',
    '##.##',
    '##..#',
    '##...',
    '#....',
    '#.P##',
  ], seed: 17),
  siphon('The Siphon', 64, [
    '####GG',
    '####..',
    '#..##.',
    '#...#.',
    'P.###.',
    '....#.',
    '#LL.#.',
    '###WWW',
  ], seed: 83),
  frozenSill('The Frozen Sill', 39, [
    '####.#',
    '###..#',
    '###.##',
    '#P#.##',
    'L.#.##',
    'L.#.##',
    '#IWW##',
    '######',
  ], seed: 83),
  otherDiamond('The Other Diamond', 12, [
    '###.#',
    '###B#',
    '#...#',
    '#....',
    '#....',
    '#...G',
    '#__IP',
    '####L',
  ], seed: 17, lavaHeat: 36),
  foundry('The Foundry', 34, [
    '####.',
    '###..',
    '###.#',
    '###G#',
    '#...#',
    '#B.H#',
    '#PHF#',
  ], seed: 83),
  coldShoulder('Cold Shoulder', 38, [
    '#.###',
    '#G..#',
    '#..##',
    '#...#',
    '#.F##',
    '#.BF#',
    '#BPH#',
    '#####',
  ], seed: 17),
  longFuse('The Long Fuse', 44, [
    '###G#',
    '#...#',
    '#..##',
    '#...#',
    '##.G#',
    '##B.H',
    '#RR.#',
    '##RP#',
  ], seed: 83),
  cistern('The Cistern', 55, [
    '#####.',
    '#####G',
    '##RP#.',
    '##RB#.',
    '##R.#.',
    '##R.#.',
    'WWBsss',
  ], seed: 17),
  thirstyBanks('The Thirsty Banks', 28, [
    '####.',
    '####.',
    '###..',
    '###B#',
    'LP#.#',
    '#.#.#',
    'MWWWD',
  ], seed: 83),
  firebreak('The Firebreak', 15, [
    '###.#',
    '##.B#',
    '#...#',
    '#..##',
    '#..G#',
    '##B.L',
    '#RDPL',
    '#####',
  ], seed: 17),
  heatThief(
    'The Heat Thief',
    55,
    ['####.#', '####..', '#####.', '###.#.', '##PG#.', '##H.#.', 'WWIsss'],
    seed: 83,
    ironHeat: 8,
  ),
  threeChimneys('Three Chimneys', 42, [
    '.#.#B#',
    '.#B#B#',
    'G#.#.#',
    '.#.#G#',
    '.#G#.#',
    '.#.H.P',
    'BR__I#',
    '######',
  ], seed: 17),
  corkLift('The Cork Lift', 15, [
    '##^###',
    '##.###',
    '#PC..#',
    '##WWW#',
    '######',
  ], seed: 17),
  interval('The Interval', 30, [
    '#######',
    '<..####',
    '##...##',
    '###.###',
    '#..CP.#',
    '##WWWW#',
    '#######',
  ], seed: 83),
  kickoff('The Kickoff', 30, [
    '#######',
    '####.S>',
    '###..##',
    '##...##',
    '##B.###',
    '#P.C..#',
    '###WWW#',
    '#######',
    '#######',
  ], seed: 17),
  drawbridge('The Drawbridge', 36, [
    '#####',
    '#P.##',
    '#.C.>',
    '#####',
  ], seed: 83),
  elbow('The Elbow', 36, [
    '######',
    '#...##',
    '#.P###',
    '#BG###',
    '#..###',
    '#....#',
    '###..#',
    '##..##',
    '##.###',
    '##..##',
    '###v##',
  ], seed: 83),
  lastGrain('The Last Grain', 18, [
    '########',
    '########',
    '######.#',
    '##.B...#',
    '<..S.P.#',
    '####C.##',
    '####WW##',
    '########',
  ], seed: 17),
  drySpan('The Dry Span', 30, [
    '#########',
    '#########',
    '##..#####',
    '#P.BB####',
    '__IA..###',
    '#####Y.##',
    '######.##',
    '#####..##',
    '#####v###',
  ], seed: 83),
  spillway('The Spillway', 42, [
    '########',
    '#.P..###',
    '##W#A###',
    '####v###',
  ], seed: 83),
  counterweight(
    'The Counterweight',
    42,
    [
      '###^###',
      '###.###',
      '##..###',
      '##.####',
      '##.####',
      '##.####',
      '##.####',
      '##B####',
      '#PS.N.>',
      '###.B##',
      '###..##',
      '#######',
    ],
    seed: 17,
    slots: 6,
    sandFill: .54,
  ),
  undercroft(
    'The Undercroft',
    38,
    [
      '#########',
      '#########',
      '#########',
      '#####..##',
      '<...NP..#',
      '####TB###',
      '####...##',
      '#####..##',
      '######.##',
      '######v##',
    ],
    seed: 83,
    slots: 6,
  ),
  rainRoom(
    'The Rain Room',
    18,
    [
      '########',
      '###..#S>',
      '##.P.B.#',
      '##WQA#C#',
      '###_S#W#',
      '####.###',
      '####.###',
      '####.###',
      '####..##',
      '#####.##',
      '####..##',
      '####v###',
    ],
    seed: 17,
    slots: 6,
  ),
  skatingHall(
    'The Skating Hall',
    20,
    [
      '#####^####',
      '#####.####',
      '####.T####',
      '<..AB#####',
      '##.C...P##',
      '##WWWZZS##',
      '##########',
      '##########',
    ],
    seed: 83,
    slots: 6,
  ),
  copperTree(
    'The Copper Tree',
    56,
    [
      '#########',
      '#####.###',
      '#####.###',
      '#####.###',
      '##HKKP###',
      '##._I_NS>',
      '##.#KKT##',
      '##.######',
      '##S.#####',
      '###.QC.##',
      '###.WWW##',
      '###.#####',
      '###v#####',
    ],
    seed: 17,
    slots: 6,
    ironHeat: 6,
  ),
  cathedral(
    'The Cathedral',
    40,
    [
      '####^#####',
      '####..####',
      '#####.####',
      '#####.####',
      '#####.####',
      '#####G#NK#',
      '<..SBPTT.>',
      '###ZW.K.##',
      '#####A####',
      '###...C.##',
      '###Q..WW##',
      '####.#####',
      '####.#####',
      '####v#####',
    ],
    seed: 83,
    slots: 6,
  ),
  plug(
    'The Plug',
    24,
    [
      '###^###',
      '###.###',
      '###S###',
      '###Y###',
      '##.PS.#',
      '####A##',
      '####.##',
      '####v##',
    ],
    seed: 17,
    slots: 6,
  ),
  leak(
    'The Leak',
    32,
    [
      '#########',
      '####BCS.>',
      '###.PWWQ#',
      '###Y###y#',
      '###S.##.#',
      '####.##_#',
      '####v####',
    ],
    seed: 83,
    slots: 6,
  ),
  thawLine(
    'The Thaw Line',
    22,
    [
      '#####^###',
      '#####.###',
      '#####S###',
      '#####Y###',
      '####BP..#',
      '####IA###',
      '#####.S.#',
      '#######v#',
    ],
    seed: 17,
    slots: 6,
  ),
  drip(
    'The Drip',
    28,
    [
      '########',
      '####.QW#',
      '####.P##',
      '<..SAY##',
      '#####S##',
      '#####.##',
      '#####v##',
    ],
    seed: 83,
    slots: 6,
  ),
  shuttle(
    'The Shuttle',
    30,
    [
      '##########',
      '<..SB#####',
      '####P.####',
      '####YAF###',
      '#####A####',
      '#####.####',
      '#####v####',
    ],
    seed: 17,
    slots: 6,
  ),
  overTheCrest(
    'Over the Crest',
    24,
    ['##########', '####..####', '<S.A.PBS.>', '###JJI####', '##########'],
    seed: 83,
    slots: 6,
  ),
  wrongBank(
    'The Wrong Bank',
    26,
    [
      '###^####',
      '###.####',
      '###S####',
      '###YJJ##',
      '<SBPIJ##',
      '##JI####',
      '########',
    ],
    seed: 17,
    slots: 6,
  ),
  copperFork(
    'The Copper Fork',
    38,
    [
      '#########',
      '####.####',
      '##L.PBS.>',
      '###IAI###',
      '###KSK###',
      '###K..###',
      '#####.###',
      '#####v###',
    ],
    seed: 83,
    slots: 6,
  ),
  narrowLanding(
    'The Narrow Landing',
    64,
    [
      '##^#####',
      '##.#####',
      '##Y#####',
      '##.#####',
      '##G#####',
      '##P..###',
      '##YJS###',
      '###.A###',
      '####.###',
      '####v###',
    ],
    seed: 17,
    slots: 6,
  ),
  conservatory(
    'The Conservatory',
    72,
    [
      '###^#####',
      '###G#####',
      '###Y#####',
      '<SBP..###',
      '####JA###',
      '#####..##',
      '######.##',
      '######.##',
      '######v##',
    ],
    seed: 83,
    slots: 6,
  ),
  firstDraw(
    'First Draw',
    8,
    ['########', '#####P##', '###WX.##', '#####A##', '#####.##', '#####v##'],
    seed: 17,
    slots: 6,
  ),
  tap(
    'The Tap',
    4,
    ['#########', '##H######', '##HKPG.X>', '#########'],
    seed: 17,
    slots: 6,
    ironHeat: 21,
  ),
  hopper(
    'The Hopper',
    6,
    [
      '########',
      '###S####',
      '###S####',
      '<..NP..#',
      '###S.###',
      '####.###',
      '########',
    ],
    seed: 17,
    slots: 6,
  ),
  lowTide(
    'Low Tide',
    4,
    ['#####^##', '###.PC##', '###JWW##', '########'],
    seed: 17,
    slots: 6,
  ),
  pump(
    'The Pump',
    12,
    [
      '##########',
      '##########',
      '##...PAA.>',
      '###W#JJJ##',
      '#####A####',
      '##########',
    ],
    seed: 17,
    slots: 6,
  ),
  returnFlame(
    'Return Flame',
    9,
    ['#########', '###O#####', '##PBOB..>', '#########'],
    seed: 17,
    slots: 6,
  ),
  chimney(
    'The Chimney',
    12,
    [
      '###^###',
      '###.###',
      '###G###',
      '###P###',
      '##BOH##',
      '#######',
      '#######',
      '#######',
    ],
    seed: 17,
    slots: 6,
    ironHeat: 20,
  ),
  wetFuse(
    'The Wet Fuse',
    22,
    [
      '#########',
      '##H#B####',
      '##HHPGXW#',
      '######A##',
      '######.##',
      '######v##',
    ],
    seed: 17,
    slots: 6,
  ),
  fork(
    'The Fork',
    12,
    [
      '#######',
      '#######',
      '###.OB>',
      '###B###',
      '##PO###',
      '###B###',
      '###.OB>',
      '#######',
    ],
    seed: 17,
    slots: 6,
  ),
  dryWell(
    'The Dry Well',
    10,
    [
      '#########',
      '##BO#####',
      'HHHPGX.##',
      '####IM.##',
      '######A##',
      '######.##',
      '######v##',
    ],
    seed: 17,
    slots: 6,
    ironHeat: 21,
  ),
  pendulum(
    'The Pendulum',
    16,
    [
      '#######^#',
      '#######.#',
      '#######G#',
      '#######.H',
      '##...PA.#',
      '###I#JJ##',
      '#########',
    ],
    seed: 17,
    slots: 8,
    ironHeat: 24,
  ),
  rekindling(
    'Rekindling',
    13,
    [
      '######^##',
      '####S#BO#',
      '####S#.##',
      '##..N..H#',
      '##..S####',
      '##G######',
      '##P######',
      '#BOH#####',
      '#########',
      '#########',
      '#########',
    ],
    seed: 17,
    slots: 8,
    ironHeat: 8,
  ),
  firstRime(
    'First Rime',
    0,
    [
      'iiiiiiiii',
      'iii~~~~ii',
      'iii~~i~ii',
      'iii~~i~ii',
      'iii~~i~~i',
      'ii~p~i~~→',
      'iii~~iiii',
      'ii~~~iiii',
      'ii~i~iiii',
      'ii~i~~iii',
      'ii~i~~iii',
      'ii~i~iiii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  coldSpark(
    'A Cold Spark',
    0,
    [
      'iii↑iiiii',
      'iiN~~iiii',
      'iii~~~~ii',
      'iii~iiiii',
      'ii~~~i~ii',
      'ii~~p~~ii',
      'iiii~~iii',
      'ii~~~iiii',
      'ii~i~~iii',
      'ii~i~iiii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  twoWells(
    'The Two Wells',
    0,
    [
      'iiii↑iiii',
      'iiiN~iiii',
      'iii~~~iii',
      'iiiii~iii',
      'iiiNpNiii',
      'iii~i~iii',
      'iii~i~iii',
      'ii~~i~~ii',
      'ii~iii~ii',
      'ii~~i~~ii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  foothold(
    'A Foothold',
    0,
    [
      'iiiiiiiii',
      'ii~i~iiii',
      'ii~i~~~ii',
      'iii~~~~ii',
      'iii~B~~ii',
      'ii~pB~~~→',
      'iii~B~~ii',
      'ii~~BBBii',
      'iiBB~~iii',
      'ii~~~iBii',
      'ii~~BB~ii',
      'iii~~~~ii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  fourthBeat(
    'The Last Degree',
    0,
    [
      'iiiiiiiii',
      'ii~~i~iii',
      'ii~ii~iii',
      'i~~~i~~ii',
      'BBB~BB~ii',
      'Hpi~~~~~→',
      'BBB~BB~ii',
      'iiB~~B~ii',
      'iiBB~iiii',
      'iii~ii~ii',
      'ii~~i~~ii',
      'ii~~~~iii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    ironHeat: 20,
  ),
  letItSink(
    'Let It Sink',
    0,
    [
      'iiiiiiiii',
      'iii~~i~ii',
      'iii~ii~ii',
      'iii~~~iii',
      'iiBpN~Bii',
      'iiB~~~BBi',
      'iiB~~~i~→',
      'ii~~i~~Bi',
      'iiB~i~BBi',
      'iiBBBBBii',
      'iii~i~~ii',
      'iii~~~iii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  tradingPlaces(
    'Trading Places',
    0,
    [
      'iiii↑iiii',
      'iiii~~iii',
      'iiii~~iii',
      'iii~~~~~i',
      'iii~p~~~→',
      'iii~~i~ii',
      'iiiiii~ii',
      'ii~~ii~ii',
      'ii~ii~~ii',
      'ii~~i~iii',
      'iii~~~iii',
      'iiFLLFiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  shortPool(
    'The Short Pool',
    0,
    [
      'iiiiiiiii',
      'ii~~i~~ii',
      'ii~iii~~i',
      'ii~~iii~i',
      'iii~iii~i',
      'ii~~ii~~i',
      'ii~iii~ii',
      'ii~iii~ii',
      'iiNiii~ii',
      'ii~pii~~→',
      'iii~~~iii',
      'iiii~~iii',
      'iiiFLLFii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  borrowedFire(
    'Borrowed Fire',
    0,
    [
      'iiiiiiiii',
      'iii~i~~ii',
      'ii~~ii~ii',
      'ii~ii~~ii',
      'ii~ii~iii',
      'ii~~i~~ii',
      'iii~ii~ii',
      'iii~~i~~i',
      'iiii~iiii',
      'iiii~i~~i',
      'iiii~~iii',
      'iii~~p~i→',
      'iiiiFLLFi',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    ironHeat: 18,
  ),
  breakwater(
    'Breakwater',
    0,
    [
      'iiiiiiiii',
      'iii~i~~ii',
      'iii~ii~ii',
      'iii~ii~ii',
      'iiii~~~ii',
      'iii~~i~ii',
      'iii~~i~~→',
      'ii~p~iiii',
      'ii~~iiiii',
      'ii~~~~iii',
      'ii~~i~iii',
      'iii↓iFLLi',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    ironHeat: 9,
  ),
  buoyancy(
    'Buoyancy',
    0,
    [
      'iiiiiiiii',
      'iii~iiiii',
      'ii~pUiiii',
      'iii~~~~~i',
      'iii~~~i~→',
      'iii~~iiii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  ballast(
    'Ballast',
    0,
    ['iiiiiiiii', 'i~~~U~~~→', 'i~~p~i~~i', 'i~~~iiiii', 'iiiiiiiii'],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  competingSupply(
    'A Competing Supply',
    0,
    [
      'iiiiiiiii',
      'i~~~iiiii',
      'iiU~p~~ii',
      'ii~iAiiii',
      'ii~~~i~~→',
      'iii~~~iii',
      'iiii~~iii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  crossCurrent(
    'Cross Current',
    0,
    [
      'iiiiiiiii',
      'iii~~iiii',
      'i~~U~~~~→',
      'i~p~~iiii',
      'i~C~~iiii',
      'iii~~iiii',
      'iii~iiiii',
      'iii↓iiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  hotSpring(
    'Hot Spring',
    0,
    [
      'iiiiiiiii',
      'iii~~~iii',
      'ii~~U~iii',
      'iii~~~iii',
      '←ii~p~iii',
      'iiiH~~iii',
      'iii#iiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  slipstream(
    'Slipstream',
    0,
    [
      'iiiiiiiii',
      'i~~U~~~~→',
      'i~p~ii~~i',
      'i~~Niiiii',
      'i~~~iiiii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  twinBells(
    'Twin Bells',
    0,
    [
      'iiiiiiiii',
      'i~~U~~~~→',
      'i~~p~~i~i',
      'iii~~iiii',
      'iii~iiiii',
      '←~~~U~~~i',
      'iii~~iiii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  theKeel(
    'The Keel',
    0,
    [
      'iiii↑iiii',
      'iiiiiiiii',
      'iiiB~~~~i',
      'i~~~~N~~i',
      'i~~~p~~~→',
      'i~C~~~iii',
      'i~~~~~iii',
      'iiiBiiiii',
      'iiiHiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  theLoom(
    'The Loom',
    0,
    [
      'iiiiiiiii',
      'iiUp~iiii',
      'ii~Aiiiii',
      'iii~~~iii',
      'iiii~~iii',
      'iiii~Uiii',
      'iiiiA~iii',
      'iiii~iiii',
      'iii~~~~~→',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  undertow(
    'Undertow',
    0,
    [
      'iiii↑iiii',
      'iii~~Niii',
      'i~iii~iii',
      'i~U~~~~~→',
      'i~~~p~~~i',
      'i~N~~~iii',
      'iii~~~iii',
      'iiii↓iiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  saltLine(
    'The Salt Line',
    0,
    [
      'iiiiiiiii',
      'ii~~iiiii',
      'ii~pbiiii',
      'iiiiib~~i',
      'iii~~~~~→',
      'iii~ii~ii',
      'iii~~iiii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    salinity: .75,
  ),
  shallows(
    'The Shallows',
    0,
    [
      'iiiiiiiii',
      'iiiii~~ii',
      'iii~ip~ii',
      '←i~bbbiii',
      'ii~iii~ii',
      'ii~~~i~ii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    salinity: .75,
  ),
  splitPan(
    'Split Pan',
    0,
    [
      'iiiiiiiii',
      'iii~iiiii',
      'iii~i~~ii',
      '←~iip~ii→',
      'ii~~ib~ii',
      'iii~iiiii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    salinity: .75,
  ),
  firstWash(
    'First Wash',
    0,
    [
      'iiiiiiiii',
      'iiii~pbii',
      'iiiiimiii',
      'iiiii~iii',
      '←~i~~~iii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    salinity: .5,
  ),
  saltWheel(
    'The Salt Wheel',
    0,
    [
      'iiiiiiiiii',
      'i~~~U~bbm→',
      'i~~p~i~~~i',
      'i~~~iii~~i',
      'iiiiiii~ii',
      'iiiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    salinity: .875,
  ),
  whiteMortar(
    'White Mortar',
    0,
    [
      'iiiiiiiii',
      'ii~pb~iii',
      'ii~miiiii',
      'iii~~iiii',
      'iiii~iiii',
      'iiib~~iii',
      'iiiimiiii',
      'iiii~~~~→',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    salinity: 1,
  ),
  brineLock(
    'Brine Lock',
    0,
    ['iiiiiiiii', 'iii~~iiii', 'ii~ipiiii', 'iiiiiEbb→', 'iiiiHiiii'],
    seed: 17,
    slots: 8,
    frost: true,
    salinity: 1,
    ironHeat: 6,
  ),
  saltMarsh(
    'Salt Marsh',
    0,
    [
      'iiiiiiiii',
      'iiiibpUii',
      'iiiiim~ii',
      'iiiii~iii',
      'iii~~~iii',
      'iii~iiiii',
      'iiU~iiiii',
      'ii~Aiiiii',
      'iii~iiiii',
      '←i~~iiiii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    salinity: .5,
  ),
  doubleWash(
    'Double Wash',
    0,
    [
      'iiiiiiiii',
      'ii~p~~iii',
      'ii~miiiii',
      'iii~~~iii',
      'iiiii~~ii',
      'iiiib~bii',
      'iiiiimiii',
      'iiii~~~~→',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    salinity: .625,
  ),
  motherLiquor(
    'Mother Liquor',
    0,
    [
      'iiiiiiiii',
      'iiibp~iii',
      'iiiimiiii',
      'iiii~iiii',
      'iiii~iiii',
      '←~~~~~~~→',
      'iii~~iiii',
      'iii~i~iii',
      'iiii↓iiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    salinity: 1,
  ),
  firstDrops(
    'First Drops',
    0,
    [
      'iiiiiiiii',
      'iiViiiiii',
      'ii~~~iiii',
      'ii~p~~~i→',
      'ii~ii~~~i',
      'ii~ii~~ii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  rainShadow(
    'Rain Shadow',
    0,
    [
      'iiiiiiiii',
      'iiiV~~iii',
      'ii~~p~iii',
      'iiiiA~iii',
      '←~i~~iiii',
      'iii~~iiii',
      'iii~~iiii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  highWater(
    'High Water',
    0,
    [
      'iiii↑iiii',
      'iiiVi~iii',
      'iii~~~iii',
      'iii~p~~i→',
      'iii~~biii',
      'iii~~iiii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    salinity: .5,
  ),
  catchBasin(
    'The Catch Basin',
    0,
    [
      'iiiiiiiii',
      'iiiViiiii',
      'iii~p~iii',
      'iiiimiiii',
      'iiii~iiii',
      'iiii~~i~→',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  twinFalls(
    'Twin Falls',
    0,
    [
      'iiiiiiiii',
      'iiVp~iiii',
      'ii~Aiiiii',
      'iii~i~iii',
      'iii~~~Vii',
      'iiii~~~ii',
      'iiii~AUii',
      '←~~~~iiii',
      'ii~~~iiii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  thinNeck(
    'Thin Neck',
    0,
    [
      'iiiiiiiii',
      'iii~pbiii',
      'iiiii~iii',
      'iiii~U~~→',
      'iiii~~~~i',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    salinity: .75,
  ),
  iceRaft(
    'Ice Raft',
    0,
    [
      'iiiiiiiii',
      '←~~~i~~~i',
      'i~~~ip~~i',
      'i~~ii~~~i',
      'i~~~~~~~i',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  calving(
    'The Calving',
    0,
    [
      'iiiiiiiii',
      'iiii~i~~→',
      'ii~ii~~~i',
      'ii~p~~~~i',
      'ii~~~N~~i',
      'ii~~~~~~i',
      'iiii↓iiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  coldStorage(
    'Cold Storage',
    0,
    [
      'iiiiiiiii',
      'iiiViiiii',
      'iii~iiiii',
      'ii~~pbiii',
      'iiiimiiii',
      'iiii~iiii',
      'iii~~~iii',
      '←~~~i~~~i',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    salinity: .75,
  ),
  icefall(
    'The Icefall',
    0,
    [
      'iiiiiiiii',
      'iiiVp~iii',
      'iii~Aiiii',
      'iii~iiiii',
      'iii~~~iii',
      '←~~~~~~~→',
      'iiii~~iii',
      'iii~~iiii',
      'iiii↓iiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  bankedFire(
    'Banked Fire',
    0,
    [
      'iiiiiiiii',
      'ii~~iiiii',
      'iii~ii~~i',
      'ii~pa~~~→',
      'ii~~ii~ii',
      'iii~~iiii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  longBurn(
    'The Long Burn',
    0,
    [
      'iiiiiiiii',
      'ii~i~i~~i',
      '←~~apO~~→',
      'ii~~i~~ii',
      'iii~i~iii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  fireTongue(
    'Fire Tongue',
    0,
    [
      'iiiiiiiii',
      'iii~~~iii',
      'ii~pa~~~→',
      'iiiiO~iii',
      'iiii~~iii',
      'iiii~~~~i',
      'iiii~~iii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  flue(
    'The Flue',
    0,
    [
      'iiiiiiiii',
      'iiiViiiii',
      'iii~~iiii',
      'iii~pa~~i',
      'iii~ii~~i',
      'iiiiii~~→',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  hotCoals(
    'Hot Coals',
    0,
    ['iiiiiiiii', 'ii~~~iiii', 'iiiap~ii→', 'iiiH~~iii', 'iii#iiiii'],
    seed: 17,
    slots: 8,
    frost: true,
    ironHeat: 9,
  ),
  kilnMouth(
    'The Kiln Mouth',
    0,
    [
      'iiiiiiiii',
      'iibp~iiii',
      'ii~miiiii',
      'iii~a~~ii',
      'iii~ii~ii',
      'iiiiii~~→',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    salinity: .5,
  ),
  cinderLake(
    'Cinder Lake',
    0,
    [
      'iiiiiiiii',
      'ii~~~~~~→',
      'iiOip~iii',
      'ii~i~~iii',
      'ii~i~~iii',
      'iiii~iiii',
      'iiii↓iiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
  ),
  emberStair(
    'Ember Stair',
    0,
    [
      'iiiiiiiii',
      'iiViiiiii',
      'ii~p~iiii',
      'iiiAiiiii',
      'iii~a~~ii',
      'iii~ii~~i',
      'iiiii~~bi',
      'iiiiiimii',
      '←~~~~~~ii',
      'iiiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    salinity: .5,
  ),
  afterglow(
    'The Undertide',
    0,
    [
      'iiiiiiiiiii',
      'i~~~U~~bbm→',
      'i~~p~ii~~~i',
      'i~~~iii~iii',
      'ii~iiii~~ii',
      'i~~~iii~i~i',
      'i~~iii~~mii',
      'ii~iiiiiiii',
      'ii↓iiiiiiii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    salinity: .875,
  ),
  lastCrossing(
    'The Last Crossing',
    0,
    [
      'iiiiiiiiiii',
      'i~~~~i~~~Vi',
      'i~~p~iii~~i',
      'iiia~iiim~i',
      'iiiiHii~~~i',
      'i~~q#iiiO~i',
      'iii~#ii~~ii',
      '←~i~#iii~ii',
      'iiii#iii↓ii',
    ],
    seed: 17,
    slots: 8,
    frost: true,
    ironHeat: 12,
  ),
  openCircuit(
    'Open Circuit',
    0,
    [
      '##.####',
      '##..###',
      '#..####',
      '##.####',
      '##GMMO#',
      '#.PJ..M',
      '##CKKK#',
      '#######',
    ],
    seed: 17,
    slots: 4,
    jumperMass: 1,
  ),
  shortBranch(
    'The Short Branch',
    1,
    [
      '###.###',
      '##..###',
      '#KOG###',
      '#g#.###',
      '#K#GOM#',
      '#K.PJ.M',
      '#KKCK##',
      '#######',
    ],
    seed: 17,
    slots: 4,
    jumperMass: 1,
  ),
  passingContact(
    'Passing Contact',
    1,
    [
      '##.#####',
      '#..#####',
      '##G##O##',
      '##.##K##',
      '##GOMKM#',
      '#.PJ...M',
      '###CKK##',
      '########',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.65,
  ),
  steelReturn(
    'The Steel Return',
    0,
    [
      '####.####',
      '###..####',
      '##O#G####',
      '####.####',
      '#M#M.a###',
      'M..JPJ..M',
      '####C####',
      '#########',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  breakBeforeMake(
    'Break Before Make',
    1,
    [
      '####.####',
      '###..####',
      '##O#G####',
      '####.####',
      '#M#MGOMM#',
      'M..JPJ..M',
      '####C####',
      '#########',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  drawIn(
    'Draw In',
    1,
    [
      '#.#####',
      '#..####',
      '#GO####',
      '#.#####',
      '#G#KOM#',
      'M.PJ..M',
      '##CS###',
      '#######',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  inSeries(
    'In Series',
    0,
    [
      '####.####',
      '####..###',
      '####G##O#',
      '####.####',
      '#MCM.M#M#',
      'M..JPJ..M',
      '##KK»KK##',
      '#########',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  priority(
    'Right of Way',
    1,
    [
      '####.####',
      '###..####',
      '#O##G####',
      '####.####',
      '#M#MGMOM#',
      'M..JPJ..M',
      '####C####',
      '#########',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  followThrough(
    'Follow Through',
    1,
    [
      '#####.###',
      '####..###',
      '#####G#O#',
      '#####.###',
      '#MMOMGKM#',
      'M.PJ...MM',
      '###KKCJMM',
      '####KKK##',
      '#########',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.65,
  ),
  theRelay(
    'The Relay',
    1,
    [
      '####.#####',
      '####..####',
      '#M#OG#####',
      '#MMM.#####',
      '#MKCGMMOM#',
      '#..JPJ...M',
      '##KMKK»KK#',
      '##KKKKKKK#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.65,
  ),
  firstContact(
    'First Contact',
    0,
    [
      '##.##M#',
      '##G#MOM',
      '##.MKKM',
      '##.#Rr#',
      '#M.MKM#',
      '#.PJ..#',
      '#MCKfKM',
      '##MMMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1,
    gusts: [Gust(4, 11)],
  ),
  crosswind(
    'Crosswind',
    1,
    [
      '####.#M##',
      'MMM#GMOM#',
      'KKKM.MKM#',
      'KrR#.#Rr#',
      'OMKMGMKM#',
      'M#.JPJ.##',
      '#MKWCeKM#',
      '##MDMMM##',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
    gusts: [Gust(4, 11), Gust(14, 5)],
  ),
  afterthought(
    'Afterthought',
    0,
    [
      '##.##M##',
      '##G#MOM#',
      '##.##Rr#',
      '##.#MKM#',
      '#M.MMKM#',
      '#.PJ..M#',
      '#MCKKKfM',
      '##MMMMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.65,
    gusts: [Gust(5, 14)],
  ),
  shelter(
    'Shelter',
    0,
    [
      '#M##.##',
      'MOM#G##',
      '#rR#.##',
      'MKM#.##',
      '#Rr#.##',
      'MKMM.M#',
      '#..dP.#',
      'MKKKCM#',
      '#MMMM##',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1,
    gusts: [Gust(4, 11, sheltered: true), Gust(4, 12)],
  ),
  falseTwin(
    'False Twin',
    0,
    [
      '####.####',
      '##M#.####',
      '#MOMG####',
      '#rR#.#M##',
      '#MKM.MKM#',
      '#..JPV..#',
      'MKKKCKKM#',
      '#MMMMMM##',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
    gusts: [Gust(5, 12)],
  ),
  handoff(
    'The Handoff',
    0,
    [
      '#.###M#',
      '#G##MOM',
      '#.MMrR#',
      '#.KKKKM',
      '#.RrMM#',
      '#.KMMM#',
      '#.PJ..#',
      '#MCeKKM',
      '##MMMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1,
    gusts: [Gust(3, 14), Gust(1, 10)],
  ),
  inTheLee(
    'In the Lee',
    1,
    [
      '####.M#MMM#',
      '####GOMKKKM',
      '####.KKrRKM',
      '####.MrRMKM',
      '####GMKKMOM',
      '####PJ.M#M#',
      '###MCAkM###',
      '####MMM####',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1,
    gusts: [Gust(11, 3, sheltered: true), Gust(11, 3)],
  ),
  roundAgain(
    'Round Again',
    1,
    [
      '####MM.M##',
      'MMMMMMGOM#',
      'KKKM...KM#',
      'KrR#.MMRr#',
      'OMKMG.MKM#',
      'M#.JPJ..##',
      '#MKKCKKKM#',
      '##MMMMMM##',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
    gusts: [Gust(4, 12), Gust(12, 6)],
  ),
  quietBeat(
    'The Quiet Beat',
    1,
    [
      '####.##M##',
      '####G#MOM#',
      '####.#MSM#',
      '####.#Rr##',
      '####.#MSM#',
      '##M#.#Rr##',
      '#MOMGMKKM#',
      '##.JPJ..##',
      '#MKACKgKM#',
      '##MMMMMM##',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
    gusts: [Gust(7, 9), Gust(9, 11)],
  ),
  eyeOfTheStorm(
    'Eye of the Storm',
    1,
    [
      '####.#MM##',
      'MMM#GMKOM#',
      'KKKM.MKM##',
      'KrR#.#Rr##',
      'OMKMGMKMM#',
      'M#.JPJ...#',
      '#MKKCKKKKM',
      '##MMMMMMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.65,
    gusts: [Gust(4, 11), Gust(4, 11)],
  ),
  buriedLine(
    'Buried Copper',
    0,
    [
      '##.#####',
      '##..####',
      '##.###M#',
      '##.#KKKM',
      '##GaKMO#',
      '#.Pd...M',
      '##CKKKK#',
      '#MMMMMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1,
  ),
  glassHook(
    'Glass Hook',
    0,
    [
      '##D#.####',
      '#MHM..###',
      'MOøaG####',
      'MMKK.####',
      'MKKM.aKM#',
      'MM.JPJ..M',
      'MKKKCKKKM',
      '#MMMMMMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  softStop(
    'Soft Stop',
    0,
    [
      '#.#.###',
      '#...###',
      '##G#MO#',
      '##.#MKM',
      '##.aaKM',
      '#.Pb..M',
      '#MCKKKM',
      '##MMMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  secondSkin(
    'Second Skin',
    0,
    [
      '###.####',
      '##..####',
      '###GMOM#',
      '###.#KM#',
      '###.aKM#',
      '#..Pc.M#',
      '#MMCKKM#',
      '###MMM##',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  emptyShell(
    'Empty Shell',
    0,
    [
      '###.#.####',
      '###...D###',
      '##M#GOÜKKM',
      '##M#.MüKMM',
      '#MKM.aMKMM',
      '#..JPd...M',
      'MKKKCKKKKM',
      '#MMMMMMMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.65,
  ),
  slowLane(
    'Slow Lane',
    1,
    [
      '####.####',
      '####GMOM#',
      '####.MKM#',
      '#MMM.aKM#',
      '#MOMGMKM#',
      '#..JPJ..M',
      'MKKeCfKKM',
      '#MMMMMMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  lowFlame(
    'Vanishing Film',
    0,
    [
      '##.##ñM##',
      '##.MMÜMM#',
      '##GMOßKM#',
      '##.##rRM#',
      '##.aaKKM#',
      '#.PJ...M#',
      '#MCKgKKM#',
      '##MMMMM##',
    ],
    seed: 17,
    slots: 6,
    gusts: [Gust(3, 15)],
    jumperMass: 1.35,
  ),
  hotWire(
    'Hot Wire',
    1,
    [
      '####.#MMM',
      '####GMMOM',
      '####.MMKM',
      '####GOjKM',
      '####.MhKM',
      '###MPJ.MM',
      '#MMMCAKKM',
      '####MMMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  returnSpan(
    'Return Span',
    1,
    [
      '####MM.M##',
      '#MMM#MGOM#',
      'KKKM...KM#',
      'KrR#.MMKM#',
      'OMKMG.KKM#',
      'M#.JPJ..##',
      '#MKhCMMKM#',
      '##MjMMKKM#',
      '##MKKKKMM#',
    ],
    seed: 17,
    slots: 6,
    gusts: [Gust(6, 14)],
    jumperMass: 1.35,
  ),
  silverSeam(
    'Silver Seam',
    1,
    [
      '####.##MM##',
      '####GMKKOM#',
      '####.MRr###',
      'MMM#.#KM###',
      'MOKMGMKKMM#',
      'M..JPJ...M#',
      'MKKeCKkKKM#',
      '#MMMMMMMM##',
    ],
    seed: 17,
    slots: 6,
    gusts: [Gust(6, 14)],
    jumperMass: 1.65,
  ),
  seaFan(
    'Sea Fan',
    0,
    [
      '###.#D#M#',
      '##..#Ü#D#',
      '###GOöKH#',
      '###.##KBM',
      '#M#.MMMKM',
      '#..PJ...M',
      '##MCKKKKM',
      '###MMMMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1,
  ),
  twinPools(
    'Twin Pools',
    0,
    [
      '##D#.MD##',
      '#OTMG#B##',
      '#MBM.#B##',
      '#MKM.#M##',
      'MKKM.MKM#',
      'MM.dPV..M',
      'MKK«CKKKM',
      '#MMMMMMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  reefCrest(
    'Reef Crest',
    0,
    [
      '##.###M##',
      '##G##MOM#',
      '##..#MKM#',
      '##.##rRM#',
      '##.aaKKM#',
      '#.Pd...M#',
      '#MCKKWKM#',
      '##MMMDM##',
    ],
    gusts: [Gust(3, 15)],
    seed: 17,
    slots: 6,
    jumperMass: 1,
  ),
  saltLace(
    'Salt Lace',
    0,
    [
      '####.####',
      '###..####',
      '##M#G#MOM',
      '##M#.#RrM',
      '#MFM.MSSM',
      '#..JPJ..M',
      'MKKKCKKKM',
      '#MMMMMMM#',
    ],
    gusts: [Gust(9, 14)],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  ebbLine(
    'Ebb Line',
    1,
    [
      '####.#MM#',
      '####GMOM#',
      '####.MKM#',
      '#MMM.MrR#',
      '#MMOGMKM#',
      '##MSPJ..M',
      'MKKKCKKKM',
      '#MMMMMMM#',
    ],
    gusts: [Gust(12, 3)],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  slackWater(
    'Slack Water',
    0,
    [
      '###.####',
      '###G#MOM',
      '###.MRrM',
      '###.KnKM',
      '###.KBKM',
      '#..PJ..M',
      '#MMCKKKM',
      '###MMMM#',
    ],
    gusts: [Gust(3, 9)],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  backwash(
    'Backwash',
    1,
    [
      '####MM.M##',
      '#MMM#MGOM#',
      'KKKM...KM#',
      'KrR#.MMrR#',
      'OMKMG.KKM#',
      'M#.JPJ..##',
      '#MKSC»KKM#',
      '##MMMMMM##',
    ],
    gusts: [Gust(4, 12), Gust(7, 11)],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  rainFork(
    'Rain Fork',
    1,
    [
      '#####.####',
      '#MOM#G####',
      '#MrR#.####',
      '#MKKM.MMM#',
      '#MMKMGOMM#',
      'M...JPn..#',
      'MKKfWCBKKM',
      '#MMMDMMMM#',
    ],
    gusts: [Gust(15, 4)],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  undertowReef(
    'The Rip Current',
    1,
    [
      '###.#.####',
      '###...####',
      '##MOG#####',
      '##Rr.MnMM#',
      '#MKKGMFOM#',
      'M..JPc.MM#',
      'MKKKCKkKM#',
      '#MMMMMMM##',
    ],
    gusts: [Gust(7, 15)],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  twoTides(
    'Two Tides',
    1,
    [
      'MMMM.##MM##',
      'KKKMGMKKOM#',
      'KMKM.MRr###',
      'KrR#.#KM###',
      'OMKMGMKKMM#',
      'M..JPJ...M#',
      'MKKnCKWKKM#',
      '#MKTKMDMM##',
    ],
    gusts: [Gust(6, 14), Gust(7, 15)],
    seed: 17,
    slots: 6,
    jumperMass: 1.65,
  ),
  oilSlick(
    'Oil Slick',
    1,
    [
      '###.###D#',
      '###.##MHM',
      '###G#MOøM',
      '##M.##MKM',
      'MOKG##MKM',
      '#MKPMMMKM',
      '#MnC»KKKM',
      '#MBMMMMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  highBell(
    'High Bell',
    0,
    [
      '##M#.####',
      '#MDM.####',
      'MKÜOG####',
      'MKüK.#M##',
      'MKMM.MKM#',
      '#..cPV..#',
      'MKKKCKKKM',
      '#MMMMMMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  ballastBell(
    'Ballast Bell',
    1,
    [
      '###.#######',
      '###G#M#MOM#',
      '###.MDMMKM#',
      '###GCÜOMKM#',
      '###PKöMMKM#',
      '####MK»KKM#',
      '#####MMMM##',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  saltPin(
    'Salt Pin',
    0,
    [
      '##ñ#.####',
      '#MHM.####',
      '#MÜM.####',
      'MKßOG#M##',
      'MKKM.MKM#',
      'M..JPJ..#',
      'MKKKCKKKM',
      '#MMMMMMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  twinVaults(
    'Twin Vaults',
    0,
    [
      '####.####',
      '####.#M##',
      '####GMOM#',
      '####.MKM#',
      '####.MKM#',
      '###MPMKM#',
      '##MCMAKKM',
      '###M#MMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  turnstile(
    'Turnstile',
    1,
    [
      '####.##M##',
      '####G#MOM#',
      '#MMM.#MKM#',
      'MOKKG#MKM#',
      '#MMK.#MKM#',
      '##MKPMMKM#',
      '#MKC«A»KKM',
      '##MMMMMMM#',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  ebbReturn(
    'Ebb Return',
    1,
    [
      '######.M##',
      'MMM###GOM#',
      'KKKM...KM#',
      'KrRM.#MKM#',
      'OMKMG.KKM#',
      'M#.JPJ..##',
      '#MKCåAKKM#',
      '##MMBMMM##',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
    gusts: [Gust(7, 4)],
  ),
  cutLoose(
    'Cut Loose',
    1,
    [
      '####.#M##',
      '####GMOM#',
      '####.MKM#',
      '#M##.MKM#',
      'MOMMGMKM#',
      'MKKSPMKM#',
      '#MMKCKKM#',
      '###MMMM##',
    ],
    seed: 17,
    slots: 6,
    jumperMass: 1.35,
  ),
  lastSpark(
    'Last Spark',
    1,
    [
      '###.#.####',
      '###...#M##',
      '####G#MOM#',
      '####.#MKM#',
      '###M.#MKM#',
      '##MOGMKKM#',
      '##MSPJ..##',
      '##MhCMkKM#',
      '##MjMMKM##',
      '##MKKKKM##',
    ],
    seed: 17,
    slots: 8,
    jumperMass: 1.35,
  ),
  theExchange(
    'The Final Split',
    1,
    [
      '####.##M##',
      '####G#MOM#',
      '####.#MKM#',
      '#MM#.#MKM#',
      'MOKMG#MKM#',
      '#MKMPMMKM#',
      '#MWCMAnKM#',
      '#MWKåKßKM#',
      '#MWMBMMM##',
      '#MDM######',
    ],
    seed: 17,
    slots: 8,
    jumperMass: 1.35,
  ),
  firstBreath(
    'First Breath',
    1,
    [
      '#######',
      '#.#.###',
      '#.#.###',
      '#.#.###',
      '#NPo..>',
      '#0#0###',
      '#######',
    ],
    seed: 17,
    slots: 1,
  ),
  airPocket(
    'Air Pocket',
    0,
    [
      '########',
      '####.###',
      '####.###',
      '####.###',
      '#2P.j..>',
      '####0###',
      '########',
    ],
    seed: 17,
    slots: 2,
  ),
  crossDraft(
    'Cross Draft',
    0,
    [
      '########',
      '###.####',
      '###.####',
      '#2#.####',
      '#.Po...>',
      '###0####',
      '########',
    ],
    seed: 17,
    slots: 1,
  ),
  wetHusk(
    'Wet Husk',
    1,
    [
      '#######',
      '#.#.###',
      '#.#.###',
      '#.#.###',
      '#jPi..>',
      '#0#0###',
      '#######',
    ],
    seed: 17,
    slots: 2,
  ),
  shortGust(
    'Short Gust',
    0,
    [
      '########',
      '####.###',
      '####.###',
      '####.###',
      '##..o..>',
      '##P20###',
      '########',
    ],
    seed: 17,
    slots: 1,
  ),
  seedExchange(
    'Seed Exchange',
    1,
    [
      '#########',
      '###.##.##',
      '###.##.##',
      '###.##.##',
      '<..j..oP#',
      '###0##0##',
      '#########',
    ],
    seed: 17,
    slots: 2,
  ),
  ballastReturn(
    'Ballast Return',
    0,
    [
      '#######',
      '###.###',
      '###.2##',
      '##Pi..#',
      '###1#.#',
      '#####.#',
      '###.#.#',
      '<..o..#',
      '###0###',
      '#######',
    ],
    seed: 17,
    slots: 3,
  ),
  catchTheGust(
    'Catch the Gust',
    0,
    [
      '########',
      '##.#.###',
      '##.#.###',
      '##.#.###',
      '##P.i..>',
      '##1#0###',
      '########',
    ],
    seed: 17,
    slots: 3,
  ),
  twinLift(
    'Twin Lift',
    0,
    [
      '#######',
      '###V###',
      '#2#.###',
      '#.Po..#',
      '###0#.#',
      '#####.#',
      '###V#.#',
      '###.#.#',
      '###.#.#',
      '<..j..#',
      '###0#2#',
      '#######',
    ],
    seed: 17,
    slots: 4,
  ),
  splitSky(
    'Split Sky',
    0,
    [
      '###########',
      '##.#.#.#.##',
      '##.#.#.#.##',
      '##.#.2.#.##',
      '<.j.iPi.i.>',
      '##0#0#0#0##',
      '###########',
    ],
    seed: 17,
    slots: 4,
  ),
  pipeMouth(
    'Pipe Mouth',
    0,
    [
      '########',
      '####.###',
      '####.###',
      '##2#.###',
      '#..Pi..>',
      '####0###',
      '########',
    ],
    seed: 17,
    slots: 2,
  ),
  borrowedBreath(
    'Borrowed Breath',
    0,
    [
      '#########',
      '####.####',
      '####.####',
      '####.####',
      '##..i...>',
      '##P10####',
      '#########',
    ],
    seed: 17,
    slots: 2,
  ),
  highRegister(
    'High Register',
    0,
    [
      '#########',
      '###.#####',
      '###.#####',
      '###.#####',
      '<..j...##',
      '###02#P##',
      '#########',
    ],
    seed: 17,
    slots: 1,
  ),
  echoChamber(
    'Echo Chamber',
    1,
    [
      '###########',
      '##.#.#.####',
      '##.#.#.####',
      '##.2.#.####',
      '#Po.j.o...>',
      '##0#0#0####',
      '###########',
    ],
    seed: 17,
    slots: 2,
  ),
  counterflow(
    'Counterflow',
    0,
    [
      '#########',
      '###.#.###',
      '###.#.###',
      '###.#.2##',
      '<..i.jP.#',
      '###0#0###',
      '#########',
    ],
    seed: 17,
    slots: 3,
  ),
  rainOrgan(
    'Rain Organ',
    0,
    [
      '###########',
      '###.#V#####',
      '###.#.#####',
      '###.2.#####',
      '<..i.o...##',
      '###0#0#1P##',
      '###########',
    ],
    seed: 17,
    slots: 4,
  ),
  upperGallery(
    'Upper Gallery',
    0,
    [
      '##########',
      '#W.2#.####',
      '##.##.####',
      '##.##.####',
      '##P##.####',
      '##...i...#',
      '##1##0##.#',
      '####.###.#',
      '####.###.#',
      '####.#2#.#',
      '<...j....#',
      '####0#####',
      '##########',
    ],
    seed: 17,
    slots: 4,
  ),
  thirdStop(
    'Third Stop',
    1,
    [
      '##########',
      '##.#.#.###',
      '##.#.#.###',
      '##.2.#.###',
      '#Pi.i.i..>',
      '##0#0#0###',
      '##########',
    ],
    seed: 17,
    slots: 6,
  ),
  offBeat(
    'Off Beat',
    0,
    [
      '###########',
      '#######2.W#',
      '###.#.##.##',
      '###.#.##Y##',
      '###.2.##P##',
      '<..j.j...##',
      '###0#0##1##',
      '###########',
    ],
    seed: 17,
    slots: 4,
  ),
  fullChorus(
    'Full Chorus',
    0,
    [
      '###############',
      '##.#.#.#.#.#.##',
      '##.#.#.#.#.#.##',
      '##.2.2.2.2.2.##',
      '<.j.i.oPi.i.i.>',
      '##0#0#0#0#0#0##',
      '###############',
    ],
    seed: 17,
    slots: 4,
  ),
  sandLift(
    'Sand Lift',
    1,
    [
      '########',
      '###.#.##',
      '###.#.##',
      '###.2.##',
      '##PS.j.>',
      '###0#0##',
      '########',
    ],
    seed: 17,
    slots: 3,
    sandFill: 0.96,
  ),
  stoneSkip(
    'Stone Skip',
    0,
    [
      '#########',
      '#########',
      '#PN...S.>',
      '###..####',
      '###..####',
      '#########',
    ],
    seed: 17,
    slots: 3,
    sandFill: 0.65,
  ),
  dustLine(
    'Dust Line',
    0,
    [
      '##########',
      '##.##.####',
      '##.##.####',
      '##.#2.#2##',
      '<.j..SP.##',
      '##0##0####',
      '##########',
    ],
    seed: 17,
    slots: 2,
    sandFill: 0.96,
  ),
  windStair(
    'Wind Stair',
    1,
    [
      '#########',
      '##.######',
      '##.######',
      '##.######',
      '#PS....##',
      '##0###.##',
      '####.#.##',
      '####.#.##',
      '####.2.##',
      '<...j..##',
      '####0####',
      '#########',
    ],
    seed: 17,
    slots: 4,
    sandFill: 0.96,
  ),
  stoneSieve(
    'Stone Sieve',
    1,
    [
      '#############',
      '##.######.###',
      '##.######.###',
      '##.2#####.###',
      '<.j....N.SP.#',
      '##0##..##0###',
      '#####..######',
      '#############',
    ],
    seed: 17,
    slots: 6,
    sandFill: 0.96,
  ),
  dryBank(
    'Dry Bank',
    0,
    [
      '#2########',
      '#P#.##.###',
      '#Y#.##.###',
      '#.#.##.###',
      '#..S..i..>',
      '###0##0###',
      '##########',
    ],
    seed: 17,
    slots: 6,
    sandFill: 0.98,
  ),
  reverseDrift(
    'Reverse Drift',
    0,
    [
      '##########',
      '######.###',
      '######.###',
      '######..2#',
      '##....SP##',
      '##.###0###',
      '##.#######',
      '##.#.#####',
      '##.2.#####',
      '##..i....>',
      '####0#####',
      '##########',
    ],
    seed: 17,
    slots: 6,
    sandFill: 0.98,
  ),
  sandglass(
    'Sandglass',
    0,
    [
      '##########',
      '#####S####',
      '#####.####',
      '#####S####',
      '##......##',
      '##.##02P##',
      '##.#.#####',
      '##.#.#####',
      '##.2.#####',
      '##..j....>',
      '####0#####',
      '##########',
    ],
    seed: 17,
    slots: 4,
    sandFill: 0.96,
  ),
  brakeDust(
    'Brake Dust',
    1,
    [
      '###########',
      '##.####.###',
      '##.####.###',
      '##.####.###',
      '#Pj.N..S..>',
      '##0##..0###',
      '#####..####',
      '###########',
    ],
    seed: 17,
    slots: 6,
    sandFill: 0.96,
  ),
  duneDivide(
    'Dune Divide',
    1,
    [
      '#################',
      '#######.#.#######',
      '#######.#.#######',
      '#######.#.#######',
      '##.....SPS.....##',
      '##.####0#0####.##',
      '##Y###.###.###Y##',
      '##.###.###.###.##',
      '##.2##.###.##2.##',
      '##....i.#.j....##',
      '######0.#.0######',
      '#######.#.#######',
      '#######v#v#######',
    ],
    seed: 17,
    slots: 6,
    sandFill: 0.96,
  ),
  corkSpire(
    'Cork Spire',
    1,
    [
      '########',
      '####.#.#',
      '####.#.#',
      '####.#2#',
      '##..CPN#',
      '##.#0#0#',
      '##.##.##',
      '##.##.##',
      '##.##.##',
      '##...i.>',
      '####20##',
      '########',
    ],
    seed: 17,
    slots: 4,
  ),
  twoSpeeds(
    'Two Speeds',
    0,
    [
      '###########',
      '###.#.##2##',
      '###.#.##P##',
      '###.#.##Y##',
      '<..j.C...##',
      '###0#0#####',
      '###########',
    ],
    seed: 17,
    slots: 4,
  ),
  thePlummet(
    'The Plummet',
    0,
    [
      '########',
      '###..###',
      '###..###',
      '#.#...##',
      '#..C..##',
      '#Y#01P##',
      '#.######',
      '#.####.#',
      '#.####.#',
      '#.###2.#',
      '#.....j>',
      '######0#',
      '########',
    ],
    seed: 17,
    slots: 4,
  ),
  tightWeave(
    'Tight Weave',
    1,
    [
      '#########',
      '###.#####',
      '###.#####',
      '###.#####',
      '##PC....#',
      '###0###Y#',
      '###.###.#',
      '###.###.#',
      '###.#2#.#',
      '<..i....#',
      '###0#####',
      '#########',
    ],
    seed: 17,
    slots: 6,
  ),
  crossStitch(
    'Cross Stitch',
    1,
    [
      '#########',
      '##.#.#P##',
      '##.#.#Y##',
      '##.#.2.##',
      '<.j.S..##',
      '##0#0####',
      '#########',
    ],
    seed: 17,
    slots: 6,
    sandFill: 0.96,
  ),
  underPressure(
    'Under Pressure',
    0,
    [
      '##########',
      '#######P##',
      '####.##Y##',
      '####.##.##',
      '####.#2.##',
      '##..C...##',
      '##.#0##1##',
      '##.##.####',
      '##.##.####',
      '##.#2.####',
      '##...i...>',
      '#####0####',
      '##########',
    ],
    seed: 17,
    slots: 6,
  ),
  highShelf(
    'High Shelf',
    0,
    [
      '##########',
      '#W.2#.####',
      '##.##.####',
      '##Y##.####',
      '##P##.####',
      '##...C...>',
      '##1##0####',
      '##########',
    ],
    seed: 17,
    slots: 3,
  ),
  needleEye(
    'Needle Eye',
    0,
    [
      '############',
      '####.#######',
      '####.#######',
      '####.#######',
      '#...C.....##',
      '#P2#0####.##',
      '#####.###Y##',
      '#####.###.##',
      '#####.##2.##',
      '<....j....##',
      '#####0######',
      '############',
    ],
    seed: 17,
    slots: 4,
  ),
  crosswindCut(
    'Crosswind Cut',
    0,
    [
      '##########',
      '###.######',
      '###.######',
      '#2#.######',
      '#.PC....##',
      '###0###.##',
      '##.##.#.##',
      '##.##.#.##',
      '##.2#.2.##',
      '<.S..C..##',
      '##0##0####',
      '##########',
    ],
    seed: 17,
    slots: 6,
    sandFill: 0.96,
  ),
  forkedSpire(
    'Forked Spire',
    0,
    [
      '#############',
      '##.#.##.#.###',
      '##.#.#..#.###',
      '##.2.2#.2.###',
      '<.C.S..S.i..>',
      '##0#0#Y0#0###',
      '######P######',
      '######1######',
      '#############',
    ],
    seed: 17,
    slots: 6,
    sandFill: 0.96,
  ),
  rainScreen(
    'Rain Screen',
    0,
    [
      '###########',
      '#####V#V###',
      '#####.#.###',
      '#####.2.###',
      '##...o.j..>',
      '##P1#0#0###',
      '###########',
    ],
    seed: 17,
    slots: 3,
  ),
  theDownpour(
    'The Downpour',
    0,
    [
      '##########',
      '##P#######',
      '##Y###V###',
      '##.###.###',
      '##.##2.###',
      '##....j..>',
      '######0###',
      '##########',
    ],
    seed: 17,
    slots: 3,
  ),
  windfall(
    'Windfall',
    1,
    [
      '##########',
      '##V##S####',
      '##.##.####',
      '##.#2.####',
      '#Pi......>',
      '##0##0####',
      '##########',
    ],
    seed: 17,
    slots: 3,
    sandFill: 0.96,
  ),
  stoneOrchard(
    'Stone Orchard',
    0,
    [
      '###########',
      '######.####',
      '######.####',
      '#####2.####',
      '#PN...i...>',
      '###..#0####',
      '###..######',
      '###########',
    ],
    seed: 17,
    slots: 4,
  ),
  overUnder(
    'Over Under',
    1,
    [
      '###########',
      '##.########',
      '##.########',
      '##.########',
      '#PC......##',
      '##0#####.##',
      '###.##.#Y##',
      '###.##.#.##',
      '###.2#.2.##',
      '<..S..C..##',
      '###0##0####',
      '###########',
    ],
    seed: 17,
    slots: 6,
    sandFill: 0.96,
  ),
  rainshadow(
    'Rainshadow',
    0,
    [
      '###########',
      '#######V###',
      '#######.###',
      '#######.###',
      '##.....oP2#',
      '##.####0###',
      '##Y#####.##',
      '##.#####.##',
      '##.#2###.##',
      '##......i.>',
      '########0##',
      '###########',
    ],
    seed: 17,
    slots: 6,
  ),
  theLastLedge(
    'The Last Ledge',
    0,
    [
      '############',
      '######.#####',
      '######.#####',
      '#####2.#####',
      '#PN...i...##',
      '###..#0##.##',
      '###..####.##',
      '#########.##',
      '####.####.##',
      '####.####.##',
      '####.2###.##',
      '<...S.....##',
      '####0#######',
      '############',
    ],
    seed: 17,
    slots: 8,
    sandFill: 0.96,
  ),
  threeBends(
    'Three Bends',
    1,
    [
      '#############',
      '##.##########',
      '##.##########',
      '#PC.....#####',
      '##0####.#####',
      '####.##Y#####',
      '####.2#.#####',
      '##..j...#####',
      '##.#0########',
      '##.######.###',
      '##.#####2.###',
      '##.N.....i..>',
      '####..###0###',
      '####..#######',
      '#############',
    ],
    seed: 17,
    slots: 8,
  ),
  stormLadder(
    'Storm Ladder',
    0,
    [
      '###########',
      '###.#######',
      '#2#.#######',
      '#.Pj.....##',
      '###0####.##',
      '########Y##',
      '########.##',
      '##....N..##',
      '##.#..#####',
      '##.#####.##',
      '##.####2.##',
      '##......i.>',
      '########0##',
      '###########',
    ],
    seed: 17,
    slots: 8,
  ),
  theLastGale(
    'The Last Gale',
    1,
    [
      '#####################',
      '#########.#.#########',
      '#########.#.#########',
      '########2.#.2########',
      '##....N..SPi..N....##',
      '##.#..###0#0###..#.##',
      '##.#..#.#####.#..#Y##',
      '##.####.#####.####.##',
      '##.2###.####2.###2.##',
      '##.....i..#..j.....##',
      '#######0#.#.#0#######',
      '#########.#.#########',
      '#########.#.#########',
      '#########v#v#########',
    ],
    seed: 17,
    slots: 8,
    sandFill: 0.96,
  ),
  // Lodestone. j is a striped magnet, i a wet magnet, o plain iron.
  // See Lodestone.label for fixed cells. : and ; sense opposite passes.
  throughStone(
    'Through Stone',
    1,
    [
      '###########',
      '###.##..###',
      '###.##..###',
      '###.##..###',
      '##.j.Pjj..>',
      '##.06#60###',
      '##.########',
      '##v########',
    ],
    seed: 17,
    slots: 1,
  ),
  twoTeeth(
    'Two Teeth',
    0,
    [
      '########',
      '###.####',
      '###.####',
      '##2.####',
      '#2Pj...#',
      '###0##.#',
      '######v#',
    ],
    seed: 17,
    slots: 2,
  ),
  featherweight(
    'Featherweight',
    1,
    [
      '#####3####',
      '##..#.####',
      '##..#.####',
      '##..#.####',
      '<.jjPo..##',
      '##06#8#.##',
      '#######v##',
    ],
    seed: 17,
    slots: 1,
  ),
  redEnds(
    'Red Ends',
    0,
    [
      '####33####',
      '####..####',
      '####..####',
      '####..####',
      '#2P.oo...>',
      '####8#####',
      '##########',
    ],
    seed: 17,
    slots: 3,
  ),
  ironBallast(
    'Iron Ballast',
    1,
    [
      '#####3####',
      '###.#.####',
      '###.#.####',
      '###.#.####',
      '<..iPo...>',
      '###0#8####',
      '##########',
    ],
    seed: 17,
    slots: 2,
  ),
  acrossTheSeam(
    'Across the Seam',
    0,
    [
      '#########',
      '##.###.##',
      '##.###.##',
      '##.2#2.##',
      '<.j.P.j.>',
      '##06#60##',
      '#########',
    ],
    seed: 17,
    slots: 1,
  ),
  wedge(
    'The Wedge',
    0,
    [
      '##########',
      '###.##.###',
      '###.##.###',
      '##2.##.###',
      '##Pj..j..#',
      '###0##0#.#',
      '########v#',
    ],
    seed: 17,
    slots: 3,
  ),
  overhead(
    'Overhead',
    0,
    [
      '#######',
      '###.###',
      '###.###',
      '#2#.###',
      '#P.j..#',
      '##60#.#',
      '#####.#',
      '#####v#',
    ],
    seed: 17,
    slots: 2,
  ),
  runout(
    'Runout',
    1,
    [
      '##########',
      '#####.####',
      '#####.####',
      '###...####',
      '###.Pi...>',
      '#####0####',
      '##########',
    ],
    seed: 17,
    slots: 4,
  ),
  twinGalleries(
    'Twin Galleries',
    0,
    [
      '###########',
      '#######.###',
      '#######.###',
      '###.#2#.###',
      '<..j.P.j..>',
      '###06#60###',
      '###########',
    ],
    seed: 17,
    slots: 4,
  ),
  heartwood(
    'Heartwood',
    1,
    [
      '##3####',
      '##.####',
      '##.####',
      '#8.####',
      '#Po...>',
      '#######',
      '#######',
    ],
    seed: 17,
    slots: 2,
  ),
  rainSeed(
    'Rain Seed',
    1,
    [
      '##########',
      '###.#.####',
      '###.#.####',
      '###.#.####',
      '<..iPi..##',
      '###0#0#.##',
      '#######v##',
    ],
    seed: 17,
    slots: 2,
  ),
  fullShell(
    'Full Shell',
    0,
    [
      '#######',
      '####.##',
      '####.##',
      '####.#2',
      '<...jP#',
      '####0##',
      '#######',
    ],
    seed: 17,
    slots: 1,
  ),
  borrowedLift(
    'Borrowed Lift',
    0,
    [
      '###3####',
      '###.####',
      '###.####',
      '###.8###',
      '<..o.P2#',
      '########',
      '########',
    ],
    seed: 17,
    slots: 2,
  ),
  waxwing(
    'Waxwing',
    0,
    [
      '###########',
      '###.##.####',
      '###.##.####',
      '###.22.####',
      '<..i.Pi...>',
      '###06#0####',
      '###########',
    ],
    seed: 17,
    slots: 3,
  ),
  twoMouths(
    'Two Mouths',
    1,
    [
      '#########',
      '##.##.###',
      '##.##.###',
      '##.#2.###',
      '#Pi..j..>',
      '##0##0###',
      '#########',
    ],
    seed: 17,
    slots: 4,
  ),
  rootLoop(
    'Root Loop',
    0,
    [
      '##########',
      '#####.####',
      '###2#.####',
      '###...####',
      '###.Pj...>',
      '####20####',
      '##########',
    ],
    seed: 17,
    slots: 4,
  ),
  splitBark(
    'Split Bark',
    0,
    [
      '##########',
      '###.##.###',
      '###.##.###',
      '###.2#.###',
      '<..i..jP2#',
      '###0##0###',
      '##########',
    ],
    seed: 17,
    slots: 6,
  ),
  graft(
    'The Graft',
    0,
    [
      '###########',
      '###.###.###',
      '###:###.###',
      '#2#.###.###',
      '##Pi...j..>',
      '###0###4###',
      '###########',
    ],
    seed: 17,
    slots: 4,
  ),
  crownFork(
    'Crown Fork',
    0,
    [
      '###########',
      '###.###.###',
      '###.###.###',
      '###:#2#:###',
      '<..j.P.j..>',
      '###06#60###',
      '###########',
    ],
    seed: 17,
    slots: 4,
  ),
  fallingStar(
    'Falling Star',
    1,
    [
      '#############',
      '##.#.#.#.####',
      '##.#.#.#.####',
      '##.#;#:#.####',
      '<.j.jPj.j...>',
      '##5#0#0#4####',
      '#############',
    ],
    seed: 17,
    slots: 3,
  ),
  brokenRing(
    'Broken Ring',
    0,
    [
      '###########',
      '##.#.#.####',
      '##.#.#.####',
      '##.#:#.####',
      '<.j.jPi...>',
      '##4#020####',
      '###########',
    ],
    seed: 17,
    slots: 3,
  ),
  backstroke(
    'Backstroke',
    0,
    [
      '##########',
      '###.##.###',
      '###.##.###',
      '###;##.###',
      '#2Pj..j..>',
      '###0##5###',
      '##########',
    ],
    seed: 17,
    slots: 2,
  ),
  farBank(
    'Far Bank',
    0,
    [
      '##############',
      '###.##.###.###',
      '###.##.###.###',
      '###.#2:###.###',
      '#2Pi..j...j..>',
      '###0##0###4###',
      '##############',
    ],
    seed: 17,
    slots: 4,
  ),
  softLanding(
    'Soft Landing',
    1,
    [
      '######3####',
      '##.###.####',
      '##.###.####',
      '##:#78.####',
      '#Pj...o...>',
      '##0########',
      '###########',
    ],
    seed: 17,
    slots: 6,
  ),
  breakaway(
    'Breakaway',
    0,
    [
      '#############',
      '###.##.##.###',
      '###.##.##.###',
      '###.7#.##:###',
      '<..i..j..iP2#',
      '###0##4##0###',
      '#############',
    ],
    seed: 17,
    slots: 6,
  ),
  oldFooting(
    'Old Footing',
    0,
    [
      '##########',
      '#####.####',
      '###2#.####',
      '###..:####',
      '###.Pj...#',
      '####20##.#',
      '########.#',
      '###.####.#',
      '###.####.#',
      '###.7###.#',
      '<..i.....#',
      '###0######',
      '##########',
    ],
    seed: 17,
    slots: 6,
  ),
  narrowWindow(
    'Narrow Window',
    0,
    [
      '##############',
      '###.##.###.###',
      '###:##.###.###',
      '###.##.##7.###',
      '#2Pj..j...j..>',
      '###0##4###0###',
      '##############',
    ],
    seed: 17,
    slots: 4,
  ),
  splitPulse(
    'Split Pulse',
    0,
    [
      '##############',
      '###.###.##.###',
      '###.###.##.###',
      '###:###.#7.###',
      '#2Pj...i..j..>',
      '###0###4##0###',
      '##############',
    ],
    seed: 17,
    slots: 6,
  ),
  fault(
    'The Fault',
    0,
    [
      '#################',
      '###.##.###.##.###',
      '###.##.###.##.###',
      '###.##;#2#;##.###',
      '<..i..j.P.j..i..>',
      '###5##06#60##5###',
      '#################',
    ],
    seed: 17,
    slots: 6,
  ),
  copperTwin(
    'Copper Twin',
    0,
    [
      '############',
      '######.#####',
      '######.#####',
      '#####2.#####',
      '#PN...i....>',
      '###..#0#####',
      '############',
    ],
    seed: 17,
    slots: 4,
  ),
  blindShaft(
    'Blind Shaft',
    0,
    [
      '#########',
      '###.#####',
      '###:#####',
      '###.#####',
      '#2Pj....#',
      '###0##.##',
      '######.##',
      '###.##.##',
      '###.##.##',
      '###.#7.##',
      '<..j...##',
      '###0#####',
      '#########',
    ],
    seed: 17,
    slots: 4,
  ),
  longSlide(
    'Long Slide',
    0,
    [
      '###########',
      '###.##.####',
      '###.##.####',
      '###:##.####',
      '#2Pj..j...#',
      '###0##4#.##',
      '########.##',
      '###.####.##',
      '###.####.##',
      '###.7###.##',
      '<..j.....##',
      '###0#######',
      '###########',
    ],
    seed: 17,
    slots: 4,
  ),
  heavyRain(
    'Heavy Rain',
    0,
    [
      '############',
      '###.##.#####',
      '###.##.#####',
      '###:##.#####',
      '#2Pi..j....#',
      '###0##4#.###',
      '########Y###',
      '###.####.###',
      '###.####.###',
      '###.7###.###',
      '<..j.....###',
      '###0########',
      '############',
    ],
    seed: 17,
    slots: 6,
  ),
  emptyHusk(
    'The Empty Husk',
    1,
    [
      '###########',
      '##.##.#####',
      '##.##.#####',
      '##:##.#####',
      '#Pi..j....#',
      '##0##4##.##',
      '########.##',
      '###.####.##',
      '###.####.##',
      '###.7###.##',
      '<..i.....##',
      '###0#######',
      '###########',
    ],
    seed: 17,
    slots: 6,
  ),
  switchYard(
    'Switch Yard',
    0,
    [
      '################',
      '###.##.#.##.####',
      '###.##:#:##.####',
      '###.##.2.##.####',
      '<..j..iPi..j...>',
      '###4##0#0##4####',
      '################',
    ],
    seed: 17,
    slots: 6,
  ),
  secondPass(
    'Second Pass',
    1,
    [
      '############',
      '##.#####.###',
      '##.#####.###',
      '##;#####.###',
      '#Pj..N..j..>',
      '##0###..5###',
      '############',
    ],
    seed: 17,
    slots: 3,
  ),
  falseFloor(
    'False Floor',
    1,
    [
      '#############',
      '##.##.##.####',
      '##:##.##.####',
      '##.##.#7.####',
      '#Pj..j..i...>',
      '##0##4##0####',
      '#############',
    ],
    seed: 17,
    slots: 4,
  ),
  longWayUp(
    'The Long Way Up',
    0,
    [
      '############',
      '###.##.#####',
      '###.##.#####',
      '###:##.#####',
      '#2Pi..j....#',
      '###0##4##.##',
      '#########.##',
      '###.##.##.##',
      '###.##.##.##',
      '###.2#.7#.##',
      '<..j..i...##',
      '###0##0#####',
      '############',
    ],
    seed: 17,
    slots: 6,
  ),
  twoWaysHome(
    'Two Ways Home',
    0,
    [
      '#################',
      '###.##.###.##.###',
      '###.##.###.##.###',
      '###.#2.#2#:##.###',
      '<..j..i.P.j..i..>',
      '###0##06#60##4###',
      '#################',
    ],
    seed: 17,
    slots: 6,
  ),
  acrossThePool(
    'Across the Pool',
    0,
    [
      '#############',
      '######.###.##',
      '######.###.##',
      '#####2:###.##',
      '#PN...j...j.>',
      '###..#0###4##',
      '#############',
    ],
    seed: 17,
    slots: 3,
  ),
  clearWater(
    'Clear Water',
    0,
    [
      '########',
      '###.####',
      '###.####',
      '###;####',
      '#2Pj...#',
      '###0##.#',
      '######.#',
      '#####..#',
      '#####..#',
      '#####..#',
      '<....j.#',
      '#####5##',
      '########',
    ],
    seed: 17,
    slots: 3,
  ),
  warmSpan(
    'Warm Span',
    1,
    [
      '############',
      '##.##.##.###',
      '##.##.##.###',
      '##.#2:##.###',
      '#Pi..j..j..>',
      '##0##0##4###',
      '############',
    ],
    seed: 17,
    slots: 3,
  ),
  floodLine(
    'Flood Line',
    1,
    [
      '#############',
      '##.######.###',
      '##.######.###',
      '##:#####7.###',
      '#Pj..N...i..>',
      '##0###..#0###',
      '#############',
    ],
    seed: 17,
    slots: 4,
  ),
  saltTongue(
    'Salt Tongue',
    0,
    [
      '################',
      '###.##.##.##.###',
      '###.##.##.##.###',
      '###:##.#7.#2.###',
      '#2Pj..i..j..i..>',
      '###0##4##0##0###',
      '################',
    ],
    seed: 17,
    slots: 6,
  ),
  lastPin(
    'The Last Pin',
    0,
    [
      '############',
      '###.##.#####',
      '###.##.#####',
      '###:##.#####',
      '#2Pi..j....#',
      '###0##4##.##',
      '#########.##',
      '###.#####.##',
      '###.#####.##',
      '###.7####.##',
      '<..i......##',
      '###0########',
      '############',
    ],
    seed: 17,
    slots: 6,
  ),
  iceSeat(
    'Ice Seat',
    0,
    [
      '############',
      '###.##.#####',
      '###.##.#####',
      '###:##.#####',
      '#2Pi..j....#',
      '###0##4##.##',
      '#########.##',
      '###.##.##.##',
      '###.##.##.##',
      '###.2#.7#.##',
      '<..i..j...##',
      '###0##0#####',
      '############',
    ],
    seed: 17,
    slots: 8,
  ),
  underpass(
    'The Underpass',
    0,
    [
      '############',
      '###.##.#####',
      '###.##.#####',
      '###:##.#####',
      '#2Pj..i....#',
      '###0##4##.##',
      '#########Y##',
      '###.##.##.##',
      '###.##.##.##',
      '###.2#.7#.##',
      '<..i..j...##',
      '###0##0#####',
      '############',
    ],
    seed: 17,
    slots: 8,
  ),
  bellRope(
    'The Bell Rope',
    0,
    [
      '#############',
      '###.#########',
      '#2#:#########',
      '#.Pj......###',
      '###0#####.###',
      '#########Y###',
      '#########.###',
      '##.....N..###',
      '##.##..######',
      '##.##########',
      '##.####.#####',
      '##.###7.#####',
      '##.....i....>',
      '#######0#####',
      '#############',
    ],
    seed: 17,
    slots: 8,
  ),
  lastAnchor(
    'The Last Anchor',
    1,
    [
      '###################',
      '########.#.########',
      '########:#:########',
      '########.#.########',
      '##....N.jPj.N....##',
      '##.#..##0#0##..#.##',
      '##.#############Y##',
      '##.####.###.####.##',
      '##.####.###.####.##',
      '##.###7.###.7###.##',
      '##.....i.#.i.....##',
      '#######0.#.0#######',
      '########v#v########',
    ],
    seed: 17,
    slots: 8,
  );

  const Level(
    this.title,
    this.startingHeat,
    this.grid, {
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
  Map<(int, int), double> get banks =>
      frost || spark ? const {} : containerWalls(grid);
  final String title;
  final int startingHeat, ironHeat, lavaHeat;
  final double sandFill, salinity;
  final List<String> grid;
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
  static const coldCapacity = 8;
  int get capacity => gale || lodestone
      ? 1
      : frost
      ? coldCapacity
      : spark
      ? startingHeat + 1
      : startingHeat;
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
    spillway ||
    undercroft ||
    conservatory ||
    thinGlass ||
    firstLight ||
    corkLift ||
    interval ||
    drawbridge ||
    elbow ||
    lastGrain ||
    cathedral ||
    borrowedFire ||
    openCircuit ||
    inSeries => 2,
    longFuse ||
    narrowLanding ||
    skatingHall ||
    otherDiamond ||
    cistern ||
    heatThief ||
    afterthought ||
    thirstyBanks ||
    tap => 3,
    shelter => 2,
    competingSupply ||
    theLoom ||
    brineLock ||
    saltMarsh ||
    twinFalls ||
    thinNeck ||
    coldStorage ||
    kilnMouth ||
    twoWells ||
    ballast ||
    slipstream ||
    firstWash ||
    saltWheel ||
    whiteMortar ||
    catchBasin ||
    hotCoals ||
    fourthBeat ||
    wetFuse ||
    chimney ||
    plug ||
    rainRoom ||
    thawLine ||
    drip ||
    copperTree ||
    wrongBank ||
    kickoff ||
    drySpan ||
    leak ||
    siphon ||
    frozenSill ||
    foundry ||
    coldShoulder ||
    firebreak ||
    counterweight ||
    firstDraw ||
    lowTide ||
    shuttle ||
    overTheCrest ||
    copperFork ||
    coldSpark ||
    breakwater ||
    undertow ||
    iceRaft ||
    firstRime ||
    foothold ||
    letItSink ||
    tradingPlaces ||
    shortPool ||
    buoyancy ||
    shallows ||
    crossCurrent ||
    hotSpring ||
    twinBells ||
    theKeel ||
    saltLine ||
    splitPan ||
    doubleWash ||
    motherLiquor ||
    firstDrops ||
    rainShadow ||
    highWater ||
    calving ||
    icefall ||
    fireTongue ||
    cinderLake ||
    afterglow ||
    lastCrossing ||
    steelReturn ||
    firstContact ||
    falseTwin ||
    handoff => 4,
    flue ||
    emberStair ||
    threeChimneys ||
    hopper ||
    returnFlame ||
    bankedFire ||
    longBurn ||
    drawIn ||
    roundAgain => 5,
    dryWell || fork || followThrough || inTheLee => 6,
    shortBranch || priority || crosswind || eyeOfTheStorm || quietBeat => 7,
    passingContact || breakBeforeMake => 8,
    theRelay => 9,
    pump => 10,
    rekindling => 11,
    pendulum => 12,
    buriedLine => 4,
    glassHook => 2,
    softStop => 2,
    secondSkin => 2,
    emptyShell => 4,
    slowLane => 8,
    lowFlame => 3,
    hotWire => 4,
    returnSpan => 5,
    silverSeam => 7,
    seaFan => 2,
    twinPools => 2,
    reefCrest => 4,
    saltLace => 4,
    ebbLine => 8,
    slackWater => 6,
    backwash => 7,
    rainFork => 9,
    undertowReef => 4,
    twoTides => 8,
    oilSlick => 5,
    highBell => 2,
    ballastBell => 2,
    saltPin => 4,
    twinVaults => 4,
    turnstile => 2,
    ebbReturn => 7,
    cutLoose => 6,
    lastSpark => 8,
    theExchange => 7,
    firstBreath => 2,
    airPocket => 4,
    crossDraft => 2,
    wetHusk => 4,
    seedExchange => 4,
    shortGust => 2,
    ballastReturn => 6,
    catchTheGust => 6,
    twinLift => 5,
    splitSky => 6,
    pipeMouth => 2,
    borrowedBreath => 4,
    highRegister => 2,
    counterflow => 6,
    echoChamber => 4,
    rainOrgan => 8,
    upperGallery => 8,
    thirdStop => 8,
    offBeat => 6,
    fullChorus => 6,
    sandLift => 6,
    stoneSkip => 6,
    dustLine => 4,
    windStair => 7,
    stoneSieve => 10,
    dryBank => 9,
    reverseDrift => 9,
    sandglass => 8,
    brakeDust => 8,
    duneDivide => 9,
    corkSpire => 7,
    twoSpeeds => 6,
    thePlummet => 8,
    tightWeave => 9,
    crossStitch => 9,
    underPressure => 10,
    highShelf => 6,
    needleEye => 7,
    crosswindCut => 10,
    forkedSpire => 9,
    rainScreen => 6,
    theDownpour => 6,
    windfall => 6,
    stoneOrchard => 6,
    overUnder => 10,
    rainshadow => 10,
    threeBends => 14,
    theLastLedge => 13,
    stormLadder => 13,
    theLastGale => 12,
    throughStone => 2,
    twoTeeth => 2,
    featherweight => 2,
    overhead => 2,
    ironBallast => 2,
    acrossTheSeam => 2,
    wedge => 5,
    redEnds => 4,
    runout => 4,
    twinGalleries => 2,
    heartwood => 2,
    rainSeed => 4,
    fullShell => 2,
    waxwing => 4,
    borrowedLift => 2,
    twoMouths => 6,
    rootLoop => 4,
    splitBark => 7,
    graft => 4,
    crownFork => 2,
    fallingStar => 2,
    brokenRing => 4,
    backstroke => 4,
    farBank => 7,
    softLanding => 5,
    breakaway => 7,
    oldFooting => 8,
    narrowWindow => 5,
    splitPulse => 7,
    fault => 4,
    copperTwin => 6,
    longSlide => 6,
    blindShaft => 5,
    heavyRain => 9,
    emptyHusk => 8,
    switchYard => 6,
    secondPass => 4,
    falseFloor => 6,
    longWayUp => 9,
    twoWaysHome => 4,
    acrossThePool => 4,
    clearWater => 4,
    warmSpan => 6,
    floodLine => 8,
    saltTongue => 7,
    lastPin => 9,
    iceSeat => 9,
    underpass => 12,
    bellRope => 13,
    lastAnchor => 11,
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
    twinBells,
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
    highWater,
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
  int get exitLeft => grid.first.indexOf(RegExp('[BG.]'));
  int get exitRight => grid.first.lastIndexOf(RegExp('[BG.]')) + 1;
}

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
    Property.conductive => 'Conductive',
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
    PhysicalAction.push => 'Push',
    PhysicalAction.pull => 'Pull',
    PhysicalAction.pickUp => 'Pick up',
    PhysicalAction.drop => 'Drop',
    PhysicalAction a => 'Wait ${a.beats}',
  };
}

extension PhysicalHint on PhysicalAction {
  String explanationFor(NibForm form) =>
      form == NibForm.spark &&
          (this == PhysicalAction.push || this == PhysicalAction.pull)
      ? 'Loose by default. Bolt for conductors. Heavy includes walls and heavy pieces.'
      : explanation;

  String get explanation => switch (this) {
    PhysicalAction.push => 'Push off a face or deflect a falling object.',
    PhysicalAction.pull =>
      'Pull a loose object closer or brake against a wall.',
    PhysicalAction.pickUp => 'Scoop up to ¼. Carry up to ½ mass and ½ volume.',
    PhysicalAction.drop =>
      'Release at Nib’s velocity. Sand and braids wait for Nib to pass.',
    _ => 'Pause casting for ${beats * 200} ms. Nib keeps moving.',
  };
}

extension InscriptionLabel on Inscription {
  String get label {
    if (isEmpty) return 'Empty slot';
    if (parts?.action case PhysicalAction action) {
      return [
        action.label,
        if (parts?.target case final target?) target.label,
        if (action.needsReach) reach.reachLabel,
      ].join(' · ');
    }
    final target = parts?.target;
    if (target == null || reach == Spell.empty) return 'Unreadable';
    final from = parts!.source;
    final endpoints = from == null
        ? target.label
        : '${from.label} → ${target.label}';
    return '${parts!.action!.label} · $endpoints · ${reach.reachLabel}';
  }
}

const transferDistance = '${Rule.transferRange} cells';

const transferAheadHint =
    'Ahead turns with Nib. Line up the source and target in the next $transferDistance or on opposite sides of Nib.';

const transferArrowHint =
    'Follow the arrow from source to target in $transferDistance ahead of Nib, or from one neighbour across Nib to the other.';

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

const timberMass = 42.0;

/// Decode the board once. Only physical quantities and geometry are passed
/// to the simulation. Names and artwork remain on the room side.
class Attempt extends HeatEngine {
  factory Attempt(Level level, [List<Inscription>? glyphs]) {
    final grid = level.grid;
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
            if (level.frost && tile != 'u') {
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
                  sea: level.frost,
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
    return Attempt._(level, art, x, y, sources, marks, [
      for (final mark in marks) mark.compile(),
    ]);
  }

  Attempt._(
    this.level,
    this.art,
    double x,
    double y,
    List<HeatSource> sources,
    this.marks,
    this.instructions,
  ) : super(
        x: x,
        y: y,
        sources: sources,
        program: instructions.whereType<Rule>().toList(),
        startingHeat: level.startingHeat,
        frost: level.frost,
        capacity: level.capacity,
        outlets: level.outlets,
        slip: {
          for (final (y, line) in level.grid.indexed)
            for (var x = 0; x < line.length; x++)
              if (line[x] == 'Z') (x, y): .14,
        },
        exitLeft: level.exitLeft,
        exitRight: level.exitRight,
        walls: [
          for (final row in level.grid)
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
          for (final (y, row) in level.grid.indexed)
            for (var x = 0; x < row.length; x++)
              if (level.spark ? row[x] == 'G' : socketTiles.contains(row[x]))
                (x, y),
        },
        banks: level.banks,
      ) {
    validateLayout(level.title);
  }

  @override
  late final Lodestone? magnet = level.lodestone
      ? Lodestone(this, level.grid)
      : null;
  @override
  late final Gale? gale = level.gale ? Gale(this, level.grid) : null;

  @override
  late final Circuit? circuit = level.spark
      ? Circuit(this, level.grid, gusts: level.gusts)
      : null;

  @override
  void advance() {
    // A manual step can also reveal a live result held during playback.
    if (_heldFailure != null && !_deferLoops) {
      outcome = _heldFailure;
      _heldFailure = null;
      return;
    }
    if (step == 0 && checkRelease()) return;
    if (outcome != null) return;
    super.advance();
    _events.observe(this);
    // A proven loop can keep moving while the player watches it repeat.
    if (_deferLoops && outcome == Outcome.loop) {
      _heldFailure = outcome;
      outcome = null;
    }
  }

  final _events = _StarEvents();
  final Level level;
  // An edit creates a new attempt. Pausing and resuming the same timeline
  // can reuse the pending or completed forecast.
  late final Future<FailureForecast?> forecast = forecastFailure(this)
      .then((result) => _prediction = result);
  FailureForecast? _prediction;
  Outcome? _heldFailure;
  bool _deferLoops = false;
  Duration _played = Duration.zero;

  // Count only active playback, independent of speed. Keep the clock on the
  // attempt so leaving and reopening a paused room preserves the delay.
  void playFrame(
    Duration elapsed,
    Duration minimumPlayback,
    void Function() simulate,
  ) {
    _played += elapsed;
    final waiting = _played < minimumPlayback;
    if (_heldFailure != null) {
      if (!waiting) {
        advance();
        return;
      }
      if (_heldFailure != Outcome.loop) return;
    }

    _deferLoops = waiting;
    try {
      simulate();
    } finally {
      _deferLoops = false;
    }
    if (waiting) {
      if (outcome != null && outcome != Outcome.escaped) {
        _heldFailure = outcome;
        outcome = null;
      }
      return;
    }
    final result = _prediction;
    // Show ice rising to Nib in real time, including the last contact.
    if (outcome != null ||
        result == null ||
        result.reason == StallReason.frozen) {
      return;
    }
    // Never skip a future cast. Leave a full beat for the final pulse.
    if (result.lastCastStep == 0 ||
        step >= result.lastCastStep + HeatEngine.beat) {
      _stopAtForecast(result);
    }
  }

  Property? _forecastProperty;
  Property? get blockedProperty => _forecastProperty ?? blockedBy?.property;

  // A barrier can thaw before the predicted failure. Preserve its future
  // property for the explanation without changing the material on screen.
  void _stopAtForecast(FailureForecast result) {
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
  List<String> get grid => level.grid;
  final List<Inscription> marks;
  // Each slot owns a distinct rule, even when two glyphs read identically.
  final List<Rule?> instructions;
  Spell get spell => marks.first.reach;
  bool isCopper(HeatSource source) =>
      !source.isLava && level.grid[source.initialRow][source.column] == 'K';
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
