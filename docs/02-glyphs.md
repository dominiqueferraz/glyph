# 02 · Glyph behaviour

[Design index](README.md) · [Next — Drawing and combining glyphs](02a-composition.md)

## One meaning, several ways to express it

The sentence “Transfer heat from something hot to a nearby liquid” should work whether the player chose an example, combined symbols or drew a mark. Every slot in a room accepts the same vocabulary. The [parser](../lib/inscription.dart) reads a heat glyph as one action, one target and one reach. Transfer also requires a source property. For Transfer the two property signs read from left to right, regardless of drawing order. Nearby has one ring. A second hand-drawn ring is accepted as the same reach. A missing role, an unknown stroke or a competing reading leaves the original ink intact and produces no instruction. A complete instruction can still find no eligible recipient. Both cases cost nothing and let the next slot run on the same beat.

In rooms with multiple slots, drag a glyph to move it. Its old slot becomes empty first. Starting at the destination, each displaced glyph moves one slot right, continuing onto the next row and wrapping to the first slot. The first empty slot stops the shift. A move restarts the attempt.

**Assemble** selects those same roles independently. Each occupied slot retains its own identity, even if another slot has the same instruction. The editor keeps recognised strokes coloured, even in a combination that cannot run. The slot glows when its glyph acts. With **Glyph lines** on, heat recipients light up and brief marks show the direction of a push, pull or pickup and where a load drops. Wait counts down below its slot. Its shape, speed and position on the dungeon never multiply the physical effect.

| Part | First vocabulary | Question answered |
|---|---|---|
| Operation | Give, Take or Transfer | What changes hands? |
| Quantity | Heat, cold, charge, air, magnetic pulses, carried matter or directed momentum | What is moved? |
| Source | Nib, cargo or an object matching properties | Who pays? |
| Recipient | Nib, cargo, one matching object or a group | Who receives? |
| Scope | Nearby, Ahead or one of eight arrows | Which relationships qualify? |
| Distribution | Focus or share | Where does the available amount go? |

