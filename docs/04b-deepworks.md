# 04B · The Deepworks and the next five chapters

[Design index](README.md) · [Playable rooms 01–14](04-dungeons.md#the-thaw) · [Material library](03c-library.md)

**Playable rooms 15–38 · Planned rooms 39–78.** The Deepworks introduces five actions and eight materials. Each later chapter introduces two materials over ten rooms and reuses earlier materials and glyphs. Rooms 01–14 retain their heat vocabulary. The [room data](../lib/shaft.dart), [Deepworks replays](../test/deepworks_test.dart) and [Wickworks replays](../test/wickworks_test.dart) define the current layouts and demonstrate every opening.

## The rules a player can predict

Pip seeks a marked exit on any edge. Prefer fewer obstructions, then the shorter path. Reconsider the route when a gap changes. **Ahead** follows that route and arrows stay fixed in the room. A bottom exit leaves gravity pointing down and steam rising. Draw daylight beyond each real opening. An ordinary pool bed stays closed.

Heat uses **Give**, **Take** and **Transfer**. Momentum uses **Push** and **Pull**. Carrying uses **Pick up** and **Drop**. **Wait** is the sole control glyph. The player programs the sequence and Pip flies autonomously.

| Target | Push | Pull | Pick up |
|---|---|---|---|
| Fixed wall, Heavy | Pip recoils away from the selected face. | Pip accelerates toward that face. | The attachment prevents pickup. |
| Loose granite, Heavy | The block and Pip separate if there is room. Pip usually moves farther. | Both approach. A socket or floor can restrict the block. | A whole block exceeds the weight limit. |
| Broad cork stone | Slides away across water. | Follows Pip until it meets a bank. | A whole slab is too bulky even when light. |
| Released load | Scatters or shifts in the direction of the impulse. | Draws closer but stays outside Pip. | Each scoop still takes at most ¼ volume of water or grains. Whole solids must fit both limits. |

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

The pocket starts with 0.54 measure so that braking under load puts the first release over the pit. Across the run one quarter measure reaches the pit and Pip escapes to the right. Removing Wait leaves the sand near the start. Dropping before Pull or waiting three beats returns it to the pile. Removing any one of the six slots loses the single-portion delivery or the escape. Two slots suffice to escape without that delivery.

## When to add slots

| Rooms | Available slots | Purpose |
|---|---:|---|
| 01–02 / 03–14 | 1 / 4 | Preserve existing levels, saved programs and timing. |
| 15–22 | 4 | Introduce Push, Wait, Pull, Pick up and Drop through the layouts and glyph feedback. All physical glyphs are available from room 15. |
| 23–38 | 6 | The Counterweight and The Shuttle both have six-slot deliveries. |
| 39–78 | 6 by default, 8 on evidence | Test longer cycles at chapter finales. Expand from the first room that earns it and retain that capacity thereafter. Recheck at each later chapter finale if six still suffice. |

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
| S · Sand pocket | Divisible floor fill. Initial volume and mass are 0.6, or 0.54 in The Counterweight. A scoop changes clearance. |
| A · Pleated rush | Pore volume 0.25. Contracts upward by four times the absorbed volume. The final fold clears when less than one water quantum fits. |
| N · Granite | Free square, mass 2. Heavy even after losing its support. |
| T · Pitch | Meltable support with heat limit 4. Released material uses the molten flow solver. |
| Q · Pumice comb | Holds 0.5 and leaks up to 1/32 per beat when the lower face is open. |
| Z · Polished basalt | Fixed Heavy wall with 14% of ordinary braking friction. |
| K · Copper vein | Attached thermal store, capacity 32 and conductivity 4. |

## Two new materials per ten rooms

From room 29 onward, introduce one material in the first room of each chapter and the other in the sixth. The four rooms after each introduction use only materials the player has already seen. The five chapters through room 78 draw ten materials from the [material library](03c-library.md). The other thirty stay in reserve without assigned rooms.

**Build on earlier rooms.** Teach each new behaviour alongside a familiar one. Then reverse its usefulness, combine it with a different action and give the player another route. In the fifth room, test the first material with an older puzzle. In the tenth, bring both materials together with a decision from a previous chapter. Keep earlier glyphs available throughout.

When reviewing a route, name the older material and the action that changes the outcome. If removing the older interaction leaves the same choice and the same escape, revise the room. Apply the [substitution test](03c-library.md#when-to-promote-a-specimen) before introducing a candidate. Get approval for new behaviour before implementing it.

The checkpoints below test fixed delays. Each time window must tolerate small changes in starting position and load. Change the layout if the player would have to watch a hidden timer or time a tap.

### 29–38 · The Wickworks

**How far can a little water travel?** A wet rush draws upward. A wet braid swells sideways. A wick passes water to its neighbours, including those above it. All ten rooms use six slots and the same glyphs as The Deepworks. The [replay tests](../test/wickworks_test.dart) check an empty program and a route to each of the 21 exits.

| Cell | Behaviour |
|---|---|
| Y / y · Cork braid | Introduced in 29. Holds 0.75 measure. Y starts with 0.5 and y starts dry. The left edge stays put. Width in cells is 0.14 plus 1.1 times the water held. One scoop from Y leaves a gap of 0.585, enough for Pip to pass on the right. |
| J · Lamp wick | Introduced in 34. The wick falls unless supported and connects where it lands. Each cell holds 0.125 measure and passes up to 1/32 per beat along a shared edge. Wetter fibres supply drier ones. Adjacent absorbent material takes water until its pores fill. A newly received portion can cross the next seam on the following beat. |

Read each line from left to right and repeat it. The direction before each program is the exit Pip reaches. Arrows inside a program are fixed reaches.

| Room | First escape | Another escape |
|---|---|---|
| 29 · The Plug | Up · Pick up ↑ / Give Flammable ↑ | Down · Pick up ↖ / Wait 2 / Drop |
| 30 · The Leak | Down · Pick up ↙ | Right · Give Flammable ↑ / Pick up → |
| 31 · The Thaw Line | Up · Give Flammable ↑ | Down · Give Meltable ↙ |
| 32 · The Drip | Down · Pick up ↓ | Left · Pick up ↓ / Push → / Wait 1 / Drop |
| 33 · The Shuttle | Down · Pick up ↙ / Push ← / Wait 3 / Drop / Push → / Wait 3 | Left · Give Flammable Nearby / Pick up ← |
| 34 · Over the Crest | Left · Give Meltable ↓ | Right · Give Flammable → |
| 35 · The Wrong Bank | Up · Pick up ↑ | Left · Give Meltable ↓ |
| 36 · The Copper Fork | Down · Give Meltable ↘ | Right · Give Flammable → |
| 37 · The Narrow Landing | Down · Pick up ↓ / Push ← / Wait 1 / Drop | Up · Give Meltable ↑ |
| 38 · The Conservatory | Up · Pick up ↑ / Give Meltable ↑ | Left · Give Flammable ← / Pull ← / Pick up ← |
| 38 · The Conservatory | Down · Pick up ↑ / Push ← / Wait 2 / Drop | |

**29–33 · Moving the same water twice.** Start by taking water out of a braid. In The Leak the comb draws from the cork pool and drips into a second braid. The Thaw Line returns to ice and timber. In The Drip a wall Push changes where the load falls. The Shuttle splits the descent between two successive rushes. Watch for two separate releases six beats apart. The short gap also allows Pick up ↙ / Drop once Pip can reach diagonally. The other exit revisits sand behind timber.

**34–38 · Following a wet seam.** In Over the Crest, melt the ice under Pip. Watch the colour travel left across two wick cells and up into the rush. In The Wrong Bank, heating the ice on the right feeds the braid, while the ice below supplies the rush. In The Copper Fork, compare a directed thaw with Nearby and watch the heat meter. In The Narrow Landing, a loose wick falls one cell onto the ledge beside the rush. Use recoil to carry a small load over it. Wait 1 works on the lower route and Wait 3 misses it.

**Why six slots remain.** The Conservatory puts glass above a braid, sand behind timber and a wick beside a rush. A single timed delivery reaches the lower exit. Wait 3 in place of Wait 2 loses that escape. The proposed second crossing and its two braking glyphs were unnecessary. Revisit eight slots when a distinct route needs them.

### 39–48 · The Kilns

**Which connection should survive the fire?** Return to the copper fork and pitch support. Use a wall Pull to hold Pip near a heat donor for another pass.

| Rooms | First appearance | Practice and combination |
|---|---|---|
| 39–43 | 39 · F1 · Flax thread burns through quickly. | Cut a suspension without igniting the timber beside it. In 43 vary the delay between heating the thread and the copper. Can the suspended timber fall away before it heats the pitch? |
| 44–48 | 44 · F2 · Resin knot keeps burning at a fork. | Light a second branch after the first falls. In 48 heat the flax and resin in one pass, then try Wait 2 between casts. Cut the thread early to keep the fire from boiling away the pool that feeds a wick. Leave it intact to burn through the other gate. |

### 49–58 · Fault Lines

**Where will the load settle?** Revisit the wall and loose granite pair. Compare a Pull before and after a change of support.

| Rooms | First appearance | Practice and combination |
|---|---|---|
| 49–53 | 49 · C2 · Silt paste weakens when diluted. | Let a pumice comb drip onto the toe of a granite stack. In 53 vary the delay between melting ice and cutting a flax suspension to change which block falls first. |
| 54–58 | 54 · A4 · Felt pad compresses under wet weight. | Lower a stone beneath an opening with a small Drop. In 58 a second scoop spills onto the silt supporting the landing. Compare a light delivery with a heavier one followed by a wall Pull to clear the falling stone. |

### 59–68 · The Saltworks

**What stays behind when a liquid moves?** Reuse the cork stone, pumice and wick. A partial load can change a local seam even when it barely affects the basin.

| Rooms | First appearance | Practice and combination |
|---|---|---|
| 59–63 | 59 · G5 · Brine concentrates as water evaporates. | Compare boiling with carrying liquid away from a floating cork. In 63 lower the cork to open the high passage. Boiling leaves a salt deposit that can prop the cork up too high. |
| 64–68 | 64 · C6 · Salt mortar dissolves more readily in fresh water. | Use meltwater to free a prop or let concentrated brine preserve it. In 68 move Wait across Drop to change which liquid reaches the seam first. Divert the fresh water to a felt pad to lower a block out of the other passage. |

### 69–78 · The High Vents

**Where does a Push leave Pip after impact?** Compare the same approach on polished basalt and the new surfaces. Push and Pull keep the same meaning throughout.

| Rooms | First appearance | Practice and combination |
|---|---|---|
| 69–73 | 69 · H5 · Springy rind increases rebound. | Push off a Heavy wall to reach a side pocket on the rebound. In 73 compare one, two and three beats before a braking Pull, then repeat with a scoop of water. |
| 74–78 | 74 · H6 · Rough tufa brakes a slide and retains water. | Stop at a wet bend or slide past it on basalt. In 78 time a glass release, rebound from the rind and brake on tufa to deliver water to a wick. Compare the loaded approach with an empty return. |

If six slots still suffice through 77, test eight in 78 only if the route needs both intervals and a separate load decision. No chapter requires more than eight.

## Before a room joins the playable book

1. **Read the silhouette.** Check the complete board, preview, exit lights and inspection targets on a small phone. Fit the frame to the actual edges. If the 10×14 room hides a seam or makes a target hard to distinguish, shorten the passages.
2. **Prove the program.** Start empty. Record a plausible failure and at least two escapes using different paths or physical effects, one per exit in rooms with several openings. Replay each solution in the next room. Investigate repeated wins and accidental pickup loops.
3. **Isolate the cause.** Change only the face, order, delay, load or material. Remove Wait, then vary it by one beat in each direction where possible. Record the target, applied impulse, velocity before and after, cargo mass, landing cell, clearance and chosen exit. Repeat at normal and slow presentation speeds.
4. **Protect the limits.** Check a bulky light slab, a dense small solid, an almost full load and a wall. Verify wall attachment, equal and opposite impulses, conservation of carried matter and no pickup through a sealed face. A wall remains Heavy after an adjacent opening clears.
5. **Teach in the room.** In 15–22 show the face or pickup portion, the movement trail, the countdown and the released load. Give each action an accessible name in both editors. Verify the older rooms with unchanged programs when shared rules reach implementation.
6. **Replay the clock.** Test a skipped action before Wait, adjacent waits, a final Wait with empty slots after it, pause and resume mid-delay, a lost load, and an escape during the countdown. Record each slot and beat through two cycles. Verify that a timed program cannot accidentally repeat its opening impulse on every waiting beat.
7. **Justify the capacity.** Record the shortest reproduced program for each distinct route, the extra slot that changed the outcome and what happened when it was removed. Preserve all unlocked slots in later rooms. Never require the player to fill them.
