# 04 · Dungeon book

Room numbers here refer to the original designs. Look up the [playable order by form and complexity](04o-campaign-order.md).

[Design index](README.md) · [Next — Playing on a phone](05-mobile.md)

**Designer notes with solution ideas.** Use the [trial cards](08-trials.md) for a first encounter. The [campaign replay](../test/campaign_test.dart) runs every reference program through Release and checks that each exit awards completion. Flame needs heat left. Frost can finish empty. It covers the first four rooms, [The Thaw](#the-thaw), [The Deepworks](04b-deepworks.md#replayed-routes), [The Wickworks](04b-deepworks.md#2938--the-wickworks), [The Kilns](04d-kilns.md), [The Frozen Coast](04f-frozen-coast.md), [The Tide Caves](04h-tide-caves.md), [The Saltworks](04i-saltworks.md), [the two final Frost chapters](04g-frost-finale.md), [The Copper Orchard](04j-spark-trials.md), [The Thunder Reeds](04k-thunder-reeds.md), [The Glass Desert](04r-glass-desert.md), [The Electric Reef](04q-electric-reef.md) and [The Drowned Exchange](04s-drowned-exchange.md). The older experiments in Builds 2–8 keep their original design numbers below. They are separate from the playable sequence. A resource budget can rule out a solution. It cannot prove the timing works.

[Gale 151–200](solutions.md#gale) uses compressed air. [Lodestone 201–250](04x-lodestone.md) uses magnetic pulses. Both end with two four-star rooms. The [solution key](solutions.md) shows slot counts and routes by play number.

## How to read the rooms

Read the [room grids](../lib/room_catalog.dart) from top to bottom. Each character is one cell. Rock is `#`, air is `.`, Nib is `P`, timber is `B`, dripstone is `V`, charcoal is `a`, lava is `L`, water is `W` and glass is `G`. In the first two chapters the exit spans the open part of the top edge. From The Deepworks onward, `^`, `v`, `<` and `>` mark individual open exits.

Throughout Frost (51–100), beginning with [The Frozen Coast](04f-frozen-coast.md), `~` is water, `p` is Nib in water and `i` is ice. The arrows `↑`, `↓`, `←` and `→` mark exits sealed with the same meltable ice. Nib can swim into any thawed border square. Only the arrows lead out. The tunnel beyond each seal shows where the exit leads. Rock forms occasional fixed plugs. A loose sponge starts submerged at `U`. A loose pumice block starts submerged at `q`. Brine (`b`) belongs to the same water bed.

In Spark (101–150), `G` is a shutter, `C` a capacitor, `O` a coil and `K` a copper rail. Steel `#` conducts and mica `M` insulates. Jumpers `J` and mica sleds `V` slide. Each reed moves between its rest square `r` and its bent square `R`.

**Check the bed and sides of each reservoir before playtesting.** The [container layout](../lib/containment.dart) supplies missing side walls on a sound bed. Keep one connected surface within each pool and check for exposed edges after thawing or burning a divider. Trace each lava column down to the cavern floor, rock or fixed iron. Do not leave an air gap underneath a well. Unsupported lava [flows down](03-world.md#support-and-falling) even if it touches a side wall. Confirm the [starting beds](../test/lava_test.dart) and check that each intended source is in range when the glyph fires.

Unless stated otherwise, use the [reference costs](03-world.md#heat-accounting). The starting charge is a room parameter. The source figures are the available heat above the qualifying temperature at release. These budgets exclude passive exchanges unless itemised. Tune source exposure by distance, facing surfaces and corridor length. Avoid invisible waiting points.

| Build | Rooms added | Question for the designer |
|---|---|---|
| 1 | 01 Kindling, 02 Thin Glass | Can the player build a glyph and predict what changing its target does? |
| 1 | 03 First Light, 04 The Siphon | Which obstacle needs heat from another source? |
| The Thaw | 05–14 The Frozen Sill through Three Chimneys | Can one change of property open a different route? |
| [The Deepworks](04b-deepworks.md) | 15–28 The Cork Lift through The Cathedral | How do weight, release time and recoil affect which exit Nib reaches? |
| [The Wickworks](04b-deepworks.md#2938--the-wickworks) | 29–38 The Plug through The Conservatory | Which path opens when water leaves one material and reaches another? |
| [The Kilns](04d-kilns.md) | 39–50 First Draw through Rekindling | How does one cast change what the next cast finds? |
| [The Frozen Coast](04f-frozen-coast.md) | 51–60 First Rime through Breakwater | How much water should remain liquid? |
| [The Tide Caves](04h-tide-caves.md) | 61–70 Buoyancy through Undertow | When does a wet sponge change the route? |
| [The Saltworks](04i-saltworks.md) | 71–80 The Salt Line through Mother Liquor | How does mixing change what freezes or dissolves? |
| [The Hanging Glacier](04g-frost-finale.md#the-hanging-glacier) | 81–90 First Drops through The Icefall | Can you stop a drip or free a hanging block? |
| [The Thermal Divide](04g-frost-finale.md#the-thermal-divide) | 91–100 Banked Fire through The Last Crossing | Can you circle through a dissolved joint, then cross a charcoal gate with zero cold and full cargo? |
| 2 | 05 Last Spark | Can order alone decide survival? |
| 3 | 06 The Returning Pool, 07 Rain Shadow | Can someone read a temporary opening and its cost? |
| 4 | 08 The Siphon revisited | Can a single program handle separated problems? |
| 5 | 09 The Falling Pane | Can a force serve as a means of escape? |
| 6 | 10 The Hanging Garden | Can moving water substitute for spending heat? |
| 7 | 11 Two Kinds of Liquid | Can a player express a precise intention? |
| 8 | 12 The Long Way Home | Can two different physical approaches both work? |

## 01 · Kindling

**Build 1 · One slot · 24 starting heat**

~~~text
##B##
##.##
#...#
#.P.#
....#
#....
##..#
~~~

A single timber blocks a straight climb. Start from blank paper. Combine Give (vertical wave), Flammable (three joined peaks) and Ahead (arch). Three pulses deliver the 12 heat that lights the timber. Watch the glyph fire more than once without another gesture.

## 02 · Thin Glass

**Build 1 · One slot · 48 starting heat**

~~~text
###G#
###..
##...
##..#
#...#
.P.##
...##
~~~

Build a new mark with Give and Ahead. Draw a diamond for Meltable in place of the peaks. The bend gives Nib room to approach the pane and recover after the falling glass makes contact. There is no lava to pay for the transfer.

Both tutorials accept Ahead and Nearby because each has just one recipient. The [drawing playthrough](../integration_test/tutorial_test.dart) finishes them in order. First Light asks the player to find an external heat source.

## 03 · First Light

**Build 1 · Four slots · 10 starting heat · 60 heat split between two wells**

~~~text
#BBB#
#...#
#L.L#
##.##
##..#
##...
#....
#.P##
~~~

The [playable shaft](../lib/shaft.dart) uses seed 17. All four slots start empty. Nib has 10 heat and each ordinary timber needs 12 to ignite. Only Flammable matches the cold timber. A warmed timber also qualifies as Hot until ignition.

**Transfer · Hot → Flammable · Ahead.** Both wells sit off the upward line. Aim ↗ to light the right timber and leave the other two standing. Nib keeps 10 heat.

**Give · Flammable.** Watch the heat meter during playback. Reusing the Kindling glyph sends the first pulse at 5.8 seconds and extinguishes Nib at 6.2 seconds. Nearby splits each pulse three ways with the same timing. In both cases Nib spends the initial 10 plus 0.24 recovered between pulses. No timber ignites.

**Transfer · Hot → Flammable · Nearby.** One row below the gate Nib can sense all three timbers and both wells in the same 3×3. The left well supplies 30 heat. The right supplies the final 6. The whole gate burns, leaving 72 grains of ash. The side showers land on the wells. The central shower pushes Nib down about 0.45 cell and finishes settling during the exit flight. Nib keeps all 10 heat.

**Empty slot.** The timber cannot ignite without a source of heat. With the default delay, **Path blocked** appears one second after release and offers **Edit glyph**. Nib stays at the start with all 10 heat.


## 04 · The Siphon

**Build 1 · Four slots · 64 starting heat · 60 heat available in the lava**

~~~text
####GG
####..
#..##.
#...#.
P.###.
....#.
#LL.#.
###WWW
~~~

Nib travels under the ledge to the water. Both lava cells rest on stone one row above the pool. The right well touches the water only at a corner, so no heat conducts directly from lava into the pool. Transfer from Hot to Liquid and Give to Meltable work in either slot order.

**Transfer · Hot → Liquid.** From the start, ↘ reaches the right well at step two and water at step three. Ahead misses the wells. Nearby draws from the right well at the pool. The two squares share a heat reserve across their common edge. Each cast shares the remaining heat across the cells that were molten when the pulse began. At 4.5 heat or less a 30-heat cell solidifies and leaves the Liquid targets. Each starts with 30 heat. Each water cell needs 4 heat to warm and another 16 to evaporate. The diagonal heats the left cell as water flows into it. Nearby splits heat between matching cells in range. Water can give heat back to a molten lava cell with space to receive it. As Nib crosses the pool, lava leaves reach. Water that is still warm can supply a neighbouring cell. By the time Nib reaches the glass, both the pool and the lava are out of range.

**Give · Meltable.** Nib gives heat from its own core. A pane starts softening at 24 heat and falls at 32. The coating initially weighs three times as much as Nib. It pulls Nib down about 2.4 cells before Nib recovers, compared with 0.45 cell under the ash shower in First Light. Heat flows back to Nib as the coating continues to melt, drains and settles below. **Ahead** heats the right pane directly. Its neighbour warms through their shared edge. Once the opening clears, Ahead stops spending heat. The other pane stays below its softening point. **Nearby** divides one pulse among all matching surfaces in reach.

| Transfer to Liquid | Give to Meltable | Lava heat left | Panes released | Nib heat left |
|---|---|---:|---:|---:|
| ↘ | Ahead | 20.00 | 1 | 23.17 |
| ↘ | Nearby | 20.00 | 2 | 9.72 |
| Nearby | Ahead | 1.57 | 1 | 22.47 |
| Nearby | Nearby | 1.57 | 2 | 9.02 |

As Nib climbs, the glass drains into the rightmost water cell. Watch for another plume after the lava is out of reach. The heat comes from the falling slag.

Measurements use the water glyph first and 120 physics steps per second. Reversing the slot order also works. Reversing which obstacle Nib pays for still strands Nib at the glass.

## The Thaw

Designs 05–14 all have four slots. The Cistern introduces Liquid in a chamber bubble. The editor leaves these rooms open for experimentation. The [room catalog](../lib/room_catalog.dart) gives the exact starting grids. I is ice, H and F are hot and cold iron, R is rope, M and D are dry and damp moss. A lower-case s denotes a third-full water cell and an underscore an empty bed.

The [23 playthroughs](../test/thaw_test.dart) check the route, which rules actually fired and conservation of mass and heat. The table gives two programs per room. **Give** draws on Nib. **Transfer** uses Hot as the source unless specified. Use Ahead unless another reach is specified. Read successive instructions in order, leaving spare slots blank.

| Room | Heat | First escape | Another escape |
|---|---:|---|---|
| 05 The Frozen Sill | 36 | Transfer to Meltable with Nearby, give to Liquid with Ahead. Descend to the lava first. Both glyphs can act as the ice turns to water. | Give to Meltable, transfer to Liquid ↘. Save heat for the climb. |
| 06 The Other Diamond | 12 | Transfer to Meltable Ahead, give to Flammable. The lava has 36 heat. The pane needs 32. Save Nib’s heat for the timber. | Transfer to Meltable Nearby, give to Flammable. Cross the thawed ice beneath the intact glass. |
| 07 The Foundry | 11 | Transfer Hot to Flammable Nearby, then Hot to Meltable Ahead. The iron feeds both casts. | Take Hot Nearby, transfer to Flammable Nearby and give to Meltable Ahead. |
| 08 Cold Shoulder | 56 | Take Hot →, give to Flammable, give to Meltable. Open the glass above the upper timber. | Transfer to Flammable ←, give to Meltable. |
| 09 The Long Fuse | 44 | Give to Flammable Nearby twice, give to Meltable. Follow the fire past the intact lower pane. | Transfer to Meltable Nearby, give to Meltable. Pay for both panes and leave the rope intact. |
| 10 The Cistern | 55 | Give to Flammable, give to Meltable. Leave the timber between the pools intact. | Give to Flammable Nearby, give to Liquid, give to Meltable. Burning the rope floods the crossing. |
| 11 The Thirsty Banks | 28 | Transfer to Liquid ↘, give to Flammable. Follow the water past the flax. | Give to Liquid, give to Flammable twice. Leave the lava untouched. |
| 12 The Firebreak | 15 | Transfer to Flammable Nearby, give to Flammable. Dry the link, then light the upper timber. | Transfer to Meltable Nearby, give to Flammable. Leave the moss wet. |
| 13 The Heat Thief | 55 | Give to Meltable, take Hot ↓. Draw from the iron’s 8 heat to keep the ice solid. | Give to Meltable, give to Liquid. Cross the flooded passage. |
| 14 Three Chimneys | 42 | Transfer to Meltable Nearby, transfer from Liquid to Meltable Ahead, give to Meltable, give to Flammable. Climb the middle shaft. | Use Hot for the second transfer and Nearby for the final glyph. Nib doubles back to the left shaft after the rope catches. |

**The Frozen Sill.** Try Give to Meltable Ahead and Transfer Hot → Liquid ↘. When Nib is directly above the ice, the upper lava is one step northwest and the first water cell one step southeast. The arrow heats that water across Nib. Some heat conducts into the ice before it melts. Nearby can move heat back into the lava once the water warms. Add Take Hot Nearby to escape with a full flame. For the lava-to-ice star use Transfer Hot → Meltable Nearby, then Give Liquid Ahead. The wells retain 26 each. For another crossing, use Nearby on both Transfers, first to Meltable and then to Liquid. Watch the pool refill the heated cell. When returning drops raise the pool behind Nib, the climb still clears the last ledge before the turn.

**Right chimney.** Give to Meltable Ahead, take Hot ←, then give to Flammable Ahead. Watch the slag melt the ice below the pane.

**Difficulty check.** The [single-glyph sweep](../test/thaw_sweep_test.dart) tries all 240 heat instructions in every room of The Thaw. No single glyph escapes in 05–14. The earlier pair sweep predates arrows and the revised ranges. The playthroughs cover all three exits with three glyphs and the left and middle exits with four. For the left exit, drop the second instruction. For the middle exit, also change Give to Meltable from Ahead to Nearby.

## Earlier proposals

The following numbers belong to the original eight-build plan. The slot examples after the proposals refer to that plan.

## 05 · Last Spark

**Build 2 · Two slots · 4 starting heat · 20 available at the vent**

Use a short vertical passage with an unlit timber gate directly above Nib and the accessible face of a geothermal seam beside Nib. Both must be within reach at release and throughout the first six pulses. Keep the seam behind a rock face with only its mouth exposed. Give the exit enough space above the gate for a visible final climb.

**Expected discovery.** Drawing first, then giving, keeps a reserve. Three pairs light the gate. Check that the first decision happens at release if the trial requires giving first to spend the last 4. A delay allows passive recovery and can save Nib. Check that the player can explain why Take cannot rescue Nib after a fatal Give. After ignition the give rule skips. The exact finishing charge depends on the remaining time in reach.

**Second experiment.** Start empty, pause beside the gate, add only a draw, then add the give rule after charging. This escape counts. Compare it with a single uninterrupted program. Ensure a well-timed edit cannot cancel a debit that already occurred.

## 06 · The Returning Pool

**Build 3 · Two slots · 12 starting heat · 32 available at the vent**

Make a small U with a one-cell-long, one-cell-high flooded sill between two vertical wells. One unit of water fills the sill. A hot face on the entry side and the water are simultaneously visible from Nib's approach. A cold sloping ceiling in the starting well drains back to the inlet. Give the rising air sufficient headspace. Put the exit several cells up the far well so the return remains visible.

**Routes to test.** A direct hot-to-liquid rule can boil away the obstruction without spending core heat. Drawing and then giving can store energy but delivers it more slowly. Compare an obstruction-only target with a broad rule that keeps heating as long as the water remains in range. First clearance in the ideal single cell costs 4 + 0.56 × 16 = 12.96. Full removal costs 20.

**What makes the lesson work.** Set the first return late enough for a clear win and early enough to see the sill refill on the climb. Provide a colder, short-drain variant in the trial selector. Compare the same program. Measure whether the throat re-closes before the trailing edge passes. A failed attempt should show water returning from the ceiling.

## 07 · Rain Shadow

**Build 3 · Two slots · 16 starting heat · 32 available at the vent**

Reuse the sill, add a standard dry timber gate above the far well and slope the cold lip towards the climbing line. Place the vent where it becomes hidden by the low rock after entry. A final charge of more than 12 is needed at the timber if no further heat is recovered.

**Test the budget.** A direct transfer preserves 16 at the sill before exposure. One quarter unit of cold runoff fully evaporated on Nib could cost 5, leaving 11. A brief glancing encounter might cost less than 4. Drawing a reserve before the vent leaves reach, or changing the duration of the boil, can turn the same encounter into an escape. Offer a dry comparison with the lip draining back down the other well.

**Observe.** Confirm a genuine wet-contact loss in the history. A 5-unit debit is only valid if the actual drop, contact duration and available temperature justify it. Adjust the starting heat or lip if needed. Avoid a scripted damage zone. The player should distinguish spending on the water from losing heat to the weather it creates.

## 08 · The Siphon revisited

**Proposed Build 4 · Three slots · 48 starting heat · 40 available at the vent**

This sketch uses a vent. For the playable four-slot room at 09, see [The Siphon](#04--the-siphon).

~~~text
###GG#
##....
####..
####.#
...#.#
PV.#.#
##.#.#
LLWWW#
~~~

![Nib approaching the vent, crossing the temporarily cleared bend and reaching the glass](../concepts/nib/sequence.png)

*Storyboard from the concept set. In play, the whole connected pool changes level. Stage 4 uses a catch lip. Stage 5 removes it for the falling-glass variation.*

1. **Approach.** Nib initially travels right, then down despite the exit being above. At 20 heat per second, accessing the entire 40 requires two seconds of effective draw. Verify the exposed vent provides that opportunity. A seam can extend along the wall if the original mouth is too brief.
2. **Open the bend.** Use heat on liquid obstructing the route. The mixed pool model predicts first clearance near 39 heat. A broader instruction might spend as much as 60, or more if water returns during the boil.
3. **Cross and climb.** Nib must enter, clear the underside of the central pillar and rise on the right. Track re-entry of condensed water and cooling from mist or drips. After crossing, the passage can flood behind Nib.
4. **Open one pane.** A brittle obstruction rule supplies 32 to the aligned pane. Give the released material a sloped catch lip returning it to a side pocket. Keep the other pane intact. Passing the exit with an ember counts.

**Candidate budget.** With 88 available, 44 spent on water, 5 lost to returning droplets and 32 spent on glass, 7 remain. The amount of water heated in one run follows the program and flow. The [water ledger](03a-water.md#budget-the-passage-and-the-rain-together) explains why 44 is a useful comparison. Test whether 40 actually suffices and whether a broad liquid rule captures fresh drips.

**Alternative.** Where the two endpoints overlap, pass heat directly to water for part of the boil and retain the core for glass. Verify range across the corner before claiming this solution. A narrow window may favour storing heat beforehand. Preserve a successful no-edit recording and a just-too-cold recording.

## 09 · The Falling Pane

**Build 5 · Four slots · Begin with the Siphon budget**

Keep room 08 accessible. In this variation, remove the catch lip. Give the exit recess one full cell of lateral clearance beside the chosen pane, an angled rock shoulder and a narrow side channel that bends an updraft towards that shoulder. Leave room on the far side of the drop for recovery.

**Intended interaction.** Heating begins within reach below the pane. A sustained plume or borrowed impulse changes the approach speed. A glancing rebound from the shoulder carries Nib sideways as the drop detaches. Nib's thrust then returns it to the open passage. A slower approach may instead let the drop fall clear before Nib arrives.

**Contact variation.** Keep a replay in which Nib meets the falling material. A partially molten mass should carry Nib down, soften further if the energy exists, part around the core and drain. Compare the distance dragged with the ash shower in room 03. Provide an adequately heated case where Nib escapes through the flow even without a perfect dodge. The [material model](03b-materials.md) governs the outcome.

**Prove before accepting.** Compare trajectories with and without the momentum rule. Mark impact normal, actual sideways clearance and the moment the falling mass passes Nib. Verify the shoulder never moves. If neither physical trajectory works reliably, change the channel or ledge geometry. Do not insert a dodge command. Keep the earlier protected exit as a control.

## 10 · The Hanging Garden

**Build 6 · Four slots · 16 starting heat**

Place a wet porous mat across the route. Give the dry mat an ignition cost of 12 and a quarter measure of bound water. A porous, non-flammable chalk patch by the upper bend can accept that load. Put a weak updraft above the mat where cargo mass affects the height gained. A small off-axis hot seam can supply a second approach.

**Routes to test.** Extract the quarter measure, carry it past the mat, ignite the dry fuel and deposit the load into the porous patch before the updraft. Alternatively, draw from the seam to pay the 5 drying cost and 12 ignition cost. The second route creates a plume. The first exposes Nib to a cool payload and extra weight.

**Watch for a trap.** The same mat can take its own water back. Use the condition “ahead” for extraction and “nearby” for deposition with a receiving surface that excludes fuel, or add the deposit rule after the mat burns. Check that pickup capacity is respected and that the wet patch actually gains what the carrier loses.

## 11 · Two Kinds of Liquid

**Build 7 · Four slots · Start from room 07**

Expose a shallow, already molten glass channel near the water inlet. Keep it visible, closer to Nib than the water and still liquid during the initial decision. Its temperature and wetness differ from the pool's. Give it enough heat capacity to consume a meaningful amount if selected.

**Challenge.** A generic liquid rule finds the wrong recipient. A wet-liquid rule selects the pool. An obstruction rule may bypass both the channel and returning droplets but leave too little opening time. Allow both a prepared reference program and one built with the input method under test.

**Observe.** Can someone discover the relevant difference by inspecting the world? A prepared and an authored version of the same rule must produce the same target trace. If both fail, check the room. If only the authored version fails, investigate the editor.

## 12 · The Long Way Home

**Build 8 · Four slots · 28 starting heat · 32 available at the seam**

Set two staggered openings between ledges that grow from the cave walls. Bring both paths to the same exit. On the short left route, put a cold one-cell sill and a narrow return lip. On the longer right route, put a damp fuel gate containing a quarter measure of water. Locate their near faces and the seam in reach from the initial fork. Both routes start blocked. Put a single thin glass gate after the reunion.

**Left approach.** Transfer heat from the seam to the sill, store the remainder and clear the wet passage. At 20 spent on the sill, up to 40 remain before travel losses. The common pane needs 32.

**Right approach.** Draw first and warm nearby fuel or extract moisture before ignition. Removing the fuel obstruction should make the longer route preferable because it becomes open. Drying and lighting cost 17 before exposure, or 12 plus the consequences of carrying a load. The common pane again costs 32.

**Geometry check.** Verify Nib can interact with both near faces long enough to affect the fork. Keep the first approach short and allow the initially favoured barrier to hold Nib in reach of the other. Keep rock joined to the surrounding walls. Stagger the gates to give each a support.

**Acceptance.** Record two escapes using different corridors. Give each a small timing margin. Preserve an attempt in which an apparently sensible broad rule diverts energy to the wrong destination. If one route always wins without a tradeoff, vary the cold return path or cargo cost before adding rules.

## Check the slots before authoring

These are candidate starting programs. Each numbered column occupies one cell. The arrow inside a cell denotes one joined transfer with two simultaneous endpoints. A dash is a free slot. A program must also respect the number of slots offered in its room.

| Room | 1 | 2 | 3 | 4 |
|---|---|---|---|---|
| 01 | Give to Flammable ahead | — | — | — |
| 02 | Give to Meltable ahead | — | — | — |
| 03 | Hot → Flammable nearby | — | — | — |
| 04 | Hot → Liquid ↘ | Give to Meltable ahead | — | — |
| 04 alternate | Hot → Liquid nearby | Give to Meltable nearby | — | — |
| 05 | Draw from hot | Heat fuel ahead | — | — |
| 06 | Hot → liquid ahead | — | — | — |
| 07 | Hot → liquid ahead | Heat fuel ahead | — | — |
| 08 | Draw from hot | Heat liquid ahead | Heat brittle solid ahead | — |
| 09 | Draw from hot | Heat liquid ahead | Heat brittle solid ahead | Borrow rising momentum |
| 10 | Extract water from wet porous obstruction | Heat fuel ahead | Deposit into porous non-fuel | — |
| 11 | Hot → wet liquid | Heat fuel ahead | Draw from hot | — |
| 12 left | Hot → liquid ahead | Draw from hot | Heat brittle solid ahead | — |
| 12 right | Draw from hot | Heat nearby fuel | Heat brittle solid ahead | — |

For 07 the direct channel and the gate instruction fill the two slots. Give the unedited version a survivable route with a glancing drop. To intentionally charge a reserve as a third operation, use a paused edit or begin with a draw and change to the joined channel before leaving the inlet. Do not require a third slot. For 10, offer a porous non-fuel receiver, such as a patch of chalk, and describe it through its properties. For 11, check that drawing from the heated channel is a legitimate alternative rather than an accidental mandatory step.

## Review every room

The following is a design target. Retain an empty-program run, a plausible failure and at least two distinct escapes for every level. Aim for three escapes in more complex rooms. Record the program, timed edits, source draw, core losses, opening interval, peak cargo, route and outcome. Replay at full speed and slow speed. Perturb starting charge and source exposure slightly to identify accidental one-step solutions. Decorative seeds must preserve all outcomes. Keep a room in development until its alternative escapes have been reproduced.
