# 02 · Glyph behaviour

[Design index](README.md) · [Next — Drawing and combining glyphs](02a-composition.md)

## One meaning, several ways to express it

The sentence “Transfer heat from something hot to a nearby liquid” should work whether the player chose an example, combined symbols or drew a mark. Every slot accepts the same vocabulary. The [parser](../lib/inscription.dart) reads a heat glyph as one action, one target property and one reach. Transfer also requires a source property. The two property signs read from left to right, regardless of drawing order. Nearby has one ring. A second hand-drawn ring is accepted as the same reach. A missing role, an unknown stroke or a competing reading leaves the original ink intact and produces no instruction. A complete instruction can still find no eligible recipient. Both cases cost nothing and let the next slot run on the same beat.

**Assemble** selects those same roles independently. Each occupied slot retains its own identity, even if another slot has the same instruction. The editor keeps recognised strokes coloured, even in a combination that cannot run. The slot glows when its glyph acts. With **Glyph lines** on, heat recipients light up and brief marks show the direction of a push, pull or pickup and where a load drops. Wait counts down below its slot. Its shape, speed and position on the dungeon never multiply the physical effect.

| Part | First vocabulary | Question answered |
|---|---|---|
| Operation | Give, Take or Transfer | What changes hands? |
| Quantity | Heat, carried matter or directed momentum | What is moved? |
| Source | Nib, cargo or an object matching properties | Who pays? |
| Recipient | Nib, cargo, one matching object or a group | Who receives? |
| Scope | Nearby, Ahead or one of eight arrows | Which relationships qualify? |
| Distribution | Focus or share | Where does the available amount go? |

