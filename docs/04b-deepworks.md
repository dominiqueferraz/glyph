# 04B · The Deepworks through The Kilns

[Design index](README.md) · [Playable rooms 01–14](04-dungeons.md#the-thaw) · [Material library](03c-library.md)

**Designs 15–50.** Find current play numbers in the [campaign index](04o-campaign-order.md). The Deepworks introduces five actions and eight materials. Each later chapter introduces two materials over ten rooms and reuses earlier materials and glyphs. Rooms 01–14 retain their heat vocabulary. The [room data](../lib/room_catalog.dart), [Deepworks replays](../test/deepworks_test.dart), [Wickworks replays](../test/wickworks_test.dart) and [Kilns replays](../test/kilns_test.dart) define the current layouts and demonstrate every opening.

## The rules a player can predict

Nib seeks a marked exit on any edge. Prefer fewer obstructions, then the shorter path. Reconsider the route when a gap changes. Arrows and Nearby can target a diagonal cell even when both adjoining cells block movement. **Ahead** follows that route and arrows stay fixed in the room. A bottom exit leaves gravity pointing down and steam rising. Draw daylight beyond each real opening. An ordinary pool bed stays closed.

Heat uses **Give**, **Take** and **Transfer**. Momentum uses **Push** and **Pull**. Carrying uses **Pick up** and **Drop**. **Wait** is the sole control glyph. The player programs the sequence and Nib flies autonomously.

| Target | Push | Pull | Pick up |
|---|---|---|---|
| Fixed wall, Heavy | Nib recoils away from the selected face. | Nib accelerates toward that face. | The attachment prevents pickup. |
| Loose granite, Heavy | The block and Nib separate if there is room. Nib usually moves farther. | Both approach. A socket or floor can restrict the block. | A whole block exceeds the weight limit. |
| Cork block | Slides away across water. | Follows Nib until it meets a bank. | A whole slab is too bulky even when light. |
| Released load | Scatters or shifts in the direction of the impulse. | Draws closer but stays outside Nib. | Each scoop still takes at most ¼ volume of water or grains. Whole solids must fit both limits. |

**Heavy and fixed are independent.** A wall can win the same Heavy match as a loose block. Highlight the selected face, including when it is behind Nib. A left wall gives a rightward reaction to Push and a leftward reaction to Pull. Use the floor to rise or the ceiling to descend. A Pull can brake an approach. An opening has no face to push against.

**Proportional response.** Default momentum is 1 per Push or Pull. Resolve the interaction along the line between Nib and the selected target. Give the two sides opposite impulses. A fixed face passes its share to the terrain. For each free body, the change in velocity equals impulse divided by moving mass. Add it to the velocity already present. Size affects fit, contact and available clearance. Weight affects carrying and the response to an impulse. Respect support, friction and collisions. No glyph moves a target a guaranteed number of squares.

**Small loads.** Nib has [empty mass 1](03-world.md#nibs-body) and can hold 0.5 mass and 0.5 volume. Each scoop of loose matter takes at most 0.25 volume. A large light object can fail the size check and a small dense one can fail the weight check. Loose grains and water can divide. A solid must fit whole. Mix momentum on pickup. Drop releases cargo at Nib's position with Nib's velocity. It can miss, spill or land on a different surface. The same impulse produces 80% of the empty velocity change at 0.25 added mass and about 67% at 0.5, before other forces.

**One carrying rule.** Pick up requires Loose and a reach. It collects free pieces or scoops liquid, including liquid held inside a fixed object. All portions share one size and weight budget, even when Nib carries more than one material. Drop takes no arguments. When its slot runs, Nib releases the entire load here, even after barely moving. An empty Drop skips. No material, direction, opening or change of surroundings triggers release. Pick up followed immediately by Drop is a useful failed experiment.

Pick up skips a rush if removing water would unfold its fibres into Nib. A scoop that lands on a moving sand pile travels with it until the surface can rise clear of Nib. Water that would swell a braid into Nib waits in the scoop, pool or wick until there is room.

## Bind

[Bind](../lib/binding.dart) selects a solid in reach. At least one side must be movable. A shared edge can hold a joint, a corner cannot. A touching block takes priority over masonry. Among comparable contacts choose the one nearest Nib. A fixed wall can be targeted with Heavy. A block takes part in one joint at a time. Free water, liquid in pores and molten lava cannot form joints.

Each live joint reserves one of three slots, reducing both mass and volume capacity by one third of their original limits. If cargo occupies the required space the glyph misses. Bound pieces add no carried mass. A successful joint costs one unit of the current reserve. A miss costs nothing. Drop releases carried matter and leaves joints intact.

Free pairs share momentum and displace water together. A fixed anchor holds the load in place. Heat exchange, absorption and melting continue. At constant moving mass M, vertically stacked pieces hold for 3/M seconds and side contacts for 5/M seconds. Count both moving pieces, including absorbed water. Wear accumulates each step and the joint changes from blue to red. A broken seam must separate before it can bind again. Loss of contact or solidity also releases the slot.

### Verified Bind routes

Read the slots from left to right. Times are in game seconds at normal speed. The [playback tests](../test/binding_test.dart) also remove Bind and check that the remaining strip fails.

| Room | Strip | Snap | Escape | Without Bind |
| --- | --- | ---: | ---: | --- |
| 17 The Leak | Bind Heavy ↓, Pick up Loose ↓, Give Flammable ↓, Give Flammable ↑ | 6.60 | 11.65 | Extinguished |
| 20 The Rain Room | Bind Loose Nearby, Give Flammable → | 6.73 | 7.97 | Stall |
| 41 Low Tide | Bind Loose Nearby, Pick up Loose Nearby, Drop, Pick up Loose ↓ | 2.08 | 13.37 | Loop |
| 92 Hot Coals | Bind Heavy ↖, Take Meltable Ahead | 2.70 | 10.83 | Stall |

## Timing a repeating program

Use the [existing 200 ms beat](02-glyphs.md#execution-order). Programs without Wait still make one left-to-right pass every beat. Empty slots and unavailable actions skip immediately. A Push can change velocity before Drop in the same pass. Movement into a different cell takes simulation time.

- **Wait 1, Wait 2 and Wait 3** occupy one slot each and last 0.2, 0.4 and 0.6 seconds of game time respectively. Show one to three beat marks in Draw and Assemble. Below the glyph, fill one dot per remaining beat. Empty dots show the programmed duration when idle. Keep the chamber free of text prompts. A longer delay costs another slot.
- When a Wait runs on beat *b*, suspend the sequence and resume at the next occupied slot on beat *b + duration*. No earlier slot repeats during the delay. Consecutive waits add. If Wait is last, the next slot is the first occupied slot of the next pass. Otherwise, after finishing the resumed pass, start the next pass on the following beat. Extra empty slots never lengthen a cycle.
- Wait always runs, even after a missed pickup or a skipped Push. It has no target and never checks the environment. While it runs, Nib steers, objects move, water flows, heat conducts and fires spread. Escape or extinction ends the run immediately. Pausing freezes both clocks.
- Keep the next slot and remaining beats in saved attempts, forecasts and loop comparisons. A running countdown alone cannot establish a stall. Retry starts at slot one with no outstanding delay. A repeating program of only waits must still allow a genuine stall to be detected.

**Worked example.** In The Counterweight (design 23) try `Pick up Loose → | Push Loose or Heavy ← | Wait 2 | Pull Loose or Heavy ← | Drop | Give Flammable ↘`.

| Beat | Time | What happens |
|---|---|---|
| 1 | 0.2 s | Take a quarter measure of sand. Push off the left wall and start Wait 2. |
| 2 | 0.4 s | Nib travels with the sand. One beat remains. |
| 3 | 0.6 s | Pull back and release. The load inherits Nib’s velocity after braking. The final slot checks for fuel. |
| 4 | 0.8 s | Restart at Pick up. A missed pickup still leads to the next timed pass. |

The pocket starts with 0.54 measure so that braking under load puts the first release over the pit. Across the run one quarter measure reaches the pit and Nib escapes to the right. Removing Wait leaves the sand near the start. Dropping before Pull or waiting three beats returns it to the pile. Removing any one of the six slots loses the single-portion delivery or the escape. Two slots suffice to escape without that delivery.

## When to add slots

| Rooms | Available slots | Purpose |
|---|---:|---|
| 01–02 / 03–14 | 1 / 4 | Preserve existing levels, saved programs and timing. |
| 15–22 | 4 | Introduce Push, Wait, Pull, Pick up and Drop through the layouts and glyph feedback. Assemble adds each action at its lesson and uses the same choices on replay. |
| 23–48 | 6 | The Counterweight and The Shuttle both have six-slot deliveries. |
| 49–50 | 8 | The Pendulum trades glyphs for fewer scoops. Rekindling can spare the upper resin. |

**Decision rule.** Replay the longer route with each slot removed, then try shorter sequences, reordered actions, different reaches and different delays. Expand only if the smaller capacity loses a distinct, readable strategy. A shorter escape along another route is welcome. Never add empty steps to make a program look longer. The first group of rooms after an increase should still reward compact solutions.

When the strip wraps, show six as two rows of three and eight as two rows of four in reading order. Check the countdown, room framing and both editors on the smallest supported phone before widening the program. Keep the active slot visible throughout a delay.

## Rooms 15–28

Physical actions unlock at play 04, 06, 08, 10 and 12 (designs 15, 16, 18, 20 and 22). Show each new action sign above the blank pad, including Wait on the first visit. At 08 The Drawbridge, explain Pull in the room. Introduce Bind at 14 The Undercroft on the first visit. Reserve Wait timing at 06, double casts at 11 and return paths at 14 for the [one-time route lessons](04c-stars.md#what-the-player-sees). Each starts empty, accepts any escape and awards the Escape star and any [bonus stars](04c-stars.md) earned on that run. The [tutorial tests](../test/physical_tutorial_test.dart) run each suggested program and remove one instruction at a time. The first four glyph slots stay available throughout these lessons.

- **15 and 16.** Move the cork with a single Push. In The Interval, reverse the aim and leave two beats between impulses. Push Ahead loses the cork at the turn. Aim left to keep it clear of the granite. With Push left followed by Wait 2, the slots repeat on beats 1, 3, 5 and so on. Nib keeps moving during the pause. Only pushes that find a target count for the timing star.
- **17.** Nib starts with 30 heat. Aim two Give Flammable glyphs right to deliver up to 8 heat per beat to the cork. A single Give loses too much heat to the water to reach 24. Pick up right clears the sand after the cork burns. Push right, Wait 3 and Pick up right also spare the timber.
- **18.** Pull the cork toward Nib to clear a rightward passage. The Elbow then uses the same action on an attached face.
- **20.** The Last Grain already has a one-glyph solution. Pick up only as much sand as Nib can carry. Alternatively, aim heat up-left at timber. Nearby shares heat with cork.
- **22.** Carry water to a rush. An immediate Drop leaves the exit blocked. Combine Pick up, Wait 2 and Drop before adding recoil, braking and heat in The Counterweight.

Dimensions are columns × rows of square cells. Each material has its own cell and state. A run of adjacent cells can form one continuous surface. Arrows in the overview mark exits. In the program sketches below, arrows choose a reach. Slashes separate slots in the route table. The table shows the available slots, including any left empty.

| Room | Grid | Exits | First material | Slots | Timing or action to discover |
|---|---|---|---|---|---|
| 15 · The Cork Lift | 6×5 | Top ↑ | D2 · Cork stone | 4 | Push the floating slab off the opening. |
| 16 · The Interval | 7×7 | Left ← | — | 4 | Wait between pushes. |
| 17 · The Kickoff | 7×9 | Right → | — | 4 | Choose impulse or fire, then scoop the sand at the outlet. |
| 18 · The Drawbridge | 5×4 | Right → | — | 4 | Pull the slab out of the passage. |
| 19 · The Elbow | 6×11 | Bottom ↓ | — | 4 | Pull against the ceiling to brake a descent. |
| 20 · The Last Grain | 8×8 | Left ← | D4 · Sand pocket | 4 | Pick up a small load and feel its weight. |
| 21 · The Dry Span | 10×10 | Bottom ↓ | A1 · Pleated rush | 4 | Wait for the thaw before drawing water from the braid. |
| 22 · The Spillway | 8×4 | Bottom ↓ | — | 4 | Delay Drop until the water reaches the rush. |
| 23 · The Counterweight | 10×12 | Top ↑ or right → | D1 · Loose granite | 6 | Brake and Drop before burning a support. |
| 24 · The Undercroft | 9×10 | Left ← or bottom ↓ | C1 · Pitch sludge | 6 | Let granite move before softening its support. |
| 25 · The Rain Room | 8×12 | Bottom ↓ or right → | B2 · Pumice comb | 6 | Circle above the comb or go directly to the right. |
| 26 · The Skating Hall | 10×8 | Left ← or top ↑ | H4 · Polished basalt | 6 | Vary the braking beat on polished stone. |
| 27 · The Copper Tree | 9×13 | Right → or bottom ↓ | E1 · Copper vein | 6 | Thaw one branch and scoop the sand beyond it. |
| 28 · The Cathedral | 10×14 | All four edges | — | 6 | Share the iron’s heat to climb. Drain a braid on either side. The sand sits below the left passage and a second braid blocks the bottom exit. |

### Replayed routes

Each sequence repeats in reading order. In the shorthand below, Push and Pull include Loose or Heavy and Pick up includes Loose unless a narrower property is shown. See [full inputs](solutions.md). An arrow is a fixed reach. The exit direction is the actual result of the simulation.

| Room | First escape | Another escape |
|---|---|---|
| 15 | Up · Push → | Up · Push ← / Push → |
| 16 | Left · Push Loose or Heavy ← / Wait 2 | Left · Push Loose ← |
| 17 | Right · Push → / Wait 3 / Pick up → | Right · Give Flammable Ahead / Pick up → |
| 18 | Right · Pull ↘ | Right · Pull ↘ / Wait 3 |
| 19 | Down · Give Meltable ↓ / Wait 3 / Pull ↑ | Down · Give Flammable ↙ |
| 20 | Left · Pick up ← | Left · Give Flammable ↖ |
| 21 | Down · Pull → / Give Meltable Nearby / Wait 3 / Pick up ↓ | Down · Pick up ↓ / Give Flammable Ahead |
| 22 | Down · Pick up ↙ / Wait 2 / Drop | Down · Pick up ↙ / Wait 2 / Pull → / Drop |
| 23 | Right · Six-slot delivery above | Up · Pick up → / Give Flammable ↗ |
| 24 | Left · Give Meltable Nearby / Wait 2 / Pull ↑ | Down · Push ← / Wait 3 / Give Meltable Nearby |
| 25 | Down · Pick up ↓ / Give Flammable ↓ | Right · Give Flammable → / Pick up → |
| 26 | Left · Pick up ↙ / Drop | Up · Give Flammable ↑ / Give Meltable Ahead |
| 27 | Right · Give Meltable ↘ / Pick up → | Down · Give Meltable ← / Pick up ↓ |
| 28 | Up · Transfer Hot to Meltable Nearby / Take Hot ↗ / Give Meltable ↑ | Right · Pick up → / Give Flammable → |
| 28 | Down · Pick up ↙ / Wait 2 / Drop | Left · Give Flammable ← / Pick up ← |

### Changes after simulation

- With unit impulses and delays of 0.2–0.6 seconds, the second wall in the original long jumps was out of reach. Keep the faces close together. Let the player vary the interval without moving the exit lights. In room 19 Wait 2 exhausts Nib on the glass route, while Wait 3 gives enough time to get through. A timber bypass replaces the rope at the bend.
- Room 20 has a timber bypass around the sand. Room 21 uses a short Pull across the ice and a timber bypass. Its rush contracts with absorbed meltwater. The trough extends to the left edge so one thawed square spreads across three beds and Nib can clear the stone rim. A single impulse cannot span the original wide gap.
- In room 23 sand sits to the right. Timber above it and under the granite lets the same heat action choose either route. Pitch appears in the Undercroft before the Counterweight in play order. Add Push Nearby after Give Meltable Nearby to circle four squares on the way left. In 24 the granite can move before its support softens. The outlet depends on how the player approaches the shelf.
- In room 25 the comb drips into a separate basin. Give Flammable → / Push Nearby / Pick up → / Pull Ahead makes a circuit before the right exit. In room 26, carry a full sand load to the left with Pick up ↓ / Wait 1 / Push ← / Give Flammable Ahead. For the top, use Pick up ↓ / Give Flammable ↑ / Give Meltable Ahead.
- Room 27 has two copper branches around the ice bed and pitch support. Heating the support and opening the ice passage produce distinct escapes. The ice now sits between two empty beds. The lower passage bends left around the wider trough, leaving enough clearance over both rims. In 28 the glass is above Nib, the sand and timber are to the left, and the water is diagonally below. The 30 heat in Nib cannot pay for the top pane alone. Divide the 20 in the iron between the pane and Nib. To go right, scoop the braid before heating it. Giving heat first spends too much.

### Material key

| Cell | Shared physical properties |
|---|---|
| C · Cork stone | Free square, mass 0.38, displaces water. Too bulky to carry. |
| S · Sand pocket | Divisible floor fill. Initial volume and mass are 0.6 by default, 0.54 in The Counterweight and 0.58 in The Rain Room. A scoop changes clearance. |
| A · Pleated rush | Pore volume 0.25. Contracts upward by four times the absorbed volume. The final fold clears when less than one water quantum fits. |
| N · Granite | Free square, mass 2. Heavy even after losing its support. |
| T · Pitch | Meltable support with heat limit 4. Released material uses the molten flow solver. |
| Q · Pumice comb | Holds 0.5 and leaks up to 1/32 per beat when the lower face is open. |
| Z · Polished basalt | Fixed Heavy wall with 14% of ordinary braking friction. |
| K · Copper vein | Attached thermal store, capacity 32 and conductivity 4. |

## Two new materials per ten rooms

The Wickworks and The Kilns each introduce one material in the first room and the other in the sixth. The four rooms after each introduction use only materials the player has already seen. The [material library](03c-library.md) records the other candidates. The Flame finale can draw entirely from familiar materials.

**Build on earlier rooms.** Teach each new behaviour alongside a familiar one. Then reverse its usefulness, combine it with a different action and give the player another route. In the fifth room, test the first material with an older puzzle. In the tenth, bring both materials together with a decision from a previous chapter. Keep earlier glyphs available throughout.

When reviewing a route, name the older material and the action that changes the outcome. If removing the older interaction leaves the same choice and the same escape, revise the room. Apply the [substitution test](03c-library.md#when-to-promote-a-specimen) before introducing a candidate. Get approval for new behaviour before implementing it.

The checkpoints below test fixed delays. Each time window must tolerate small changes in starting position and load. Change the layout if the player would have to watch a hidden timer or time a tap.

### 29–38 · The Wickworks

**How far can a little water travel?** A wet rush draws upward. A wet braid swells sideways. A wick passes water to its neighbours, including those above it. All ten rooms use six slots and the same glyphs as The Deepworks. The [replay tests](../test/wickworks_test.dart) check an empty program and a route to each of the 20 exits.

| Cell | Behaviour |
|---|---|
| Y / y · Cork braid | Introduced in 29. Holds 0.75 measure. Y starts with 0.5 and y starts dry. The left edge stays put. Width in cells is 0.14 plus 1.1 times the water held. One scoop from Y leaves a gap of 0.585, enough for Nib to pass on the right. |
| J · Lamp wick | Introduced in 34. The wick falls unless supported and connects where it lands. Each cell holds 0.125 measure and passes up to 1/32 per beat along a shared edge. Wetter fibres supply drier ones. Adjacent absorbent material takes water until its pores fill. A newly received portion can cross the next seam on the following beat. |

Read each line from left to right and repeat it. The direction before each program is the exit Nib reaches. Arrows inside a program are fixed reaches.

| Room | First escape | Another escape |
|---|---|---|
| 29 · The Plug | Up · Pick up ↑ / Drop | Down · Pick up ↖ / Drop / Pick up → |
| 30 · The Leak | Down · Give Wet + Flammable Nearby / Pick up ↓ | Right · Give Flammable ↑ / Wait 1 / Pick up → |
| 31 · The Thaw Line | Up · Pick up ↑ / Drop / Give Meltable ↑ | Down · Give Meltable ↙ / Pick up → |
| 32 · The Drip | Down · Drop / Pick up ↓ | Left · Pick up ↓ / Push → / Wait 1 / Drop / Pick up ← |
| 33 · The Shuttle | Down · Pick up → / Push ← / Wait 3 / Drop / Push → / Wait 3 | Left · Give Flammable ↖ / Pick up ← |
| 34 · Over the Crest | Right · Give Meltable ↓ / Wait 2 / Wait 3 / Wait 2 / Pick up → | Left · Give Flammable ← / Pick up Nearby |
| 35 · The Wrong Bank | Up · Pick up ↑ / Drop / Give Flammable ↑ | Left · Give Flammable ← / Give Flammable ← |
| 36 · The Copper Fork | Down · Give Meltable ↘ / Wait 2 / Drop / Pick up ↓ / Pick up ↓ / Give Flammable ↓ | Right · Give Flammable → / Pick up → / Transfer Hot to Meltable → |
| 37 · The Narrow Landing | Left · Pick up Ahead / Give Meltable Ahead / Give Flammable Ahead / Drop | Left · Pick up → / Give Meltable → / Give Flammable ↑ / Drop / Pick up ← |
| 38 · The Conservatory | Up · Pick up ↑ / Give Meltable ↑ | Left · Give Flammable ← / Pull ← / Pick up ← |
| 38 · The Conservatory | Down · Pick up ↑ / Push ← / Wait 2 / Drop / Give Meltable ↓ | |

**29–33 · Moving the same water twice.** In The Leak a dry timber competes with a wet braid. Joining Wet and the peaks keeps Give on the braid. A physical route also works with Pick up ↙ / Wait 2 / Drop / Pick up ↓. In The Shuttle a cold iron seam touches the upper rush. Give Flammable Ahead alone no longer opens a path. Start by taking water from the braid to the right. In The Leak the comb draws from the cork pool and drips into a second braid. The Thaw Line returns to ice and timber. In The Drip a wall Push changes where the load falls. The Shuttle splits the descent between two successive rushes. Watch for two separate releases six beats apart. The other exit revisits sand behind timber.

**34–38 · Following a wet seam.** The lower passage in 36 ends at a wick. Wait for the wick to carry the water in 34. In 36, release cargo before scooping the lower pile. In Over the Crest, melt the ice under Nib. Watch the colour travel right across two wick cells and up into the rush. In The Wrong Bank the left route needs two Give casts per pass. For the upper exit, drain the braid and drop the load to make room for sand. Heat the pitch above it as fuel. In The Thaw Line the same pitch can melt while the lower ice stays solid. In The Copper Fork, pass heat along the upper row to open the new glass gate, or thaw the lower passage and scoop twice in the same beat. Nib starts with 64 heat. In The Narrow Landing, scoop sand on the way right, heat the glass, then heat the braid and timber above. The upper passage doubles back past a second pile. Pick up Ahead follows the turn. To earn Discovery, make successful scoops with both horizontal directions.

**Why six slots remain.** The Conservatory puts glass above a braid, sand behind timber and a wick beside a rush. The 96 heat reserve must cover the glass and the wick above it or the separate glass gate below. A timed delivery opens the lower rush. Keep a downward cast for the pane beyond it. Wait 3 in place of Wait 2 loses that escape. The proposed second crossing and its two braking glyphs were unnecessary. Revisit eight slots when a distinct route needs them.

### 39–50 · The Kilns

**What changes by the next beat?** [The Kilns](04d-kilns.md) uses six slots through 48 and eight for the finale. The same strip can draw water from a changing supply, feed a different cell after Nib moves or keep a beam cool enough to supply the next transfer.

| Rooms | New material | What to watch |
|---|---|---|
| 39–43 | 39 · F1 · Flax thread stores ⅛ measure and burns in two batches. | Follow a scoop back to its source. In The Pump, compare where the second and third loads land. |
| 44–48 | 44 · F2 · Resin knot releases 40 heat over 32 batches. | Watch the donor change in The Chimney. In The Dry Well, compare the water left in the moss with one transfer slot and two. |
| 49–50 | No new material. | Watch one Give melt ice and glass, then use one timber to heat glass and burn the other to escape. |

## Material studies for later forms

[The Saltworks](04i-saltworks.md) brought G5 brine and C6 salt mortar into the playable campaign. Circle through a dissolved joint in 75, then compare a scoop in 76 with meltwater against dense mortar in 77.

The [five-form campaign](04g-campaign.md) moves these earlier chapter ideas to places where a new power can change the outcome. Keep the following comparisons as design studies. Each would need approval and simulation before joining the playable book.

| Proposed setting | First comparison | Combined challenge |
|---|---|---|
| The High Vents · Gale | Push off a Heavy wall and rebound from H5 springy rind. Delay a braking Pull by one, two or three beats, then repeat under load. | H6 rough tufa brakes a slide and retains water. Compare the same approach on basalt. Time a glass release, rebound and brake to deliver water to a wick. |
| Fault Lines · Lodestone | Drips from pumice dilute C2 silt paste beneath a granite stack. Compare melting the ice before and after a flax suspension burns through. | A4 felt compresses under wet weight. A small Drop lowers a stone. A second scoop spills onto the silt beneath the landing. Try a wall Pull to clear the fall, then repeat with iron in the field. |

## Before a room joins the playable book

1. **Read the silhouette.** Check the complete board, preview, exit lights and inspection targets on a small phone. Fit the frame to the actual edges. If the 10×14 room hides a seam or makes a target hard to distinguish, shorten the passages.
2. **Prove the program.** Start empty. Record a plausible failure and at least two escapes using different paths or physical effects, one per exit in rooms with several openings. Replay each solution in the next room. Investigate repeated wins and accidental pickup loops.
3. **Isolate the cause.** Change only the face, order, delay, load or material. Remove Wait, then vary it by one beat in each direction where possible. Record the target, applied impulse, velocity before and after, cargo mass, landing cell, clearance and chosen exit. Repeat at normal and slow presentation speeds.
4. **Protect the limits.** Check a bulky light slab, a dense small solid, an almost full load and a wall. Verify wall attachment, equal and opposite impulses, conservation of carried matter and no pickup through a sealed face. A wall remains Heavy after an adjacent opening clears.
5. **Teach in the room.** In 15–22 show the face or pickup portion, the movement trail, the countdown and the released load. Give each action an accessible name in both editors. Verify the older rooms with unchanged programs when shared rules reach implementation.
6. **Replay the clock.** Test a skipped action before Wait, adjacent waits, a final Wait with empty slots after it, pause and resume mid-delay, a lost load, and an escape during the countdown. Record each slot and beat through two cycles. Verify that a timed program cannot accidentally repeat its opening impulse on every waiting beat.
7. **Justify the capacity.** Record the shortest reproduced program for each distinct route, the extra slot that changed the outcome and what happened when it was removed. Preserve all unlocked slots in later rooms. Never require the player to fill them.
