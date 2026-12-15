part of 'engine.dart';

/// One downward field, measured in cells and seconds. Upward impulses
/// retain their sign until gravity brings the object back down.
abstract final class Gravity {
  static const acceleration = 4.0;
  static const terminalSpeed = 3.0;

  static double fall(
    double velocity, {
    double limit = terminalSpeed,
    double displaced = 0,
    double mass = 1,
  }) {
    final dv = acceleration / HeatEngine.hz * (1 - displaced / mass);
    return math.min(limit, velocity + dv);
  }

  // A load travelling with the wisp also experiences air resistance.
  static double weight(double velocity) =>
      acceleration / HeatEngine.hz * (1 - velocity / terminalSpeed);
}
