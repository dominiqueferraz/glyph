import 'package:glyph/shaft.dart';

const _pushRight = (
  action: PhysicalAction.push,
  reach: Spell.right,
  target: Property.looseOrHeavy,
  source: null,
);
const _twoBeats = (
  action: PhysicalAction.wait2,
  reach: null,
  target: null,
  source: null,
);

extension LessonRoutes on Level {
  List<Composition> get physicalExamples => switch (this) {
    Level.corkLift => const [_pushRight],
    Level.interval => const [
      (
        action: PhysicalAction.push,
        reach: Spell.left,
        target: Property.looseOrHeavy,
        source: null,
      ),
      _twoBeats,
    ],
    Level.drawbridge => const [
      (
        action: PhysicalAction.pull,
        reach: Spell.downRight,
        target: Property.looseOrHeavy,
        source: null,
      ),
    ],
    Level.lastGrain => const [
      (
        action: PhysicalAction.pickUp,
        reach: Spell.left,
        target: Property.loose,
        source: null,
      ),
    ],
    Level.spillway => const [
      (
        action: PhysicalAction.pickUp,
        reach: Spell.downLeft,
        target: Property.loose,
        source: null,
      ),
      _twoBeats,
      (action: PhysicalAction.drop, reach: null, target: null, source: null),
    ],
    _ => const [],
  };

  List<Rule> get examples => switch (this) {
    Level.kindling => const [Rule(Property.flammable, Spell.ahead)],
    Level.thinGlass => const [Rule(Property.meltable, Spell.ahead)],
    Level.firstLight => const [
      Rule(
        Property.flammable,
        Spell.nearby,
        action: HeatAction.transfer,
        source: Property.hot,
      ),
    ],
    Level.siphon => const [
      Rule(
        Property.liquid,
        Spell.nearby,
        action: HeatAction.transfer,
        source: Property.hot,
      ),
      Rule(Property.meltable, Spell.ahead),
    ],
    _ => const [],
  };
}
