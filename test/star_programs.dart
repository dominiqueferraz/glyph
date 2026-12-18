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
  Level.shelter: 'Pl Pl',
  Level.falseTwin: 'PEx 1 3',
  Level.handoff: '1 Lr',
  Level.inTheLee: 'Pr 3 Qx',
  Level.roundAgain: 'Pl Pr Qx',
  Level.quietBeat: '1 Pr 2 Pl Qx',
  Level.eyeOfTheStorm: 'Pl Pl 3 2 Pr Qx',
};

const variations = {
  Level.wetFuse: 'THM THM GWx B',
  Level.shuttle: 'Cz Pl D Pr',
  Level.breakwater: 'Pr GLl AM PHd',
  Level.icefall: glacier.lower,
  Level.afterglow: glacier.circuit,
  Level.lastCrossing: glacier.fullLoad,
  Level.motherLiquor: salt.lower,
  Level.undertow: tide.upper,
  Level.foundry: 'B M AHd',
  Level.threeChimneys: 'Tx TWM M B',
  Level.elbow: 'Md TFMx',
  Level.cathedral: 'Bl Cl 2 D',
  Level.conservatory: 'Bl Ll Cl D',
  Level.fork: 'Br Br TFFe TFFc THF THF',
};

List<Inscription> starProgram(String code) =>
    code.split(' ').map(_mark).toList();

// Extend the existing Deepworks route notation with the heat-only rooms.
Inscription _mark(String code) {
  if (code == 'AHd') {
    return const Inscription.assembled((
      action: HeatAction.take,
      source: null,
      target: Property.hot,
      reach: Spell.down,
    ));
  }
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
