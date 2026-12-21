part of 'shaft.dart';

const forecastSteps = 240 * HeatEngine.hz;

typedef FailureForecast = ({
  Outcome outcome,
  int lastCastStep,
  int? loopStartStep,
  StallReason? reason,
  int? barrier,
  Property? property,
});

// The input is the complete deterministic program. Never copy the live
// particle lists, drawing paths, or progress history onto the worker.
// The worker keeps advancing its own copy until it finds an outcome or
// reaches its horizon. Results are keyed by step, so a late answer still
// applies to the live attempt. Cancel it when the attempt is replaced.
@visibleForTesting
Future<FailureForecast?> forecastFailure(
  Attempt run, {
  Duration? budget = const Duration(seconds: 5),
  ForecastWorker? worker,
}) async {
  final parts = [for (final mark in run.marks) mark.parts ?? emptySlot];
  final port = ReceivePort();
  try {
    if (worker?.cancelled ?? false) return null;
    final isolate = await Isolate.spawn(
      _work,
      (port.sendPort, run.plan, parts, budget, run.trackingRecoil),
      debugName: 'Nib failure forecast',
      onExit: port.sendPort,
      onError: port.sendPort,
    );
    worker?._attach(isolate);
    final message = await port.first;
    // An error arrives as a pair of strings. Exit without a result,
    // including after a cancel, arrives as null.
    if (message is List) throw StateError('${message.first}');
    return message as FailureForecast?;
  } catch (error) {
    // The ordinary live progress monitor remains authoritative.
    debugPrint('Failure forecast unavailable: $error');
    return null;
  } finally {
    port.close();
  }
}

/// Stops a running forecast worker when its attempt is discarded.
class ForecastWorker {
  Isolate? _isolate;
  bool cancelled = false;

  void _attach(Isolate isolate) {
    _isolate = isolate;
    if (cancelled) cancel();
  }

  void cancel() {
    cancelled = true;
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
  }
}

void _work(
  (SendPort, RoomPlan, List<Composition>, Duration?, bool) input,
) {
  final (port, plan, parts, budget, liveRecoil) = input;
  Isolate.exit(port, _simulate((plan, parts, budget, liveRecoil)));
}

FailureForecast? _simulate(
  (RoomPlan, List<Composition>, Duration?, bool) input,
) {
  final (plan, parts, budget, liveRecoil) = input;
  final run = Attempt(plan, parts.map(Inscription.assembled).toList())
    ..lookahead = true;
  final clock = Stopwatch()..start();
  var lastCastStep = 0;
  // Bound speculative work even if the state never repeats. Neither
  // reaching a limit nor a quiet stretch is proof that the path is blocked.
  // Repeating impulses can keep a liquid surface moving for several
  // minutes before the exact state returns. Extra time is evidence only
  // when the same live detector actually confirms a failure.
  final tidal =
      run.frost &&
      run.program.isNotEmpty &&
      run.program.every(
        (r) =>
            r.action == PhysicalAction.push || r.action == PhysicalAction.pull,
      );
  // Brine may still be redistributing after several recoil windows.
  // Keep the worker deadline and require the same live evidence.
  final extendedLimit = (run.canTrackBrine ? 900 : 450) * HeatEngine.hz;
  var extended = tidal || liveRecoil;
  while (run.outcome == null && run.step < extendedLimit) {
    run.advance();
    if (run.step % HeatEngine.beat == 0 &&
        (run.casts.isNotEmpty ||
            run.interactions.isNotEmpty ||
            (run.circuit?.pulse.isNotEmpty ?? false) ||
            run.waitingRule != null)) {
      lastCastStep = run.step;
    }
    if (run.outcome == null && run.step % HeatEngine.hz == 0) {
      // Continue the same simulation when recoil repeats.
      if (!extended && run.step >= forecastSteps) {
        if (!run.trackingRecoil) return null;
        extended = true;
      }
      if (budget != null && clock.elapsed >= budget) return null;
    }
  }
  final outcome = run.outcome;
  if (outcome == null || outcome == Outcome.escaped) return null;
  final barrier = run.blockedBy;
  return (
    outcome: outcome,
    lastCastStep: lastCastStep,
    loopStartStep: run.loopStartStep,
    reason: run.stallReason,
    barrier: barrier == null ? null : run.bodies.indexOf(barrier),
    property: barrier?.property,
  );
}
