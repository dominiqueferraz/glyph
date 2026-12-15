import 'package:flutter/foundation.dart'
    show compute, debugPrint, visibleForTesting;

import 'containment.dart';
import 'engine.dart';
import 'inscription.dart';

export 'engine.dart';
export 'inscription.dart';

part 'forecast.dart';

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
    [
      '####.#',
      '####..',
      '#####.',
      '###.#.',
      '##PG#.',
      '##H.#.',
      'WWIsss',
    ],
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
  ], seed: 17);

  const Level(
    this.title,
    this.startingHeat,
    this.grid, {
    required this.seed,
    this.ironHeat = 28,
  });
  Map<(int, int), double> get banks => containerWalls(grid);
  final String title;
  final int startingHeat, ironHeat;
  final List<String> grid;
  final int seed;
  int get capacity => startingHeat;
  int get slotCount => this == kindling || this == thinGlass ? 1 : 4;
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
    Property.spillable => 'Spillable',
    Property.needsAttachment => 'Needs attachment',
    Property.needsCeiling => 'Needs ceiling',
    Property.retainsLiquid => 'Retains liquid',
    Property.supportsDeposits => 'Supports deposits',
  };
}

extension ActionLabel on HeatAction {
  String get label => switch (this) {
    HeatAction.give => 'Give',
    HeatAction.take => 'Take',
    HeatAction.transfer => 'Transfer',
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

enum Appearance { timber, water, glass, rope, moss, ice }

const timberMass = 42.0;

/// Decode the board once. Only physical quantities and geometry are passed
/// to the simulation. Names and artwork remain on the room side.
class Attempt extends HeatEngine {
  factory Attempt(Level level, [List<Inscription>? glyphs]) {
    final supplied = glyphs ?? const <Inscription>[];
    if (supplied.length > level.slotCount) {
      throw ArgumentError('At most ${level.slotCount} glyphs fit');
    }
    final marks = List<Inscription>.unmodifiable([
      ...supplied,
      for (int i = supplied.length; i < level.slotCount; i++)
        const Inscription.empty(),
    ]);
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
                initial: line[col] == 'H' ? level.ironHeat : 0,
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
        exitLeft: level.exitLeft,
        exitRight: level.exitRight,
        walls: [
          for (final row in level.grid)
            [for (final cell in row.split('')) '#HF'.contains(cell)],
        ],
        bodies: art.keys.toList(),
        checkSupports: true,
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
    super.advance();
  }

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
  bool isIron(HeatSource source) => !source.isLava;
  late final fuel = bodies.where((b) => art[b] == Appearance.timber).toList();
  late final panes = bodies.where((b) => art[b] == Appearance.glass).toList();
  Iterable<Body> get waterCells =>
      bodies.where((b) => b.property == Property.liquid);
  List<Body> get waters => waterCells.toList();
  Appearance appearance(Body b) =>
      b.property == Property.liquid ? Appearance.water : art[b]!;
}
