# 02 · Glyph behaviour

[Design index](README.md) · [Next — Drawing and combining glyphs](02a-composition.md)

## One meaning, several ways to express it

The sentence “Transfer heat from something hot to a nearby liquid” should work whether the player chose an example, combined symbols or drew a mark. Every slot accepts the same vocabulary. The [parser](../lib/inscription.dart) reads a confirmed drawing as one action, one target property and one reach. Transfer also requires a source property. The two property signs read from left to right, regardless of drawing order. Nearby has one ring. A second hand-drawn ring is accepted as the same reach. A missing role, an unknown stroke or a competing reading leaves the original ink intact and produces no instruction. A complete instruction can still find no eligible recipient. Both cases cost nothing and let the next slot run on the same beat.

**Assemble** selects those same roles independently. Each occupied slot retains its own identity, even if another slot has the same instruction. The editor keeps recognised strokes coloured, even in a combination that cannot run. The slot glows on each heat transfer. With **Glyph lines** on, a bright outline also marks the recipients. Its shape, speed and position on the dungeon never multiply the physical effect.

| Part | First vocabulary | Question answered |
|---|---|---|
| Operation | Give, Take or Transfer | What changes hands? |
| Quantity | Heat, later water mass or directed momentum | What is moved? |
| Source | Pip, cargo or an object matching properties | Who pays? |
| Recipient | Pip, cargo, one matching object or a group | Who receives? |
| Scope | Nearby, Ahead or one of eight arrows | Which relationships qualify? |
| Distribution | Focus or share | Where does the available amount go? |

Absorb and release are readable names for transfers into and out of Pip. Retaining a payload is the default until a transfer or physical process changes it. Hold off on a separate retain command. Use the same available parts in all playable rooms.

### Starting examples

| Player-facing phrase | Operational meaning |
|---|---|
| Heat flammable material ahead | Pip gives heat to the first flammable obstruction on the intended route within reach, up to ignition. |
| Heat nearby flammable material | Split one pulse across all flammable cells in the 3×3 square centred on Pip’s cell. |
| Take · Hot · Ahead | The next obstruction gives stored heat to Pip if it is Hot and in reach, up to capacity. |
| Transfer · Hot → Liquid · Ahead | Heat the flooded obstruction ahead. The obstruction and a Hot source must each be within three cells of Pip. |
| Transfer · Liquid → Meltable | Draw only from liquid with available heat. If the pool is cold, skip even when a hot seam is present. |
| Heat the brittle barrier | Pip gives heat to the first solid brittle obstruction ahead. Remains valid while it softens and still qualifies. |
| Take moisture | Water leaves a wet porous body and occupies free carrying capacity. |
| Water the fuel | Carried water enters the nearest absorbent flammable surface up to its remaining pore volume. |
| Borrow a rising current | A moving gas parcel shares upward momentum with Pip. Its upward momentum falls accordingly. |

**Flammable** describes a property of the recipient. Timber reaches its heat capacity at ignition and stops receiving pulses then. Other materials can have their own limits. Show any explicit qualifiers such as “solid” and “ahead” in the inspection view. Liquid selects free water, including newly thawed ice. Released glass can warm water by contact, but a glyph cannot select it. Match the current properties of each cell independently of its artwork and room.

### What changes between glyphs in The Thaw

