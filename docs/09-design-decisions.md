# 09 · Lessons from the playable rooms

[Design index](README.md) · [Trial cards](08-trials.md)

**Nib and the Living Script** is the game. The launcher label is **Nib**. **Nib** is the wisp. Each form has fifty rooms. Give sends heat as Flame, cold as Frost, charge as Spark, compressed air as Gale and a pulse as Lodestone. Take recovers the same resource where available. A *glyph* is a mark the player makes. Keep glyphs unnamed so the strokes, their meaning and their effects stay connected.

## Show what holds every attached piece

Apply this to every form, campaign room, experiment and preview. Follow each fixed piece through intact, shared faces to a wall connected to the frame. Show the fixing across the face that carries the load. A continuous ice sheet shows its own connection. Ice freezes directly onto rock. Fit the frozen edge to the stone without adding hardware. Keep visible fasteners on mounted equipment, including equipment supported by ice. Ropes must reach a ceiling fixing. Use bolts for mounted equipment and solder for fused connections. When support changes, move or remove the fixing. Loose cargo must be visibly free.

A bank that stops at an invisible grid edge can still look suspended. Show its footing in the playable view. Route outlets beside the footing so the wall still stands when the passage opens.

Check the opening without glyphs and replay the intended routes. Watch what happens when a support burns, melts or moves. Reject unsupported walls and accidental lava contact with ice or water. Where heat must cross a barrier, show the conductor, support it and measure the delay before boiling. Check the [campaign layouts](../test/fixture_test.dart) and [release behaviour](../test/support_test.dart) before accepting changes.

## Let the outcome surprise the player

A player must always be able to reason from the visible cause to the result. Before accepting a room, try a plausible unintended glyph. Pause on the first beat that differs. Can the player identify the eligible objects, see which one paid or received the pulse and explain the next change? Change the aim or order and replay to check the prediction. Inspection can confirm a number. The basic explanation should survive with the inspector closed.

If a real property breaks the intended route, keep the property and rebalance the room. For example, the block under the charcoal in The Last Crossing is now pumice. The mineral still soaks up water and moves. A sponge in the same place would also attract Take Flammable. A room-specific exemption would make that result impossible to learn elsewhere.

## Give the player a prediction to test

In First Light, an empty slot cannot heat the timber. By default, wait one second before explaining the blockage and offering an edit. Players can remove the wait for quick retries or choose five seconds to watch a loop repeat. If the glyph can heat the timber, let Nib climb into reach and cast even when the heat will fall short. Two quiet beats prompt another check, since travel and conduction can still change what the next beat will find.

Kindling lets Nib pay for an isolated timber. First Light gives Nib 10 heat against the same 12 needed for ignition. Both Give reaches exhaust Nib. The result points to lava so players can discover the source stroke before juggling two glyphs.

Transfer Ahead uses the same line as an arrow pointing in the direction of travel. This makes a turn predictable and gives Nearby a distinct use for side donors. In First Light both wells miss the upward line. Aim ↗ for one timber or use Nearby for all three. Switch on **Glyph lines** to follow each pulse.

The Siphon asks which obstacle Nib should pay for. The ↘ arrow draws from the right lava cell on approach. Nearby reaches the right cell at the pool. The two cells share heat while they touch. Compare the waterline and the number of panes that fall as each glyph changes reach.

**For the next room**, change what the player has to reason about. A longer shaft with the same sequence taught little in the prototypes. Consider an earlier action that changes the next visit to a junction, or two useful instructions competing on the same beat. Prove the difference by replaying both programs. These are design tests for proposed rooms.

## Let the player invent the mark

- Start each new glyph on blank paper. Show each suggested shape above the pad with its purpose. Explain the combined mark before saving, then show where heat actually moves on each pulse. Keep the player’s original line, including a line the recogniser cannot read.
- Colour each recognised stroke throughout editing. A player can then distinguish a badly read shape from a valid part in an incomplete combination. In play, show an amber halo only when the glyph fires. Keep the ink still.
- Test the same drawing with the strokes entered in reverse order. For a direct transfer, keep the source on the left and the target on the right. Exchanging their positions changes the meaning.
- Keep **Draw** and **Assemble** independent. Switching tools should preserve the experiment in each. Overlay the editor on the room so Nib stays in place. Leave enough paper around the complete drawing and keep solution cues within the tutorials.

See [composition](02a-composition.md) for the notation and [matching](02-glyphs.md) for the effect of a complete mark.

## Let properties decide who pays

Selecting Liquid used to change Give into Transfer. That made the same action stroke mean two things. Keep a vertical wave for Give, a V for Take and a horizontal wave for Transfer. Use a single circle for Nearby everywhere. The assembler shows only the choices. Its preview should teach how to draw the same mark.

A transfer needs two properties. Keep **From** and **To** visible after selection, especially when both signs are identical. A missing source leaves the mark incomplete. When a source runs cold, look for another cell with the same property. If none qualifies, try the next glyph on that beat. Never substitute a different property or spend Nib’s heat.

**The player chooses the direction of Transfer.** Nib can move heat from cooler timber to warmer timber. In Cold Shoulder, a source with 2 heat can bring a target from 6 to 8. The glyph line should show where those 2 units went. Heat flowing through a shared edge follows the temperature gradient.

**The outcome can surprise the player, but the cause must be visible.** Hot follows the signed reading above zero. A Liquid donor at zero can still freeze. Show both phase depths and the energy available for Transfer so a player can predict the result without knowing the intended solution.

