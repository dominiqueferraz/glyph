import 'engine.dart';
import 'inscription.dart';

export 'engine.dart';
export 'inscription.dart';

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
  siphon(
    'The Siphon',
    64,
    [
      '####GG',
      '####..',
      '#..##.',
      '#...#.',
      'P.###.',
      '....#.',
      '.LL.#.',
      '###WWW',
    ],
    seed: 83,
    slotCount: 2,
  ),
  frozenSill(
    'The Frozen Sill',
    52,
    [
      '####.#',
      '###..#',
      '###.##',
      '#.#.##',
      'L.#.##',
      'LP#.##',
      '#IWW##',
      '######',
    ],
    seed: 83,
    slotCount: 2,
    hint: 'Ice melts into water',
  ),
  otherDiamond(
    'The Other Diamond',
    42,
    ['###.#', '##..#', '#...#', '#....', '#....', '#...G', '#__IP', '####L'],
    seed: 17,
    hint: 'Ice and glass both melt',
  ),
  foundry(
    'The Foundry',
    34,
    ['####.', '###..', '###.#', '###G#', '#...#', '#B.H#', '#PHF#'],
    seed: 83,
    slotCount: 2,
    hint: 'Hot iron can give heat',
  ),
  coldShoulder(
    'Cold Shoulder',
    52,
    ['#.###', '#...#', '#..##', '#...#', '#.F##', '#.BF#', '#BP.#', '#####'],
    seed: 17,
    slotCount: 2,
    hint: 'Cold iron draws heat',
  ),
  longFuse(
    'The Long Fuse',
    35,
    ['###.#', '#...#', '#..##', '#...#', '##.G#', '##B.#', '#RR.#', '##RP#'],
    seed: 83,
    hint: 'Fire climbs rope. Loose ends fall.',
  ),
  cistern(
    'The Cistern',
    56,
    ['#####.', '#####.', '##RP#.', '##RB#.', '##R.#.', '##R.#.', 'WWBsss'],
    seed: 17,
    slotCount: 2,
    hint: 'Timber holds back water',
  ),
  thirstyBanks(
    'The Thirsty Banks',
    50,
    ['####.', '####.', '###..', '###B#', '#.#.#', '#P#.#', 'MWWWM'],
    seed: 83,
    slotCount: 2,
    hint: 'Dry moss drinks from the pool',
  ),
  firebreak(
    'The Firebreak',
    12,
    ['###.#', '##..#', '#...#', '#..##', '#..G#', '##B.L', '#RDPL', '#####'],
    seed: 17,
    hint: 'Wet moss must dry to burn',
  ),
  heatThief(
    'The Heat Thief',
    50,
    ['#####.', '#####.', '#####.', '###.#.', '##PB#.', '##H.#.', 'WWIsss'],
    seed: 83,
    slotCount: 2,
    hint: 'Warm iron can melt ice',
  ),
  threeChimneys(
    'Three Chimneys',
    38,
    [
      '.#.#.#',
      '.#.#.#',
      '.#.#..',
      '.#.#..',
      '.#.#.#',
      '.#G#.#',
      'BRPI__',
      '##L###',
    ],
    seed: 17,
    hint: 'Which chimney will open first?',
  );

  const Level(
    this.title,
    this.startingHeat,
    this.grid, {
    required this.seed,
    this.slotCount = 1,
    this.hint,
  });
  final String title;
  final int startingHeat;
  final List<String> grid;
  final int seed;
  int get capacity => startingHeat;
  final int slotCount;
  final String? hint;
  int get exitLeft => grid.first.indexOf(RegExp('[BG.]'));
  int get exitRight => grid.first.lastIndexOf(RegExp('[BG.]')) + 1;
}

extension PropertyLabel on Property {
  String get label => switch (this) {
    Property.flammable => 'Flammable',
    Property.liquid => 'Liquid',
    Property.meltable => 'Meltable',
    Property.hot => 'Hot',
    Property.wet => 'Wet',
  };
}

extension ActionLabel on HeatAction {
  String get label => switch (this) {
    HeatAction.give => 'Give heat',
    HeatAction.take => 'Take heat',
    HeatAction.transfer => 'Transfer heat',
  };
}

extension InscriptionLabel on Inscription {
  String get label {
    if (isEmpty) return 'Empty slot';
    final target = parts?.target;
    if (target == null || reach == Spell.empty) return 'Unreadable';
    final from = parts!.source;
    final endpoints = from == null
        ? target.label
        : '${from.label} → ${target.label}';
    return '${parts!.action!.label} · $endpoints · ${reach.reachLabel}';
  }
}

extension SpellLabel on Spell {
  String get reachLabel => switch (this) {
    Spell.ahead => 'Ahead',
    Spell.nearby => 'Nearby',
    Spell.empty => 'Reach',
  };
}

enum Appearance { timber, water, glass, rope, moss, ice }

const timberMass = 42.0;

/// Decode the board once. Only physical quantities and geometry are passed
/// to the simulation. Names and artwork remain on the room side.
class Attempt extends HeatEngine {
  factory Attempt(Level level, [List<Inscription>? glyphs]) {
    final marks = List<Inscription>.unmodifiable(
      glyphs ?? List.filled(level.slotCount, const Inscription.empty()),
    );
    if (marks.length != level.slotCount) {
      throw ArgumentError('Expected ${level.slotCount} glyphs');
    }
    final art = <Body, Appearance>{};
    final sources = <HeatSource>[];
    late double x, y;
    for (final (row, line) in level.grid.indexed) {
      for (var col = 0; col < line.length; col++) {
        switch (line[col]) {
          case 'P':
            x = col + .5;
            y = row + .5;
          case 'L':
            sources.add(HeatSource.lava(col, row, supply: 30));
          case 'H' || 'F':
            sources.add(
              HeatSource(
                col,
                row,
                supply: 28,
                initial: line[col] == 'H' ? 28 : 0,
                conductivity: 2,
              ),
            );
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
                  mass: 3,
                )] =
                Appearance.glass;
          case 'W' || 's' || '_':
            art[Body(
                  col,
                  row,
                  property: Property.liquid,
                  warmup: 4,
                  heatLimit: 20,
                  missing: switch (line[col]) {
                    's' => 16 * quanta * 2 ~/ 3,
                    '_' => 16 * quanta,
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
        exitLeft: level.exitLeft,
        exitRight: level.exitRight,
        walls: [
          for (final row in level.grid)
            [for (final cell in row.split('')) '#HF'.contains(cell)],
        ],
        bodies: art.keys.toList(),
        checkSupports: true,
      );

  @override
  void advance() {
    if (step == 0 && checkRelease()) return;
    super.advance();
  }

  final Level level;
  final Map<Body, Appearance> art;
  List<String> get grid => level.grid;
  final List<Inscription> marks;
  // Each slot owns a distinct rule, even when two glyphs read identically.
  final List<Rule?> instructions;
  Spell get spell => marks.first.reach;
  bool isIron(HeatSource source) => !source.isLava;
  late final fuel = bodies.where((b) => art[b] == Appearance.timber).toList();
  late final panes = bodies.where((b) => art[b] == Appearance.glass).toList();
  Iterable<Body> get waterCells =>
      bodies.where((b) => b.property == Property.liquid);
  List<Body> get waters => waterCells.toList();
  Appearance appearance(Body b) =>
      b.property == Property.liquid ? Appearance.water : art[b]!;
}
