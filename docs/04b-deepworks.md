# 04B · The Deepworks and the next five chapters

[Design index](README.md) · [Playable rooms 01–14](04-dungeons.md#the-thaw) · [Material library](03c-library.md)

**Playable rooms 15–28 · Planned rooms 29–78.** The Deepworks introduces five actions and eight materials. Five later chapters divide the remaining forty materials. Rooms 01–14 retain their heat vocabulary. The [room data](../lib/shaft.dart) and [replays](../test/deepworks_test.dart) define the current layouts and demonstrate every opening.

## The rules a player can predict

Pip seeks a marked exit on any edge. Prefer fewer obstructions, then the shorter path. Reconsider the route when a gap changes. **Ahead** follows that route and arrows stay fixed in the room. A bottom exit leaves gravity pointing down and steam rising. Draw daylight beyond each real opening. An ordinary pool bed stays closed.

Heat uses **Give**, **Take** and **Transfer**. Momentum uses **Push** and **Pull**. Carrying uses **Pick up** and **Drop**. **Wait** is the sole control glyph. The player programs the sequence and Pip flies autonomously.

| Target | Push | Pull | Pick up |
|---|---|---|---|
| Fixed wall, Heavy | Pip recoils away from the selected face. | Pip accelerates toward that face. | The attachment prevents pickup. |
| Loose granite, Heavy | The block and Pip separate if there is room. Pip usually moves farther. | Both approach. A socket or floor can restrict the block. | A whole block exceeds the weight limit. |
| Broad cork stone | Slides away across water. | Follows Pip until it meets a bank. | A whole slab is too bulky even when light. |
| Released load | Scatters or shifts in the direction of the impulse. | Draws closer but stays outside Pip. | Only the portion that fits by size and weight comes aboard. |

**Heavy and fixed are independent.** A wall can win the same Heavy match as a loose block. Highlight the selected face, including when it is behind Pip. A left wall gives a rightward reaction to Push and a leftward reaction to Pull. Use the floor to rise or the ceiling to descend. A Pull can brake an approach. An opening has no face to push against.

**Proportional response.** Default momentum is 1 per Push or Pull. Resolve the interaction along the line between Pip and the selected target. Give the two sides opposite impulses. A fixed face passes its share to the terrain. For each free body, the change in velocity equals impulse divided by moving mass. Add it to the velocity already present. Size affects fit, contact and available clearance. Weight affects carrying and the response to an impulse. Respect support, friction and collisions. No glyph moves a target a guaranteed number of squares.

**Small loads.** Pip has [empty mass 1](03-world.md#pips-body) and can hold 0.5 mass and 0.5 volume. Each scoop of loose matter takes at most 0.25 volume. A large light object can fail the size check and a small dense one can fail the weight check. Loose grains and water can divide. A solid must fit whole. Mix momentum on pickup. Drop releases cargo at Pip's position with Pip's velocity. It can miss, spill or land on a different surface. The same impulse produces 80% of the empty velocity change at 0.25 added mass and about 67% at 0.5, before other forces.

**One carrying rule.** Pick up uses reach alone. All portions share one size and weight budget, even when Pip carries more than one material. Drop takes no arguments. When its slot runs, release the entire load here, even if Pip has barely moved. An empty Drop skips. No material, direction, opening or change of surroundings triggers release. Pick up followed immediately by Drop is a useful failed experiment.

## Timing a repeating program

Use the [existing 200 ms beat](02-glyphs.md#execution-order). Programs without Wait still make one left-to-right pass every beat. Empty slots and unavailable actions skip immediately. A Push can change velocity before Drop in the same pass. Movement into a different cell takes simulation time.

- **Wait 1, Wait 2 and Wait 3** occupy one slot each and last 0.2, 0.4 and 0.6 seconds of game time respectively. Show one to three beat marks in Draw and Assemble. Below the glyph, fill one dot per remaining beat. Empty dots show the programmed duration when idle. Keep the chamber free of text prompts. A longer delay costs another slot.
- When a Wait runs on beat *b*, suspend the sequence and resume at the next occupied slot on beat *b + duration*. No earlier slot repeats during the delay. Consecutive waits add. If Wait is last, the next slot is the first occupied slot of the next pass. Otherwise, after finishing the resumed pass, start the next pass on the following beat. Extra empty slots never lengthen a cycle.
- Wait always runs, even after a missed pickup or a skipped Push. It has no target and never checks the environment. While it runs, Pip steers, objects move, water flows, heat conducts and fires spread. Escape or extinction ends the run immediately. Pausing freezes both clocks.
- Keep the next slot and remaining beats in saved attempts, forecasts and loop comparisons. A running countdown alone cannot establish a stall. Retry starts at slot one with no outstanding delay. A repeating program of only waits must still allow a genuine stall to be detected.

**Worked example.** In room 23 try `Pick up → | Push ← | Wait 2 | Pull ← | Drop | Give Flammable ↘`.

| Beat | Time | What happens |
|---|---|---|
| 1 | 0.2 s | Take a quarter measure of sand. Push off the left wall and start Wait 2. |
| 2 | 0.4 s | Pip travels with the sand. One beat remains. |
| 3 | 0.6 s | Pull back and release. The load inherits Pip’s velocity after braking. The final slot checks for fuel. |
| 4 | 0.8 s | Restart at Pick up. A missed pickup still leads to the next timed pass. |

Across the run one quarter measure reaches the pit and Pip escapes to the right. Removing Wait leaves the sand near the start. Dropping before Pull or waiting three beats returns it to the pile. Removing any one of the six slots loses the single-portion delivery or the escape. Two slots suffice to escape without that delivery.

## When to add slots

| Rooms | Available slots | Purpose |
|---|---:|---|
| 01–02 / 03–14 | 1 / 4 | Preserve existing levels, saved programs and timing. |
| 15–22 | 4 | Introduce Push, Wait, Pull, Pick up and Drop through the layouts and glyph feedback. All physical glyphs are available from room 15. |
| 23–37 | 6 | The Counterweight’s delivery uses all six slots. Rooms after 28 are planned. |
| 38–78 | 6 by default, 8 on evidence | Test the first eight-slot cycle in 38. Expand from the first room that earns it and retain that capacity thereafter. Recheck at each later chapter finale if six still suffice. |

**Decision rule.** Replay the longer route with each slot removed, then try shorter sequences, reordered actions, different reaches and different delays. Expand only if the smaller capacity loses a distinct, readable strategy. A shorter escape along another route is welcome. Never add empty steps to make a program look longer. The first group of rooms after an increase should still reward compact solutions.

Show six as two rows of three and eight as two rows of four in reading order. Check the countdown, room framing and both editors on the smallest supported phone before widening the program. Keep the active slot visible throughout a delay.

## Rooms 15–28

Five numbered rooms teach the new glyphs. Each starts empty, accepts any escape and awards the Escape star and any [bonus stars](04c-stars.md) earned on that run. The [tutorial tests](../test/physical_tutorial_test.dart) run each suggested program and remove one instruction at a time. The first four glyph slots stay available throughout these lessons.

- **15 and 16.** Move the cork with a single Push. In The Interval, reverse the aim and leave two beats between impulses. Push Ahead can also clear The Interval because Pip changes aim as the route turns. Both ideas come back in The Kickoff.
- **18.** Pull the cork toward Pip to clear a rightward passage. The Elbow then uses the same action on an attached face.
- **20.** The Last Grain already has a one-glyph solution. Pick up only as much sand as Pip can carry.
- **22.** Carry water to a rush. An immediate Drop leaves the exit blocked. Combine Pick up, Wait 2 and Drop before adding recoil, braking and heat in The Counterweight.

Dimensions are columns × rows of square cells. Each material has its own cell and state. A run of adjacent cells can form one continuous surface. Arrows in the overview mark exits. In the program sketches below, arrows choose a reach. Slashes separate slots in the route table. The table shows the available slots, including any left empty.

| Room | Grid | Exits | First material | Slots | Timing or action to discover |
|---|---|---|---|---|---|
| 15 · The Cork Lift | 6×5 | Top ↑ | D2 · Cork stone | 4 | Push the floating slab off the opening. |
| 16 · The Interval | 7×7 | Left ← | — | 4 | Wait between pushes. |
| 17 · The Kickoff | 7×9 | Right → | — | 4 | Push a floating slab or recoil from a wall. |
| 18 · The Drawbridge | 5×4 | Right → | — | 4 | Pull the slab out of the passage. |
| 19 · The Elbow | 6×11 | Bottom ↓ | — | 4 | Pull against the ceiling to brake a descent. |
| 20 · The Last Grain | 8×8 | Left ← | D4 · Sand pocket | 4 | Pick up a small load and feel its weight. |
| 21 · The Dry Span | 9×9 | Bottom ↓ | A1 · Pleated rush | 4 | Wait between a Pull and a thaw. |
| 22 · The Spillway | 8×4 | Bottom ↓ | — | 4 | Delay Drop until the water reaches the rush. |
| 23 · The Counterweight | 7×12 | Top ↑ or right → | D1 · Loose granite | 6 | Brake and Drop before burning a support. |
| 24 · The Undercroft | 9×10 | Left ← or bottom ↓ | C1 · Pitch sludge | 6 | Let granite move before softening its support. |
| 25 · The Rain Room | 8×12 | Bottom ↓ or right → | B2 · Pumice comb | 6 | Deliver water beside a dripping comb. |
| 26 · The Skating Hall | 10×8 | Left ← or top ↑ | H4 · Polished basalt | 6 | Vary the braking beat on polished stone. |
| 27 · The Copper Tree | 9×13 | Right → or bottom ↓ | E1 · Copper vein | 6 | Let heat spread between a cast and a Push. |
| 28 · The Cathedral | 10×14 | All four edges | — | 6 | Use different release and braking times for four exits. |

### Replayed routes

Each sequence repeats in reading order. An unqualified Push or Pull can act on a loose body or an attached face. An arrow is a fixed reach. The exit direction is the actual result of the simulation.

| Room | First escape | Another escape |
|---|---|---|
| 15 | Up · Push → | Up · Push ← / Push → |
| 16 | Left · Push ← / Wait 2 | Left · Push Ahead |
| 17 | Right · Push → / Wait 3 | Right · Give Flammable Ahead / Push ← |
| 18 | Right · Pull ↘ | Right · Pull ↘ / Wait 3 |
| 19 | Down · Give Meltable ↓ / Wait 3 / Pull ↑ | Down · Give Flammable Nearby |
| 20 | Left · Pick up ← | Left · Give Flammable Nearby |
| 21 | Down · Pull → / Wait 2 / Give Meltable Nearby | Down · Give Flammable Ahead |
| 22 | Down · Pick up ↙ / Wait 2 / Drop | Down · Pick up ↙ / Wait 2 / Pull → / Drop |
| 23 | Right · Six-slot delivery above | Up · Pick up → / Give Flammable ↗ |
| 24 | Left · Give Meltable Nearby / Wait 2 / Pull ↑ | Down · Push ← / Wait 3 / Give Meltable Nearby |
| 25 | Down · Pick up ↙ / Wait 2 / Drop | Right · Give Flammable → |
| 26 | Left · Pick up Nearby / Push ← / Wait 2 / Drop | Up · Push → / Wait 2 / Pull → / Give Flammable Ahead |
| 27 | Right · Give Meltable ↘ | Down · Give Meltable Nearby / Wait 2 / Push Ahead |
| 28 | Up · Give Meltable ↑ | Right · Give Meltable Nearby / Wait 2 / Pull ↑ |
| 28 | Down · Pick up ↙ / Wait 2 / Drop | Left · Give Flammable ← / Pick up ← |

### Changes after simulation

- With unit impulses and delays of 0.2–0.6 seconds, the second wall in the original long jumps was out of reach. Keep the faces close together. Let the player vary the interval without moving the exit lights. In room 19 Wait 2 exhausts Pip on the glass route, while Wait 3 gives enough time to get through. A timber bypass replaces the rope at the bend.
- Room 20 has a timber bypass around the sand. Room 21 uses a short Pull across the ice and a timber bypass. Its rush contracts with absorbed meltwater. A single impulse cannot span the original wide gap.
- In room 23 sand sits to the right. Timber above it and under the granite lets the same heat action choose either route. Pitch first appears in 24. In 24 the granite can move before its support softens. The outlet depends on how the player approaches the shelf.
- In room 25 the comb drips into a separate basin. Water carried from the left can reach the rush. A timber gate guards the high route above the cork. In room 26 the polished approach weakens braking. Neither room checks for a particular number of beats.
- Room 27 has two copper branches around the ice bed and pitch support. Heating the support and opening the ice passage produce distinct escapes. In 28 the glass is above Pip, the sand and timber are to the left, and the water is diagonally below. Omitting Wait from the right-hand program sends Pip upward.

### Material key

| Cell | Shared physical properties |
|---|---|
| C · Cork stone | Free square, mass 0.38, displaces water. Too bulky to carry. |
| S · Sand pocket | Divisible floor fill, initial volume and mass 0.6. A scoop changes clearance. |
| A · Pleated rush | Pore volume 0.25. Contracts upward by four times the absorbed volume. |
| N · Granite | Free square, mass 2. Heavy even after losing its support. |
| T · Pitch | Meltable support with heat limit 4. Released material uses the molten flow solver. |
| Q · Pumice comb | Holds 0.5 and leaks up to 1/32 per beat when the lower face is open. |
| Z · Polished basalt | Fixed Heavy wall with 14% of ordinary braking friction. |
| K · Copper vein | Attached thermal store, capacity 32 and conductivity 4. |

## Where the other forty materials enter

Use five ten-room chapters. Each half introduces four materials one at a time, then gives the fifth room entirely to combinations. Each row pairs two first appearances in successive rooms. The third column specifies a later test for **both** materials. Each chapter also brings back earlier materials and actions. If a specimen does the same job as an existing one in both tests, hold it back and use its room for a second route.

The checkpoints below test fixed delays. Each time window must tolerate small changes in starting position and load. Change the layout if the player would have to watch a hidden timer or time a tap.

### 29–38 · The Wickworks

**How far can a little water travel?** Start with a familiar rush. Let one small delivery help one path and obstruct another. Reuse cork stone, pumice and the dry span.

**33 · First repeating delivery, six slots.** Try `Pick up ↓ | Push ← | Wait 3 | Drop | Push → | Wait 3`. Put two short facing launch walls across a narrow gap. Collect on the left, release over the wick on the right and return. The final Wait spaces the next pickup. Require more than one small delivery to swell the braid and expose an exit. Check that the refill and second landing really occur with autonomous steering. Once the leak closes, the new route should take Pip beyond the walls.

**38 · First eight-slot trial.** Move the landing to one narrow root and shorten the pickup shelf. Try `Pick up ↓ | Push ← | Wait 3 | Pull ← | Drop | Push → | Wait 2 | Pull →`. The first Pull brakes a loaded crossing before release. The second brakes the lighter return before the next pass. Put a short trailing face within reach at each brake. Compare against the six-slot shuttle with retuned delays, then against both seven-slot versions. If the two brakes do not independently change where the load lands and where Pip returns, keep six slots.

**Compare at the same pace.** Both shuttles start on beat 1, release on beat 4 and restart on beat 7, a 1.2-second cycle. In 33 the final Wait 3 leads directly into the next pass. In 38 the return Wait 2 resumes at the braking Pull on beat 6. The next pass starts one beat later. Run both programs on the same layout and compare the landing positions, the second pickup and the first exit that opens.

| First appearance | Second introduction | Reuse together |
|---|---|---|
| 29 · A2 · Cork braid swells across a side channel. | 30 · A3 · Twisted reed bends toward the wetter bank. | 33 · Bend the reed to feed the braid and close a leak. The same swelling can seal the way out. |
| 31 · B1 · Chalk sponge holds a large dose. | 32 · B4 · Lamp wick lifts water over a crest. | 33 · A sponge can intercept the wick's supply or save water for a later pickup. |
| 34 · A5 · Resin cord drinks through a burnt end. | 35 · B3 · Clay skin stays damp beside heat. | 38 · Expose the cord to wet the clay and interrupt a fire before it reaches the rush. |
| 36 · B5 · Peat bed hides water under a dry crust. | 37 · A6 · Root fringe retracts in uneven tufts. | 38 · Pick up a small load from peat and Drop at the longest root. Leave enough moisture to slow the fire. |

### 39–48 · The Kilns

**Which connection should survive the fire?** Return to the copper fork and pitch support. Let a wall Push carry Pip past a burning branch or a wall Pull hold Pip near a useful donor for another pass.

**43 and 48 · Space the heat pulses.** In 43 compare immediate heating of flax and resin with Wait 2 between them. The first flame can separate a link before the second catches. In 48 try a final Wait 3 after drawing from the geode, then compare two consecutive delays. Count the heat returned to the rind and the ignition the slower cycle might miss. Test a longer program only if the recovery interval and wall manoeuvre both matter.

| First appearance | Second introduction | Reuse together |
|---|---|---|
| 39 · E2 · Firebrick stores a large charge. | 40 · E3 · Mica sheet limits heat across its layers. | 43 · Keep the pitch cold beside a charged brick. The same insulation frustrates heating from the far side. |
| 41 · F1 · Flax thread burns through quickly. | 42 · F2 · Resin knot continues burning at a fork. | 43 · Separate a flax link before the knot fires both branches, or leave it intact to reach a distant gate. |
| 44 · E5 · Warm geode slowly reheats its rind. | 45 · F3 · Charcoal sustains a slow burn. | 48 · Use charcoal while the geode recovers, or draw early and save the fuel for the return. |
| 46 · F5 · Damp tow dries at exposed ends first. | 47 · F6 · Ash felt leaves absorbent residue. | 48 · Burn felt to dry a tow junction or spare it so the intercepted water reaches the firebreak. |

### 49–58 · Fault Lines

**Where will the load settle?** Revisit the wall and loose granite pair. Compare what happens when Pip changes a support before a Pull, then try the reverse order.

**53 and 58 · Time a landing.** In 53 vary the delay between releasing gravel and warming the second support. A short fall preserves shale. In 58 move Wait from before Drop to after it and record the first contact between the cobble and falling material. Keep a route that uses a wax landing instead of an extra braking pair.

| First appearance | Second introduction | Reuse together |
|---|---|---|
| 49 · C2 · Silt paste weakens when diluted. | 50 · A4 · Felt pad compresses under wet weight. | 53 · A Drop lowers the felt into a safe landing. Overflow weakens the silt beneath the other route. |
| 51 · C5 · Frost cement binds loose gravel. | 52 · D3 · Shale leaves separate on a hard landing. | 53 · Release the gravel first to shorten a fall, or break the shale to fill a trough. |
| 54 · C3 · Wax ledge drains and sets on a cold lip. | 55 · C4 · Tar ribbon stretches and clings. | 58 · Set a short landing above the tar, or use the added drag to brake a descent. |
| 56 · E4 · Iron filings conduct while packed. | 57 · D6 · Padded cobble absorbs impacts. | 58 · Drop the filings to interrupt a heat path. Pull the cobble into the fall line to keep the rebound clear of the new bed. |

### 59–68 · The Saltworks

**What stays behind when a liquid moves?** Reuse the cork stone, pumice and wick. A partial load can change a local seam even when it barely affects the basin.

**63 and 68 · Time two fluids.** In 63 move a Wait across Drop to reverse the arrival order of fresh water and brine. In 68 time a Push on the ceramic before or after flooding changes its mass. Reuse the longer shuttle only if a second delivery changes the fire path. Test whether the same result follows from a single well-timed release.

| First appearance | Second introduction | Reuse together |
|---|---|---|
| 59 · G5 · Brine concentrates as water evaporates. | 60 · C6 · Salt mortar dissolves more readily in fresh water. | 63 · Drop fresh water on the seam before brine reaches it, or preserve the support by letting the brine arrive first. |
| 61 · B6 · Mineral crust releases trapped water. | 62 · G4 · Slush lets its liquid edge drain before the core melts. | 63 · Drain the slush by wick before opening the crust, or combine the flows to lift the cork. |
| 64 · D5 · Hollow ceramic loses buoyancy when cracked and flooded. | 65 · G6 · Oil film carries flame across a surface. | 68 · Float the shell between two burning edges or sink it to let the oil connect them. |
| 66 · G1 · Thin glaze drains early. | 67 · E6 · Glazed tile sheds condensate quickly. | 68 · Release the glaze to warm a wet surface. Let the next bead leave the tile before it evaporates. |

### 69–78 · The High Vents

**Where does a Push leave Pip when the air and walls also affect motion?** Reuse basalt, charcoal, cork and loose loads. Currents act through contact. Push and Pull keep the same meaning throughout.

**73 and 78 · Time the rebound.** In 73 try one, two and three beats between release of a plume and a wall Push. In 78 combine a timed pane release with a second delay before braking. Compare the same sequence with a small load and empty. Try eight slots only for a route that needs both intervals and a separate load decision. No chapter requires more than eight.

| First appearance | Second introduction | Reuse together |
|---|---|---|
| 69 · H1 · Cold flue condenses a plume. | 70 · H2 · Perforated stone passes gas through a solid face. | 73 · Push against the stone as a jet emerges, or let the cold flue weaken the jet before descending. |
| 71 · H3 · Reed screen slows gas and catches mist. | 72 · F4 · Bark roll sheds light airborne curls. | 73 · Compare a screened landing with an exposed one. Use the visible curls to read the current before a wall Pull. |
| 74 · G2 · Thick bottle glass falls with a heavy centre. | 75 · G3 · Bubble glass opens earlier and scatters widely. | 78 · Release one pane over a descending route and leave the other intact for the upward return. |
| 76 · H5 · Springy rind increases rebound. | 77 · H6 · Rough tufa brakes a glancing contact. | 78 · Push into the springy face to cross the shaft, then brake on tufa. A carried load changes the first impact and the landing. |

## Before a room joins the playable book

1. **Read the silhouette.** Check the complete board, preview, exit lights and inspection targets on a small phone. Fit the frame to the actual edges. If the 10×14 room hides a seam or makes a target hard to distinguish, shorten the passages.
2. **Prove the program.** Start empty. Record a plausible failure and at least two escapes using different paths or physical effects, one per exit in 28. Replay each solution in the next room. Investigate repeated wins and accidental pickup loops.
3. **Isolate the cause.** Change only the face, order, delay, load or material. Remove Wait, then vary it by one beat in each direction where possible. Record the target, applied impulse, velocity before and after, cargo mass, landing cell, clearance and chosen exit. Repeat at normal and slow presentation speeds.
4. **Protect the limits.** Check a bulky light slab, a dense small solid, an almost full load and a wall. Verify wall attachment, equal and opposite impulses, conservation of carried matter and no pickup through a sealed face. A wall remains Heavy after an adjacent opening clears.
5. **Teach in the room.** In 15–22 show the face or pickup portion, the movement trail, the countdown and the released load. Give each action an accessible name in both editors. Verify the older rooms with unchanged programs when shared rules reach implementation.
6. **Replay the clock.** Test a skipped action before Wait, adjacent waits, a final Wait with empty slots after it, pause and resume mid-delay, a lost load, and an escape during the countdown. Record each slot and beat through two cycles. Verify that a timed program cannot accidentally repeat its opening impulse on every waiting beat.
7. **Justify the capacity.** Record the shortest reproduced program for each distinct route, the extra slot that changed the outcome and what happened when it was removed. Preserve all unlocked slots in later rooms. Never require the player to fill them.
