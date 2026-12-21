import 'package:glyph/shaft.dart';

import 'glacier_routes.dart' as glacier;
import 'salt_routes.dart' as salt;
import 'tide_routes.dart' as tide;
import 'deepworks_test.dart' show glyph;

const sparkRoutes = {
  Level.openCircuit: 'Pr',
  Level.shortBranch: 'Lr 2 Pr Qx',
  Level.passingContact: 'PHr Pr 3 Qx',
  Level.steelReturn: 'Pl 3',
  Level.breakBeforeMake: 'Wu Pr 3 Pl Qc Qz',
  Level.drawIn: '1 Lr Qd',
  Level.inSeries: 'Pl Pr 3',
  Level.priority: 'Pl 3 Pr Qx',
  Level.followThrough: 'P 3 Qx',
  Level.theRelay: 'Ll 1 Px 3 Qd',
  Level.firstContact: '3 Pz',
  Level.crosswind: 'Pl 1 Pr Qx',
  Level.afterthought: 'Lr 1 Pl',
  Level.shelter: '2 Pr Px',
  Level.falseTwin: 'PEx Pr 3',
  Level.handoff: '1 Lr',
  Level.inTheLee: 'Pr 3 Qx',
  Level.roundAgain: 'PHr PHx Qx',
  Level.quietBeat: 'Lr 3 PHx Pr Qc',
  Level.eyeOfTheStorm: 'We 3 Pr Qc Pl Qz',
  Level.buriedLine: 'Lx 3 Pl',
  Level.glassHook: 'We Qd Pl',
  Level.softStop: 'Pr 2',
  Level.secondSkin: 'Pr',
  Level.emptyShell: '1 Pr',
  Level.slowLane: 'Pr 3 Pl 2 Qx',
  Level.lowFlame: 'Wc Lr Qz',
  Level.hotWire: 'Pr Pr Qx',
  Level.returnSpan: 'Pl Pr 1 Qx',
  Level.silverSeam: 'Pr 3 Pl Qx',
  Level.seaFan: 'Wz Qc Pr',
  Level.twinPools: 'Pz',
  Level.reefCrest: '3 1 PEx',
  Level.saltLace: '3 PEx',
  Level.ebbLine: 'Pr 3 Cl Qx',
  Level.slackWater: 'We Pl Pl Pr 2 Qc',
  Level.backwash: 'Pl 3 Pr 3 Cz Qx',
  Level.rainFork: 'Pl 3 1 Cr Qx',
  Level.undertowReef: 'Pr Qx',
  Level.twoTides: '1 Pl 1 Pr Qc',
  Level.oilSlick: '3 3 Qd',
  Level.highBell: 'Pr Pr',
  Level.ballastBell: '3 Qe',
  Level.saltPin: '1 Pc',
  Level.twinVaults: 'Wz Qc',
  Level.turnstile: '2 Qr',
  Level.ebbReturn: 'Wc Pl Pr Qc 2 Qz',
  Level.cutLoose: '3 Cl Qd',
  Level.lastSpark: 'Pl 3 Cr Qd',
  Level.theExchange: 'Wz Qc 3 3 Qz 3',
};

const sparkMastery = {
  Level.lastSpark: 'Pl 1 2 PHx PHx Cr Qx LHe',
  Level.theExchange: 'Wz 3 3 Qz 1 Wz Qc 3',
};

// Extra Spark escapes retained from the simulation audit.
const sparkAlternatives = {
  Level.turnstile: ['Wx Qc'],
  Level.highBell: ['Wd Qz'],
  Level.slackWater: ['We Pl Pl 1 Qz'],
  Level.passingContact: ['1 Pr Pr 3 Qx'],
  Level.breakBeforeMake: ['Wu Pl 3 Pr Qz Qc'],
  Level.theRelay: ['Ll 1 Px 2 Qx'],
  Level.shortBranch: ['3 Pr Qc'],
  Level.lowFlame: ['2 Pr'],
  Level.shelter: ['Pr Pr'],
  Level.afterthought: ['1 PHx'],
  Level.buriedLine: ['Pr 2 Px'],
  Level.steelReturn: ['Px 3'],
  Level.softStop: ['Pr PHz'],
  Level.roundAgain: ['Pl PHx Qx'],
  Level.hotWire: ['Pr Qx', 'Wc Pr Qx', 'Pr Pr Qd'],
  Level.ballastBell: ['PHu 3 3 Qz', '3 Qx'],
  Level.emptyShell: ['1 Pr PHz PHz'],
  Level.glassHook: ['Wx Pl Qd'],
  Level.saltLace: ['3 Pc'],
  Level.drawIn: ['LHq Lr Qd'],
  Level.inTheLee: ['Pr 3 Qd'],
  Level.returnSpan: ['Pl PHx Qx PHx PHx'],
  Level.crosswind: ['Wx Pl 1 Pr Qx'],
  Level.followThrough: ['Pl 3 Qz'],
  Level.priority: ['Pl 3 Wx Pr Qx'],
  Level.undertowReef: ['Pr PHz Qx LHq'],
  Level.oilSlick: ['Wx 3 Qd'],
  Level.slowLane: ['Pr 3 Wx Pl 2 Qx'],
  Level.cutLoose: ['D 3 Cl Qd'],
  Level.silverSeam: ['Pr 3 Wx Pl Qx'],
  Level.quietBeat: ['Lr 3 LHu Pr Qc'],
  Level.ebbLine: ['D Pr 3 Cl Qx'],
  Level.rainFork: ['Pl 3 1 Cx Qx'],
  Level.ebbReturn: ['Pl Pr 2 Qz'],
  Level.lastSpark: ['D Pl 3 Cr Qd'],
  Level.theExchange: ['Wz 3 3 Qz 3 Qc'],
};

const variations = {
  Level.wetFuse: 'THM THM GWx B',
  Level.shuttle: 'Cr PAl D PAr',
  Level.breakwater: 'GLl AMr Jc',
  Level.icefall: glacier.lower,
  Level.afterglow: glacier.circuit,
  Level.lastCrossing: glacier.fullLoad,
  Level.motherLiquor: salt.lower,
  Level.undertow: tide.upper,
  Level.foundry: 'AHx AHx M B',
  Level.threeChimneys: 'Tx TWM M B',
  Level.elbow: 'Md TFMx',
  Level.cathedral: 'Cl Bl D Cd',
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
