# 04 · Dungeon book

[Design index](README.md) · [Next — Playing on a phone](05-mobile.md)

**Designer notes with solution ideas.** Use the [trial cards](08-trials.md) for a first encounter. Playthrough tests cover First Light and The Siphon. Later routes remain proposals to prove through play. A resource budget can rule out a solution. It cannot prove the timing works.

## How to read the rooms

The grids show the [authored cavern layouts](../concepts/walls/walls.mjs) and their variants from top to bottom. Each character is one cell. Rock is #, air is a dot, P is Pip, B is timber, V is an exposed vent, L is buried lava, W is water and G is glass. The exit spans the open part of the top edge. The other room descriptions specify changes to these foundations or new layouts to author later.

Unless stated otherwise, use the [reference costs](03-world.md#heat-accounting). The starting charge is a room parameter. The source figures are the available heat above the qualifying temperature at release. These budgets exclude passive exchanges unless itemised. Tune source exposure by distance, facing surfaces and corridor length. Avoid invisible waiting points.

| Build | Rooms added | Question for the designer |
|---|---|---|
| 1 | 01 First Light, 02 The Siphon | Can the same heat be concentrated or wasted? |
| 2 | 03 Last Spark | Can order alone decide survival? |
| 3 | 04 The Returning Pool, 05 Rain Shadow | Can someone read a temporary opening and its cost? |
| 4 | 06 The Siphon revisited | Can a single program handle separated problems? |
| 5 | 07 The Falling Pane | Can a force serve as a means of escape? |
| 6 | 08 The Hanging Garden | Can moving water substitute for spending heat? |
| 7 | 09 Two Kinds of Liquid | Can a player express a precise intention? |
| 8 | 10 The Long Way Home | Can two different physical approaches both work? |

## 01 · First Light

**Build 1 · One slot · 24 starting heat**

~~~text
#BBB#
#...#
...##
...##
...##
#...#
#....
##P.#
~~~

The [playable shaft](../lib/shaft.dart) uses seed 17. The slot starts empty and accepts every target. Only the flammable target matches the timber. Combine the vertical wave of **Give heat** and the three peaks of **Flammable** with a reach stroke. The arch focuses it ahead. A single ring shares it nearby. Ahead first fires at 5.4 seconds. Nearby first reaches all three timbers at 5.8 seconds.

**Focused escape.** Five pulses deliver 18.9 heat to the centre. Each neighbour draws 3.45 heat through its shared edge. The centre reaches 12 heat and ignites on tick 31 at 6.2 seconds. The timber weighs 42 times as much as Pip. It sheds 24 batches of smoke and ash over 1.2 seconds. The coarse 10% residue pushes Pip back about 1.7 cells before it parts around the core. Twelve grains settle on the left ledge and twelve on the floor. Each pile holds 2.1 mass and 1.8 heat. Pip recovers 4.605 heat during the climb, clears the opening with 9.705 heat and leaves both side blocks intact.

**Shared loss.** Six pulses divide 24 heat equally. Pip automatically recovers 3 heat every 5 seconds after the first pulse. On tick 35 at 7 seconds a seventh pulse spends the remaining 0.72. Each timber holds 8.24 of the 12 heat needed for ignition. Pip goes out. In debug mode, close the dialog and tap a block to check its heat.

**Empty slot.** Pip brakes at the centre of the open cell directly below the middle timber, without contact or rebound. All 24 heat remains. Once a full scheduling cycle passes without change, the attempt fails and offers **Edit glyph**.


## 02 · The Siphon

**Build 1 · Two slots · 64 starting heat · 60 heat available in the lava**

~~~text
####GG
####..
#..##.
#...#.
P.###.
....#.
....#.
LL#WWW
~~~

The [room](../lib/shaft.dart) uses seed 83. Both basins sit on the cavern floor. A full cell of rock separates the two lava cells on the left from the three water cells on the right. Pip starts beside the left end of the ledge and passes underneath it. The pillar reaches the water so Pip must clear the flooded passage to reach the glass. No program specifies a path, a cell or a named object. The [engine](../lib/engine.dart) checks properties and local reach for each recipient. Either slot accepts any glyph. Try Transfer heat from Hot to Liquid and Give heat to Meltable in either order. Only the first matching glyph acts during a beat. The next scan starts after it.

**Transfer heat · Hot → Liquid.** Each water cell needs 4 heat to warm up, then up to 16 to evaporate. Each lava cell starts with 30 heat. The closest one with heat left supplies the pulse at any distance. The hotter left cell replenishes the right cell as the glyph draws from it. After the last draw the reserves settle within one indivisible quantum of each other. **Ahead** heats the left cell and then the middle one until the shared surface falls far enough for Pip to pass. **Nearby** continues to draw heat during the crossing and leaves a thin layer of water. Drops on cold rock fall back into the pool. Pip’s warmth evaporates the film beneath the pane, making the surrounding air **Wet**. Vapour escapes through the opening once the pane falls.

**Give heat · Meltable.** Pip gives heat from its own core. A pane starts softening at 24 heat and falls at 32. The coating initially weighs three times as much as Pip. It pulls Pip down about 2.4 cells before Pip recovers, compared with 1.7 cells under the ash shower in First Light. Heat flows back to Pip as the coating continues to melt, drains and settles below. **Ahead** heats the right pane directly. Its neighbour warms through their shared edge. As Pip crosses the opening, the active glyph sends a weaker pulse to the exposed side of the intact pane. This leaves it slightly soft and still in place. **Nearby** divides one pulse among all matching surfaces in reach.

| Liquid | Meltable | Lava heat left | Passage at crossing and pane left | Pip heat after evaporation and recovery |
|---|---|---:|---|---:|
| Ahead | Ahead | 21.33 | Shallow water, one pane intact | 16.46 |
| Nearby | Ahead | 1.29 | Thin layer, one pane intact | 16.43 |
| Ahead | Nearby | 21.33 | Shallow water, both panes gone | 9.50 |
| Nearby | Nearby | 1.29 | Thin layer, both panes gone | 8.48 |

The table rounds heat to two decimal places. Ahead draws about 38.67 heat. Only the left and middle water cells receive glyph pulses. The right one warms by contact. All three cells are about 40% full as Pip crosses. Nearby draws about 58.71 heat. The water keeps dropping as the right cell enters reach. Drops raise the whole surface behind Pip. Both the pool and the glass need heat for an escape.

**Alternate route.** Choose **Give heat · Liquid** and **Transfer heat · Hot → Meltable**. Once Pip reaches the panes, the warm water qualifies as Hot. Watch the source marker move from the pool to another supply when the water cools. This route takes about a minute of simulation time and leaves more heat in Pip. Both slot orders work.

| Water reach | Glass reach | Seconds to escape | Panes released | Pip heat left |
|---|---|---:|---:|---:|
| Ahead | Ahead | 57.43 | 1 | 59.87 |
| Nearby | Ahead | 59.03 | 1 | 39.41 |
| Ahead | Nearby | 59.83 | 2 | 60.83 |
| Nearby | Nearby | 61.03 | 2 | 39.89 |

Measurements use the water glyph first and 120 physics steps per second. Test each route with the opposite slot order too. Changing **Hot** to **Liquid** restricts the donor to the water alone. A pool can run out of usable heat before the glass falls.

## 03 · Last Spark

**Build 2 · Two slots · 4 starting heat · 20 available at the vent**

Use a short vertical passage with an unlit timber gate directly above Pip and the accessible face of a geothermal seam beside Pip. Both must be within reach at release and throughout the first six pulses. Keep the seam behind a rock face with only its mouth exposed. Give the exit enough space above the gate for a visible final climb.

**Expected discovery.** Drawing first, then giving, keeps a reserve. Three pairs light the gate. Check that the first decision happens at release if the trial requires giving first to spend the last 4. A delay allows passive recovery and can save Pip. Watch whether the player can identify the starting cursor. After ignition the give rule skips. The exact finishing charge depends on the remaining time in reach.

**Second experiment.** Start empty, pause beside the gate, add only a draw, then add the give rule after charging. This escape counts. Compare it with a single uninterrupted program. Ensure a well-timed edit cannot cancel a debit that already occurred.

## 04 · The Returning Pool

**Build 3 · Two slots · 12 starting heat · 32 available at the vent**

Make a small U with a one-cell-long, one-cell-high flooded sill between two vertical wells. One unit of water fills the sill. A hot face on the entry side and the water are simultaneously visible from Pip's approach. A cold sloping ceiling in the starting well drains back to the inlet. Give the rising air sufficient headspace. Put the exit several cells up the far well so the return remains visible.

**Routes to test.** A direct hot-to-liquid rule can boil away the obstruction without spending core heat. Drawing and then giving can store energy but delivers it more slowly. Compare an obstruction-only target with a broad rule that keeps heating as long as the water remains visible. First clearance in the ideal single cell costs 4 + 0.56 × 16 = 12.96. Full removal costs 20.

**What makes the lesson work.** Set the first return late enough for a clear win and early enough to see the sill refill on the climb. Provide a colder, short-drain variant in the trial selector. Compare the same program. Measure whether the throat re-closes before the trailing edge passes. A failed attempt should show water returning from the ceiling.

## 05 · Rain Shadow

**Build 3 · Two slots · 16 starting heat · 32 available at the vent**

Reuse the sill, add a standard dry timber gate above the far well and slope the cold lip towards the climbing line. Place the vent where it becomes hidden by the low rock after entry. A final charge of more than 12 is needed at the timber if no further heat is recovered.

**Test the budget.** A direct transfer preserves 16 at the sill before exposure. One quarter unit of cold runoff fully evaporated on Pip could cost 5, leaving 11. A brief glancing encounter might cost less than 4. Drawing a reserve before the vent leaves reach, or changing the duration of the boil, can turn the same encounter into an escape. Offer a dry comparison with the lip draining back down the other well.

**Observe.** Confirm a genuine wet-contact loss in the history. A 5-unit debit is only valid if the actual drop, contact duration and available temperature justify it. Adjust the starting heat or lip if needed. Avoid a scripted damage zone. The player should distinguish spending on the water from losing heat to the weather it creates.

## 06 · The Siphon revisited

**Build 4 · Three slots · 48 starting heat · 40 available at the vent**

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

![Pip approaching the vent, crossing the temporarily cleared bend and reaching the glass](../concepts/pip/sequence.png)

*Storyboard from the concept set. In play, the whole connected pool changes level. Stage 4 uses a catch lip. Stage 5 removes it for the falling-glass variation.*

1. **Approach.** Pip initially travels right, then down despite the exit being above. At 20 heat per second, accessing the entire 40 requires two seconds of effective draw. Verify the exposed vent provides that opportunity. A seam can extend along the wall if the original mouth is too brief.
2. **Open the bend.** Use heat on liquid obstructing the route. The mixed pool model predicts first clearance near 39 heat. A broader instruction might spend as much as 60, or more if water returns during the boil.
3. **Cross and climb.** Pip must enter, clear the underside of the central pillar and rise on the right. Track re-entry of condensed water and cooling from mist or drips. After crossing, the passage can flood behind Pip.
4. **Open one pane.** A brittle obstruction rule supplies 32 to the aligned pane. Give the released material a sloped catch lip returning it to a side pocket. Keep the other pane intact. Passing the exit with an ember counts.

**Candidate budget.** With 88 available, 44 spent on water, 5 lost to returning droplets and 32 spent on glass, 7 remain. The amount of water heated in one run follows the program and flow. The [water ledger](03a-water.md#budget-the-passage-and-the-rain-together) explains why 44 is a useful comparison. Test whether 40 actually suffices and whether a broad liquid rule captures fresh drips.

**Alternative.** Where the two endpoints overlap, pass heat directly to water for part of the boil and retain the core for glass. Verify sight across the corner before claiming this solution. A narrow window may favour storing heat beforehand. Preserve a successful no-edit recording and a just-too-cold recording.

## 07 · The Falling Pane

**Build 5 · Four slots · Begin with the Siphon budget**

Keep room 06 accessible. In this variation, remove the catch lip. Give the exit recess one full cell of lateral clearance beside the chosen pane, an angled rock shoulder and a narrow side channel that bends an updraft towards that shoulder. Leave room on the far side of the drop for recovery.

**Intended interaction.** Heating begins within reach below the pane. A sustained plume or borrowed impulse changes the approach speed. A glancing rebound from the shoulder carries Pip sideways as the drop detaches. Pip's thrust then returns it to the open passage. A slower approach may instead let the drop fall clear before Pip arrives.

**Contact variation.** Keep a replay in which Pip meets the falling material. A partially molten mass should carry Pip down, soften further if the energy exists, part around the core and drain. Compare the distance dragged with the ash shower in room 01. Provide an adequately heated case where Pip escapes through the flow even without a perfect dodge. The [material model](03b-materials.md) governs the outcome.

**Prove before accepting.** Compare trajectories with and without the momentum rule. Mark impact normal, actual sideways clearance and the moment the falling mass passes Pip. Verify the shoulder never moves. If neither physical trajectory works reliably, change the channel or ledge geometry. Do not insert a dodge command. Keep the earlier protected exit as a control.

## 08 · The Hanging Garden

**Build 6 · Four slots · 16 starting heat**

Place a wet porous mat across the route. Give the dry mat an ignition cost of 12 and a quarter measure of bound water. A porous, non-flammable chalk patch by the upper bend can accept that load. Put a weak updraft above the mat where cargo mass affects the height gained. A small off-axis hot seam can supply a second approach.

**Routes to test.** Extract the quarter measure, carry it past the mat, ignite the dry fuel and deposit the load into the porous patch before the updraft. Alternatively, draw from the seam to pay the 5 drying cost and 12 ignition cost. The second route creates a plume. The first exposes Pip to a cool payload and extra weight.

**Watch for a trap.** The same mat can take its own water back. Use the condition “ahead” for extraction and “nearby” for deposition with a receiving surface that excludes fuel, or add the deposit rule after the mat burns. Check that pickup capacity is respected and that the wet patch actually gains what the carrier loses.

## 09 · Two Kinds of Liquid

**Build 7 · Four slots · Start from room 05**

Expose a shallow, already molten glass channel near the water inlet. Keep it visible, closer to Pip than the water and still liquid during the initial decision. Its temperature and wetness differ from the pool's. Give it enough heat capacity to consume a meaningful amount if selected.

**Challenge.** A generic liquid rule finds the wrong recipient. A wet-liquid rule selects the pool. An obstruction rule may bypass both the channel and returning droplets but leave too little opening time. Allow both a prepared reference program and one built with the input method under test.

**Observe.** Can someone discover the relevant difference by inspecting the world? A prepared and an authored version of the same rule must produce the same target trace. If both fail, check the room. If only the authored version fails, investigate the editor.

## 10 · The Long Way Home

**Build 8 · Four slots · 28 starting heat · 32 available at the seam**

Author two potential paths around a rock island leading to one common exit. On the short left route, put a cold one-cell sill and a narrow return lip. On the longer right route, put a damp fuel gate containing a quarter measure of water. Locate their near faces and the seam in reach from the initial fork. Both routes start blocked. Put a single thin glass gate after the reunion.

**Left approach.** Transfer heat from the seam to the sill, store the remainder and clear the wet passage. At 20 spent on the sill, up to 40 remain before travel losses. The common pane needs 32.

**Right approach.** Draw first and warm nearby fuel or extract moisture before ignition. Removing the fuel obstruction should make the longer route preferable because it becomes open. Drying and lighting cost 17 before exposure, or 12 plus the consequences of carrying a load. The common pane again costs 32.

**Geometry check.** Verify Pip can interact with both near faces long enough to affect the fork. Keep the first approach short and allow the initially favoured barrier to hold Pip in reach of the other. A room with a rock island exceeds the current decorative wall study. Use authored collision outlines and plain inset art until the renderer supports that topology.

**Acceptance.** Record two escapes using different corridors. Give each a small timing margin. Preserve an attempt in which an apparently sensible broad rule diverts energy to the wrong destination. If one route always wins without a tradeoff, vary the cold return path or cargo cost before adding rules.

## Check the slots before authoring

These are candidate starting programs. Each numbered column occupies one cell. The arrow inside a cell denotes one joined transfer with two simultaneous endpoints. A dash is a free slot. A program must also respect the number of slots offered in its room.

| Room | 1 | 2 | 3 | 4 |
|---|---|---|---|---|
| 01 | Heat fuel ahead | — | — | — |
| 02 | Hot → Liquid ahead | Give heat to Meltable ahead | — | — |
| 02 alternate | Give heat to Liquid ahead | Hot → Meltable ahead | — | — |
| 03 | Draw from hot | Heat fuel ahead | — | — |
| 04 | Hot → liquid ahead | — | — | — |
| 05 | Hot → liquid ahead | Heat fuel ahead | — | — |
| 06 | Draw from hot | Heat liquid ahead | Heat brittle solid ahead | — |
| 07 | Draw from hot | Heat liquid ahead | Heat brittle solid ahead | Borrow rising momentum |
| 08 | Extract water from wet porous obstruction | Heat fuel ahead | Deposit into porous non-fuel | — |
| 09 | Hot → wet liquid | Heat fuel ahead | Draw from hot | — |
| 10 left | Hot → liquid ahead | Draw from hot | Heat brittle solid ahead | — |
| 10 right | Draw from hot | Heat nearby fuel | Heat brittle solid ahead | — |

For 05 the direct channel and the gate instruction fill the two slots. Give the unedited version a survivable route with a glancing drop. To intentionally charge a reserve as a third operation, use a paused edit or begin with a draw and change to the joined channel before leaving the inlet. Do not require a third slot. For 08, offer a porous non-fuel receiver, such as a patch of chalk, and describe it through its properties. For 09, check that drawing from the heated channel is a legitimate alternative rather than an accidental mandatory step.

## Review every room

The following is a design target. First Light currently has one verified escape. Retain an empty-program run, a plausible failure and at least two distinct escapes for every level. Aim for three escapes in more complex rooms. Record the program, timed edits, source draw, core losses, opening interval, peak cargo, route and outcome. Replay at full speed and slow speed. Perturb starting charge and source exposure slightly to identify accidental one-step solutions. Decorative seeds must preserve all outcomes. Keep a room in development until its alternative escapes have been reproduced.
