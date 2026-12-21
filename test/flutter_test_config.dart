import 'dart:async';

import 'package:glyph/shaft.dart';

// Players should never wait more than 30 simulated seconds for an escape or
// a failure. Any test that plays an attempt longer than that fails.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  HeatEngine.watchedStepLimit = 30 * HeatEngine.hz;
  await testMain();
}