Designs 15–250 support physical actions, starting with The Cork Lift in play order. Assemble shows the [signs taught so far](05-mobile.md) through the current room, including on replay. Draw still recognises the full physical vocabulary in these rooms. Designs 01–14 keep their original heat actions wherever they appear in the [campaign](04o-campaign-order.md). Push and Pull require a target in every form. The open curve selects Loose, including free heavy blocks. The square selects Heavy, including fixed walls. Draw both signs for Loose or Heavy to act on the first match in reach. Pick up requires Loose and a reach. It collects free pieces or scoops liquid, including liquid held inside a fixed object. **Drop** and **Wait 1–3** stand alone. No change in clearance or material triggers Drop. See [the clock and capacity rules](04b-deepworks.md#timing-a-repeating-program).

Push and Pull target whole objects. A soaked block moves with its contents. A pool or the liquid inside a block cannot receive an impulse on its own. See [wet objects and their contents](03c-library.md#a-wet-object-and-its-contents).

Push and Pull change the current velocity of a loose object and give Nib the opposite impulse. A socketed face takes the force through the wall. Gravity continues between casts, including during Wait. Picking up a moving portion combines its momentum with Nib’s. Drop preserves that velocity, then the released load rises or falls under gravity. After 10 seconds motionless on a fixed floor, a water drop resists small sideways skids from glancing hits. Lifting the drop or removing its support frees it.

### What Give sends

Give sends Nib’s current resource to an eligible cell. Take brings the same resource into Nib. Each slot checks the current properties and reach again. The strokes and their direction stay the same across forms.

| Form | Give | Take | Transfer |
|---|---|---|---|
| Flame | Spend heat to warm a target. | Draw heat from a target. | Move heat between two cells. |
| Frost | Spend cold to cool a target. Liquid can freeze. | Recover cold by warming a target. Ice can thaw. | Move heat between two cells. |
| Spark | Send two charge units to a Chargeable cell. | Recover two charge units from a Charged capacitor. | Unavailable |
| Gale | Fill a tank from Nib. | Recover unspent air. | Move air directly between tanks. |
| [Lodestone](04x-lodestone.md) | Power a winding, switch or bank. | Recover a stored pulse. | Move the pulse between stores. |

In [The Seed Vault](04t-seed-vault.md), add a reach and the store properties. Give needs Refillable, Take needs Pressurized and Transfer needs Pressurized on the left and Refillable on the right. Nearby chooses the closest eligible tank for each role. A Transfer arrow runs from source to receiver.

**Nib directs Transfer.** The player chooses From and To. Heat moves from the source to the target even when the target is warmer or both are equally warm. The source supplies the heat directly, leaving Nib’s reserve unchanged. Passive conduction follows the temperature gradient. In [The Copper Orchard](04j-spark-trials.md) and [The Thunder Reeds](04k-thunder-reeds.md) Give targets Chargeable and Take targets Charged. Draw or select the corresponding sign. A full capacitor skips Give without consuming a charge. Take can withdraw a stored charge before release. Travelling, spent and lost pulses cannot be withdrawn.

**Two properties on one object.** In Flame and Frost, Give and Take accept **Wet + Flammable**. Touch the double-loop Wet sign to the peaks in either order or pick the joined sign in Assemble. Draw the double loop alone for Wet. The drop by itself still means Liquid. Existing paired drawings using the drop remain valid. Leave Transfer endpoints apart, source on the left. The same fuel must hold moisture when the slot runs. Nearby shares only among eligible wet fuels. A pool beside dry timber never completes the pair. Flame and Frost Transfer moves heat between separate cells. In Spark, the bolt alone selects **Electrically conductive** for Push and Pull, including fixed conductors for recoil. Add the open curve for **Loose + Electrically conductive** to skip fixed conductors. Mica matches neither.

**Loose + Wet.** In Flame, Frost, Gale or Lodestone draw Wet with Push or Pull to match wet objects, including fixed wet solids for recoil. Add the open curve or select Loose + Wet under Target to match loose wet pieces. Only a loose solid with moisture qualifies. A dry cork, a fixed wall and the surrounding liquid all fail this test. Try Pull · Loose + Wet · Nearby in 161 Pipe Mouth. The wet seed matches. The dry waxed seed at the next vent does not.

**Other glyphs.** Select Loose to move a jumper past a fixed wall. Add the bolt to limit the match to loose conductors. Pick up still needs a reachable portion that fits. Drop still needs cargo. Neither can move a whole jumper. Wait 1, 2 and 3 delay the strip while the world continues. Ahead, Nearby and all eight arrows keep their geometry. The [editor checks](../test/inscription_test.dart) cover these combinations across all five forms.

Steel conducts along shared edges. The jumper’s exposed pads conduct above and below. Mica blocks the connection. Fixed steel and mica both match Heavy.

### Starting examples

**Bind** takes Loose, Heavy or Loose or Heavy and one reach. In First Breath, Bind Loose → attaches the seed to the vent. The link in the room marks the joint. A matching link occupies a cargo pip. See [joint rules](04b-deepworks.md#bind) and [form reserves](03-world.md#form-reserves).

| Player-facing phrase | Operational meaning |
|---|---|
| Heat flammable material ahead | Nib gives heat to the first flammable obstruction on the intended route within reach, up to ignition. |
| Heat nearby flammable material | Split one pulse across all flammable cells in the 3×3 square centred on Nib’s cell. |
| Give · Chargeable · Nearby in Spark | Send two charge units to an empty capacitor in Nib’s 3×3 square. |
| Give · Liquid · ↑ in Frost | Spend up to four cold to cool water above Nib and start a shelf. |
| Take · Meltable · Ahead in Frost | Recover cold by thawing ice in Nib’s path. |
| Take · Hot · Ahead in Flame | The next obstruction gives stored heat to Nib if it is Hot and in reach, up to capacity. |
| Transfer · Hot → Liquid · Ahead | Follow the direction of travel from a Hot source to water on the same line. |
| Transfer · Liquid → Meltable · Nearby | Draw from a liquid. Water can freeze to release heat, even at 0. Lava supplies its stored heat. |
| Heat the brittle barrier | Nib gives heat to the first solid brittle obstruction ahead. Remains valid while it softens and still qualifies. |
| Pick up · Loose · ↓ | Take a portion of loose matter directly below Nib if it fits. |
| Drop | Release the full load at Nib’s current velocity. The landing surface determines what happens next. |
| Push · Heavy · ← | Recoil from a fixed face or move a Heavy body to the left. |

**Flammable** describes a property of the recipient. Timber reaches its heat capacity at ignition and stops receiving pulses then. Other materials can have their own limits. Show any explicit qualifiers such as “solid” and “ahead” in the inspection view. Liquid selects free water, including brine and freshly thawed ice, and molten lava. Hardened rock can still match Hot. In First Light, Transfer from Liquid to Flammable works because the lava holds heat. In The Siphon, Liquid → Liquid can move heat between two different cells. Nearby can also send warmth back into a still-molten well. Released glass can warm water by contact, but a glyph cannot select it. Match the current properties of each cell independently of its artwork and room.

### What changes between glyphs in The Thaw

Ice and glass both match Meltable. At 0 thermal energy, ice becomes water, joins its pool and matches Liquid. It takes a further positive amount of heat to match Hot. Timber, rope, moss, cork, braid, rush, wick, sponge, flax, resin, pitch and charcoal match Flammable. Pitch melts before it can ignite. A wet target spends incoming heat on drying before it can ignite. Iron gains and loses Hot like any other store. These materials need no new signs. See the [shared material rules](03-world.md#the-thaw).

## Match a heat rule

Use the world at the start of each slot, including all changes from earlier slots. Compute Nib's intended path before testing “ahead.”

1. Test each cell for reach and property separately. Connected water can refill a target and touching lava can share heat. Neither extends a glyph’s reach.
2. Match Flammable, Liquid, Meltable, Hot or Wet. Give and Take can also require Wet + Flammable. For warming, look for room in the selected cell. For cooling, look for available heat or freezable liquid. Ignited fuel, released glass, dry basins, chemical energy and heat carried off in vapour are unavailable.
3. Start at the cell containing Nib’s centre on this beat. Count each neighbour as one step, including diagonals. Empty cells count. **Give** and **Take** reach one step. For a **Transfer** arrow, inspect the next three cells along the chosen row, column or diagonal. The source and target can occupy steps 1 and 2, 1 and 3, or 2 and 3 respectively. The arrow can also cross Nib from the neighbour directly behind (−1) to the neighbour directly ahead (+1). A directed Transfer excludes Nib’s own cell. For ↘, step down and right together. **Transfer · Ahead** uses exactly these pairs along the current leg of travel, even when Nib waits at a barrier. It turns on the next leg. **Give** and **Take** with Ahead select the adjacent obstruction and stop when the way opens. **Nearby** checks Nib’s current cell and all eight neighbours.
4. Nib senses materials through rock, other solids and closed corners. Arrows and Nearby reach across closed corners for heat, charge, Push, Pull and Pick up. Walls count towards range. They still block movement and radiant warmth. Passive conduction still needs a shared edge.
5. **Give** spends Nib’s reserve. **Take** needs room in it. **Transfer** bypasses Nib’s reserve. Find a cell with the chosen source property and usable heat. For Ahead and fixed arrows, exclude sources that have no target on the selected ray before comparing donors. Count the larger of the horizontal and vertical offsets. With Nearby, both endpoints must be inside Nib’s 3×3. Prefer cells that do not also match the target property. This keeps the first warm drop from diverting heat from its neighbours while another supply is available. Within each group choose the nearest face to Nib, breaking ties in simulation order. Remove the donor from the recipients. If no distinct pair exists, skip without changing either store.
6. Divide up to 0.8 heat per Flame Take pulse or four units for other thermal pulses. Limit Give by the available reserve, Take by the space in the reserve and Transfer by the donor’s available heat. Split equally across eligible cells and cap each share by the change that cell can accept. Distribute indivisible remainders in cell order so shares differ by at most one quantum before capacity limits. Only the delivered amount counts. Recheck candidates before each glyph.

**Frost Nib.** The bar beside the snowflake shows how much cold remains. Give · Liquid removes warmth first, then freezes a full measure for eight cold. Give · Hot and Transfer · Hot stop at 0. In Flame and Frost, Transfer · Liquid can continue by freezing water. Only the amount delivered leaves the source. A mixed square still matches Liquid. Take · Liquid melts the shelf before warming the water. Nearby includes the water Nib occupies. Contact cooling continues during Wait. When the last water freezes, the next slot sees Meltable and can take cold from the ice. Zero cold or a reading over capacity stops the run before the next slot. See [The Frozen Coast](04f-frozen-coast.md).

**Hot is a state.** Check for strictly positive thermal energy in a material still in place. At 0 or below, even partly thawed ice fails the Hot test. Transfer · Meltable can still recover heat absorbed by that ice. A warmed pane is both Meltable and Hot. A cooled reservoir loses Hot. A boiling pool can give up its remaining warmth, while energy carried away by vapour remains unavailable. Two different cells can match the same property. Nib participates through Give and Take.

**First Light.** Nib has 10 heat. Give exhausts the core with Ahead or Nearby. Transfer from Hot with Ahead misses both side wells. Aim ↗ to light one timber. Nearby draws from both wells in turn and lights all three timbers. Three Take Liquid Nearby slots followed by Give Flammable Ahead also work. Liquid draws only from the wells here. Hot can draw heat back out of the warming timber. The wells sit on solid ledges one square to each side of Nib.

**The Siphon.** Each lava cell has 30 heat. Water needs 4 heat per cell to warm up and 16 more to evaporate. The two cells share their remaining heat after each cast while both remain molten and touch. The water stays level across all three cells as it boils away or refills. Try ↘ from the starting square. The right well is step 2 and the leftmost water is step 3. With Nearby a warm water cell can supply its neighbours after lava leaves reach. With Glyph lines enabled, highlight the donor and recipients while they remain in reach.

Glyphs contain no cell references. The interpreter scans the current surroundings on each beat. If a required source or recipient is missing, another glyph may work immediately. A quiet scan cannot end a level by itself. Check the first barrier on release. After two quiet beats (0.4 simulated seconds), recheck the route and all possible heat sources. Allow travel into reach and pending changes that could enable a transfer. An unavoidable barrier with no possible heat supply can end the attempt even during recovery. Repeating the same physical state at the same clock phase ends an unchanging attempt as blocked or a recurring sequence as a loop.

### What happens when the world changes

In every playable room, a glyph resolves once on the 200 ms tick. Select the targets and commit the entire debit and all credits together. One Flame Take slot draws up to 0.8 heat per beat (4 per second). Give, Transfer and Frost Take can move 4 per beat. The thread travels, the flame dims and the grain changes colour over subsequent display frames. These effects show an exchange already recorded in the inspector. Pausing, stepping or changing speed cannot repeat the transfer.

**Possible continuous heat transfer.** Select recipients for one interval only. Recheck reach, path of the link, available quantity and accepting capacity as the world advances. Stop a link immediately when it breaks, a target ceases to qualify or there is no further work. A new target cannot inherit the rest of that pulse. If one shared target vanishes, the others keep their original shares.

The initial list of “ahead” candidates is bound for the interval. A change of heading alone will not jump an active link between targets. A newly traversable gap ends the obstruction match at the next evaluation. Physical separation or loss of the target's required properties interrupts it sooner.

## Execution order

The first pass starts 200 ms after release. Every 200 ms, run occupied slots in reading order through the end or the first Wait. Wait suspends only the program. On beat b + duration, resume after that Wait, wrapping immediately if it was the last occupied slot. A completed pass restarts on the next beat. Ignore blank slots. Store the cursor and remaining beats for pause, prediction and loop detection.

1. Check the current route, reach, properties, available resource and capacity. Skip unreadable marks and impossible transfers without spending anything.
2. If a positive amount can move, settle that glyph’s entire exchange. Apply any material and route changes immediately. Spending the last heat extinguishes Flame Nib. Frost Nib can continue with an empty core.
3. Continue to the next slot whether the previous slot succeeded or failed. A skipped slot waits until the next pass even if a later slot enables it. Two identical marks get separate checks. Two Give slots can deliver up to 8 heat in one beat before the next exchange with the water.

The heat-only shortcut applies only when no glyph moved heat. Physical runs compare the complete state and program phase. A pair of opposite transfers still counts as two successes even when the net heat change is zero. Pausing freezes the simulation and preserves all committed transfers.

### The Frozen Sill

Try **Give · Meltable · Ahead** followed by **Transfer · Hot → Liquid · ↘**. Directly above the ice, Nib lies between the upper lava and the water diagonally below to the right. The diagonal can heat that water while the ice is still solid. Water can then conduct heat into touching ice.

Put **Transfer · Hot → Meltable · Nearby** before **Give · Liquid · Ahead**. At first, only the ice matches. On the pass that melts it, the second glyph finds water in that very square and heats it immediately. Reverse the marks and the water has to wait until the next pass. This route leaves 26 heat in each lava cell and earns the lava-to-ice star. Transfer Ahead misses the side wells.

### Drawing and giving

With space in Flame Nib’s core, Take can draw 0.8 heat from a hot source and Give can spend 4 on the next slot. Taking heat above capacity ends the attempt immediately. Putting Give first lets Take begin refilling that space immediately, provided Nib survives the debit. A direct Transfer bypasses the core and needs both endpoints in reach together.

### Edits and replay

In all playable rooms, confirming a changed draft resets the attempt. Cancel or confirm without changes to keep the paused state.

**Proposed live editing for Build 2.** A paused edit creates a draft. Applying it changes the program at the next spell boundary and starts the new sequence at its first slot. Show a pending marker until it takes effect. Discarding a draft leaves the current program and its transfers untouched. Multiple edits before one boundary replace the pending draft.

Retry starts at time zero with the current program. In the proposed replay system, Replay reproduces the recorded initial program **and** its timed edits. Branching from a rewind keeps the history through the chosen instant and replaces the future only on the new branch.

## Failure language

Show a failure once the active play time reaches the minimum chosen in Settings. If any glyphs can act, show their transfers before cutting short the remaining wait. **Level failed** reports a loop or heat exhaustion. **Path blocked** reports a blocked route, freezing or an unreadable glyph. Keep each message to one sentence and leave hints to the tutorial and editor. Keep the current board and all marks available for inspection and editing.

For a future explanation view, report the first useful mismatch in a fixed order. Examples include “No hot source,” “Out of reach,” “Already full,” “No room for water,” and “The path is clear.” Record a broken link separately from a skipped instruction. On inspection, show the last amount moved and the circumstance that ended it.

Distinguish three problems in the editor. A malformed drawing can be saved and released. The interpreter skips it on each scan. A well-formed rule with no current match may become useful later. If a rule spends Nib’s last heat, let the player see the final transfer before explaining the failure.

## Vocabulary to defer

Test the basic cycle before adding thresholds, persistent target locks, repeat counts, guarded subprograms or remembered encounters. Write down the first room where a player can clearly state a useful intention that the vocabulary cannot express. Use that example to decide which addition earns a place.
