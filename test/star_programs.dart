import 'package:glyph/shaft.dart';

import 'glacier_routes.dart' as glacier;
import 'salt_routes.dart' as salt;
import 'tide_routes.dart' as tide;
import 'deepworks_test.dart' show glyph;

const sparkRoutes = {
  Level.openCircuit: 'Pr',
  Level.shortBranch: '3 Pr 3 Qx',
  Level.passingContact: '3 Pr Pr 3 Qx',
  Level.steelReturn: 'Pl 3',
  Level.breakBeforeMake: 'Pr 3 Pl 3 Qx',
  Level.drawIn: '1 Lr Qd',
  Level.inSeries: 'Pl Pr 3',
  Level.priority: 'Pl 3 Pr Qx',
  Level.followThrough: 'Pr 3 Qc',
  Level.theRelay: 'Pl Pr 3 2 Pr Qq',
  Level.firstContact: 'Pr 3',
  Level.crosswind: 'Pl 1 Pr Qx',
  Level.afterthought: 'Pr Pr',
  Level.shelter: 'Pl',
  Level.falseTwin: 'PEx 1 3',
  Level.handoff: '1 Lr',
  Level.inTheLee: 'Pr 3 Qx',
  Level.roundAgain: 'Pl Pr Qx',
  Level.quietBeat: 'Pr 3 Pl Qx',
  Level.eyeOfTheStorm: 'Pl Pl 3 2 Pr Qx',
  Level.buriedLine: 'Pr 2',
  Level.glassHook: 'Pl',
  Level.softStop: 'Pr 2',
  Level.secondSkin: 'Pr',
  Level.emptyShell: '1 Pr',
  Level.slowLane: 'Pr 3 Pl 2 Qx',
  Level.lowFlame: 'Pr Pr',
  Level.hotWire: 'Pr Pr Qx',
  Level.returnSpan: 'Pl Pr Qx',
  Level.silverSeam: 'Pr 3 Pl Qx',
  Level.seaFan: 'Pr',
  Level.twinPools: 'Pl',
  Level.reefCrest: '3 1 PEx',
  Level.saltLace: '3 PEx',
  Level.ebbLine: 'Pr 3 Cl Qx',
  Level.slackWater: 'Wx 2 Qx',
  Level.backwash: 'Pl 3 Pr 3 Cz Qx',
  Level.rainFork: 'Pl 3 1 Cr Qx',
  Level.undertowReef: 'Pr Qx',
  Level.twoTides: 'Pl 3 2 Pr Qx',
  Level.oilSlick: '3 3 Qd',
  Level.highBell: 'Pl',
  Level.ballastBell: '3 Qe',
  Level.saltPin: 'Pz 2',
  Level.twinVaults: 'Wz Qc',
  Level.turnstile: 'Qc',
  Level.ebbReturn: 'Wz Pl Pr Qz 3 Qc',
  Level.cutLoose: '3 Cl Qd',
  Level.lastSpark: 'Pr 3 Cl Qx',
  Level.theExchange: 'Wz Qc 3 3 Qz 3',
};

const sparkMastery = {
  Level.lastSpark: 'Pr 1 2 PHx PHx Cl Qx LHq',
  Level.theExchange: 'Wz 3 3 Qz 1 Wz Qc 3',
};

// Extra Spark escapes retained from the simulation audit.
const sparkAlternatives = {
  Level.steelReturn: ['Px 3'],
  Level.softStop: ['PHx', 'Pr PHz'],
  Level.falseTwin: ['PEx Lx 3'],
  Level.twinPools: ['Px'],
  Level.roundAgain: ['PHx Pr Qx'],
  Level.hotWire: ['Pr Qx', 'Wc Pr Qx', 'Pr Pr Qd'],
  Level.ballastBell: ['Qr'],
  Level.emptyShell: ['1 Pr PHz PHz'],
  Level.glassHook: ['Px'],
  Level.saltLace: ['3 Pc'],
  Level.drawIn: ['LHq Lr Qd'],
  Level.reefCrest: ['3 PEx', 'Lx 1 PEx'],
  Level.inTheLee: ['Pr 3 Qd'],
  Level.returnSpan: ['PHx Pr Qx'],
  Level.crosswind: ['Wx Pl 1 Pr Qx'],
  Level.saltPin: ['PHx 2'],
  Level.followThrough: ['P 3 Qc'],
  Level.priority: ['Pl 3 Wx Pr Qx'],
  Level.undertowReef: ['Pr PHz Qx LHq'],
  Level.oilSlick: ['Wx 3 Qd'],
  Level.slowLane: ['Pr 3 Wx Pl 2 Qx'],
  Level.cutLoose: ['D 3 Cl Qd'],
  Level.silverSeam: ['Pr 3 Wx Pl Qx'],
  Level.quietBeat: ['1 Pr 2 Pl Qd'],
  Level.ebbLine: ['D Pr 3 Cl Qx'],
  Level.rainFork: ['Pl 3 1 Cx Qx'],
  Level.ebbReturn: ['Pl Pr 3 Qc'],
  Level.lastSpark: ['D Pr 3 Cl Qx', 'PHx Lr Pr 3 Cl Qx D Lr'],
  Level.theExchange: ['Wz 3 3 Qz 3 Qc'],
};

const variations = {
  Level.wetFuse: 'THM THM THM GWx B',
  Level.shuttle: 'Cz PAl D PAr',
  Level.breakwater: 'PHd GLz AMd',
  Level.icefall: glacier.lower,
  Level.afterglow: glacier.circuit,
  Level.lastCrossing: glacier.fullLoad,
  Level.motherLiquor: salt.lower,
  Level.undertow: tide.upper,
  Level.foundry: 'B M AHx',
  Level.threeChimneys: 'Tx TWM M B',
  Level.elbow: 'Md TFMx',
  Level.cathedral: 'Bl Cl 2 D',
  Level.conservatory: 'Bl LAl Cl D',
  Level.fork: 'Br Br TFFe TFFc Bu THF',
};

List<Inscription> starProgram(String code) =>
    code.split(' ').map(_mark).toList();

// Extend the existing Deepworks route notation with the heat-only rooms.
Inscription _mark(String code) {
  final target = switch (code) {
    'F' || 'Fx' => Property.flammable,
    'T' || 'Tx' || 'TWM' => Property.meltable,
    'H' || 'W' => Property.liquid,
    _ => null,
  };
  if (target == null) return glyph(code);
  return Inscription.assembled((
    action: code == 'W' ? HeatAction.give : HeatAction.transfer,
    source: switch (code) {
      'W' => null,
      'TWM' => Property.liquid,
      _ => Property.hot,
    },
    target: target,
    reach: code.endsWith('x') ? Spell.nearby : Spell.ahead,
  ));
}
