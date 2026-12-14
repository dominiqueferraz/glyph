# 01 · The game

[Design index](README.md) · [Next — Glyph behaviour](02-glyphs.md)

## The first minute

Choose **First Light** from Home. The room opens on a cream shaft cut through dark stone. A small flame floats near the bottom. Its eyes follow the light above three heavy pieces of timber.

Tap the empty slot. Draw a vertical wave for **Give heat**, three connected peaks (`^^^`) for **Flammable** and an arch for **Ahead**. Draw the parts in any order. Lift after each stroke. Long press a line to erase it. Each recognised line stays coloured while you edit. Unfamiliar strokes keep their original ink. To build the same mark by tapping, open **Assemble**. Set **Action** to **Give heat**, **Target** to **Flammable** and **Reach** to **Ahead**. Confirm the mark and release Pip.

Pip climbs toward the middle of the gate. The handwritten glyph and the middle block flash together each time heat flows. Pip slows down to leave a gap below the wood. Each pulse dims the flame without changing its size. The grain glows, catches, then breaks into ash. The falling ash pushes Pip down before it parts around the flame. Pip recovers and climbs through the opening. The other two blocks can remain intact.

Replace the arch with a circle and play again. **Nearby** splits the same heat across the three timbers in Pip’s 3×3 area. This time the wood darkens everywhere and catches nowhere before Pip goes out. Hold the final moment. Three warm pieces of wood and Pip’s closed eyes tell the story. One tap returns to the beginning with the same instruction selected.

Turn on **Glyph lines** to see which squares qualify. Follow the glowing borders as each pulse lands.

**The first discovery should be that the same amount of heat can do different things depending on where it goes.** The second should be that Pip only needs a way through.

## The player's job

Read a room, make a prediction, express it as a rule and see how the prediction fares. The important question is often “What else matches this?” A broad rule that helped in one room might heat a puddle beside the path in the next.

| The player decides | Pip decides | The world determines |
|---|---|---|
| Which properties to look for | Which route has fewer obstructions, then the shorter distance | Whether the opening fits |
| What to transfer and between which endpoints | Which way to accelerate | Where momentum actually carries Pip |
| Which rule gets first opportunity | How to recover after impact | How much heat or mass can move |
| Whether to pause, revise or retry | When to take a newly opened route | Whether matter burns, moves, changes phase or remains in the way |

A glyph describes a transfer between matching properties. A cell address, a material name and the destination of a previous transfer are never part of a glyph. The player never selects a destination by tapping the map. Only debug mode enables inspection by touch. A glyph can say “flammable material ahead” or “nearby liquid.” Wet is currently observable in the inspector. It cannot say “the third block from the left.”

## A run

1. **Look.** The world waits. The exit, Pip, obvious obstacles and initial heading are visible. In debug mode, inspect a material to see its current properties.
2. **Prepare.** Choose or edit a short sequence. The actual recipients depend on reach and the state of the room at each beat. Empty slots are legal. An empty program on a blocked route opens the edit prompt immediately.
3. **Release.** Check the first barrier. If it can open, the room begins advancing. Pip tries to escape from the first instant, even while casting. The player may watch at normal or reduced speed.
4. **Intervene through rules.** Opening a slot pauses the room. Cancel to keep the current attempt or confirm a change to restart it. Retry keeps the glyphs. Applying an edit mid-run is a later proposal.
5. **Understand the outcome.** Preserve the final state. Offer a short factual explanation and the last causal event. Retry with the current sequence, inspect the attempt, or continue after an escape.
6. **Experiment.** The Build 4 proposal would let players revisit an earlier moment and try a different rule from there. Retain the earlier recording for comparison.

### What counts as an escape

Pip must cross the marked exit plane alive with its entire collision shape inside the clear width of the opening. Crossing happens when the trailing edge clears the plane. Reaching a square below the exit is insufficient. Pausing or changing speed leaves the escape conditions unchanged.

