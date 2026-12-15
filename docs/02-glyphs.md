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
| Scope | Nearby, ahead, touching | Which relationships qualify? |
| Distribution | Focus or share | Where does the available amount go? |

Absorb and release are readable names for transfers into and out of Pip. Retaining a payload is the default until a transfer or physical process changes it. Hold off on a separate retain command. Use the same available parts in all playable rooms.

### Starting examples

| Player-facing phrase | Operational meaning |
|---|---|
| Heat flammable material ahead | Pip gives heat to the first flammable obstruction on the intended route within reach, up to ignition. |
| Heat nearby flammable material | Split one pulse across all visible flammable cells in the 3×3 square centred on Pip’s cell. |
| Take heat · Hot · Ahead | The next obstruction gives stored heat to Pip if it is Hot and in reach, up to capacity. |
| Transfer heat · Hot → Liquid · Ahead | Draw from a visible Hot cell in Pip’s 3×3 and heat the flooded obstruction ahead. |
| Transfer heat · Liquid → Meltable | Draw only from liquid with available heat. If the pool is cold, skip even when a hot seam is present. |
| Heat the brittle barrier | Pip gives heat to the first solid brittle obstruction ahead. Remains valid while it softens and still qualifies. |
| Take moisture | Water leaves a wet porous body and occupies free carrying capacity. |
| Water the fuel | Carried water enters the nearest absorbent flammable surface up to its remaining pore volume. |
| Borrow a rising current | A moving gas parcel shares upward momentum with Pip. Its upward momentum falls accordingly. |

**Flammable** describes a property of the recipient. Timber reaches its heat capacity at ignition and stops receiving pulses then. Other materials can have their own limits. Show any explicit qualifiers such as “solid” and “ahead” in the inspection view. A broad liquid rule can heat exposed molten glass. A narrow rule for a wet liquid will leave molten glass alone. Neither rule may inspect the art name or the room number.

### What changes between beats in The Thaw

