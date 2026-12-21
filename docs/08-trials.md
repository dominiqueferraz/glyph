# 08 · Trial cards

[Design index](README.md) · [Implementation plan with designer notes](07-plan.md)

Card 1 covers play numbers 01, 02, 03 and 09. Chapter trials use [design numbers](04o-campaign-order.md) unless marked otherwise. Cards 2–8 are for proposed builds. Each trial starts in the named room. Try the first run before looking up the intended solution. One surprising attempt with a clear description is enough to guide a revision.

**Always available** — Release Nib, pause, slow down, retry with the current program and return to the room list. There is no steering. A retry is free. Hold any cell to inspect it. Debug mode also enables tap inspection. If a build behaves differently from an earlier one, keep the run identifier.

## Lodestone · 201–250

Compare the two descents in Through Stone. In Across the Seam, predict which winding can draw from the opposite bank. In the Ironwood, watch a wet magnet before and after a scoop. Follow a striped magnet through a pickup. Does crossing the ring in the other direction change the result? In The Bell Rope, watch the lower bank as each magnet rises. Try leaving with a full pulse, first empty-handed and then carrying water. In The Last Anchor, compare a compact left escape with a braking run on the right.

## The High Vents and The Storm Canopy · 181–200

Watch which material rises in Cork Spire. Try scooping through the braid in Tight Weave. Find both routes in Forked Spire. Compare rain on wax and porous seeds. In Storm Ladder, use Transfer for the first lift. Finish empty-handed, then carry water out. In The Last Gale, compare the left exit with the compact route on the right. Can you finish on the right with a full tank and an empty scoop?

## The Black Dunes · 171–180

Try two ways past the first dune. In Stone Skip, compare waiting with dropping a load. In Wind Stair, watch when the return vent comes into reach. Find both lower exits of Dune Divide.

## The Organ Cliffs · 161–170

Compare the two lower supply rooms. In High Register, which lift needs Nib to carry air? In Third Stop, count the scoops when the last seed comes into reach. Compare Upper Gallery with Off Beat. Try both exits of Full Chorus.

## The Seed Vault · 151–160

Compare the two vents in First Breath. In Cross Draft, can you fill the vent under the seed without using Nib’s reserve? In Ballast Return, watch what rises when Nib takes the water. Watch both seeds in Twin Lift before casting. Find both exits in Split Sky.

## The Drowned Exchange · designs 141–150

