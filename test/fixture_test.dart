import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'granite_ledge.dart';
import 'room_support.dart';

void main() {
  test(
    'Granite ledge anchors the heater and fuel but leaves granite loose',
    () {
      final a = Attempt(graniteLedge);
      for (final row in a.grid.skip(2)) {
        expect(row, startsWith('##'), reason: 'The rock bank needs a footing');
      }
      expect(a.grid.last[2], 'v');
      expect(a.mounts[(3, 2)], (2, 2));
      expect(a.mounts[(3, 4)], (3, 5));
      expect(a.mounts[(5, 3)], (5, 4));
      expect(a.mounts.containsKey((4, 3)), isFalse);
    },
  );
  test('Borrowed Fire separates the water and lava with bolted iron', () {
    final a = Attempt(Level.borrowedFire);
    expect(a.grid[12].substring(4, 8), '#FF#');
    expect(a.grid[13].substring(4, 8), '#LL#');
    expect(a.grid[14].substring(4, 8), '####');
    expect(a.mounts[(5, 12)], (4, 12));
    expect(a.mounts[(6, 12)], (7, 12));
    for (var i = 0; i < 3 * HeatEngine.beat; i++) {
      a.advance();
      expect(a.mist, isEmpty);
    }
  });
  test('lava starts clear of water and ice in every thermal room', () {
    for (final plan in Level.campaign) {
      final a = Attempt(plan);
      for (final lava in a.sources.where((source) => source.isLava)) {
        for (final b in a.bodies) {
          if (!b.meltsToWater && b.property != Property.liquid) continue;
          final distance =
              (lava.column - b.column).abs() + (lava.row - b.row).abs();
          expect(
            distance,
            greaterThan(1),
            reason: '${plan.title} exposes (${b.column},${b.row}) to lava',
          );
        }
      }
    }
  });
  test('all 250 starting layouts have supported fixtures and solids', () {
    expect(Level.campaign, hasLength(250));
    for (final level in Level.campaign) {
      checkRoomSupport(level);
    }
  });
  test('the two batteries in Waxwing hang from the ceiling', () {
    final mounts = Attempt(Level.waxwing).mounts;
    expect(mounts[(4, 3)], (4, 2));
    expect(mounts[(5, 3)], (5, 2));
  });
  test('Crown Fork mounts both rings to the bank between them', () {
    final a = Attempt(Level.crownFork);
    expect(a.mounts[(4, 3)], (5, 3));
    expect(a.mounts[(6, 3)], (5, 3));
    final rows = [...a.grid]..[3] = '###.:.:.###';
    expect(
      () => Attempt(RoomPlan(Level.crownFork, rows)),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('missing fixture mount'),
        ),
      ),
    );
  });
}
