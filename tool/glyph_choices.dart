import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial.dart';

Iterable<Inscription> choices(Level level) sync* {
  for (final action in <GlyphAction>[
    ...level.form.actions,
    if (level.hasPhysicalGlyphs) ...PhysicalAction.values,
  ]) {
    final transfer = action == HeatAction.transfer;
    final impulse =
        action == PhysicalAction.push || action == PhysicalAction.pull;
    final needsReach = action is! PhysicalAction || action.needsReach;
    final targets = action is PhysicalAction
        ? [
            null,
            if (impulse) ...[
              Property.heavy,
              level.spark ? Property.looseElectrical : Property.looseWet,
            ],
          ]
        : level.spark || level.form.usesStores
        ? [level.form.implicitTarget(action)]
        : [...Property.heatTargets, if (!transfer) Property.wetFlammable];
    for (final source
        in transfer
            ? (level.form.usesStores
                  ? [Property.pressurized]
                  : Property.heatTargets)
            : [null]) {
      for (final target in targets) {
        for (final reach in needsReach ? Spell.reaches : [null]) {
          final mark = Inscription.assembled((
            action: action,
            source: source,
            target: target,
            reach: reach,
          ));
          if (mark.compile() == null) throw StateError(mark.label);
          yield mark;
        }
      }
    }
  }
}

String tag(Inscription mark) {
  final p = mark.parts!;
  return [
    (p.action! as Enum).name,
    ?p.source?.name,
    ?p.target?.name,
    ?p.reach?.name,
  ].join('.');
}

String key(List<Inscription> strip) => strip.map(tag).join(' ');
