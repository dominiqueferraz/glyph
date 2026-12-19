part of 'shaft.dart';

const forecastSteps = 180 * HeatEngine.hz;

typedef FailureForecast = ({
  Outcome outcome,
  int lastCastStep,
  StallReason? reason,
  int? barrier,
  Property? property,
});

// The input is the complete deterministic program. Never copy the live
// particle lists, drawing paths, or progress history onto the worker.
@visibleForTesting
Future<FailureForecast?> forecastFailure(
  Attempt run, {
  Duration? budget = const Duration(milliseconds: 500),
}) async {
  final parts = [for (final mark in run.marks) mark.parts ?? emptySlot];
  try {
    final input = (run.plan, parts, budget);
    return await compute(_simulate, input, debugLabel: 'Nib failure forecast');
  } catch (error) {
    // The ordinary live progress monitor remains authoritative.
    debugPrint('Failure forecast unavailable: $error');
    return null;
  }
}

FailureForecast? _simulate((RoomPlan, List<Composition>, Duration?) input) {
  final (plan, parts, budget) = input;
  final run = Attempt(plan, parts.map(Inscription.assembled).toList());
  final clock = Stopwatch()..start();
  var lastCastStep = 0;
  // Bound speculative work even if the state never repeats. Neither
  // reaching a limit nor a quiet stretch is proof that the path is blocked.
  while (run.outcome == null && run.step < forecastSteps) {
    run.advance();
    if (run.step % HeatEngine.beat == 0 &&
        (run.casts.isNotEmpty ||
            run.interactions.isNotEmpty ||
            (run.circuit?.pulse.isNotEmpty ?? false) ||
            run.waitingRule != null)) {
      lastCastStep = run.step;
    }
    if (run.outcome == null &&
        run.step % HeatEngine.hz == 0 &&
        budget != null &&
        clock.elapsed >= budget) {
      return null;
    }
  }
  final outcome = run.outcome;
  if (outcome == null || outcome == Outcome.escaped) return null;
  final barrier = run.blockedBy;
  return (
    outcome: outcome,
    lastCastStep: lastCastStep,
    reason: run.stallReason,
    barrier: barrier == null ? null : run.bodies.indexOf(barrier),
    property: barrier?.property,
  );
}
