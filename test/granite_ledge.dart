import 'package:glyph/grid_constructor.dart';
import 'package:glyph/shaft.dart';

// Keep the original hot pool only to reproduce the historical detector bug.
final recoilFixture = RoomPlan(
  Level.borrowedFire,
  buildGrid([
    'iiiiiiiiiii',
    '###.....iii',
    '###O....iii',
    '###PNi..iii',
    '###Liiiiiii',
    '####....iii',
    '<.i.....iii',
    '###########',
  ]),
  title: 'Recoil fixture',
);

const graniteLedge = Level.kilnMouth;
