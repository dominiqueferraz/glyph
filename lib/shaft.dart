import 'engine.dart';
import 'inscription.dart';

export 'engine.dart';
export 'inscription.dart';

enum Level {
  firstLight('First Light', 24, [
    '#BBB#',
    '#...#',
    '...##',
    '...##',
    '...##',
    '#...#',
    '#....',
    '##P.#',
  ], seed: 17),
  siphon('The Siphon', 64, [
    '####GG',
    '####..',
    '#..##.',
    '#...#.',
    'P.###.',
    '....#.',
    '....#.',
    'LL#WWW',
  ], seed: 83);

  const Level(this.title, this.startingHeat, this.grid, {required this.seed});
  final String title;
  final int startingHeat;
  final List<String> grid;
  final int seed;
  int get capacity => startingHeat;
  int get slotCount => this == firstLight ? 1 : 2;
  int get exitLeft => grid.first.indexOf(RegExp('[BG]'));
  int get exitRight => grid.first.lastIndexOf(RegExp('[BG]')) + 1;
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

enum Appearance { timber, water, glass }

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
            sources.add(HeatSource(col, row, supply: 30));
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
          case 'W':
            art[Body(
                  col,
                  row,
                  property: Property.liquid,
                  warmup: 4,
                  heatLimit: 20,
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
            [for (final cell in row.split('')) cell == '#' || cell == 'L'],
        ],
        bodies: art.keys.toList(),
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
  late final fuel = bodies.where((b) => art[b] == Appearance.timber).toList();
  late final panes = bodies.where((b) => art[b] == Appearance.glass).toList();
  late final waters = bodies.where((b) => art[b] == Appearance.water).toList();
}