In Salt Pin, compare a left push with a diagonal push down and left. In Ballast Bell, compare Wait 2 with Wait 3 before Give ↗. Which seat still carries the first pulse? In Cut Loose, drain while the first pulse is travelling. In Last Spark, try both exits with and without a load. In The Final Split, compare the [Mastery route](04s-drowned-exchange.md#two-part-finale) with the same strip missing its second Take. Which shutter opens first?

## The Glass Desert · designs 121–130

Try identical pushes in Soft Stop and Second Skin. Which ceramic should survive? Try the other light in Soft Stop, Empty Shell and The Rip Current. Watch how a push against a Heavy surface changes the turn. In Return Span, follow the first pulse past the filament. Which gap has closed by the time the next pulse leaves?

## The Electric Reef · designs 131–140

In Slack Water, compare the long return through the reed with the path from the right reserve. Can both use the same wet pad? In Backwash, return to the starting cell carrying brine. In Two Tides, trace each pulse back to its store. Which one crosses the wick?

## The Thunder Reeds · designs 111–120

Tap a reed before release. Which gap will close first? In Shelter, compare the two vents. In False Twin, hold each block and compare its properties. In Eye of the Storm, try opening the shutters in the opposite order. Which program uses fewer marks? Which gets Nib out sooner?

## The Copper Orchard · designs 101–110

In Open Circuit, hold a steel cell and trace the route to the coil. In The Short Branch, watch which shutter opens first. In Draw In, compare the charge before and after the jumper moves. Can you keep the second pulse from following the first?

## 1 · From Kindling to The Siphon

**Tutorials.** Start with Kindling. What does each stroke do? Predict how many pulses the timber will need. In Thin Glass, which part did you change and why? Try the other editor tool. In First Light and The Siphon, follow the heat from its source to the barrier. Which glyph acted first?

**First pass, about two minutes.** With the default delay, release Nib in First Light without a rule. Check that Nib stays in place for one second before the result explains what is missing. Choose **Edit glyph**. Try the Kindling glyph and watch the heat drop over three pulses. Can you open a gap while keeping Nib at full heat? Watch which well cools. Change only the reach and compare. Open **The Siphon**. Before editing, point to the material that could pay for heating the pool.

**Second pass with the inspector.** Choose **Give** and then **Liquid**. Check that the action stays selected. Switch to **Transfer** and select **Hot** as the source. Keep **Liquid** as the target and choose a reach. Add **Give · Meltable** in another slot. Enable **Debug mode** in Settings. Try **Nearby** on the water. Can Nib sense a source and a target in the same 3×3? Watch which well supplies the heat and which one replenishes it. Switch to **Ahead**. Can you see why both wells miss the line? Aim ↘ and inspect the lava cells. Watch one supply the glyph and the other replenish its neighbour. Step forward after a cast and compare the heat in each water cell with the shared pool level. Change the reach of each glyph separately. Watch the vapour collect overhead and the drops return. Compare how far the ash and the molten pane pull Nib down. Inspect Nib's slag load as the coating drains. Follow the detached drops with the selection outlines. With Ahead, verify that no heat is spent on the side pane after the passage opens. Try Give to Liquid alone and check that the result identifies the blocked glass without waiting for a full recharge.

- Before release, which piece do you think will change first?
- Can you tell where the energy went and what happened to the remains?
- Would you try The Siphon again after the first escape?

Now swap who pays. Give to Liquid and transfer from Hot to Meltable. Compare Nearby with Ahead and ↑. At the glass, can Nib sense a source inside the 3×3 or on the chosen line? Try Transfer from Hot to Liquid with ↘ in The Siphon. Count the three steps from Nib, including empty cells. Which step supplies heat? Which receives it?

Use Nearby for the water. On the climb in **The Siphon**, inspect the thin film beneath the glass. Step until Nib's warmth dries the pane. Select the air below it and follow **Wet** until the vapour escapes. If Nib covers the square, tap the selected object’s name and choose the cell under **Wet air**. Repeat without a melt glyph to see which change depends on Nib's warmth alone.

On the way out, follow a drop of slag into the rightmost water cell. Watch it slow down and spread on the bed. Does the second plume appear only after the water heats up? Step through the transfer and compare the heat lost by the glass with the heat credited to water and steam.

To review a contact, tap the **Settings** gear at the top right and turn on **Debug mode**. Select Nib and step with **Next tick**. Watch the vertical velocity change as ash lands. Select a grain by name and use **Step** to follow it past Nib.

**Check the editor.** Draw a mark. Add an unfamiliar line and save. Does the original ink survive? Can you correct just that line and get the same result using Assemble? For Transfer, keep the two material signs in place while changing their drawing order, then swap their positions and predict which end pays.

**Check the presentation.** Return to Home and reopen each level. Look for movement behind Settings, a jump in the cover, a clipped heading or a change in the board’s size while editing. Compare the same contact at ¼× and 1×. Use the [review examples](09-design-decisions.md#make-the-physics-visible) after the first pass.

## The Thaw

Try the rooms in pairs. Predict the first recipient and the route before releasing Nib. On a retry, change one part of the glyph and watch the same square.

- **05–06** Which side of Nib holds the lava? Compare ↘ with Nearby in The Frozen Sill. Give heat to the ice and watch for droplets. Which cell keeps receiving heat as the pool levels out?
- **07–08** Which piece of iron supplied the heat? Was it already hot at release?
- **09–10** Where did the glyph act, and how far did the fire travel on its own?
- **11–12** Where did the water go? What happened to the first heat the moss received?
- **13–14** Can the same transfer open one passage and keep another sealed? Can you get Nib to use all three openings on separate attempts? Can you make the slag melt the ice after Nib starts climbing? Check which material supplied those 8 heat. Can changing the reach of just one glyph turn Nib around after the crossing?

## 2 · Last Spark

Cards 2–8 describe the original proposals. For the playable Spark finale at 149–150, use [The Drowned Exchange](#the-drowned-exchange--designs-141150).

**About three minutes.** Fill both cells. Predict the first two actions. Pause and step a beat at a time, then try the opposite order. Return to an earlier room with an empty cell.

- How did the first glyph change what the second could do?
- Can you see why an instruction did nothing?
- After a paused change, did you know when the new program would start?

Keep the first beat whose result differed from your prediction.

## 3A · The Returning Pool

**About three minutes.** Watch the ceiling as well as the pool. Compare separate marks with a joined pair. Try the same program in both ceiling conditions. Keep watching the water after Nib crosses.

- Where did the missing water go?
- What was available to Nib once the source was behind it?
- Could you tell whether the opening would last?

## 3B · Rain Shadow

**About three minutes.** Keep your program fixed for the first comparison between the two drainage paths. Inspect Nib at the final gate, then try changing the program.

- Which loss of heat did you intend? Which one surprised you?
- Could you tell whether the mist warmed Nib or cooled it?
- Did the sound or the picture explain the contact better? Try one muted run.

Save two attempts that reach roughly the same position with different amounts of heat.

## 4 · The Siphon revisited

**About five minutes.** Set up a three-cell spell. Run it end to end. Rewind to the moment you think mattered most, change just one thing and compare both journeys.

- Did Nib turn the way you expected at the bottom?
- Could you identify an earlier decision that mattered at the exit?
- Did rewind preserve the event you wanted to study?

Save the pair, even if both attempts failed.

## 5 · The Falling Pane

**About four minutes.** Compare the new exit with the protected version. Try to pass cleanly. Then investigate what happens when Nib actually touches the falling material. Revisit the first room for comparison.

- What determined Nib's sideways motion?
- How did the two falling materials differ on contact?
- Could you tell what was keeping Nib down and what let it rise again?

Save a slow replay covering the instant before contact through release.

## 6 · The Hanging Garden

**About four minutes.** Inspect what Nib carries before and after the first obstacle. Try to escape with a different load. Revisit a water room.

- Could you distinguish cargo from water that landed on Nib?
- How did the payload change the climb?
- What did the room gain or lose when Nib's load changed?

## 7 · Two Kinds of Liquid

**About five minutes.** Use a prepared mark, rebuild it from its parts, then change only the intended target. If drawing is available, repeat the task by hand. Try composing a rule you have never been offered.

- Could you read the mark after putting the phone down for a moment?
- Which part would you change to reverse the transfer?
- Which was easier to repair, a mistaken stroke or a mistaken choice of property?

Keep one rejected mark and one recognised mark that did something unexpected.

## 8 · The Long Way Home

**About ten minutes.** Play the fork once without hints. Try to escape through the other corridor. Choose an earlier room and bring back an idea from the finale.

- Which decision changed Nib's route?
- Did the second route require a different idea or just different timing?
- Which earlier room would you most like to see expanded?

## One short note per discovery

| Field | Your note |
|---|---|
| Build, room, variant and attempt | |
| What I expected | |
| What happened instead, and when | |
| How I understood the cause | |
| What I tried next | |
| The one thing I would change | |

A useful report can be as short as “In Rain Shadow I reached the gate with a dimmer flame. I saw the drip, but I thought the glyph was still spending heat. I wanted to tap the drop and see what it cost.”

## The Deepworks

- **15–21** Compare a wall and a floating slab. Can you brake with a Pull, carry the crest of the mound, and see Nib move during Wait?
- **22–25** Try releasing first, then waiting before release. Where does the load settle? Change just one beat. Compare a fixed wall with loose granite. Watch the comb drain.
- **26–28** Follow the glide on polished stone and watch heat move through copper. Escape The Cathedral through each edge. Try a different Wait with the other glyphs unchanged.

See the [reference replays](04b-deepworks.md#replayed-routes) after trying the rooms.

## The Wickworks

- **29–32** Watch the gap beside the braid. Where does the water go when Nib takes a scoop? Can that load open a different exit?
- **33** Follow the first release through two program passes. Does the second load reach the same rush?
- **34–36** Trace the blue thread from the thaw to its destination. Compare heating a single ice cell with heating every nearby match.
- **37** Follow the turn from the lower sand pile past the glass and timber. Can one pickup direction clear both piles? Try again with a separate direction for each.
- **38** Change just the delay before Drop. Find a way out of The Conservatory through each of its three openings.

See the [Wickworks replays](04b-deepworks.md#2938--the-wickworks) after trying the rooms.

## The Kilns

- **39–41** Pause after a scoop or transfer. Which cell will supply the next one? Watch the blue edge in First Draw and the glow in The Tap.
- **42–43** Follow the second and third loads. What moved between drops? Try pushing on the same beat as a drop.
- **44–45** Compare a short wait with a longer one. Which piece of wood needs to survive to heat the glass?
- **46–47** Try a different direction. Can Nib leave through the lower opening in The Fork with the upper beam intact?
- **48** Try adding a second transfer. Does any water remain in the moss? Remove it and watch what catches.
- **49** Which two obstacles can the same heat glyph melt? Try escaping with fewer glyphs, then with fewer scoops.
- **50** Follow the two timbers. What happens if you burn the first? Can you open the summit with the upper knot intact?

See the [Kilns replays](04d-kilns.md) after trying the rooms.

## The Frozen Coast

- **Contact.** Start First Rime with an empty strip. Watch the crystal ring and the ice under Nib. Pause, resume and compare with Wait. Can you make Nib leave the square before the ice catches up?
- **51–53 · Beneath the Ice.** In First Rime, aim Ahead to follow the upper bend, then right to cut through. Can Nib swim into the outer ice above the exit? In A Cold Spark, can Nib pass the shelf without melting it? How long can the two granite blocks rest on half-height ice?
- **54–56 · The Frozen Wreck.** After the timber burns, can Nib cross the opening instead of climbing over the hull? Try leaving the granite to sink, then push it. Change the wait by one beat.
- **57–60 · The Volcanic Shelf.** Can you change exits by aiming only the first Take elsewhere? Watch the warm channel in 58. Can the lava pay the full cost of an escape in 59? Compare both exits in Breakwater. Can you cut underneath the central tongue and see it rise?
- **Readability.** Compare an exit in each setting. Can you tell which ice you can melt, which direction leads out and when a piece is loose? Check the sky in The Siphon and the ice in First Rime for gaps along both curved dividers.

See the [Frozen Coast replays](04f-frozen-coast.md#playtest-key) after trying the rooms.

## The Tide Caves

- **61–63.** Can a Heavy sponge still float? Watch which object receives the second Push. Try escaping with and without the circuit. Can a scoop free the rush?
- **64–67.** Compare the cork, sponge and granite. Try the other exit in Cross Current and Silt Fork. Can you refreeze the exit in Hot Spring? In Slipstream, does a full scoop help?
- **68–70.** Compare the cork and granite as you change exits. In The Loom, can you freeze the first feed while the rushes fill? In Undertow, what happens when Take points away from the chosen exit?

See the [Tide Caves playtest key](04h-tide-caves.md#playtest-key) after trying the rooms.

## The Saltworks

- **71–74.** Inspect the brine before release and after one beat. Which side freezes first? Can a scoop change how much ice forms in First Wash?
- **75–77.** Can you cross the same dissolved joint twice? Where does the water go after the first joint dissolves? Try opening a joint without Drop.
- **78–80.** Can you freeze the new passage in Salt Marsh? Can you leave Brine Switchback without scooping sand? Which reaches close the side routes in Mother Liquor?

## The Hanging Glacier

- **81–85.** Freeze the water below the stone. How much remains in its pores? Can you drain half the upper stone in Twin Falls?
- **86–90.** Cross Ice Raft twice. Can you point to the block that will come loose before it moves? Which two reaches leave only the bottom passage open in The Icefall?

## The Thermal Divide

- **91–95.** In The Long Burn, predict which fire costs less and which route opens sooner. Can you leave the charcoal intact in Hot Coals?
- **96–98.** Try using the same water to wash a joint and pay for a fire.
- **99.** Watch the sponge and the ice when the lower support dissolves. What changes when you take heat from below instead of above? Can you return to the upper joint from a different side?
- **100.** Try leaving both fuels intact. Then compare giving heat to the resin with transferring some of it. Can you cross the charcoal gate and leave with a full load and no cold left?
