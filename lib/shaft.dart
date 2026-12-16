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
  otherDiamond('The Other Diamond', 39, [
    '###.#',
    '###B#',
    '#...#',
    '#....',
    '#....',
    '#...G',
    '#__IP',
    '####L',
  ], seed: 17),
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
    ironHeat: 22,
  ),
  threeChimneys('Three Chimneys', 37, [
    '.#.#B#',
    '.#B#B#',
    'G#.#.#',
    '.#G#G#',
    '.#.#.#',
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
  kickoff('The Kickoff', 15, [
    '#######',
    '####..>',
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
    '#_IA..###',
    '#####..##',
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
      '######.>',
      '##.P.B.#',
      '##WQA#C#',
      '###_.#W#',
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
      '####..####',
      '<...B#####',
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
      '###.I_N.>',
      '###.KKT##',
      '###.#####',
      '###.#####',
      '###.QC.##',
      '###.WWW##',
      '###.#####',
      '###v#####',
    ],
    seed: 17,
    slots: 6,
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
      '###B###',
      '###Y###',
      '##.P..#',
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
      '####BC..>',
      '###.PWWQ#',
      '###Y###y#',
      '###..##.#',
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
      '#####y###',
      '#####B###',
      '####.P..#',
      '####IA###',
      '#####.###',
      '#####v###',
    ],
    seed: 17,
    slots: 6,
  ),
  drip(
    'The Drip',
    28,
    [
      '########',
      '#####QW#',
      '####.P##',
      '<...AY##',
      '#####.##',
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
      '####YA####',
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
    ['##########', '####..####', '<..A.PB..>', '###JJI####', '##########'],
    seed: 83,
    slots: 6,
  ),
  wrongBank(
    'The Wrong Bank',
    26,
    [
      '###^####',
      '###.####',
      '###.####',
      '###YJJ##',
      '<.APIJ##',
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
      '##L.PB..>',
      '###IAI###',
      '###K.K###',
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
      '##.#####',
      '##.#####',
      '##G#####',
      '##P..###',
      '##YJ.###',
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
    ['#########', 'H########', 'HK..PGX.>', '#########'],
    seed: 17,
    slots: 6,
    ironHeat: 23,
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
      '##BO###',
      '###.###',
      '###H###',
      '#######',
    ],
    seed: 17,
    slots: 6,
    ironHeat: 12,
  ),
  wetFuse(
    'The Wet Fuse',
    9,
    [
      '#########',
      'H########',
      'HK..PGXW#',
      '######A##',
      '######.##',
      '######v##',
    ],
    seed: 17,
    slots: 6,
  ),
  fork(
    'The Fork',
    9,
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
      'H..PGM.##',
      '####IX.##',
      '######A##',
      '######.##',
      '######v##',
    ],
    seed: 17,
    slots: 6,
    ironHeat: 20,
  ),
  pendulum(
    'The Pendulum',
    11,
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
    11,
    [
      '######^##',
      '####S#BO#',
      '####S#.##',
      '##..N..H#',
      '##..S####',
      '##G######',
      '##P######',
      '#BO######',
      '##.######',
      '##H######',
      '#########',
    ],
    seed: 17,
    slots: 8,
    ironHeat: 8,
  );

  const Level(
    this.title,
    this.startingHeat,
    this.grid, {
    required this.seed,
    this.ironHeat = 28,
    this.sandFill = .6,
    this.slots = 4,
  });
  Map<(int, int), double> get banks => containerWalls(grid);
  final String title;
  final int startingHeat, ironHeat;
  final double sandFill;
  final List<String> grid;
  final int seed;
  int get capacity => startingHeat;
  final int slots;
  int get slotCount => this == kindling || this == thinGlass ? 1 : slots;
  List<Outlet> get outlets => gridOutlets(grid);
  int get exitLeft => grid.first.indexOf(RegExp('[BG.]'));
  int get exitRight => grid.first.lastIndexOf(RegExp('[BG.]')) + 1;
}

