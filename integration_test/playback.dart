import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

Future<void> pumpPlayback(
  WidgetTester tester,
  Attempt run,
  int milliseconds,
) async {
  final step = run.step;
  await tester.pump(Duration(milliseconds: milliseconds));
  // A frame gap over a second pauses the room on a busy simulator.
  // Continue the same attempt without retrying a failed escape.
  if (run.outcome == null && run.step == step) {
    final resume = find.bySemanticsLabel(step == 0 ? 'Release Nib' : 'Resume');
    if (resume.evaluate().isNotEmpty) await tester.tap(resume);
  }
}
