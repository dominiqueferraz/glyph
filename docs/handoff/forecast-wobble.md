> **Historical handoff at `03c0ab2`.** The failures below describe the
> pre-integration branch. See [current campaign results](../04n-room-scores.md)
> and [forecast behavior](../06-technical.md) for the merged implementation.
> The [route probe](../../tool/route_probe.dart) now uses the live 30-second
> deadline by default. Set `DIAGNOSTIC=1` for the original extended horizons.

# Handoff: forecast wobbles, the 30 s rule and Push/Pull fade

Branch `codex/forecast-wobble` in the worktree
`/Users/dominique/Projects/glyph-forecast-wobble`, cut from `main` at 79adcf4
(the integrated campaign redesigns). Nothing is pushed or promoted. Drop this
folder and `tool/route_probe.dart` before promotion if they are not wanted.

## What the owner asked for

- Fix forecasts that miss repeats in rooms where Nib wobbles back and forth.
- A bounce that only escapes after minutes counts as a loop. Players should
  not wait for it. It is a physics artefact.
- No solution or failure should take more than 30 simulated seconds unless a
  room is doing real work. Tests longer than that are banned permanently.
  Fix the cause, or redesign the room.
- Keep forecasting after 500 ms instead of giving up.
- Push and Pull should fade with distance by the inverse-square law, with no
  effect outside the 3×3 reach. The reference distance is still undecided.

## Commits on the branch

1. `Speed up loose block and steam puff simulation`: about 20% more steps
   per ms overall, 29% in Frost. Every campaign single omission ends with
   the same outcome on the same step.
2. `Detect wobbles in still rooms for every kinetic strip`: `WobbleWatch(still:
   true)` in `lib/progress.dart`, `_stillRoom` in `lib/stall.dart`. Three
   16-beat windows, spans up to three cells, loose matching of bounds, drift
   tolerance of 0.05 cells per window. Flame away from condensate compares
   `remaining - recovered`, so passive refill does not hide a loop. Other
   forms keep the exact reserve: in Runout route 2 a Gale jet strengthens as
   the reserve refills and lifts Nib out.
3. `Fail any test attempt that runs past 30 simulated seconds`:
   `test/flutter_test_config.dart` sets `HeatEngine.watchedStepLimit`.
   `advance()` throws past it unless `lookahead` is set, which only the
   forecast worker and tools set.
4. `Keep forecasting past 500 ms instead of giving up`: `Isolate.spawn` with
   a `ForecastWorker` that `Room.restart` kills. Five second budget, same
   horizons. The forecast audit now catches 744 of 744 failures.

`bin/flutter analyze` is clean at every commit.

## Test status

`bin/test` gives +2521 −140. Each failure either runs past the new 30 s cap
or is a late-escape test that the loop ruling changed on purpose. The list is
in `forecast-wobble-failing-tests.txt`, grouped as follows.

- Slow solutions. Reference routes over 30 s in rooms 15, 50, 75, 148, 198,
  199, 227, 243, 245, 249 and 250 (30.3 to 37.7 s). These need redesigns.
  Bring proposals to the owner before changing any room.
- Failure sweeps that need more than 30 s to conclude, such as "no single
  glyph escapes within the forecast window" in the glacier, saltworks and tide
  caves tests. Faster detection or tighter sweeps.
- Late-escape tests in `test/forecast_test.dart` that now see a loop, as the
  owner ruled: sideways aiming late escape, temporary flat stretch, repeated
  impulses timing, old Twin Lift, recoil inside an outlet, Low Tide. Rewrite
  them to expect a loop, or delete them if they only covered the old rule.
- `contact-free steering chatter in a still room is a loop` uses The Leak,
  which is only confirmed at 63 s because the room keeps cooling. Move it to a
  case that settles within 30 s, such as The Kickoff (23 s).

## Long-bounce cases and their detection times

Strips use `route_probe` notation. Before the branch → now.

