# 09 · Lessons from the playable rooms

[Design index](README.md) · [Trial cards](08-trials.md)

**Pip of the Flame** is the game. **Pip** is the flame wisp and the name beneath the app icon. A *glyph* is a mark the player makes. Keep glyphs unnamed so the strokes, their meaning and their effects stay connected.

## Give the player a prediction to test

In First Light, an empty slot cannot heat the timber. Explain this on release and let the player edit immediately. For a viable program, allow the climb to bring the timber into reach. Two quiet beats prompt another check, since travel and conduction can still change what the next beat will find.

Now compare **Ahead** with **Nearby**. Change just the reach stroke. Watch the centre timber ignite in one run and three timbers warm in the other. A broad cast has one budget to share. Neighbours can also warm by conduction. Switch on **Glyph lines** to distinguish a direct recipient from a neighbour, then check the figures in debug mode.

The Siphon makes the same choice twice. Hold the glass rule fixed while changing the water rule. Compare the waterline and the heat left in each lava cell. Then hold the water rule fixed and compare the number of panes that fall. Both runs can succeed while leaving visibly different rooms.

**For the next room**, change what the player has to reason about. A longer shaft with the same sequence taught little in the prototypes. Consider an earlier action that changes the next visit to a junction, or two useful instructions competing on the same beat. Prove the difference by replaying both programs. These are design tests for proposed rooms.

## Let the player invent the mark

- Leave the paper blank. A tracing guide can give away the answer. Keep the player’s original line, including a line the recogniser cannot read.
- Colour each recognised stroke throughout editing. A player can then distinguish a badly read shape from a valid part in an incomplete combination. In play, pulse the mark only when something moves between endpoints.
- Test the same drawing with the strokes entered in reverse order. For a direct transfer, keep the source on the left and the target on the right. Exchanging their positions changes the meaning.
- Keep **Draw** and **Assemble** independent. Switching tools should preserve the experiment in each. Overlay the editor on the room so Pip stays in place. Leave enough paper around the complete drawing and avoid instructions that name a solution.

See [composition](02a-composition.md) for the notation and [matching](02-glyphs.md) for the effect of a complete mark.

## Let properties decide who pays

Selecting Liquid used to change Give into Transfer. That made the same action stroke mean two things. Keep a vertical wave for Give, a V for Take and a horizontal wave for Transfer. Use a single circle for Nearby everywhere. The assembler shows only the choices. Its preview should teach how to draw the same mark.

A transfer needs two properties. Keep **From** and **To** visible after selection, especially when both signs are identical. A missing source leaves the mark incomplete. When a source runs cold, look for another cell with the same property. If none qualifies, try the next glyph on that beat. Never substitute a different property or spend Pip’s heat.

**A recipient can become a source.** At release the two reservoirs in The Siphon have heat. Once Pip warms the water, the pool can pay for heating the glass. Try the [alternate route](04-dungeons.md#02--the-siphon) and watch the source marker. Change the source from Hot to Liquid and only water can supply the pulse. With Hot, a warmed pane or timber can also qualify. Check the stored heat again after each exchange. Fuel still locked in wood and energy already carried off in steam are unavailable.

## Make the physics visible

| Watch for | What a player should see | What to check if it looks wrong |
|---|---|---|
| A glyph fires repeatedly | Each successful beat has a distinct pulse. Motion continues between beats. | Compare **Next tick** with **Step**. A second display frame must never spend heat again. |
| Timber burns | The grain changes before the wood gives way. Ash falls, touches Pip, pushes down and parts. | Watch at ¼×. Look for downward motion before impact, a pause at a cell edge or a pile suspended above its support. |
| Lava bubbles | Bubbles follow simulation time and fade as the cell cools. | Pause and compare the two reserves. Each cell has its own animation and heat account. |
| Two cells touch | Heat flows from the warmer cell to the cooler one, across any shared material edge. | Isolate the pair from other exchanges and check that the heat lost by one equals the heat gained by the other. A corner never conducts. The last indivisible quantum must stay put if moving it would reverse the imbalance. |
| A pool boils | Individual targets heat while a connected surface falls together. Drops returning to one square raise the surface across the pool. | Compare each cell’s heat with its water content. A shared waterline can hide very different local transfers. |
| Vapour reaches glass | It gathers under the closed pane. A film can dry in Pip’s warmth. The air stays Wet while it contains vapour. | Follow water through film, beads, vapour and the eventual opening. Look for vanished drops or steam crossing solid glass. |
| Glass falls | The coating drags Pip farther than ash. Lift returns as the slag drains. | Check contact before drag and gradual recovery. With two panes, follow each impact and runoff separately. |

A small result should look small. Equal heat produces equal softening whether it came from a glyph or a neighbour. Ahead uses the same obstruction test for all properties and stops once the passage opens. Scale visible transfer light by delivered heat and surface ripples by returning momentum. Thin vapour should look like a lighter version of dense vapour. Keep the same visual language across droplets, mist and runoff. The [material model](03b-materials.md) describes which quantities should explain the difference.

## Keep the chamber readable

Use faint square tracery inside irregular rock. Every interactive material owns a square, with a fitted boundary and independent state. Check the divider between lava and water at phone size. A wall, a reservoir and a decorative seam must be easy to tell apart. Vary the contour even on a single block. Change the seed to vary the cut edge while preserving the route.

In The Siphon, the low ledge turns left and leaves a route underneath. Judge the whole silhouette at phone size before refining the rock. Break up long straight edges and repeated one-cell outlines without moving a collision face. Use one element per cell. Put a full rock square between the pools and support both from below. An open gap beside liquid is a route for flow, and a seam drawn over a liquid square cannot contain it.

Keep the warm paper, etched controls and fine grain continuous across the width. Insets protect taps and text. The orange flame in the header should read as the same Pip in the chamber. Reserve the strongest motion for changes the player can act on.

Before a trial, open and close Settings from Home and during a climb. Check for a flash, a shifted board or an unintended resume. Turn off **Glyph lines** with debug off and confirm the path, outlines and source marker disappear together. Tapping the room should leave play alone. Turn debug on to inspect a specific grain or surface, then turn it off and verify the original preference returns.

## What remains open

The [room book](04-dungeons.md) records the current two rooms and later proposals. First Light demonstrates a focused escape, a shared loss and a blocked attempt. The shared loss is useful feedback but does not count as a second escape. The Siphon supports two ways to pay for the obstacles, each with four reach combinations and either slot order. The 16 winning programs represent two strategies. Whether players find those alternatives meaningfully different is a question for the [trial](08-trials.md). Rewind, cargo puzzles, joined glyphs and the later rooms remain proposals.