Ice and glass both match Meltable. A thawed cell immediately joins its pool and matches Liquid. Rope, moss and timber all match Flammable, including damp moss. A wet target spends incoming heat on drying before it can ignite. Iron gains and loses Hot like any other store. These materials need no new signs. See the [shared material rules](03-world.md#the-thaw).

## Match a rule

Use the world at the start of each slot, including all changes from earlier slots. Compute Pip's intended path before testing “ahead.”

1. Treat each cell as an independent candidate. Even adjacent cells of the same material have their own heat, phase and capacity.
2. Match Flammable, Liquid, Meltable or Hot. Give and Transfer need room in the selected cell. Take needs stored heat in an intact cell and room in Pip. Ignited fuel, released glass, dry basins, chemical energy and heat carried off in vapour are unavailable.
3. Count from the cell containing Pip’s centre. A neighbouring cell is step 1, including diagonally. Empty cells count. **Give** and **Take** reach one step. **Transfer** reaches up to three steps from Pip to each endpoint independently. For Give and Take, an **arrow** selects the neighbour in that direction from Pip. For Transfer, follow the arrow from each possible source to the first eligible target in range. The grid offsets must follow the arrow exactly. For ↘, right and down offsets are equal and positive. Pip can be anywhere within range of both. **Ahead** selects the next obstruction on Pip’s route within range. This applies to every property, including **Hot**. When the aligned square has boiled its share, continue along that same flooded obstruction, nearest square first. Check each cell’s range. When the way opens, Ahead stops acting on that obstruction. **Nearby** checks Pip’s current cell and all eight neighbours, including diagonals. Use the cell containing Pip’s centre at the start of the pulse.
4. Pip senses materials through rock, other solids and closed corners. Walls count towards range. They still block movement and radiant warmth. Passive conduction still needs a shared edge.
5. **Give** spends Pip’s heat. **Take** moves heat from the selection into Pip. **Transfer** bypasses Pip’s reserve. Find a cell with the chosen source property and usable heat. The Transfer source can be on any side of Pip. For arrows, exclude sources that have no target on the selected ray before comparing donors. Count the larger of the horizontal and vertical offsets. With Nearby, both endpoints must be inside Pip’s 3×3. Prefer cells that do not also match the target property. This keeps the first warm drop from diverting heat from its neighbours while another supply is available. Within each group choose the nearest face to Pip, breaking ties in simulation order. Remove the donor from the recipients. If no distinct pair exists, skip without changing either store.
6. Split the pulse equally across eligible selected cells. Give and Transfer divide up to 4 available heat and cap each share by the recipient’s spare capacity. Take divides up to 4 units of free space in Pip and caps each share by the selected cell’s available heat. Distribute indivisible remainders in cell order so shares differ by at most one quantum before capacity limits. Only delivered heat leaves a source. Recheck candidates before each glyph.

**Hot is a state.** Check for positive sensible heat in a material still in place after passive exchange. A warmed pane is both Meltable and Hot. A cooled reservoir loses Hot. A boiling pool can give up its remaining warmth, while energy carried away by vapour remains unavailable. Two different cells can match the same property. Pip participates through Give and Take.

**First Light.** Pip has 10 heat. Give exhausts the core with Ahead or Nearby. Transfer from Hot with Ahead draws from the left well and lights the middle timber. Nearby draws from both wells in turn and lights all three timbers. The wells sit on solid ledges one square to each side of Pip.

**The Siphon.** Each lava cell has 30 heat. Water needs 4 heat per cell to warm up and 16 more to evaporate. The hotter lava cell replenishes its cooler neighbour. The water stays level across all three cells as it boils away or refills. Ahead heats one cell at a time. If the first evaporates its share of the water while the way is still flooded, Ahead continues at the closest cell in the same pool within reach. With Nearby a warm water cell can supply its neighbours after lava leaves reach. With Glyph lines enabled, show the square as it was on that beat, highlight the actual donor and outline each recipient.

Glyphs contain no cell references. The interpreter scans the current surroundings on each beat. If a required source or recipient is missing, another glyph may work immediately. A quiet scan cannot end a level by itself. Check the first barrier on release. After two quiet beats (0.4 simulated seconds), recheck the route and all possible heat sources. Allow travel into reach and pending changes that could enable a transfer. An unavoidable barrier with no possible heat supply can end the attempt even during recovery. Repeating the same physical state at the same clock phase ends an unchanging attempt as blocked or a recurring sequence as a loop.

### What happens when the world changes

In every playable room, a glyph resolves once on the 200 ms tick. Select the targets and commit the entire debit and all credits together. A full pulse moves 4 heat. The thread travels, the flame dims and the grain changes colour over subsequent display frames. These effects show an exchange already recorded in the inspector. Pausing, stepping or changing speed cannot repeat the transfer.

**Later continuous links under consideration.** Bind targets for one interval only. Recheck reach, path of the link, available quantity and accepting capacity as the world advances. Stop a link immediately when it breaks, a target ceases to qualify or there is no further work. A new target cannot inherit the rest of that pulse. If one shared target vanishes, the others keep their original shares.

The initial list of “ahead” candidates is bound for the interval. A change of heading alone will not jump an active link between targets. A newly traversable gap ends the obstruction match at the next evaluation. Physical separation or loss of the target's required properties interrupts it sooner.

## Execution order

Every 200 ms of game time, Pip tries each occupied slot once from left to right. The first pass starts 200 ms after release. Every pass starts from the left, including after a pass in which nothing happened.

1. Check the current route, reach, properties, available heat and capacity. Skip unreadable marks and impossible transfers without spending heat.
2. If a positive amount can move, settle that glyph’s entire exchange. Apply any material and route changes immediately. Spending Pip’s last heat ends the attempt.
3. Continue to the next slot whether the previous slot succeeded or failed. A skipped slot waits until the next pass even if a later slot enables it. Two identical marks get separate checks.

A pass is quiet only if no glyph moved heat. A pair of opposite transfers still counts as two successes even when the net heat change is zero. Pausing freezes the simulation and preserves all committed transfers.

### The Frozen Sill

A single **Transfer · Hot → Liquid · ↘** can heat water beyond the ice. The water melts the ice by contact. The same glyph can now heat the new water. **Nearby** also works on its own.

Put **Transfer · Hot → Meltable · Nearby** before **Give · Liquid · Ahead**. At first, only the ice matches. On the pass that melts it, the second glyph finds water in that very square and heats it immediately. Reverse the marks and the water has to wait until the next pass.

### Drawing and giving

With space in Pip’s core, Take can draw 4 heat from a hot source and Give can spend 4 on the next slot. With a full core, Take skips and Give leaves room for the next pass. Putting Give first lets Take refill that space immediately, provided Pip survives the debit. A direct Transfer bypasses the core and needs both endpoints in reach together.

### Edits and replay

In all playable rooms, confirming a changed draft resets the attempt. Cancel or confirm without changes to keep the paused state.

**From Build 2.** A paused edit creates a draft. Applying it changes the program at the next spell boundary and starts the new sequence at its first slot. Show a pending marker until it takes effect. Discarding a draft leaves the current program and its transfers untouched. Multiple edits before one boundary replace the pending draft.

Retry starts at time zero with the current chosen program. Replay reproduces the recorded initial program **and** its timed edits. Branching from a rewind keeps the history through the chosen instant and replaces the future only on the new branch.

## Failure language

Play stops as soon as the simulation confirms a stall, a loop or heat exhaustion. **Level failed** names a loop or explains that Pip would run out of heat. **Path blocked** explains an obstacle. Explain the eventual obstacle even when Pip has yet to reach it. Keep the current board and all marks available for inspection and editing.

For a future explanation view, report the first useful mismatch in a fixed order. Examples include “No hot source,” “Out of reach,” “Already full,” “No room for water,” and “The path is clear.” Record a broken link separately from a skipped instruction. On inspection, show the last amount moved and the circumstance that ended it.

Distinguish three problems in the editor. A malformed drawing can be saved and released. The interpreter skips it on each scan. A well-formed rule with no current match may become useful later. If the simulation shows a rule would spend Pip’s last heat, explain the failure immediately.

## Vocabulary to defer

Test the basic cycle before adding thresholds, persistent target locks, repeat counts, guarded subprograms or remembered encounters. Write down the first room where a player can clearly state a useful intention that the vocabulary cannot express. Use that example to decide which addition earns a place.