| Room | Strips | Before | Now |
|---|---|---|---|
| 6 The Interval | p0.2 p2.0 | 32 s | 16 s |
| 11 The Kickoff | p0.3 p0.5 p3.0 p5.0 | 39 s | 23 s |
| 17 The Leak | p1.6 p2.6 p5.6 p6.1 p6.2 p6.5 | 73 s | 63 s |
| 19 The Shuttle | p1.6 p6.1 p6.9 p9.6 | 44 s | 28 s |
| 20 The Rain Room | p0.5 p1.5 p1.7 p3.5 p5.0 p5.1 p5.3 p5.6 p6.5 p7.1 s5 | 23–126 s | 13–27 s |
| 22 The Conservatory | p4.8 p8.4 | 48 s | 17–23 s |
| 24 The Skating Hall | p4.6 p5.6 p6.4 p6.8 p8.6 | 26–52 s | 16–23 s |
| 42 Three Chimneys | p0.3 p3.0 | none | none |
| 75 The Salt Wheel | p1.5 p1.8 p5.1 p5.8 p8.1 p8.5 | none | none |

- The Leak is not a bounce. Nib chatters at the steering threshold in
  `_steer` (`lib/navigation.dart`), while the room cools until 53 s. A cooling
  timber can let Give fire again, so do not ignore the cooling.
- Three Chimneys cycles mist through evaporation and condensation. The Salt
  Wheel cycles immersion and heat exchange in Frost.
- Push and Pull fire once per beat, five times a second, at full strength
  anywhere in reach. Against rock Nib takes the whole kick and steering pulls
  it back, which drives the Rain Room and Kickoff jitter.

## Pending decision: the Push/Pull fade

Measured with the probe over 565 reference routes. Strength is
`min(1, (d0 / d)²)`, where `d` runs from Nib's centre to the nearest point of
the target's face.

| Full strength out to `d0` | Routes broken | Long cases |
|---|---|---|
| contact, 0.25 | 127 | most drop to 5–28 s |
| casting distance, 0.82 | 21 in 19 rooms | Rain Room worst 3 s, Salt Wheel loops at 38 s, Kickoff 16 s |

With `d0 = 0.82` the broken routes are in rooms 19, 28, 50, 54, 65, 69, 75,
80, 86, 88, 90, 114, 126, 137, 148, 194, 231, 241 and 250. A fade is a rule
change. Update the glyph docs, the in-game teaching and the Glyph lines
feedback, then replay and rebalance every affected room. The owner must
approve the reference distance and the rebalancing first. Insert this into
`_act` in `lib/mechanics.dart` before `final k =`, then multiply `k` by
`strength`:

```dart
var strength = 1.0;
final (left, top, right, bottom) = loose != null
    ? (tx, ty, tx, ty)
    : piece != null
    ? (piece.left, piece.faceTop, piece.left + piece.faceWidth,
        piece.faceBottom)
    : (col.toDouble(), row.toDouble(), col + 1.0, row + 1.0);
final gx = math.max(0.0, math.max(left - x, x - right));
final gy = math.max(0.0, math.max(top - y, y - bottom));
final d = math.sqrt(gx * gx + gy * gy);
if (d > d0) strength = d0 * d0 / (d * d);
```

Rejected after measuring: lower wall restitution (17–26 routes broken, no
long case shortened) and a steering centring latch (10 routes broken).

## Measuring

```bash
CASES="11:p0.3 20:p1.5" bin/test --no-pub -r expanded tool/route_probe.dart
```

Save the `PROBE|` lines from a baseline run and a candidate run, then compare
them. A full run takes about four minutes. Stagger parallel runs by about 45 s
to avoid a lipo race during compilation. `tool/forecast_audit.dart` checks
forecasts against live play in about a minute. `tool/engine_benchmark.dart`
times the campaign.

## Still to do besides the above

- Show one in-app screenshot of a detected loop, as `AGENTS.md` requires. Use
  the shared test simulator, not the owner's playtest device.
- Get separate approval for promotion to `main`, pushing and any pull request.
