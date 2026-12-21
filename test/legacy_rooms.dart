import 'package:glyph/shaft.dart';

final longIcefall = RoomPlan(Level.icefall, [
  '####Hiiii',
  'iiiVpCiii',
  'iii~Aiiii',
  'iii~iiiii',
  'iii~~~iii',
  '←b~~~~~i>',
  'iiii~~iii',
  'ii~~~iiii',
  'iiii↓iiii',
], startCharge: 64);
final longFirstDraw = RoomPlan(
  Level.firstDraw,
  [...Level.firstDraw.grid]..[1] = '#####PS#',
);
final longTwinLift = RoomPlan(
  Level.twinLift,
  [...Level.twinLift.grid]..[8] = '#.#.#.#',
);
final longLowTide = RoomPlan(Level.lowTide, [
  '#####^###',
  '##N.PC..#',
  '##.JWW#.#',
  '##J####C#',
  '#########',
]);

// Original geometry for the falling wick and submerged cork regressions.
final fallingWick = RoomPlan(Level.narrowLanding, [
  '##^######',
  '##.######',
  '##YS#####',
  '##..#####',
  '##G######',
  '##P..####',
  '##YJS####',
  '###.A####',
  '####...##',
  '####.C.##',
  '###..TT##',
  '###.#####',
  '###..####',
  '####v####',
]);
final submergedCork = RoomPlan(Level.twinBells, [
  'iiiiiiiii',
  'i~~U~~~~>',
  'i~CpCCi~i',
  'iiNU~iiii',
  'ii~~~####',
  '<~~~U~~~i',
  'iii~~iiii',
  'iiiiiiiii',
]);

// Preserve the long recoil trajectories used to test the forecast.
final longBellRope = RoomPlan(Level.bellRope, [
  '#############',
  '########..###',
  '########.:#2#',
  '###.....jjP.#',
  '###Y####06###',
  '###.#########',
  '###.#########',
  '###.N......##',
  '######..##.##',
  '##########.##',
  '#####:####.##',
  '#####.####.##',
  '<....i.....##',
  '#####0#7#####',
  '#############',
]);

final longSaltWheel = RoomPlan(Level.saltWheel, [
  'iiiiiiiiii',
  'i~~~U~bbm→',
  'iN~pCi~~~i',
  'iiU~~ii~~i',
  'iii~~~i~#i',
  'iiiiiiii#i',
], title: 'original Salt Wheel');

// Preserve the 198-second stall from before the cork and ice changes.
final drippingRainShadow = RoomPlan(Level.rainShadow, [
  'iiiiii#ii',
  'iiiV~~#ii',
  'iii~p~#ii',
  'iiiiA~iii',
  '<aiU~iiii',
  'iii~~iiii',
  'iii~~iiii',
  'iiiiiiiii',
]);

final longPendulum = RoomPlan(Level.pendulum, [
  '#######^###',
  '#######G###',
  '##.Y###.H##',
  '##...PA.###',
  '###I#JJ####',
  '###########',
]);

final longPump = RoomPlan(Level.pump, [
  '#############',
  '#####TTSS####',
  '##...PAA....>',
  '###W#JJJ#..##',
  '#####A###.###',
  '#########C###',
  '#############',
]);

final longRainShadow = RoomPlan(Level.rainShadow, [
  'iiiiii#ii',
  'iiiV~~#ii',
  'iiiip~#ii',
  'iiiiA~iii',
  '<aiU~iiii',
  'iii~~iiii',
  'iii~Ciiii',
  'iiiiiiiii',
]);

final longEbbReturn = RoomPlan(Level.ebbReturn, [
  '######.DMM',
  'MMM###GFOM',
  'K«K....KM#',
  'KrRM.#MKM#',
  'OMKMG.SKM#',
  'M#.JPJ..##',
  '#MKCåAKKM#',
  '##MaBFMM##',
]);

final recoilBallast = RoomPlan(Level.ballast, [
  'iiiiiiiii',
  'i~~~U~~~→',
  'iN~p~i~~i',
  'ii~~Niiii',
  'ii~ii~~ii',
  'ii~~#N~ii',
  'iiii#iiii',
]);

final tidalLoop = RoomPlan(Level.tradingPlaces, [
  'iiii^iiii',
  'iiii~~iii',
  'iiiiX~iii',
  'iii~~~i~i',
  'iiU~pCi~>',
  '###~~i~ii',
  'iiiiii~ii',
  'ii~iii~ii',
  'ii~iN~~ii',
  'ii~i~iiii',
  'ii~i~~iii',
  'ii#FF#iii',
  'ii#LL#iii',
  'ii####iii',
], startCharge: 40);

final longUndertide = RoomPlan(Level.afterglow, [
  'iiiiiiiiiii',
  'i~~iU~~bbm→',
  'i~~p~ii~~~i',
  'i~~~i#~~iii',
  'iiCii#i~~ii',
  'iN~Ci#iNi~i',
  'i~~ii#~~mii',
  'ii~i~#iiiii',
  'ii↓ii#iiiii',
], startCharge: 72);

final quietRefill = RoomPlan(Level.quietBeat, [
  '####.##M##',
  '####G#MOM#',
  '####.#MSM#',
  '####.#Rr##',
  '#MDM.#MSM#',
  '#MÜM.#Rr##',
  '#OßMGMKKM#',
  '##.JPJ.V##',
  '#MkACKgKM#',
  '##MMMMMM##',
]);
