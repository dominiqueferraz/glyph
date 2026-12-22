import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/recognizer.dart';
import 'package:glyph/shaft.dart';

import 'freehand.dart';

List<Offset> curve(double start, double sweep) => [
  for (var i = 0; i <= 24; i++)
    Offset(
      55 + 50 * math.cos(start + sweep * i / 24),
      52 + 42 * math.sin(start + sweep * i / 24),
    ),
];

void expectReading(List<Offset> points, GlyphStroke? expected) {
  for (final line in [points, points.reversed.toList()]) {
    expect(recognizeStroke(line), expected, reason: '$line');
  }
}

List<Offset> rotate(List<Offset> points, double degrees) => [
  for (final p in points)
    Offset.fromDirection(p.direction + degrees * math.pi / 180, p.distance),
];

void main() {
  test('Loose accepts wide and narrow openings in tilted Cs', () {
    for (final degrees in [160, 180, 220, 280]) {
      final sweep = degrees * math.pi / 180;
      final ink = curve(math.pi - sweep / 2, sweep);
      for (final tilt in [-25.0, 0.0, 25.0]) {
        expectReading(rotate(ink, tilt), GlyphStroke.loose);
      }
    }
    expectReading(const [
      Offset(80, 0),
      Offset(0, 50),
      Offset(80, 100),
    ], GlyphStroke.pull);
    expectReading(curve(math.pi / 9, 16 * math.pi / 9), GlyphStroke.nearby);
  });

  test('tilted palette strokes keep their identity between compass points', () {
    for (final symbol in GlyphStroke.values) {
      final path = strokePath(symbol);
      final metric = path.computeMetrics().single;
      final ink = [
        for (var i = 0; i <= 72; i++)
          metric.getTangentForOffset(metric.length * i / 72)!.position *
              (100 / path.getBounds().longestSide),
      ];
      for (final angle in [-20.0, -13.0, 13.0, 20.0]) {
        expectReading(rotate(ink, angle), symbol);
      }
    }
  });

  test('freehand waves, peaks and outlines tolerate rotation either way', () {
    for (final entry in [...liquidAhead.entries, ...transferAhead.entries]) {
      for (final angle in [-23.0, 23.0]) {
        expectReading(rotate(entry.value, angle), entry.key);
      }
    }
  });

  for (final entry in wideTransfer.entries) {
    test('wide pad with short finishing strokes: ${entry.key}', () {
      final points = [for (final p in entry.value) p / 3.75];
      expectReading(points, entry.key);
      expectReading([
        points.first,
        for (var i = 1; i < points.length; i++)
          for (var j = 1; j <= 6; j++)
            Offset.lerp(points[i - 1], points[i], j / 6)!,
      ], entry.key);
    });
  }
  test('a hooked base crossing the left edge still reads as Hot', () {
    final triangle = wideTransfer[GlyphStroke.hot]!;
    expectReading([
      const Offset(211, 444),
      ...triangle,
      const Offset(185, 446),
    ], GlyphStroke.hot);
  });

  test('wide pad transfers Hot to Flammable diagonally', () {
    final mark = Inscription.drawn([
      for (final line in wideTransfer.values) [for (final p in line) p / 3.75],
    ]);
    expect(mark.parts, (
      action: HeatAction.transfer,
      source: Property.hot,
      target: Property.flammable,
      reach: Spell.upRight,
    ));
  });

  test('precise palette outlines work at compact and ordinary sizes', () {
    for (final symbol in GlyphStroke.values) {
      final path = strokePath(symbol);
      final curve = path.computeMetrics().single;
      for (final size in [16.0, 90.0]) {
        final scale = size / path.getBounds().longestSide;
        expectReading([
          for (var i = 0; i <= 60; i++)
            curve.getTangentForOffset(curve.length * i / 60)!.position * scale,
        ], symbol);
      }
    }
  });

  test('outlines can stop just short or trace past their starting point', () {
    for (final symbol in [
      GlyphStroke.hot,
      GlyphStroke.meltable,
      GlyphStroke.liquid,
      GlyphStroke.nearby,
    ]) {
      final curve = strokePath(symbol).computeMetrics().single;
      Offset point(int i) {
        final distance = curve.length * (i % 100) / 100;
        return curve.getTangentForOffset(distance)!.position * 2;
      }

      for (final start in [0, 13, 37, 61]) {
        for (final end in [92, 108]) {
          expectReading([
            for (var i = 0; i <= end; i++) point(start + i),
          ], symbol);
        }
      }
    }
  });

  test('the ends can cross on opposite sides of a corner', () {
    expectReading(const [
      Offset(42, -13),
      Offset(100, 85),
      Offset(0, 85),
      Offset(58, -13),
    ], GlyphStroke.hot);
    expectReading(const [
      Offset(38, -12),
      Offset(100, 50),
      Offset(50, 100),
      Offset(0, 50),
      Offset(62, -12),
    ], GlyphStroke.meltable);
  });

  test('each palette stroke keeps its identity with a lean and wobble', () {
    for (final symbol in GlyphStroke.values) {
      final path = strokePath(symbol);
      final metric = path.computeMetrics().single;
      final scale = 100 / path.getBounds().longestSide;
      for (final lean in [-.08, .08]) {
        final ink = <Offset>[];
        for (var i = 0; i <= 48; i++) {
          final p =
              metric.getTangentForOffset(metric.length * i / 48)!.position *
              scale;
          ink.add(p + Offset(p.dy * lean + math.sin(i), math.cos(i)));
        }
        expectReading(ink, symbol);
      }
    }
  });

  test('short jolts preserve each symbol in either direction', () {
    for (final symbol in GlyphStroke.values) {
      final path = strokePath(symbol);
      final curve = path.computeMetrics().single;
      final scale = 60 / path.getBounds().longestSide;
      final steps = (curve.length * scale / 7).ceil();
      final ink = bumpy([
        for (var i = 0; i <= steps; i++)
          curve.getTangentForOffset(curve.length * i / steps)!.position * scale,
      ]);
      expectReading(ink, symbol);
    }
    for (final entry in transferAhead.entries) {
      expectReading(bumpy(entry.value), entry.key);
    }
  });

  test('pausing on tiny peaks does not flatten the corners', () {
    final peaks = [
      for (var i = 0; i <= 24; i++)
        Offset(i * 2 / 3, (i % 8 - 4).abs().toDouble()),
    ];
    expectReading(peaks, GlyphStroke.flammable);
    expectReading([
      for (final p in peaks) ...[p, p],
    ], GlyphStroke.flammable);
  });

  test('jolts do not add or erase deliberate peaks', () {
    for (final count in [2, 3, 4, 6]) {
      final ink = bumpy([
        for (var i = 0; i <= 2 * count; i++)
          Offset(i * 15.0, i.isEven ? 20 : 0),
      ]);
      expectReading(ink, count == 3 ? GlyphStroke.flammable : null);
    }
    expectReading(bumpy(const [Offset.zero, Offset(90, 0)]), null);
  });

  test('accepts an off-centre V, a small backtrack and uneven peaks', () {
    expectReading(const [
      Offset.zero,
      Offset(57, 60),
      Offset(80, 0),
    ], GlyphStroke.take);
    const wave = [
      Offset.zero,
      Offset(20, -14),
      Offset(7, -15),
      Offset(70, 15),
      Offset(100, 0),
    ];
    expectReading(wave, GlyphStroke.transfer);
    expectReading([for (final p in wave) Offset(p.dy, p.dx)], GlyphStroke.give);
    expectReading(const [
      Offset(0, 40),
      Offset(15, 2),
      Offset(30, 40),
      Offset(45, 1),
      Offset(37, 5),
      Offset(60, 32),
      Offset(75, 1),
      Offset(90, 40),
    ], GlyphStroke.flammable);
  });

  test('a small closing gap still requires a distinct outline', () {
    expectReading(const [
      Offset(0, 70),
      Offset(45, 0),
      Offset(90, 70),
      Offset(32, 70),
    ], GlyphStroke.hot);
    expectReading(const [
      Offset(0, -50),
      Offset(50, 0),
      Offset(0, 50),
      Offset(-50, 0),
      Offset(-25, -25),
    ], GlyphStroke.meltable);
    expectReading(curve(0, 1.77 * math.pi), GlyphStroke.nearby);

    // Place each sample midway between a circle and a diamond.
    final rounded = <Offset>[];
    for (var i = 0; i <= 32; i++) {
      final p = Offset.fromDirection(i * math.pi / 16, 50);
      final corner = p * (50 / (p.dx.abs() + p.dy.abs()));
      rounded.add((p + corner) / 2);
    }
    expectReading(rounded, null);
  });

  test('rejects marks with competing readings', () {
    // A diagonal wave could be either Give or Transfer.
    expectReading(const [
      Offset.zero,
      Offset(9, 32),
      Offset(51, 48),
      Offset(90, 62),
      Offset(100, 100),
    ], null);
    // Three peaks with a deep valley also trace a horizontal wave.
    expectReading(const [
      Offset(0, 22),
      Offset(15, 2),
      Offset(30, 40),
      Offset(45, 1),
      Offset(60, 22),
      Offset(75, 1),
      Offset(90, 22),
    ], null);
    // A rounded bracket could also be an arch.
    expectReading(const [
      Offset(0, 100),
      Offset(2, 32),
      Offset(16, 7),
      Offset(50, 0),
      Offset(84, 7),
      Offset(98, 32),
      Offset(100, 100),
    ], null);
  });

  test('tilted freehand reaches from the drawing pad', () {
    expectReading(const [
      Offset(559, 339),
      Offset(548, 314),
      Offset(548, 294),
      Offset(552, 279),
      Offset(562, 263),
      Offset(581, 240),
      Offset(601, 219),
      Offset(624, 203),
      Offset(648, 198),
      Offset(672, 198),
      Offset(693, 210),
      Offset(710, 229),
      Offset(719, 247),
      Offset(722, 262),
      Offset(728, 268),
    ], GlyphStroke.ahead);
    expectReading(const [
      Offset(651, 497),
      Offset(666, 507),
      Offset(708, 524),
      Offset(731, 533),
      Offset(767, 550),
      Offset(793, 560),
      Offset(821, 576),
      Offset(851, 597),
      Offset(832, 583),
      Offset(818, 564),
      Offset(784, 514),
      Offset(783, 496),
      Offset(805, 542),
      Offset(828, 578),
      Offset(840, 597),
      Offset(790, 617),
      Offset(744, 633),
      Offset(736, 639),
    ], GlyphStroke.downRight);
  });

  test('level only modest tilts and keep the compass tie gap', () {
    final arch = curve(math.pi, math.pi);
    const arrow = [
      Offset.zero,
      Offset(100, 0),
      Offset(65, -35),
      Offset(100, 0),
      Offset(65, 35),
    ];
    for (final sign in [-1.0, 1.0]) {
      expectReading(rotate(arch, sign * 27), GlyphStroke.ahead);
      expectReading(rotate(arch, sign * 35), null);
      expectReading(rotate(arrow, sign * 21), GlyphStroke.right);
      expectReading(rotate(arrow, sign * 22), null);
    }
  });

  test('rough arrows work in every direction with either wing first', () {
    const compass = [
      GlyphStroke.right,
      GlyphStroke.downRight,
      GlyphStroke.down,
      GlyphStroke.downLeft,
      GlyphStroke.left,
      GlyphStroke.upLeft,
      GlyphStroke.up,
      GlyphStroke.upRight,
    ];
    for (final arrow in const [
      // Bowed shaft, short return and a narrow second wing.
      [
        Offset.zero,
        Offset(43, 18),
        Offset(100, 0),
        Offset(57, -34),
        Offset(76, -8),
        Offset(62, 13),
      ],
      // Overshoot on the way back, then curl in slightly at lift-off.
      [
        Offset.zero,
        Offset(100, 0),
        Offset(73, -20),
        Offset(114, 10),
        Offset(65, 22),
        Offset(68, 11),
      ],
      // Rounded tip, uneven wings and a return that misses sideways.
      [
        Offset.zero,
        Offset(88, 3),
        Offset(99, 0),
        Offset(95, -6),
        Offset(60, -43),
        Offset(91, -21),
        Offset(74, 28),
      ],
    ]) {
      for (final (i, direction) in compass.indexed) {
        for (final side in [-1.0, 1.0]) {
          final ink = [for (final p in arrow) Offset(p.dx, side * p.dy)];
          final rotated = rotate(ink, i * 45.0);
          expectReading(rotated, direction);
          expectReading([
            rotated.first,
            for (var j = 1; j < rotated.length; j++)
              for (var k = 1; k <= 8; k++)
                Offset.lerp(rotated[j - 1], rotated[j], k / 8)!,
          ], direction);
          expectReading(rotate(ink, i * 45.0 + 22.5), null);
        }
      }
    }
  });

  test('arrows still need a return and wings on opposite sides', () {
    for (final head in const [
      [Offset(60, -35), Offset(64, -8), Offset(60, 35)],
      [Offset(60, -35), Offset(90, -5), Offset(65, -22)],
      [Offset(60, -35), Offset(94, -5), Offset(70, 4)],
    ]) {
      expectReading([Offset.zero, const Offset(100, 0), ...head], null);
    }
  });

  test('arrows can wobble but cannot point between compass directions', () {
    const right = [
      Offset.zero,
      Offset(45, 14),
      Offset(100, 0),
      Offset(65, -35),
      Offset(81, 0),
      Offset(65, 35),
    ];
    expectReading(right, GlyphStroke.right);
    for (var i = 0; i < 8; i++) {
      final angle = (i + .5) * math.pi / 4;
      expectReading([
        for (final p in right)
          Offset.fromDirection(p.direction + angle, p.distance),
      ], null);
    }
  });

  for (final entry in transferAhead.entries) {
    test('freehand Transfer accepts ${entry.key} on a wide pad', () {
      for (final line in [entry.value, entry.value.reversed.toList()]) {
        expect(recognizeStroke(line), entry.key);
      }
    });
  }

  test('a tilted triangle with a flat base still means Hot', () {
    const triangle = [
      Offset(0, 70),
      Offset(16, 30),
      Offset(28, 0),
      Offset(54, 30),
      Offset(82, 69),
      Offset(55, 70),
      Offset(5, 69),
    ];
    expect(recognizeStroke(triangle), GlyphStroke.hot);
    expect(recognizeStroke(triangle.reversed.toList()), GlyphStroke.hot);
  });

  final samples = {
    GlyphStroke.give: const [
      Offset(30, 72),
      Offset(34, 64),
      Offset(45, 57),
      Offset(46, 49),
      Offset(40, 42),
      Offset(22, 33),
      Offset(15, 24),
      Offset(17, 16),
      Offset(27, 10),
      Offset(30, 3),
    ],
    GlyphStroke.take: const [Offset(0, 5), Offset(40, 55), Offset(77, 1)],
    GlyphStroke.transfer: const [
      Offset(0, 20),
      Offset(12, 4),
      Offset(21, 0),
      Offset(33, 7),
      Offset(55, 33),
      Offset(65, 40),
      Offset(76, 35),
      Offset(88, 20),
    ],
    GlyphStroke.hot: const [
      Offset(0, 75),
      Offset(45, 0),
      Offset(90, 75),
      Offset(0, 75),
    ],
    GlyphStroke.flammable: const [
      Offset(0, 26),
      Offset(13, 3),
      Offset(24, 25),
      Offset(40, 1),
      Offset(58, 28),
      Offset(67, 6),
      Offset(82, 24),
    ],
    GlyphStroke.bracket: const [
      Offset(4, 58),
      Offset(5, 3),
      Offset(59, 4),
      Offset(60, 59),
    ],
    GlyphStroke.upRight: const [
      Offset(0, 65),
      Offset(27, 36),
      Offset(61, 4),
      Offset(60, 38),
      Offset(64, 2),
      Offset(30, 3),
    ],
    GlyphStroke.left: const [
      Offset(80, 40),
      Offset(44, 41),
      Offset(0, 40),
      Offset(21, 60),
      Offset(2, 39),
      Offset(26, 19),
    ],
    GlyphStroke.ahead: curve(math.pi, math.pi),
    GlyphStroke.nearby: curve(.7, 2 * math.pi - .23),
  };

  for (final entry in samples.entries) {
    test('${entry.key} survives translation, scaling, reversal and jitter', () {
      for (final scale in [.4, 1.2]) {
        final ink = [
          for (final (i, p) in entry.value.indexed)
            (p + Offset(i.isEven ? 1 : -1, i % 3 - 1.0)) * scale +
                const Offset(-3, 15),
        ];
        expect(recognizeStroke(ink), entry.key);
        expect(recognizeStroke(ink.reversed.toList()), entry.key);
      }
    });
  }

  test('accepts mirrored waves and a hand-drawn arch', () {
    final mirror = [
      for (final p in samples[GlyphStroke.give]!) Offset(-p.dx, p.dy),
    ];
    expect(recognizeStroke(mirror), GlyphStroke.give);
    expect(recognizeStroke(mirror.reversed.toList()), GlyphStroke.give);
    expect(
      recognizeStroke(const [
        Offset(0, 51),
        Offset(7, 24),
        Offset(24, 7),
        Offset(42, 2),
        Offset(67, 5),
        Offset(88, 19),
        Offset(97, 46),
      ]),
      GlyphStroke.ahead,
    );
  });

  test('heat can lean, be narrow or have an extra bend', () {
    for (final wave in [
      liquidAhead[GlyphStroke.give]!,
      const [
        Offset(0, 42),
        Offset(4, 32),
        Offset(5, 21),
        Offset(-4, -6),
        Offset(-5, -17),
        Offset(-3, -29),
        Offset(0, -42),
      ],
      const [
        Offset(0, 48),
        Offset(9, 35),
        Offset(8, 26),
        Offset(-8, 9),
        Offset(-9, -4),
        Offset(7, -22),
        Offset(8, -30),
        Offset(1, -43),
      ],
    ]) {
      for (final sign in [-1, 1]) {
        final points = [for (final p in wave) Offset(p.dx * sign, p.dy)];
        expect(recognizeStroke(points), GlyphStroke.give, reason: '$points');
        expect(recognizeStroke(points.reversed.toList()), GlyphStroke.give);
      }
    }
  });

  test('horizontal waves can start with a trough and lean either way', () {
    for (final wave in [
      samples[GlyphStroke.transfer]!,
      const [
        Offset(0, 0),
        Offset(12, 10),
        Offset(23, 13),
        Offset(37, 9),
        Offset(62, -9),
        Offset(80, -18),
        Offset(93, -19),
        Offset(115, -9),
      ],
    ]) {
      for (final sign in [-1, 1]) {
        final points = [for (final p in wave) Offset(p.dx, p.dy * sign)];
        expect(
          recognizeStroke(points),
          GlyphStroke.transfer,
          reason: '$points',
        );
        expect(recognizeStroke(points.reversed.toList()), GlyphStroke.transfer);
      }
    }
  });

  test('long shallow waves can have an extra bend or a second cycle', () {
    for (final bends in [2, 3, 4]) {
      final wave = [
        for (var i = 0; i <= 48; i++)
          Offset(i * 3.0, 9 * math.sin(bends * math.pi * i / 48)),
      ];
      expect(
        recognizeStroke(wave),
        GlyphStroke.transfer,
        reason: '$bends bends',
      );
    }
  });

  test('a single or doubled loop means sharing', () {
    for (final count in [1, 2]) {
      final ink = curve(1.3, 2 * math.pi * count);
      expect(recognizeStroke(ink), GlyphStroke.nearby);
    }
  });

  test(
    'closed target outlines are distinct from sharing in either direction',
    () {
      const glass = [
        Offset(12, 35),
        Offset(32, 14),
        Offset(53, 35),
        Offset(31, 55),
        Offset(12, 34),
      ];
      const water = [
        Offset(32, 55),
        Offset(20, 51),
        Offset(16, 42),
        Offset(19, 33),
        Offset(28, 21),
        Offset(32, 14),
        Offset(44, 30),
        Offset(48, 40),
        Offset(45, 50),
        Offset(38, 54),
        Offset(33, 55),
      ];
      for (final (target, points) in [
        (GlyphStroke.meltable, glass),
        (GlyphStroke.liquid, water),
      ]) {
        expect(recognizeStroke(points), target);
        expect(recognizeStroke(points.reversed.toList()), target);
      }
    },
  );

  test('rejects the old bowl, a single point and two or four peaks', () {
    expect(
      recognizeStroke(const [
        Offset(2, 2),
        Offset(20, 60),
        Offset(62, 60),
        Offset(82, 2),
      ]),
      isNull,
    );
    for (final count in [1, 2, 3, 4]) {
      final ink = [
        for (var i = 0; i <= count * 2; i++)
          Offset(15.0 * i, i.isEven ? 20 : 0),
      ];
      expect(
        recognizeStroke(ink),
        count == 3 ? GlyphStroke.flammable : null,
        reason: '$count peaks',
      );
    }
  });

  test('rejects dots, lines, partial loops and scribbles', () {
    for (final ink in <List<Offset>>[
      [],
      [Offset.zero],
      List.filled(5, Offset.zero),
      [Offset.zero, const Offset(4, 4), const Offset(8, 0)],
      [Offset.zero, const Offset(40, 20), const Offset(80, 40)],
      [
        Offset.zero,
        const Offset(8, 24),
        const Offset(13, 48),
        const Offset(20, 72),
      ],
      [
        Offset.zero,
        const Offset(11, 20),
        const Offset(11, 45),
        const Offset(0, 65),
      ],
      [for (var i = 0; i <= 10; i++) Offset(i.isEven ? 0 : 13, i * 7.0)],
      [for (var i = 0; i <= 10; i++) Offset(i * 7.0, i.isEven ? 0 : 13)],
      [
        Offset.zero,
        const Offset(50, -13),
        const Offset(20, 16),
        const Offset(90, 0),
      ],
      [
        Offset.zero,
        const Offset(22, 1),
        const Offset(0, 55),
        const Offset(22, 56),
      ],
      curve(0, 1.6 * math.pi),
      [
        Offset.zero,
        const Offset(90, 90),
        const Offset(0, 90),
        const Offset(90, 0),
        Offset.zero,
      ],
      [
        Offset.zero,
        const Offset(40, 70),
        const Offset(60, 1),
        const Offset(80, 70),
        const Offset(99, 5),
      ],
    ]) {
      expect(recognizeStroke(ink), isNull, reason: '$ink');
    }
  });
}