List<Outlet> gridOutlets(List<String> grid) => [
  for (final (y, line) in grid.indexed)
    for (final (x, tile) in line.split('').indexed)
      if (const {'^', '<', '>', 'v'}.contains(tile))
        (
          x: x,
          y: y,
          dx: tile == '<'
              ? -1
              : tile == '>'
              ? 1
              : 0,
          dy: tile == '^'
              ? -1
              : tile == 'v'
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
    Property.saturated => 'Saturated',
    Property.absorbent => 'Absorbent',
    Property.capillary => 'Capillary',
    Property.conductive => 'Conductive',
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
  String get explanation => switch (this) {
    PhysicalAction.push => 'Push off a face or deflect a falling object.',
    PhysicalAction.pull =>
      'Pull a loose object closer or brake against a wall.',
    PhysicalAction.pickUp => 'Scoop up to ¼. Carry up to ½ mass and ½ volume.',
    PhysicalAction.drop => 'Release at Pip’s velocity. Gravity takes over.',
    _ => 'Pause casting for ${beats * 200} ms. Pip keeps moving.',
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

const transferArrowHint =
    'From Pip, follow the arrow up to $transferDistance. Source first, then target.';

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
  braid,
  wick,
  flax,
  resin,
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
        switch (line[col]) {
          case 'P':
            x = col + .5;
            y = row + .5;
          case 'K':
            sources.add(
              HeatSource(col, row, supply: 32, initial: 0, conductivity: 4),
            );
          case 'C' || 'N':
            final light = line[col] == 'C';
            art[Body(
              col,
              row,
              property: Property.loose,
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
                  property: Property.porous,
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
                  property: Property.porous,
                  heatLimit: 12,
                  poreCapacity: .125,
                  capillaryRate: 1 / 32,
                )] =
                Appearance.wick;
          case 'A' || 'Q':
            final folds = line[col] == 'A';
            art[Body(
              col,
              row,
              property: Property.porous,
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
                  heatLimit: 4,
                  mass: 1.2,
                  supportsDeposits: true,
                )] =
                Appearance.pitch;
          case 'L':
            sources.add(HeatSource.lava(col, row, supply: 30));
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
          case 'I':
            art[Body(
                  col,
                  row,
                  property: Property.meltable,
                  heatLimit: 8,
                  meltsToWater: true,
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
          case 'W' || 's' || '_':
            art[Body(
                  col,
                  row,
                  property: Property.liquid,
                  warmup: Body.waterWarmup,
                  heatLimit: Body.waterLimit,
                  missing: switch (line[col]) {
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
            [for (final cell in row.split('')) '#HFKZ'.contains(cell)],
        ],
        bodies: art.keys.toList(),
        sockets: {
          for (final (y, row) in level.grid.indexed)
            for (var x = 0; x < row.length; x++)
              if (socketTiles.contains(row[x])) (x, y),
        },
        banks: level.banks,
      ) {
    validateLayout(level.title);
  }

  @override
  void advance() {
    // A manual step can also reveal a live result held during playback.
    if (_heldFailure != null) {
      outcome = _heldFailure;
      _heldFailure = null;
      return;
    }
    if (step == 0 && checkRelease()) return;
    if (outcome != null) return;
    super.advance();
    _events.observe(this);
  }

  final _events = _StarEvents();
  final Level level;
  // An edit creates a new attempt. Pausing and resuming the same timeline
  // can reuse the pending or completed forecast.
  late final Future<FailureForecast?> forecast = forecastFailure(this)
      .then((result) => _prediction = result);
  FailureForecast? _prediction;
  Outcome? _heldFailure;
  Duration _played = Duration.zero;
  static const _minimumPlayback = Duration(seconds: 1);

  // Count only active playback, independent of speed. Keep the clock on the
  // attempt so leaving and reopening a paused room preserves the delay.
  void playFrame(Duration elapsed, void Function() simulate) {
    _played += elapsed;
    if (_heldFailure != null) {
      if (_played >= _minimumPlayback) advance();
      return;
    }

    simulate();
    if (_played < _minimumPlayback) {
      if (outcome != null && outcome != Outcome.escaped) {
        _heldFailure = outcome;
        outcome = null;
      }
      return;
    }
    final result = _prediction;
    if (outcome != null || result == null) return;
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
    if (result.barrier case final index?) blockedBy = bodies[index];
    _forecastProperty = result.property;
  }

  final Map<Body, Appearance> art;
  List<String> get grid => level.grid;
  final List<Inscription> marks;
  // Each slot owns a distinct rule, even when two glyphs read identically.
  final List<Rule?> instructions;
  Spell get spell => marks.first.reach;
  bool isCopper(HeatSource source) =>
      level.grid[source.initialRow][source.column] == 'K';
  bool isIron(HeatSource source) => !source.isLava && !isCopper(source);
  late final fuel = bodies.where((b) => art[b] == Appearance.timber).toList();
  late final panes = bodies.where((b) => art[b] == Appearance.glass).toList();
  Iterable<Body> get waterCells =>
      bodies.where((b) => b.property == Property.liquid);
  List<Body> get waters => waterCells.toList();
  Appearance appearance(Body b) =>
      b.property == Property.liquid ? Appearance.water : art[b]!;
}