If a damaging contact happens at the crossing, resolve it before awarding the escape. After an escape, freeze the result while Pip flies into the light and fades away. Show a compact dialog after each outcome. Dismiss it to see the frozen room, retry with the current glyph or return to Levels.

### What can go wrong

| Situation | Player sees | Recovery |
|---|---|---|
| Core energy reaches zero | The last glow fades. The final heat transfer or contact remains marked. | Retry, or rewind once available. |
| Proposed crushing hazard in a later room | Freeze the point of impact and show the incoming path. | Inspect how that body was released. |
| A transfer lacks a source | The slot stays quiet. Another rule can run on the same beat. | Change the rule or the preceding conditions. |
| No route can open or the room stops changing | Pip stays lit. **Path blocked** identifies an empty or unreadable glyph, missing match, missing source or shortfall when known. | Edit the glyph or return to Levels. |
| The same state recurs after motion or other changes | The attempt ends with a loop. | Edit the glyph or return to Levels. |
| The player backgrounds the app | The world stops immediately. | Return paused with the same program and state. |

Check the entire room after every simulation step. A repeat at the same point in the schedule means the attempt cannot progress on its own. Compare the exact values driving play. A warming surface, a falling grain or recovering heat can keep the room changing even when Pip holds still. Pauses and display animation never count towards failure.

### The room keeps changing behind Pip

A pool boils low enough for Pip to pass. A faint plume curls into a cool recess. The underside of the stone darkens, beads grow, and the first drops strike the pool behind Pip. On the next run a smaller opening makes Pip linger under the drip. Its flame dims. It reaches the glass alive but too cold to finish melting it.

The important difference between these runs is the amount of water Pip met and the heat that changed hands. Pip crossing the passage never tells the water to return. Leave the camera on the room long enough to see the consequences. Allow the player to inspect the heat spent on the pool separately from the heat lost in transit.

## Why replay a solved room?

Let players compare **how** Pip escaped. A first run might spend almost all its heat boiling a pool. Another might move a little water to a porous bank, expose a gap and keep most of the heat. A third might use the steam to cross a current.

Today the result shows the remaining heat. For a later comparison view, show the program and one room-specific fact, such as “Two pieces of timber left standing.” Save successful programs locally. Offer another try alongside the next room. Avoid making shortest time, smallest program and most remaining heat mandatory simultaneous goals. They reward different discoveries.

The design goal is at least two distinct escapes per level. First Light still has one verified escape. A shared loss teaches the trade-off but leaves that goal open. Aim for three in complex rooms. A distinct solution changes a cause somewhere in the escape. Swapping two instructions that never contend, waiting longer or grazing a different pixel on the same wall does not establish a second solution.

## Structure and pacing

- **A room** fits in one portrait view. Aim first at 8–25 seconds of motion for a successful run and a one-tap retry. Larger reasoning challenges can still occupy a small space.
- **A pair of rooms** introduces a useful rule, then changes one circumstance that makes the obvious use wasteful. A later room combines that rule with an older one.
- **A short session** allows two or three new rooms and a return to a favourite. Every trial build opens its new room directly and offers all earlier rooms from a simple list.
- **A campaign** can eventually link chambers into themed underground regions. Start with ten authored rooms. Expand based on which physical relationships players remember and recombine.

Early forgiveness comes from ample margins and readable consequences. Later difficulty comes from competing targets, finite sources, changing routes and interactions that perform two jobs. Keep the underlying rules stable as difficulty increases.

## Boundaries for the first collection

Use a quiet, word-light presentation. Let Pip's behaviour supply the character. Defer dialogue, a world map, daily challenges, procedural puzzle generation, currencies, unlock economies and online services. Keep rules and attempts inspectable offline.

A room should survive three questions during review.

1. Can someone explain Pip's decision even when they dislike it?
2. Can a failed attempt suggest a different action without revealing the solution?
3. Does success follow from a reusable property or physical interaction that will still work elsewhere?

If the answer to the third is unclear, move the special case out of the level and reconsider the shared rule before building more content around it.
