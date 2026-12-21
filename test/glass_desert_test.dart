import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'deepworks_test.dart' show marks;
import 'spark_test.dart' show replay;
import 'star_programs.dart' show sparkRoutes;

void main() {
  Attempt solve(Level l) => replay(l, marks(sparkRoutes[l]!));
  for (final l in Level.values.where((l) => l.desert)) {
    test('${l.title} has a lossless escape', () {
      final run = solve(l);
      expect(run.outcome, Outcome.escaped);
      expect(run.circuit!.lost, 0);
      expect(run.circuit!.spent, run.circuit!.coils.length);
    });
  }
  test('buried copper insulates and cannot connect a jumper', () {
    final c = Attempt(Level.buriedLine).circuit!;
    expect(c.fixed[(4, 4)], SparkMaterial.pane);
    expect(c.contacts.contains((4, 4)), isFalse);
  });
  test('impact breaks a bridge but exposes a sleeved conductor', () {
    final slow = solve(Level.softStop).circuit!;
    expect(slow.desert!.cracked, isEmpty);
    final fast = replay(Level.softStop, marks('Pr')).circuit!;
    expect(fast.conducts(fast.desert!.cracked.single), isFalse);
    final other = solve(Level.secondSkin).circuit!;
    expect(other.conducts(other.desert!.cracked.single), isTrue);
  });
  test('equal pushes distinguish mass and film drag', () {
    for (final l in [Level.emptyShell, Level.slowLane]) {
      final run = Attempt(l, marks('Pl Pr 3'));
      while (run.step < HeatEngine.beat + 10 && run.outcome == null) {
        run.advance();
      }
      final pair = run.circuit!.parts.keys.where((b) => b.free).toList();
      expect(pair.last.drift.abs(), greaterThan(pair.first.drift.abs()));
    }
  });
  test('the tray first conducts on beat six', () {
    final a = Attempt(Level.lowFlame, marks(sparkRoutes[Level.lowFlame]!));
    final c = a.circuit!;
    while (a.step < 6 * HeatEngine.beat && a.outcome == null) {
      expect(c.contacts.contains((3, 3)), isFalse);
      a.advance();
    }
    expect(c.contacts.contains((3, 3)), isTrue);
  });
  test('a strip needs two beats after the pulse arrives', () {
    final a = Attempt(Level.hotWire, marks(sparkRoutes[Level.hotWire]!));
    final c = a.circuit!;
    int? start;
    while (a.step < 1800 && a.outcome == null) {
      a.advance();
      if (c.desert!.expansion.values.single > 0) start ??= a.step;
      expect(
        c.contacts.contains((6, 3)),
        start != null && a.step - start >= 2 * HeatEngine.beat,
      );
    }
    expect(start, isNotNull);
    expect(a.outcome, Outcome.escaped);
  });
  test('solder anchors only the pulsed shoe and resets on retry', () {
    final a = solve(Level.silverSeam);
    final c = a.circuit!;
    final fused = c.desert!.fused.single;
    expect(a.attached(fused), isTrue);
    expect(a.hasProperty(fused, Property.loose), isFalse);
    expect(c.movingContacts.values.where((b) => !a.attached(b)), hasLength(1));
    expect(Attempt(Level.silverSeam).circuit!.desert!.fused, isEmpty);
  });
}