**A recipient can become a source.** In The Siphon, a warmed water cell qualifies as Hot. As Nib crosses the pool and leaves the lava behind, a Nearby transfer can use warm water to heat another cell in the same 3×3. At the glass, the water is out of reach. Heat from a distant cell can travel through a chain of touching materials by conduction. Count the neighbouring square as one even on a diagonal. Give and Take reach one cell. Nib senses through walls. Ahead and arrows require each end of a Transfer to be within three cells of Nib. The arrow points from source to recipient. They can lie in the three cells ahead of Nib or be opposite neighbours with Nib between them. An arrow stays fixed when Nib turns. Ahead follows the route.

## Make the water part of the route

In [First Rime](04f-frozen-coast.md), change Take · Meltable from Ahead to Right. Nib cuts through the ice wall and bypasses the long bend. Every square in that wall responds to the same glyph as the exit seal. The orange light tells the player where leaving the grid is possible.

In The Two Wells, draw heat diagonally from the two wells and spend it on the ice above. Adding two Wait 3 marks leaves each well exactly half frozen. Without the waits the same casts freeze about 92% of each well. Check the ice under the granite and how much water it displaces. A thin shelf already blocks a dive, even when Nib can swim over it.

Wait also gives contact cooling time to act. The crystal ring warns the player that Nib has stayed in one square. Keep the final moments visible, even when a forecast has already found the trap. The player needs to see where to open a route sooner.

## Make the physics visible

| Watch for | What a player should see | What to check if it looks wrong |
|---|---|---|
| A glyph fires repeatedly | Each successful beat has a distinct pulse. Motion continues between beats. | Compare **Next tick** with **Step**. A second display frame must never spend heat again. |
| Timber burns | The grain changes before the wood gives way. Ash falls, touches Nib, pushes down and parts. | Watch at ¼×. Look for downward motion before impact, a pause at a cell edge or a pile suspended above its support. |
| Lava bubbles | Bubbles follow simulation time and fade as the cell cools. | Compare the separate wells in First Light with the joined pair in The Siphon. Inspect where a glyph drew heat and how the pair shared what remained. |
| Two cells touch | Heat flows from the warmer cell to the cooler one, across any shared material edge. | Isolate the pair from other exchanges and check that the heat lost by one equals the heat gained by the other. A corner never conducts. The last indivisible quantum must stay put if moving it would reverse the imbalance. |
| A pool boils | Water flowing into a heated cell mixes with it, letting the same cell boil more than its original volume. Drops returning to one square raise the surface across the pool. | Compare each cell’s heat with its water content. A shared waterline can hide very different local transfers. |
| Vapour reaches glass | It gathers under the closed pane. A film can dry in Nib’s warmth. The air stays Wet while it contains vapour. | Follow water through film, beads, vapour and the eventual opening. Look for vanished drops or steam crossing solid glass. |
| Glass falls | The coating drags Nib farther than ash. Lift returns as the slag drains. | Check contact before drag and gradual recovery. With two panes, follow each impact and runoff separately. |

A small result should look small. Equal heat produces equal softening whether it came from a glyph or a neighbour. Give and Take with Ahead use the same obstruction test for all properties and stop once the passage opens. Scale visible transfer light by delivered heat and surface ripples by returning momentum. Thin vapour should look like a lighter version of dense vapour. Keep the same visual language across droplets, mist and runoff. The [material model](03b-materials.md) describes which quantities should explain the difference.

## Keep the chamber readable

Keep each square individually selectable without drawing block faces. In Flame and Frost, carry the etched background through connected rock to the edge of the screen. Keep the separate block outline for loose granite. Draw touching ice as a single jagged sheet, including new ice. Use water and lighting to distinguish the Frost settings. Keep ice around every flooded chamber and reserve rock for local obstructions and supports. Check the divider between lava and water at phone size. A wall, a reservoir and a decorative seam must be easy to tell apart. Vary the contour even on a single block. Change the seed to vary the cut edge while preserving the route.

In The Siphon, the low ledge turns left and leaves a route underneath. Judge the whole silhouette at phone size before refining the rock. Break up long straight edges and repeated one-cell outlines without moving a collision face. Use one element per cell. Seat both lava cells on rock one row above the water. The right well and the pool meet only at a corner so they cannot exchange heat directly. A drawn seam cannot support lava over an empty square.

Keep the warm paper, etched controls and fine grain continuous across the width. Insets protect taps and text. Use the same symbol and count layout for every form. A flame marks heat, a snowflake marks cold and a gold bolt marks charge. Cut the passages out of a continuous sheet of steel. Keep each cell available for inspection and Heavy targeting. Check that rock, sky and ice meet the gold dividers at both control bands. Reserve the strongest motion for changes the player can act on.

Before a trial, open and close Settings from Home and during a climb. Check for a flash, a shifted board or an unintended resume. Turn off **Glyph lines** with debug off and confirm the heat threads, physical action cues and target markers disappear together. In The Conservatory, try Pick up above and Push left on the same beat. Check that both slots light up with lines on or off. Tapping the room should leave play alone. Turn debug on to inspect a specific grain or surface, then turn it off and verify the original preference returns.

## What remains open

The [room book](04-dungeons.md) covers 100 Flame and Frost rooms. The [ten Copper Orchard designs](04j-spark-trials.md) test whether a player can trace a pulse through a wall. In [The Thunder Reeds](04k-thunder-reeds.md), can they predict when the shoe can move safely? In the [trials](08-trials.md), compare what players notice when they change a reach, delay a freeze or carry water away. Can they explain why the new route worked and repeat it in another setting?

In [Pipe Mouth](04u-organ-cliffs.md), compare Pull Loose + Wet Nearby with draining the wet seed and passing air between the vents. In [Across the Seam](04x-lodestone.md), compare both diagonal Transfers. Can players predict the selected piece or store before casting?

Joined properties are playable. Rewind remains a proposal. The [campaign](04g-campaign.md) includes all five forms. [Lodestone](04x-lodestone.md) uses fixed windings and one-shot pickups.
