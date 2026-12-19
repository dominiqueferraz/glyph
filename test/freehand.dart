import 'dart:math' as math;
import 'dart:ui';

import 'package:glyph/recognizer.dart';

final nearbyCircle = [
  for (var i = 0; i <= 40; i++)
    Offset(
      25 * math.cos(i * math.pi / 20),
      -82 + 25 * math.sin(i * math.pi / 20),
    ),
];

// Freehand, pad-relative coordinates. The wave leans across a tall drop.
final liquidAhead = {
  GlyphStroke.give: const [
    Offset(-10, 48),
    Offset(0, 39),
    Offset(8, 26),
    Offset(8, 12),
    Offset(0, 1),
    Offset(-9, -12),
    Offset(-8, -25),
    Offset(0, -34),
    Offset(7, -39),
  ],
  GlyphStroke.liquid: const [
    Offset(0, -75),
    Offset(-10, -56),
    Offset(-24, -30),
    Offset(-34, -5),
    Offset(-37, 21),
    Offset(-31, 43),
    Offset(-18, 64),
    Offset(0, 68),
    Offset(15, 66),
    Offset(29, 54),
    Offset(36, 36),
    Offset(37, 16),
    Offset(29, -12),
    Offset(17, -35),
    Offset(7, -57),
    Offset(2, -71),
  ],
  GlyphStroke.ahead: [
    for (var i = 0; i <= 24; i++)
      Offset.fromDirection(math.pi + math.pi * i / 24, 110),
  ],
};

// Four separate strokes on the short, wide pad. A low arch leaves room
// below it for both material signs and the horizontal wave.
final transferAhead = {
  GlyphStroke.transfer: const [
    Offset(-78, -25),
    Offset(-57, -39),
    Offset(-40, -42),
    Offset(-22, -38),
    Offset(21, -16),
    Offset(43, -12),
    Offset(61, -15),
    Offset(76, -24),
  ],
  GlyphStroke.hot: const [
    Offset(-95, 71),
    Offset(-82, 43),
    Offset(-55, 2),
    Offset(-48, 4),
    Offset(-30, 38),
    Offset(-14, 68),
    Offset(-17, 73),
    Offset(-59, 75),
    Offset(-92, 73),
  ],
  GlyphStroke.flammable: const [
    Offset(15, 62),
    Offset(28, 26),
    Offset(39, 61),
    Offset(54, 28),
    Offset(66, 64),
    Offset(80, 25),
    Offset(94, 60),
  ],
  GlyphStroke.liquid: [
    for (final p in liquidAhead[GlyphStroke.liquid]!)
      p * .6 + const Offset(55, 40),
  ],
  GlyphStroke.ahead: const [
    Offset(-115, -54),
    Offset(-109, -66),
    Offset(-91, -77),
    Offset(-59, -86),
    Offset(-22, -90),
    Offset(20, -90),
    Offset(58, -85),
    Offset(89, -76),
    Offset(108, -64),
    Offset(115, -52),
  ],
};

// Interpolate between finger positions and add small, uneven jolts.
List<Offset> bumpy(List<Offset> path) {
  const jolts = [
    Offset(2, -2),
    Offset(-3, 3),
    Offset(1, -4),
    Offset(2, 2),
    Offset(-2, 1),
    Offset(1, -2),
    Offset(-1, 5),
    Offset(0, -5),
    Offset(2, 2),
    Offset(-2, -1),
    Offset(1, 3),
  ];
  final points = [path.first];
  for (var i = 1; i < path.length; i++) {
    final start = path[i - 1], end = path[i];
    final steps = ((end - start).distance / 4).ceil();
    for (var j = 1; j <= steps; j++) {
      final p = Offset.lerp(start, end, j / steps)!;
      points.add(p + jolts[points.length % jolts.length]);
    }
  }
  return points;
}

// Traced from the wide drawing pad, in screenshot pixels.
const wideTransfer = {
  GlyphStroke.hot: [
    Offset(210, 439),
    Offset(207, 424),
    Offset(207, 410),
    Offset(210, 399),
    Offset(219, 378),
    Offset(237, 345),
    Offset(266, 304),
    Offset(276, 293),
    Offset(290, 292),
    Offset(298, 304),
    Offset(311, 338),
    Offset(328, 382),
    Offset(353, 428),
    Offset(320, 424),
    Offset(278, 421),
    Offset(229, 421),
    Offset(216, 424),
    Offset(202, 431),
    Offset(191, 442),
  ],
  GlyphStroke.transfer: [
    Offset(492, 373),
    Offset(490, 351),
    Offset(494, 336),
    Offset(512, 319),
    Offset(531, 315),
    Offset(583, 315),
    Offset(615, 318),
    Offset(664, 318),
    Offset(680, 309),
    Offset(702, 281),
  ],
  GlyphStroke.flammable: [
    Offset(858, 383),
    Offset(858, 356),
    Offset(894, 323),
    Offset(905, 319),
    Offset(913, 324),
    Offset(928, 377),
    Offset(936, 376),
    Offset(960, 334),
    Offset(975, 327),
    Offset(981, 330),
    Offset(993, 353),
    Offset(1001, 353),
    Offset(1017, 334),
    Offset(1030, 328),
    Offset(1066, 328),
    Offset(1073, 333),
  ],
  GlyphStroke.upRight: [
    Offset(505, 237),
    Offset(507, 215),
    Offset(521, 210),
    Offset(572, 177),
    Offset(610, 146),
    Offset(661, 92),
    Offset(579, 114),
    Offset(598, 114),
    Offset(669, 94),
    Offset(664, 100),
    Offset(664, 133),
    Offset(670, 142),
  ],
};
