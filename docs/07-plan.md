# 07 · Implementation plan

[Design index](README.md) · [Next — Spoiler-light trial cards](08-trials.md)

## Delivery promise

Each numbered build ends with a **complete, repeatable game on a phone**. Give the player the new room, a way to win, a legible way to fail, pause, retry and access to previous rooms. Keep the last working version available while the next one is being developed. Do not spend a delivery on an engine demo, a disconnected editor or a collection of effects.

**Playable today.** The [playable order](04o-campaign-order.md) mixes locations and alternates short lessons with longer challenges in Flame, interleaves Frost locations and revisits earlier skills across all fifty Spark rooms. This plan and the [room book](04-dungeons.md) use the original design numbers. Rooms 01–50 cover Flame Nib, including momentum and cargo in [The Deepworks](04b-deepworks.md) and an eight-slot finale in [The Kilns](04d-kilns.md). Rooms 51–60 introduce Frost Nib in [The Frozen Coast](04f-frozen-coast.md). Rooms 61–70 use sponge buoyancy, shared water and return trips in [The Tide Caves](04h-tide-caves.md). Rooms 71–80 share liquid capacity between freezing and dissolving in [The Saltworks](04i-saltworks.md). Rooms 81–100 finish Frost with [The Hanging Glacier and The Thermal Divide](04g-frost-finale.md), including a [two-part finale](04g-frost-finale.md#two-part-finale) in 99–100. Spark rooms 101–120 connect [sliding jumpers](04j-spark-trials.md) and [wind-driven reeds](04k-thunder-reeds.md). Rooms 121–140 add [The Glass Desert](04r-glass-desert.md) and [The Electric Reef](04q-electric-reef.md). Rooms 141–150 conclude Spark in [The Drowned Exchange](04s-drowned-exchange.md). Rooms 151–160 introduce Gale in [The Seed Vault](04t-seed-vault.md). Rooms 161–170 extend air routing and cargo in [The Organ Cliffs](04u-organ-cliffs.md). Rooms 171–180 combine scooping, recoil and rising air in [The Black Dunes](04v-black-dunes.md). Rooms 181–200 add cork and wet braid to the air puzzles and close with [two four-star rooms](04w-gale-finale.md). Rooms 201–250 introduce [Lodestone](04x-lodestone.md), directional pickups and remote lifts.

The Hollow Cube has [trial locations for the outstanding action joins, rewind and plume experiments](hollow-cube-studies.md#trials-for-controls-and-replay). They remain proposals.

## Original delivery plan

Builds 2–8 keep their original proposal numbers. Some ideas, including carrying water and drawing glyphs, are already playable in other rooms. Rewind and joining separate actions remain proposals. Joined properties already work in a single glyph. The next build starts with what was learned in the last trial. If a feature needs longer, continue delivering improvements to the last playable room, with a named experiment the player can try. Internal test fixtures and unfinished tools stay outside the trial menu.

| Build | Playable change | Main dependency | What the player can decide |
|---|---|---|---|
| 1 | A timber gate and a flooded bend | First small mobile game loop | Is watching Nib make progress enjoyable? |
| 2 | A sequence that can save or extinguish Nib | One reliable physical transfer | Can I predict the order? |
| 3 | Two wet passages, joined glyphs, condensation and rain | A transferable heat budget and clear slot order | When should I channel heat and when should I store it? |
| 4 | The entire Siphon and rewind | Predictable wet crossing | Can I diagnose a problem several steps upstream? |
| 5 | Rebound, steam impulse and falling glass | Siphon recording and contact accounting | Can I influence movement without steering? |
| 6 | Carrying water, drying moss and changing inertia | Working phases, contacts and momentum | Is transporting matter worth the burden? |
| 7 | A spell editor tested in a real room | Stable meanings and reference programs | Can I invent and correct a spell? |
| 8 | A two-route finale and a twelve-room collection | Proven earlier rooms | Which strategies are worth building a campaign around? |

## Build 1 · First Light

**Trial entry** — [01 Kindling through 04 The Siphon](04-dungeons.md#01--kindling). Target a two-minute first session.

**Playable now.** All four rooms use the same editor, heat budget rules and left-to-right pass. Kindling and Thin Glass teach three strokes on blank paper. First Light adds a source. The Siphon combines two glyphs. Drawing, assembly, recovery, debug stepping, the returning water, wet films and falling glass arrived in the first playable build. Later milestones below describe experiments with that foundation. Read them as proposals. Changes to the rules still need approval.

1. Release Nib with no mark in First Light. Check that Nib moves during the selected delay, then the game explains the blocked timber and offers an edit. With **Immediately**, the same warning appears before Nib moves.
2. Try the Kindling glyph with Ahead and Nearby. Check that Nib runs out of heat each time. Check that Transfer from Hot with Ahead misses both wells. Aim ↗ and follow one grain from the burning timber to its resting place. Change only the reach and check that Nearby draws from both wells in turn.
3. In The Siphon, try ↘ and Nearby on Hot → Liquid with Ahead and Nearby on Give to Meltable. Check that reversing the payments stalls when the glass is out of range of every heat source. Record the waterline, actual donors, remaining reserves, panes left standing and heat at escape.
4. Check the two input methods with the same intended rule. Retry it, change one part and reopen the other room. Confirm each room keeps its own attempt for the session.

**Evidence.** The [First Light playthrough](../integration_test/first_light_test.dart) covers a stall, extinction, ash contact and a full gate burn. The [Siphon playthrough](../integration_test/siphon_test.dart) compares ↘ and Nearby on water, then Ahead and Nearby on glass. The [heat action tests](../test/heat_action_test.dart) check each direction and both endpoints at the edge of range. The [room tests](../test/shaft_test.dart) check geometry and outcomes.

**Trial decision.** Ask what caused adjacent blocks to warm when only the right one received a pulse. In The Siphon, ask which change affected the water and which affected the glass. Use the [observations from earlier trials](09-design-decisions.md) to decide whether to adjust the feedback or the room.

## Build 2 · Last Spark

**Trial entry** — [05 Last Spark](04-dungeons.md#05--last-spark). Keep rooms 01–04 available.

1. Add a finite geothermal reservoir with an exposed hot face. Use the existing Take action and Hot property to test local reach and core capacity.
2. Reuse the four slots and left-to-right pass from The Siphon. Show each successful transfer. Permit swapping, removing and restoring a rule. Surface the most recent skip reason.
3. Extend pause-to-edit and debug stepping to support replay from the beginning with timed edits. Show when a change is pending and when it takes effect.
4. Set up the simultaneous-match encounter. Show Nib trying to advance during both successful and failed scans.

**Prove it.** Reverse the order and reproduce the two different outcomes. Confirm every pass starts at the left, skips cost nothing and each debit and credit settles before the following slot. A full core must leave the donor unchanged. Check multiple pause edits do not duplicate a pulse.

**Trial decision.** Ask the player which glyphs will act before they step. If the result surprises them, check whether they saw the effect of the first glyph on the second. Keep a single reading order.

## Build 3 · The returning water

**Trial entry** — [06 The Returning Pool and 07 Rain Shadow](04-dungeons.md#06--the-returning-pool). This is the largest modelling risk. Deliver the two rooms as separate playable updates if useful.

1. **First playable update, 3A.** Reuse the two heat signs in a one-cell sill. Allow joining and separating them. Isolate the existing water cycle on one cold collecting surface so that the effect of each returning drop is measurable. Keep the geometry small enough to follow one drop. Give the player an actual exit up the far well and time to see the refill.
2. Show current clearance, donor and receiver in inspection. Provide the cold and warm ceiling variants as replayable room choices. Check the cycle in the absence of Nib by replaying the same supplied heat in a test fixture.
3. **Second playable update, 3B.** Move the drainage lip over Nib's path, add the timber gate and expose the split between deliberate spending and contact cooling. Keep the dry comparison. Show beads attaching, evaporating or falling away.
4. Tune the two crossings with the [water measurements](03a-water.md#measurements-for-every-water-trial). Where the early room looked forgiving, the new room should reveal the value of keeping a reserve.

**Prove it.** Show a win with water returning behind Nib, a run in which it comes back too soon and a run where rain changes the outcome at the gate. Confirm mass and energy balance through repeated cycles. Compare the direct channel with separate marks under identical initial conditions. Changing Nib's location alone must never trigger a refill.

**Trial decision.** Can the player distinguish heating too little, waiting too long and losing heat in transit? If the three failures look identical, improve the film, drip and core feedback before adding the longer dungeon.

**Scope cut.** Restrict the room to one collecting surface and one connected basin first. Keep the evaporation, cooling, condensation, falling water and actual heat exchange in the first public water trial.

## Build 4 · The Siphon revisited

**Trial entry** — [08 The Siphon revisited](04-dungeons.md#08--the-siphon-revisited). Use the existing U-bend with a protected exit.

1. Reuse the connected three-cell basin. Make navigation seek a continuous path under the pillar, then up the right-hand shaft. Test natural turning and avoiding corner cuts while the level changes.
2. Add three ordered slots and brittle-solid selection. Use the common support model and a temperature-dependent glass mixture. Route the first softened mass into a real catch pocket.
3. Add periodic checkpoints, a scrubber and a safe way to compare two histories. Show the energy account with links to the relevant instants. A complete room with replay from the beginning can be trialled before fine scrubbing is ready.
4. Tune the exposed seam, headspace and drip locations. Compare minimum clearance with excess evaporation. Use the ideal budget as a lower bound, then measure the actual passage.

**Prove it.** Capture one escape with a pane left intact, one loss from excess spending and one alternate attempt from just before the boil. Rewind into the middle of a transfer, a droplet contact and the instant of support loss. An unchanged replay must recover the same state, outcome and balance. Compare two visual seeds.

**Trial decision.** Does the player use rewind to change an earlier decision? If they repeatedly need frame-perfect edits, widen the physical margin and verify an uninterrupted solution before adding complexity.

**Milestone.** This is the first complete demonstration of the long-term puzzle loop. It is a sensible point to reassess room length, instructional friction and performance before expanding the simulation.

## Build 5 · The Falling Pane

**Trial entry** — [09 The Falling Pane](04-dungeons.md#09--the-falling-pane), alongside the original protected Siphon.

1. Couple the existing plume to motion. Add a fourth slot and an inward momentum sign. Limit the transfer to available directed impulse. Make the donor's change visible.
2. Author the angled shoulder and lateral space. Remove the catch lip in this variant. Use the same glass, now able to meet the moving core.
3. Resolve partially molten contact through relative velocity, film retention, shear, cooling and continued phase change. Show an ash replay beside a heavy contact during review. Confirm that moving matter can separate around the same body.
4. Give this room two objectives to try independently. Escape without touching the fall. Then survive a glancing or enveloping contact using the remaining heat and the material's own motion.

**Prove it.** Record a clean miss and a recoverable drag, plus a failure. Measure downward displacement, retained film and energy needed for drainage. Repeat with a cooler lump. A loss of heat cannot spontaneously complete melting. Confirm that thrust never moves the rock and that reducing decorative particles does not change the path.

**Trial decision.** If the dodge looks like luck, improve the pre-release sag and show the trajectory during inspection. If the coating behaves like a fixed stun duration, revisit the physical model before using it in other rooms.

## Build 6 · The Hanging Garden

**Trial entry** — [10 The Hanging Garden](04-dungeons.md#10--the-hanging-garden).

1. Add pore capacity, retained water, voluntary cargo and pickup or deposit strokes. Reuse the water, combustion and contact processes. Distinguish a carried droplet from surface wetting.
2. Update mass, momentum and thermal contact during pickup, transport, evaporation and deposit. Add a clear cargo readout and a separate surface-film indicator.
3. Use the wet gate, porous receiving patch and weak current to compare extraction with direct drying. Try a run still carrying the load and one that deposits it first.
4. Add a second unnamed fuel sample made only of existing constituents in a review fixture. Check that it works without a new material-specific interaction.

**Prove it.** Track one quarter measure through each route. Full cargo and full pores must refuse further transfers. Replaying a pickup cannot create water. Compare loaded and unloaded acceleration under identical forces. Confirm the earlier rain room behaves consistently with an empty cargo hold.

**Trial decision.** Keep the quantity and surface restrictions that players can explain. If receiving and carrying are confused, separate their visible signs before adding another cargo type.

## Build 7 · Composing a spell

**Trial entry** — [11 Two Kinds of Liquid](04-dungeons.md#11--two-kinds-of-liquid), with the same editor available in earlier rooms.

1. Start from a saved prepared program. Expose the centre, outline, boundary and property signs as separately editable pieces. Keep joining, splitting and slot order visible.
2. Provide a nested composition pad, an exact sentence reading, target preview and an easy way to remove one mistaken part. Save favourite programs locally.
3. Compare piece selection with a drawing study on the same meanings if the drawing direction is ready. Keep prepared and selectable alternatives playable regardless of recognition quality. A drawing experiment can be a second update of the same room.
4. Use an unfamiliar combination and the competing liquid targets to distinguish an expression error from a physical surprise.

**Prove it.** Construct the same program using two methods and compare the instruction trace. Reverse heat direction and change only scope. Test an ambiguous stroke, a full strip during a split, an incompatible pair and a valid rule with no current target. Confirm all can be corrected without losing the rest of the spell.

**Trial decision.** Record which method made the player feel able to invent something. Measure mistaken commitments and repair effort separately from solve time. Defer the final drawing decision if only prepared and assembled marks have been tried.

## Build 8 · The Long Way Home

**Trial entry** — [12 The Long Way Home](04-dungeons.md#12--the-long-way-home), plus the entire twelve-room set.

1. Build the fork with two potential paths and a common glass exit. Anchor both ledges to the surrounding rock. Preserve the same route preference and glyph semantics used in the earlier rooms.
2. Reproduce both escapes using different physical causes. Display the surviving heat, selected route and program at the result. Keep both saved attempts.
3. Arrange the twelve rooms into a small collection with local progress, room selection, one-tap replay and an optional second-solution invitation. Keep every trial room accessible.
4. Conduct the full replay, phone layout, accessibility, interruption and performance review. Rebalance only with the cause of each failure recorded. Recheck all rooms touched by a shared change.

**Prove it.** Finish all ten from a fresh start without special tools. Reopen the collection offline. Replay the alternate route on each supported phone platform. Confirm no prior save was silently replaced. Show the same result with muted sound and reduced decoration.

**Trial decision.** Choose the next group of rooms from interactions players deliberately reused. If the fork yielded one real route, change the geometry or resource trade before describing it as an open puzzle.

## What accompanies every handoff

- A runnable, versioned local build for the agreed playtest phone, with launch instructions, the new room selected and the previous build recoverable. Agree the installation route before the first delivery. Keep local trials separate from store distribution.
- A short list of differences, known issues, controls and the corresponding [trial card](08-trials.md). Place solution explanations behind the designer notes.
- At least one legible capture of the running feature and a recorded success and failure. For moving material, include a sequence that shows the cause and result.
- Verification results for earlier rooms, physical balances, determinism, layout and actual device coverage. Identify anything still unverified.
- A place to record what was expected, what happened, the attempt identifier and the single change most worth testing next.

If an experiment fails, keep the last stable build as the default, leave the experimental room identifiable and make the next delivery answer the unresolved question. Advancing by calendar alone would bury the evidence from the trial.
