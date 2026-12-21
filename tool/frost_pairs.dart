// bin/flutter test --no-pub tool/frost_pairs.dart -r expanded
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/deepworks_test.dart' show marks;

void main() {
  test('common freeze and thaw pairs stop within three consecutive rooms', () {
    for (final code in const [
      'GLl AM',
      'GLr AM',
      'GLx AM',
      'GLx AMr',
      'GLd AM',
      'GLu AM',
      'GLz AM',
      'AM GLq',
      'AM GLz',
      'GLl AMr',
      'GLx AMd',
      'GLd AMu',
    ]) {
      var streak = 0, longest = 0, wins = 0, unresolved = 0;
      for (final level in Level.campaign.where((l) => l.frost)) {
        final a = Attempt.diagnostic(level, marks(code));
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
        }
        if (a.outcome == null) unresolved++;
        if (a.outcome == Outcome.escaped) {
          wins++;
          longest = math.max(longest, ++streak);
        } else {
          streak = 0;
        }
      }
      stdout.writeln(
        '$code · $wins wins · $longest consecutive · $unresolved unresolved',
      );
      expect(longest, lessThanOrEqualTo(3), reason: code);
    }
  }, timeout: const Timeout(Duration(minutes: 5)));
}