From room 15 both editors add **Push** and **Pull** with a reach and optional Heavy filter. **Pick up** takes a reach alone. **Drop** and **Wait 1–3** stand alone. No change in clearance or material triggers Drop. See [the clock and capacity rules](04b-deepworks.md#timing-a-repeating-program).

Push and Pull change the current velocity of a loose object and give Nib the opposite impulse. A socketed face takes the force through the wall. Gravity continues between casts, including during Wait. Picking up a moving portion combines its momentum with Nib’s. Drop preserves that velocity, then the released load rises or falls under gravity.

### Starting examples

| Player-facing phrase | Operational meaning |
|---|---|
| Heat flammable material ahead | Nib gives heat to the first flammable obstruction on the intended route within reach, up to ignition. |
| Heat nearby flammable material | Split one pulse across all flammable cells in the 3×3 square centred on Nib’s cell. |
| Take · Hot · Ahead | The next obstruction gives stored heat to Nib if it is Hot and in reach, up to capacity. |
| Transfer · Hot → Liquid · Ahead | Heat the flooded obstruction ahead. The obstruction and a Hot source must each be within three cells of Nib. |
| Transfer · Liquid → Meltable | Draw only from liquid with available heat. If the pool is cold, skip even when a hot seam is present. |
| Heat the brittle barrier | Nib gives heat to the first solid brittle obstruction ahead. Remains valid while it softens and still qualifies. |
| Pick up ↓ | Take a portion of loose matter directly below Nib if it fits. |
| Drop | Release the full load at Nib’s current velocity. The landing surface determines what happens next. |
| Push · Heavy · ← | Recoil from a fixed face or move a Heavy body to the left. |

**Flammable** describes a property of the recipient. Timber reaches its heat capacity at ignition and stops receiving pulses then. Other materials can have their own limits. Show any explicit qualifiers such as “solid” and “ahead” in the inspection view. Liquid selects free water, including newly thawed ice. Released glass can warm water by contact, but a glyph cannot select it. Match the current properties of each cell independently of its artwork and room.

### What changes between glyphs in The Thaw

Ice and glass both match Meltable. A thawed cell immediately joins its pool and matches Liquid. Rope, moss and timber all match Flammable, including damp moss. A wet target spends incoming heat on drying before it can ignite. Iron gains and loses Hot like any other store. These materials need no new signs. See the [shared material rules](03-world.md#the-thaw).

## Match a heat rule

Use the world at the start of each slot, including all changes from earlier slots. Compute Nib's intended path before testing “ahead.”

1. Test each cell for reach and property separately. Connected water can refill a target and touching lava can share heat. Neither extends a glyph’s reach.
2. Match Flammable, Liquid, Meltable or Hot. Give and Transfer need room in the selected cell. Take needs room in Nib and a source of heat. Frost Nib can also extract heat by freezing liquid. Ignited fuel, released glass, dry basins, chemical energy and heat carried off in vapour are unavailable.
3. Start at the cell containing Nib’s centre on this beat. Count each neighbour as one step, including diagonals. Empty cells count. **Give** and **Take** reach one step. For a **Transfer** arrow, inspect the next three cells along the chosen row, column or diagonal. The source and target can occupy steps 1 and 2, 1 and 3, or 2 and 3 respectively. For ↘, step down and right together. **Ahead** selects the next obstruction on Nib’s route within range, including for **Hot**. Transfer with Ahead checks each end independently within three steps of Nib. When the way opens, Ahead stops acting on that obstruction. **Nearby** checks Nib’s current cell and all eight neighbours.
4. Nib senses materials through rock, other solids and closed corners. Walls count towards range. They still block movement and radiant warmth. Passive conduction still needs a shared edge.
5. **Give** spends Nib’s heat. **Take** moves heat from the selection into Nib. **Transfer** bypasses Nib’s reserve. Find a cell with the chosen source property and usable heat. With Ahead the source can be on any side of Nib. For arrows, exclude sources that have no target on the selected ray before comparing donors. Count the larger of the horizontal and vertical offsets. With Nearby, both endpoints must be inside Nib’s 3×3. Prefer cells that do not also match the target property. This keeps the first warm drop from diverting heat from its neighbours while another supply is available. Within each group choose the nearest face to Nib, breaking ties in simulation order. Remove the donor from the recipients. If no distinct pair exists, skip without changing either store.
6. Split the pulse equally across eligible selected cells. Give and Transfer divide up to 4 available heat and cap each share by the recipient’s spare capacity. Take divides up to 4 units of free space in Nib and caps each share by the selected cell’s available heat. Distribute indivisible remainders in cell order so shares differ by at most one quantum before capacity limits. Only delivered heat leaves a source. Recheck candidates before each glyph.

**Frost Nib.** A Take aimed at Liquid can also extract eight heat per cold measure. Warmth comes out first. Only **Take · Liquid** can freeze water by glyph. Take · Hot and Transfer can draw only the warmth already in the water. A mixed square still matches Liquid. Give · Liquid melts the shelf before heating the water. Nearby includes the water Nib occupies. Contact cooling continues during Wait. When the last water freezes, the next slot sees Meltable and can act on the ice. A full eight-heat store skips Take. An empty store skips Give. Both leave all other slots and movement available. See [The Frozen Coast](04f-frozen-coast.md).

**Hot is a state.** Check for positive sensible heat in a material still in place after passive exchange. A warmed pane is both Meltable and Hot. A cooled reservoir loses Hot. A boiling pool can give up its remaining warmth, while energy carried away by vapour remains unavailable. Two different cells can match the same property. Nib participates through Give and Take.

**First Light.** Nib has 10 heat. Give exhausts the core with Ahead or Nearby. Transfer from Hot with Ahead draws from the left well and lights the middle timber. Nearby draws from both wells in turn and lights all three timbers. The wells sit on solid ledges one square to each side of Nib.

**The Siphon.** Each lava cell has 30 heat. Water needs 4 heat per cell to warm up and 16 more to evaporate. The two cells share their remaining heat after each cast while they touch. The water stays level across all three cells as it boils away or refills. Ahead keeps heating the entrance as water flows in and mixes. Try ↘ from the starting square. The right well is step 2 and the leftmost water is step 3. With Nearby a warm water cell can supply its neighbours after lava leaves reach. With Glyph lines enabled, highlight the donor and recipients while they remain in reach.

Glyphs contain no cell references. The interpreter scans the current surroundings on each beat. If a required source or recipient is missing, another glyph may work immediately. A quiet scan cannot end a level by itself. Check the first barrier on release. After two quiet beats (0.4 simulated seconds), recheck the route and all possible heat sources. Allow travel into reach and pending changes that could enable a transfer. An unavoidable barrier with no possible heat supply can end the attempt even during recovery. Repeating the same physical state at the same clock phase ends an unchanging attempt as blocked or a recurring sequence as a loop.

### What happens when the world changes

In every playable room, a glyph resolves once on the 200 ms tick. Select the targets and commit the entire debit and all credits together. A full pulse moves 4 heat. The thread travels, the flame dims and the grain changes colour over subsequent display frames. These effects show an exchange already recorded in the inspector. Pausing, stepping or changing speed cannot repeat the transfer.

**Later continuous links under consideration.** Bind targets for one interval only. Recheck reach, path of the link, available quantity and accepting capacity as the world advances. Stop a link immediately when it breaks, a target ceases to qualify or there is no further work. A new target cannot inherit the rest of that pulse. If one shared target vanishes, the others keep their original shares.

The initial list of “ahead” candidates is bound for the interval. A change of heading alone will not jump an active link between targets. A newly traversable gap ends the obstruction match at the next evaluation. Physical separation or loss of the target's required properties interrupts it sooner.

## Execution order

The first pass starts 200 ms after release. Every 200 ms, run occupied slots in reading order through the end or the first Wait. Wait suspends only the program. On beat b + duration, resume after that Wait, wrapping immediately if it was the last occupied slot. A completed pass restarts on the next beat. Ignore blank slots. Store the cursor and remaining beats for pause, prediction and loop detection.

1. Check the current route, reach, properties, available heat and capacity. Skip unreadable marks and impossible transfers without spending heat.
2. If a positive amount can move, settle that glyph’s entire exchange. Apply any material and route changes immediately. Spending the last heat extinguishes Flame Nib. Frost Nib can continue with an empty core.
3. Continue to the next slot whether the previous slot succeeded or failed. A skipped slot waits until the next pass even if a later slot enables it. Two identical marks get separate checks.

The heat-only shortcut applies only when no glyph moved heat. Physical runs compare the complete state and program phase. A pair of opposite transfers still counts as two successes even when the net heat change is zero. Pausing freezes the simulation and preserves all committed transfers.

### The Frozen Sill

In this room both wells are to Nib’s left. **Transfer · Hot → Liquid · ↘** cannot use them. Try **Give · Meltable · Ahead** followed by **Transfer · Hot → Liquid · Ahead**. Watch the water refill the heated square as steam rises.

Put **Transfer · Hot → Meltable · Nearby** before **Give · Liquid · Ahead**. At first, only the ice matches. On the pass that melts it, the second glyph finds water in that very square and heats it immediately. Reverse the marks and the water has to wait until the next pass.

### Drawing and giving

With space in Nib’s core, Take can draw 4 heat from a hot source and Give can spend 4 on the next slot. With a full core, Take skips and Give leaves room for the next pass. Putting Give first lets Take refill that space immediately, provided Nib survives the debit. A direct Transfer bypasses the core and needs both endpoints in reach together.

### Edits and replay

In all playable rooms, confirming a changed draft resets the attempt. Cancel or confirm without changes to keep the paused state.

**From Build 2.** A paused edit creates a draft. Applying it changes the program at the next spell boundary and starts the new sequence at its first slot. Show a pending marker until it takes effect. Discarding a draft leaves the current program and its transfers untouched. Multiple edits before one boundary replace the pending draft.

Retry starts at time zero with the current chosen program. Replay reproduces the recorded initial program **and** its timed edits. Branching from a rewind keeps the history through the chosen instant and replaces the future only on the new branch.

## Failure language

Show a failure once the active play time reaches the minimum chosen in Settings. If any glyphs can act, show their transfers before cutting short the remaining wait. **Level failed** names a loop or explains heat exhaustion. **Path blocked** explains an obstacle. Explain the eventual obstacle even when Nib has yet to reach it. Keep the current board and all marks available for inspection and editing.

For a future explanation view, report the first useful mismatch in a fixed order. Examples include “No hot source,” “Out of reach,” “Already full,” “No room for water,” and “The path is clear.” Record a broken link separately from a skipped instruction. On inspection, show the last amount moved and the circumstance that ended it.

Distinguish three problems in the editor. A malformed drawing can be saved and released. The interpreter skips it on each scan. A well-formed rule with no current match may become useful later. If a rule spends Nib’s last heat, let the player see the final transfer before explaining the failure.

## Vocabulary to defer

Test the basic cycle before adding thresholds, persistent target locks, repeat counts, guarded subprograms or remembered encounters. Write down the first room where a player can clearly state a useful intention that the vocabulary cannot express. Use that example to decide which addition earns a place.
