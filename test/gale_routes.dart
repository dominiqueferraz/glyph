import 'package:glyph/shaft.dart';

import 'deepworks_test.dart' show glyph;

Inscription airMark(String code) {
  final action = switch (code[0]) {
    'G' => HeatAction.give,
    'A' => HeatAction.take,
    'T' => HeatAction.transfer,
    _ => null,
  };
  if (action == null) return glyph(code);
  return Inscription.assembled((
    action: action,
    source: action == HeatAction.transfer ? Property.pressurized : null,
    target: action == HeatAction.take
        ? Property.pressurized
        : Property.refillable,
    reach: glyph('P${code.substring(1)}').reach,
  ));
}

List<Inscription> airStrip(String code) =>
    code.isEmpty ? [] : code.split(' ').map(airMark).toList();

const galeRoutes = {
  Level.firstBreath: ['Gc'],
  Level.airPocket: ['Al Gc', 'Ax Gc'],
  Level.crossDraft: ['Tc'],
  Level.wetHusk: ['Cr Gc', 'Cx Gc'],
  Level.shortGust: ['Tr'],
  Level.seedExchange: ['Ad Gz', 'Ax Gz'],
  Level.ballastReturn: ['Cr Aq Gz', 'Cx Aq Gz'],
  Level.catchTheGust: ['Ad Cr Gc', 'Az Cr Gc'],
  Level.twinLift: ['Tc Ad Gz', 'Ax Gz Gc', 'Tc Cx Ad Gz'],
  Level.splitSky: ['Ax Gz Cl', 'Au Gc Cr Ad', 'Ax Gc Cr D'],
  Level.pipeMouth: ['Cr Tc', 'LWx'],
  Level.borrowedBreath: ['Tr Cr'],
  Level.highRegister: ['Tl'],
  Level.echoChamber: ['Ax Gc'],
  Level.counterflow: ['Ax Cl Gz'],
  Level.rainOrgan: ['Tl Au Gz Cl', 'Ax Cl Gz D'],
  Level.upperGallery: ['Tz Ae Cr Gc', 'Tz Ar Cr Gc', 'Tz Ax Cr Gc'],
  Level.thirdStop: ['Ax Cr Gc D', 'Ad Cr Gc Au D'],
  Level.offBeat: ['Cu Ax Gz', 'Cu Aq Gz Ad'],
  Level.fullChorus: ['Au Gz Cl', 'Ax Gc Cr D'],
  Level.sandLift: ['Cr Gc Ad', 'Cr Gc Au'],
  Level.stoneSkip: ['PAr 2 Cr', 'PAr Cr D'],
  Level.dustLine: ['Cl Tz'],
  Level.windStair: ['Cr Gc Au Gz', 'Cr D Ax Gz'],
  Level.stoneSieve: ['PAl Cl D Ax Gz', 'Cl Gz PHl D Ax'],
  Level.dryBank: ['Cd D Ax Cr Gc', 'Cd D Au Cr Gc Ad'],
  Level.reverseDrift: ['Cl D Ax Gc Cr', 'Cl Tz D Au Cr Gc'],
  Level.sandglass: ['Cl D Ax Gc'],
  Level.brakeDust: ['PAr Cr Gc D', 'PHr Cr Gc Ad D'],
  Level.duneDivide: ['Cl D Au Cd Gc Cr', 'Cr Gc D Cd Au Gz', 'Cr D Ax Gz Cd'],
  Level.corkSpire: ['Gz Ad Gc Cr', 'Tz Ad Gc Cr'],
  Level.twoSpeeds: ['Cd Au Gz Ad', 'Cd Ax Gz'],
  Level.thePlummet: ['Tl Cd Au Gc', 'Tl Cd Ax Gc'],
  Level.tightWeave: ['Gc Cd D Cl Tz'],
  Level.crossStitch: ['Cd D Cl Gz Au', 'Cd D Cl Gz Ad'],
  Level.underPressure: ['Cd D Ae Cr Gz Gc'],
  Level.highShelf: ['Cu Ax Gc'],
  Level.needleEye: ['Tr Cd Au Gz', 'Ax Cd Gc Gz'],
  Level.crosswindCut: ['Tc Au Gz Cl D'],
  Level.forkedSpire: ['Cu D Au Gz Cl', 'Cu D Ad Gc Cr'],
  Level.rainScreen: ['Tr Au Gc', 'Tr Ax Gc'],
  Level.theDownpour: ['Cd Au Gc', 'Cd Ax Gc'],
  Level.windfall: ['Cr Gc D'],
  Level.stoneOrchard: [
    'PAr Ax Cr Gc',
    'PAr Cr Ax Gc',
    'PAr Au Cr Gc',
    'PAr Tx Cr',
  ],
  Level.overUnder: ['Gc Cd Au Gz Cl D', 'Gc Cd D Cl Gz Au'],
  Level.rainshadow: ['Ax Cd Gz Cr Gc D'],
  Level.theLastLedge: ['PAr 1 Ax Cr Gc Cl D', 'PAr Ax Cr Gc Cl D 3'],
  Level.threeBends: ['PHr 2 Gc Cd Au Gz Cr D', 'PHr 2 Gc Cd Au Gz D Cr'],
  Level.stormLadder: [
    'Cr D Ax Cx Pl Gc',
    'Cr Tc D Au Cd PAl Gc 2',
    'Cr Tc D Au Cx PAl Gc 2',
  ],
  Level.theLastGale: [
    'PAl 1 Cl Au Gc Cr D',
    'Pr Cr Gc Au Gz Cd',
    'PAr Cr Gc Au Gz Cd 3 D',
  ],
};
