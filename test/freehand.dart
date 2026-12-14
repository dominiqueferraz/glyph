import 'dart:math' as math;
import 'dart:ui';

import 'package:glyph/recognizer.dart';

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
