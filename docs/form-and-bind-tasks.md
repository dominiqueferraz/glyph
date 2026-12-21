# Form reserves and Bind

See [form reserves](03-world.md#form-reserves), [Bind](04b-deepworks.md#bind) and [first visits](05-mobile.md#opening-home) for the rules. Room numbers below are in play order.

## Gameplay

- [x] Check the five current resource systems, the three cargo indicators and the physical simulation.
- [x] Give each form a variable starting charge. Show the current charge and the limits in play.
- [x] Apply consistent replenishment. End the attempt on depletion or overload. Include these outcomes in forecasts and results.
- [x] Add Bind to Assemble, Draw, the glyph reference and accessibility labels. Keep conditions out.
- [x] Bind touching solids, including blocks against walls. Exclude liquids and molten lava. Preserve heat exchange, buoyancy, gravity and momentum.
- [x] Use the current mass to determine joint strain and lifetime. Hanging loads and wall bonds must eventually snap.
- [x] Deduct a fixed charge per successful bond. Reserve one of three carry slots per live bond. Release the slot when the joint breaks or either end ceases to be solid. Show active bonds and occupied slots.
- [x] Include joint state and resource changes in loop detection. Verify that delayed breaks can still open an escape.
- [x] Rebalance affected rooms and stars. Update hints, help, diagrams and verified solutions.

## First room introductions

Show a dismissible introduction before play on first entry. Explain the form’s resource, how to replenish it, both failure limits and its characteristic interaction. Support replay and preserve saved progress.

- [x] 01 Flame — heat, ignition and melting.
- [x] 51 Frost — cold, freezing and thawing.
- [x] 101 Spark — charge, capacitors and circuits.
- [x] 151 Gale — air, tanks and lift.
- [x] 201 Lodestone — pulses, windings and magnets.

## Verification

- [x] Test targeting, cost, full cargo, multiple bonds, release, mass, heat, movement and delayed failure.
- [x] Test all five forms at both limits, recovery, forecasts and first-entry screens.
- [x] Replay every campaign room and star route. Check shortcuts and revised solutions.
- [x] Run `bin/flutter analyze`. Verify layout and input on iOS and Android. Capture the changes in use.
- [x] Complete the full `bin/test` run. Rerun the focused tests after the final interface and regression test edits.

## Verification notes

- [x] Replace the separate life meter with the primary reserve. Verify zero and overload on the same cast in all five forms.
- [x] Check 575 reference strips across 250 rooms, plus the printed solution key covering 474 escapes and 488 stars.
- [x] Confirm the seven 900-second Twin Bells cases. All seven now loop in 32–57.6 seconds. Two have empty Push sweeps. The remaining five repeatedly hit the same targets.
- [x] Check all 13 Trading Places cases. With full history, one exact repeat takes 195.8 seconds and the other twelve take 241. All thirteen repeat after 25 seconds. Forecasting continues through these repeats for Frost impulse strips. Timeouts leave the attempt live.
- [x] Check slow successful impulses in Low Tide, and replay Hot Coals with Bind removed. See [forecast tests](../test/forecast_test.dart) and [joint tests](../test/binding_test.dart).
- [x] Replay 5,000 Frost Push and Pull strips with the impulse stop disabled. None of 374 flagged strips escaped by 900 seconds. See the [control results and limits](04n-room-scores.md#frost-push-and-pull-forecasts).
- [x] Raise the standard forecast to 240 simulated seconds and retain both worker budgets. Trace the 29 open omissions, check vector and timing sensitivity, and guard delayed wins. See the [recoil audit](04n-room-scores.md#horizontal-recoil-audit).
