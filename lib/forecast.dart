part of 'shaft.dart';

const playStepLimit = 30 * HeatEngine.hz;
// Offline searches can outlast the player's deadline.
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
      (
        port.sendPort,
        run.plan,
        parts,
        budget,
        run.trackingRecoil,
        run._diagnostic,
        run.destination,
      ),
      debugName: 'Nib failure forecast',
      onExit: port.sendPort,
      onError: port.sendPort,
    );
    worker?._attach(isolate);
    final message = await port.first;
    if (worker?.cancelled ?? false) return null;
    // An error arrives as a pair of strings. Exit without a result,
    // including after a cancel, arrives as null.
    if (message is List) throw StateError('${message.first}');
    return message as FailureForecast?;
  } catch (error) {
    // The ordinary live progress monitor remains authoritative.
    debugPrint('Failure forecast unavailable: $error');
    return null;
  } finally {
    worker?._isolate = null;
    port.close();
  }
}

/// Stops a running forecast worker when its attempt is discarded.
class ForecastWorker {
  Isolate? _isolate;
  bool _cancelled = false;
  bool get cancelled => _cancelled;

  void _attach(Isolate isolate) {
    _isolate = isolate;
    if (cancelled) cancel();
  }

  void cancel() {
    _cancelled = true;
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
  }
}

void _work(
  (SendPort, RoomPlan, List<Composition>, Duration?, bool, bool, Outlet?) input,
) {
  final (port, plan, parts, budget, liveRecoil, diagnostic, target) = input;
  Isolate.exit(
    port,
    _simulate((plan, parts, budget, liveRecoil, diagnostic, target)),
  );
}

FailureForecast? _simulate(
  (RoomPlan, List<Composition>, Duration?, bool, bool, Outlet?) input,
) {
  final (plan, parts, budget, liveRecoil, diagnostic, target) = input;
  final marks = parts.map(Inscription.assembled).toList();
  final run = diagnostic
      ? Attempt.diagnostic(plan, marks, target)
      : Attempt(plan, marks, target);
  final progress = diagnostic ? null : ExitProgress(run);
  final clock = Stopwatch()..start();
  var lastCastStep = 0;
  // In diagnostic replays, a time limit is never evidence of a stall.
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
  final extendedLimit = diagnostic
      ? (run.canTrackBrine ? 900 : 450) * HeatEngine.hz
      : playStepLimit;
  var extended = tidal || liveRecoil;
  while (run.outcome == null && run.step < extendedLimit) {
    run.advance();
    if (run.step % HeatEngine.beat == 0) progress?.sample(run);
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
  // A quiet interval is only a candidate. The full replay must miss the
  // exit. Without a warning, leave the deadline to live playback.
  if (run.stallReason == StallReason.timeLimit &&
      progress?.firstWarningStep == null) {
    return null;
  }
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
