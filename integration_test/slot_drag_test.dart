import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/deepworks_test.dart' show marks;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('drop on the last glyph wraps into the first slot', (
    tester,
  ) async {
    final original = marks('ALx GF THFx GFd');
    var attempt = Attempt(Level.firstLight, original);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: Room(
          initial: attempt,
          settings: GameSettings(),
          onAttempt: (next) => attempt = next,
        ),
      ),
    );
    await tester.pumpAndSettle();
    Offset center(int n) =>
        tester.getCenter(find.bySemanticsLabel(RegExp('Edit glyph $n[.]')));
    final start = center(3);
    final end = center(4);
    final drag = await tester.startGesture(start);
    await drag.moveTo(Offset.lerp(start, end, .5)!);
    await tester.pump();
    await drag.moveTo(end);
    await tester.pumpAndSettle();
    await drag.up();
    await tester.pumpAndSettle();
    expect(attempt.marks, [original.last, ...original.take(3)]);
  });
}