Ice and glass both match Meltable. A thawed cell immediately joins its pool and matches Liquid. Rope, moss and timber all match Flammable, including damp moss. A wet target spends incoming heat on drying before it can ignite. Iron gains and loses Hot like any other store. These materials need no new signs. See the [shared material rules](03-world.md#the-thaw).

## Match a rule

Use the world at the start of the spell interval. Compute Pip's intended path before testing “ahead.”

1. Treat each cell as an independent candidate. Even adjacent cells of the same material have their own heat, phase and capacity.
2. Match Flammable, Liquid, Meltable or Hot. Give and Transfer need room in the selected cell. Take needs stored heat in an intact cell and room in Pip. Ignited fuel, released glass, dry basins, chemical energy and heat carried off in vapour are unavailable.
3. **Ahead** selects the next obstruction on Pip’s route if its exposed surface is within 1.5 cells. This applies to every property, including **Hot**. When the aligned square has boiled its share, continue along that same flooded obstruction, nearest square first. Check reach and sight for each face. When the way opens, Ahead stops acting on that obstruction. **Nearby** checks Pip’s current cell and all eight neighbours, including diagonals. Use the cell containing Pip’s centre at the start of the pulse.
4. Require a clear line from Pip to the target. For Take, this is the cell supplying Pip. Two solid sides close a diagonal corner.
5. **Give heat** spends Pip’s heat. **Take heat** moves heat from the selection into Pip. **Transfer heat** bypasses Pip’s reserve. Find a cell with the chosen source property and usable heat. For both Take and Transfer the source must be visible in the 3×3 centred on Pip on this beat. With Nearby every recipient must also be inside that square. Prefer cells that do not also match the target property. This keeps the first warm drop from diverting heat from its neighbours while another supply is available. Within each group choose the nearest face to Pip, breaking ties in simulation order. Remove the donor from the recipients. If no distinct pair exists, skip without changing either store.
6. Split the pulse equally across eligible selected cells. Give and Transfer divide up to 4 available heat and cap each share by the recipient’s spare capacity. Take divides up to 4 units of free space in Pip and caps each share by the selected cell’s available heat. Distribute indivisible remainders in cell order so shares differ by at most one quantum before capacity limits. Only delivered heat leaves a source. Recheck the candidates on the next beat.

**Hot is a state.** Check for positive sensible heat in a material still in place after passive exchange. A warmed pane is both Meltable and Hot. A cooled reservoir loses Hot. A boiling pool can give up its remaining warmth, while energy carried away by vapour remains unavailable. Two different cells can match the same property. Pip participates through Give and Take.

**First Light.** Pip has 10 heat. Give exhausts the core with either reach. Transfer from Hot with Ahead draws from the left well and lights the middle timber. Nearby draws from both wells in turn and lights all three timbers. The wells sit on solid ledges one square to each side of Pip.

**The Siphon.** Each lava cell has 30 heat. Water needs 4 heat per cell to warm up and 16 more to evaporate. The hotter lava cell replenishes its cooler neighbour. The water stays level across all three cells as it boils away or refills. Ahead heats one cell at a time. If the first evaporates its share of the water while the way is still flooded, Ahead continues at the closest visible cell in the same pool within reach. With Nearby a warm water cell can supply its neighbours after lava leaves reach. With Glyph lines enabled, show the square as it was on that beat, highlight the actual donor and outline each recipient.

Glyphs contain no cell references. The interpreter scans the current surroundings on each beat. If a required source or recipient is missing, another glyph may work immediately. A quiet scan cannot end a level by itself. Check the first barrier on release. After two quiet beats (0.4 simulated seconds), recheck the route and all possible heat sources. Allow travel into reach and pending changes that could enable a transfer. An unavoidable barrier with no possible heat supply can end the attempt even during recovery. Repeating the same physical state with the same cursor and clock phase ends an unchanging attempt as blocked or a recurring sequence as a loop.

### What happens when the world changes

In every playable room, a glyph resolves once on the 200 ms tick. Select the targets and commit the entire debit and all credits together. A full pulse moves 4 heat. The thread travels, the flame dims and the grain changes colour over subsequent display frames. These effects show an exchange already recorded in the inspector. Pausing, stepping or changing speed cannot repeat the transfer.

**Later continuous links under consideration.** Bind targets for one interval only. Recheck reach, path of the link, available quantity and accepting capacity as the world advances. Stop a link immediately when it breaks, a target ceases to qualify or there is no further work. A new target cannot inherit the rest of that pulse. If one shared target vanishes, the others keep their original shares.

The initial list of “ahead” candidates is bound for the interval. A change of heading alone will not jump an active link between targets. A newly traversable gap ends the obstruction match at the next evaluation. Physical separation or loss of the target's required properties interrupts it sooner.

## The cyclic machine

A program has an ordered list of slots, a cursor and, during a pulse, one active instruction with its endpoints. Begin at the first occupied slot. Give each 200 ms of game time at most **one successful instruction**. A success means the transfer can and does begin with a positive quantity.

| State | Trigger | Next action |
|---|---|---|
| Ready | Spell boundary | Start at the cursor and examine each occupied slot at most once, wrapping around. |
| Skipping | No valid pair | Inspect the following slot on the same boundary. |
| Flowing | First successful pair | Commit the entire exchange and move the cursor past the winning slot. |
| Waiting | Pulse committed | Animate the effect. Wait for the next boundary, keeping the advanced cursor. |
| Quiet | One full scan without success | Keep the original cursor and try again next boundary. |
| Paused | Player pauses or app loses focus | Freeze simulation time. A committed pulse stays paid. |
| Finished | Escape or loss | End links, preserve facts and stop all clocks. |

An empty program cannot open a closed gate. A program that could work later stays active while Pip moves. A failed scan never drains resources and never stalls motion. Repeating a rule in two occupied slots gives it more opportunities when several rules compete. That is a legitimate use of program space.

### A worked second

The table isolates glyph transfers. Add 0.12 passive heat per completed interval while the core has room. Pip starts with 8 heat. A finite hot surface and a pool are simultaneously in reach. The first slot wants a brittle solid, the second draws from the hot surface, the third heats liquid. The surface can give 8. Each uninterrupted pulse transfers 4. The pool remains liquid throughout this example.

| Start | First slot checked | Outcome during the interval | Pip at end | Source left to give | Pool gain so far |
|---|---|---|---:|---:|---:|
| 0.0 s | Brittle | Skip, then draw | 12 | 4 | 0 |
| 0.2 s | Liquid | Give | 8 | 4 | 4 |
| 0.4 s | Brittle | Skip, then draw | 12 | 0 | 4 |
| 0.6 s | Liquid | Give | 8 | 0 | 8 |
| 0.8 s | Brittle | Skip brittle, skip exhausted source, give | 4 | 0 | 12 |

A direct hot-to-liquid rule alone in the same scene would move 8 in the first 0.4 seconds and then fall quiet. Pip would keep its original 8 and recover 0.6 over the second. Storing energy takes longer but lets Pip spend it around a corner after leaving the source.

### Edits and replay

In all playable rooms, confirming a changed draft resets the attempt. Cancel or confirm without changes to keep the paused state.

**From Build 2.** A paused edit creates a draft. Applying it changes the program at the next spell boundary and starts the new sequence at its first slot. Show a pending marker until it takes effect. Discarding a draft leaves the cursor and active transfer untouched. Multiple edits before one boundary replace the pending draft.

Retry starts at time zero with the current chosen program. Replay reproduces the recorded initial program **and** its timed edits. Branching from a rewind keeps the history through the chosen instant and replaces the future only on the new branch.

## Failure language

For a future explanation view, report the first useful mismatch in a fixed order. Examples include “No hot source,” “Behind glass,” “Out of reach,” “Already full,” “No room for water,” and “The path is clear.” Record a broken link separately from a skipped instruction. On inspection, show the last amount moved and the circumstance that ended it.

Distinguish three problems in the editor. A malformed drawing can be saved and released. The interpreter skips it on each scan. A well-formed rule with no current match may become useful later. A valid but dangerous rule can spend Pip's final heat and is allowed to run.

## Vocabulary to defer

Test the basic cycle before adding thresholds, persistent target locks, repeat counts, guarded subprograms or remembered encounters. Write down the first room where a player can clearly state a useful intention that the vocabulary cannot express. Use that example to decide which addition earns a place.
