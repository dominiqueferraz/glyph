import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final readme = File('README.md').readAsStringSync();

  test('local README links resolve', () {
    for (final link in RegExp(r'\]\(([^)]+)\)').allMatches(readme)) {
      final uri = Uri.parse(link[1]!);
      if (uri.hasScheme || uri.path.isEmpty) continue;
      final path = Uri.decodeComponent(uri.path);
      expect(
        FileSystemEntity.typeSync(path),
        isNot(FileSystemEntityType.notFound),
        reason: path,
      );
    }
  });

  test('README reports the available campaign stars', () {
    final count = Level.campaign.fold<int>(
      0,
      (n, level) => n + level.starCount,
    );
    expect(readme, contains('Collect $count stars.'));
  });
}
