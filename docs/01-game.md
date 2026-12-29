# 01 · The game

[Design index](README.md) · [Next — Glyph behaviour](02-glyphs.md)

## A surprise must make sense

**The outcome can surprise the player. The player must always be able to reason out why it happened.** Show the material, the state it was in when the glyph fired and the path of the effect. A player who changes just one sign should be able to predict what will change on replay.

In The Last Grain, Nearby shares heat with the cork. The timber receives less. Aim ↖ to miss the cork and the gate burns. That explanation should work anywhere those materials meet.

## The first minute

The first visit to each form opens its introduction. Tap **Continue** to return to the untouched room. Read the amount and maximum above the resource bar. [Zero or overflow](03-world.md#form-reserves) ends the run immediately.

Open **Kindling** from Home. One timber blocks the light. Tap **+** to open a blank sheet. Draw a vertical wave to send heat from Nib. Lift your finger, draw three connected peaks for flammable material, then add an arch to aim ahead. Read the combined instruction, save with the check mark and release Nib. Watch each pulse add 4 heat until the timber catches at 12.

In **Thin Glass**, draw all three parts again. Keep Give and Ahead, but replace the peaks with a diamond to select meltable material. Watch the pane soften and pull Nib down as it falls. Both **Draw** and **Assemble** start empty.

## Drawing heat from another cell

Choose **First Light** from Home. The room opens on a cream shaft cut through dark stone. A small flame floats near the bottom. Its eyes follow the light above three heavy pieces of timber.

To see why the Kindling glyph fails here, tap any of the four empty slots. Unused slots are skipped. Draw a vertical wave for **Give**, three connected peaks (`^^^`) for **Flammable** and an arch for **Ahead**. Draw the parts in any order. Lift after each stroke. Long press a line to erase it. Each recognised line stays coloured while you edit. Unfamiliar strokes keep their original ink. To build the same mark by tapping, open **Assemble**. Set **Action** to **Give**, **Target** to **Flammable** and **Reach** to **Ahead**. Confirm the mark and release Nib.

With the default delay, **Level failed** predicts that Nib would run out of heat. Step through the program in Debug mode to see the final pulse. The meter started at 10. The wood needs 12 to ignite, and both neighbours take some of the heat.

Keep the peaks on the right. Draw a horizontal wave for **Transfer**, a triangle on the left for **Hot** and a circle above the signs for **Nearby**. The wells pay for the pulses and all three timbers burn. Nib keeps all 10 heat.

Replace the circle with an arch. Transfer **Ahead** points straight up here, just like ↑. The wells sit to either side of Nib, so neither can supply this arrow. Draw from the tail to the tip and trace both wings, returning to the tip between them. Count the neighbour as step 1 in all eight directions. Give and Take reach that cell. For Transfer, look for a source followed by a target in the three cells ahead. The arrow can also connect opposite neighbours through Nib. Walls and empty cells count.

Try ↗ to light just one timber. The arrow stays fixed as Nib moves. Ahead would turn with Nib.

Turn on **Glyph lines** to see where each glyph acts. Follow heat pulses between cells, arrows for Push and Pull, a bead for Pick up and a ripple for Drop.

**The first discovery is where the heat comes from.** The second is how reach determines which materials can exchange heat.

## The player's job

Read a room, make a prediction, express it as a rule and see how the prediction fares. The important question is often “What else matches this?” A broad rule that helped in one room might heat a puddle beside the path in the next.

| The player decides | Nib decides | The world determines |
|---|---|---|
| Which properties to look for | Which route has fewer obstructions, then the shorter distance | Whether the opening fits |
| What to transfer and between which endpoints | Which way to accelerate | Where momentum actually carries Nib |
| Which rule gets first opportunity | How to recover after impact | How much heat or mass can move |
| Whether to pause, revise or retry | When to take a newly opened route | Whether matter burns, moves, changes phase or remains in the way |

A glyph describes a transfer between matching properties. A cell address, a material name and the destination of a previous transfer are never part of a glyph. The player never selects a destination by tapping the map. Holding a cell pauses the run and shows its properties at first contact. A glyph can say “flammable material ahead” or “nearby liquid.” Wet can qualify Flammable for Give or Take and Loose for Push or Pull. It cannot say “the third block from the left.”

## A run

1. **Look.** The world waits. The exit, Nib, obvious obstacles and initial heading are visible. Hold any object to see its properties at any time, including while editing. Browse the list to inspect objects hidden behind others.
2. **Prepare.** Choose or edit a short sequence. Nib tries the glyphs from left to right. Each checks reach and the state left by the preceding glyphs. Empty slots are legal. In the opening heat puzzles, an empty program on a blocked route opens the edit prompt after the delay chosen in Settings (one second by default). In Frost rooms, Nib can still swim and cool water on contact.
3. **Release.** Check the first barrier. If it can open, the room begins advancing. Nib tries to escape from the first instant, even while casting. The player may watch at normal or reduced speed.
4. **Intervene through rules.** Opening a slot pauses the room. Cancel to keep the current attempt or confirm a change to restart it. Retry keeps the glyphs. Applying an edit mid-run is a later proposal.
5. **Understand the outcome.** Preserve the final state. Offer a short factual explanation and the last causal event. Retry with the current sequence, inspect the attempt, or continue after an escape.
6. **Experiment.** The Build 4 proposal would let players revisit an earlier moment and try a different rule from there. Retain the earlier recording for comparison.

### What counts as an escape

Nib must cross the marked exit plane alive with its entire collision shape inside the clear width of one opening. In Three Chimneys each shaft has its own light. Crossing happens when the trailing edge clears the plane. Reaching a square below the exit is insufficient. Pausing or changing speed leaves the escape conditions unchanged.

If a damaging contact happens at the crossing, resolve it before awarding the escape. After an escape, freeze the result while Nib flies into the light and fades away. Show a compact dialog after each outcome. Dismiss it to see the frozen room, retry with the current glyph or return to Levels.

### What can go wrong

**Show loops and failures** in Settings controls when a predicted failure interrupts play. Choose **Immediately**, **After 1s** (default) or **After 5s**. **Until Loop** shows three seconds of a loop and uses five seconds for other failures. Nib and the room keep moving during the delay, even if a barrier is already known to be impassable. A forecast can end playback before the last cast or contact. The board shows the moment playback stopped.

| Situation | Player sees | Recovery |
|---|---|---|
| Flame Nib would run out of heat | **Level failed** warns that Nib would run out of heat. | Retry, or rewind once available. |
| Ice catches Frost Nib | An early warning says “Nib would freeze in place.” If the ice already reached Nib, the message says “Nib froze in place.” | Aim Give away from Nib or open a passage sooner. Wait lets contact cooling continue. |
| Proposed crushing hazard in a later room | Freeze the point of impact and show the incoming path. | Inspect how that body was released. |
| A transfer lacks a source | The slot stays quiet. Another rule can run on the same beat. | Change the rule or the preceding conditions. |
| No route can open or the room stops changing | Nib stays lit. **Path blocked** says “Nib can’t get through.” If a drawing is unreadable, the message identifies its slot. | Edit the glyph or return to Levels. |
| The same state recurs, repeated impulses keep Nib wobbling without progress, or Nib keeps steering back and forth without touching anything while the rest of the room holds still | After the selected delay or three seconds of the loop under **Until Loop**, **Level failed** says “Nib would get stuck in a loop.” | Edit the glyph or return to Levels. |
| Nib misses the 30-second deadline | **Time limit** says “Nib won’t reach the exit in 30 seconds.” At the deadline it says “Nib didn’t reach the exit in 30 seconds.” | Edit the glyph or return to Levels. |
| The player backgrounds the app | The world stops immediately. | Return paused with the same program and state. |

Check the entire room after every simulation step. A repeat at the same point in the schedule means the attempt cannot progress on its own. Compare the exact values driving play. Nib’s own position can wobble without ever returning exactly. When the room stays still, three matching windows of 16 beats can reveal a loop. If the strip includes a wait or recoil might still open a route, keep watching for a repeat at the same point in the schedule. An escape on the last step of 30 simulated seconds counts. Otherwise the attempt ends by that step. The forecast compares Nib’s closest approach to an exit over 10 simulated seconds. If less than 10% of the remaining distance has been covered, it can show a missed deadline early only after simulating through the deadline and confirming no escape. A return to the same point earns no extra progress. A warming surface, a falling grain or recovering heat can keep the room changing even when Nib holds still. Pauses and display animation never count towards failure.

### The room keeps changing behind Nib

A pool boils low enough for Nib to pass. A faint plume curls into a cool recess. The underside of the stone darkens, beads grow, and the first drops strike the pool behind Nib. On the next run a smaller opening makes Nib linger under the drip. Its flame dims. It reaches the glass alive but too cold to finish melting it.

The important difference between these runs is the amount of water Nib met and the heat that changed hands. Nib crossing the passage never tells the water to return. Leave the camera on the room long enough to see the consequences. Allow the player to inspect the heat spent on the pool separately from the heat lost in transit.

## Playing as Frost

From [The Frozen Coast](04f-frozen-coast.md) through The Thermal Divide, Nib swims through flooded ice passages. The starting reserve varies by room. Keep some cold until the exit. On the sixth consecutive beat in one water square, Nib starts drawing heat from it. Warm water cools first. Cold water starts freezing under Nib. Crystals around the wisp warn that the opening is closing. Giving cold to Liquid freezes a chosen square much faster. Taking cold from Meltable can open an exit seal or cut through any ice wall inside the grid. The new passage fills with water. Taking cold from Liquid melts a submerged shelf. Plan a route that leaves time to swim clear before the next cast.

## Playing as Spark, Gale and Lodestone

In **101 Open Circuit**, push the jumper right and watch the stored charge follow the conducting path. In **123 Draw In**, Take can store two more units of charge until the contact moves. Spark has no Transfer glyph.

In **151 First Breath**, Give ↘ powers the vent under a seed. In **201 Through Stone**, the same gesture powers a winding. Both forms let Nib take back an unspent supply or transfer it between stores. The [campaign guide](04g-campaign.md) explains what air can lift and which pieces respond to a field.

## Why replay a solved room?

Let players compare **how** Nib escaped. A first run might spend almost all its heat boiling a pool. Another might move a little water to a porous bank, expose a gap and keep most of the heat. A third might use the steam to cross a current.

The [488 stars](04c-stars.md) reward different discoveries. The first two rooms, forty-four Spark rooms and forty-eight rooms each in Gale and Lodestone give one star each. In rooms 03–100, 110, 114, 123, 146, 149, 150, 199, 200, 249 and 250, two or three bonus goals are visible from the start. Nine rooms reward a [variation](04e-fourth-star-study.md) with a fourth star, even on a first escape. Rooms 49, 50, 70, 80, 90, 99, 100, 149, 150, 199, 200, 249 and 250 each have a fourth star for Mastery. In The Siphon, a player can conserve heat in one escape and melt both panes in another. Stars accumulate across runs. Keep fewest occupied slots separately from most heat in Flame or least cold left in Frost. All rooms remain available.

First Light teaches a single transfer with two possible reaches. From The Siphon onward, aim for at least two distinct escapes per level. Aim for three in complex rooms. A distinct solution changes a cause somewhere in the escape. Swapping two instructions that never contend, waiting longer or grazing a different pixel on the same wall does not establish a second solution.

## Structure and pacing

- **A room** fits in one portrait view. Aim first at 8–25 seconds of motion for a successful run and a one-tap retry. Larger reasoning challenges can still occupy a small space.
- **A pair of rooms** introduces a useful rule, then changes one circumstance that makes the obvious use wasteful. A later room combines that rule with an older one.
- **A short session** allows two or three new rooms and a return to a favourite. Home opens a group of ten rooms at a time. All 250 rooms are available from the start.
- **The [campaign](04o-campaign-order.md)** mixes locations within each form. Average reference complexity rises by page within each form. Individual rooms can get easier as the materials and actions change. Each page holds ten rooms.

Early forgiveness comes from ample margins and readable consequences. Later difficulty comes from competing targets, finite sources, changing routes and interactions that perform two jobs. Keep the underlying rules stable as difficulty increases.

## Boundaries for the first collection

Use a quiet, word-light presentation. Let Nib's behaviour supply the character. Defer dialogue, a world map, daily challenges, procedural puzzle generation, currencies, unlock economies and online services. Keep rules and attempts inspectable offline.

A room should survive three questions during review.

1. Can someone explain Nib's decision even when they dislike it?
2. Can a failed attempt suggest a different action without revealing the solution?
3. Does success follow from a reusable property or physical interaction that will still work elsewhere?

If the answer to the third is unclear, move the special case out of the level and reconsider the shared rule before building more content around it.
