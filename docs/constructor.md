# Offline puzzle construction

Run from the project root after `bin/flutter pub get`. Grid construction and solution search run separately. They leave campaign entries, progress, stars and the Hollow Cube atlas untouched.

## From candidate to campaign

The [catalog](../lib/room_catalog.dart) holds a fixed layout for each stable level ID. The [grid constructor](../lib/grid_constructor.dart) validates and assembles rectangular rows once when the catalog loads. The [level profile](../lib/shaft.dart) carries the title, seed, resource settings and slot count. A catalog level and a generated proposal both implement `RoomPlan`. The same `Attempt` constructor interprets their cells for simulation and forecasting. The game never reruns the search on launch.

Every proposal passes its rows through `buildGrid`. The simulator checks starts, material support, containment and attachments separately. When previewing a proposal, use the attempt's plan for the wall outline, cell positions, outlets, wind preview and restarts. The profile supplies art, controls and default resources. Previews show a Lab badge and the proposal’s own title.

[CampaignRoom](../lib/campaign_constructor.dart) extends the same proposal implementation for Hollow Cube. Pass a map address, title, profile and rows, or use `CampaignRoom.channels` with the original `rockChannels` cuts. Both paths preserve the profile’s charge limits and the single-start check. The address replaces the preview badge. Each campaign passage binds a zero-based (column, row) to one outward arrow in the grid. Use `^`, `v`, `<` and `>` for top, bottom, left and right. Give every outlet one unique cube face, destination and gate. Face names identify atlas directions, so two different destinations can share the top edge in a side view. Both constructors reject duplicate faces, unmatched arrows and inward cuts.

The engine steers toward `room.forward` on release. For a specific route use `Attempt(room, marks, room.port(side))`. A gate can open while Nib approaches. Collision and escape check the live gate at the boundary. Only the outlet actually crossed sets `crossedPassage`. The constructor does no pathfinding. The camera centers the playable grid and fits the passage mouths. The prompt floats over a clear patch of the room. The campaign uses the Free levels [cavern renderer](../lib/cavern.dart) and controls. [Passages](../lib/campaign_passages.dart) use the same outlet coordinates as the simulation. The etched mortar and growing stem are clipped to the continuous rock surface.

The Vestibule uses `SeedBed(2, 6)`. Its two-cell cup starts with half a cell of water distributed over `w_`. Cut an open nook into the right bank above a low sill. The slot admits the seed but is too small for Nib. The soil fills the base of this recess. Support both cells and the soil from below. The left bank is 94% of a cell high. The soil-side sill is 75%. Falling meltwater joins from above, leaving exactly two cells of liquid at 75% depth. Only the submerged part of the cork displaces water. Transfer all excess over the sill into the soil together with its share of heat. The first tenth of a cell starts the four-second seed and shoot sequence. Check both banks and reject duplicate water cells on every tick, including after germination. The two exits share this clock through pauses and redirects. Both open once the shoot has lifted the bar. Keep route checks in tests, outside the constructor.

Follow the [attachment rule](09-design-decisions.md#show-what-holds-every-attached-piece) before showing a proposal. Trace supports to the frame, inspect visible joints and run an idle simulation for collapse and unintended heat transfer. Check the same joints during replay. The reserve, momentum and cargo controls use the same widget as campaign play.

The [kiln constructor](../tool/construct_rooms.dart) cuts a stair or a fork through an ice sheet. It keeps a rock shelf beneath the sand and a narrow rock support around the iron. [Thermal experiments](../tool/frost_heat.dart) replay the resulting grids separately.

For an approved candidate, the report’s `grid` array is the catalog value. Preserve the profile settings used by the search. A two-way proposal includes a separate `returnGrid` for testing the opposite entrance. Publishing still requires a level ID, campaign placement, goals, solutions and lesson checks. Keep existing IDs stable for saved progress.

## Compare execution

```sh
bin/compare-execution 7d7dfb8
bin/compare-execution main --benchmark
```

Use a trusted local revision with compatible campaign tests and engine APIs. The command exports the revision to disposable scratch, resolves its packages offline and runs the same [recorder](../tool/replay_campaign.dart) in both trees. It compares every recorded solution by room and route index, including the glyph strip, outcome, exit and Nib's step, position and raw remaining units at every beat and finish. Missing or changed routes fail the check. This samples gameplay and does not compare every particle, drawing or frame.

The optional [benchmark](../tool/engine_benchmark.dart) warms up each version and times three passes in eight-step batches. Compare the same route and batch counts. Repeat on an idle machine before interpreting mean or p99 times.

## Build grids

The [constructor](../tool/construct_rooms.dart) builds every requested grid, including repeats. It never plays glyphs, looks up solutions, scores rooms or filters candidates. CAMPAIGN exports all fixed layouts in play order. TEMPLATE makes variants. With neither option the constructor carves Flame tunnels. Use OUTPUT to write a fresh JSON file instead of printing the grids.

```sh
bin/flutter test -r expanded --dart-define=CAMPAIGN=true tool/construct_rooms.dart
bin/flutter test -r expanded --dart-define=TEMPLATE=coldStorage --dart-define=COUNT=4 tool/construct_rooms.dart
```

A rock passage is an (x, y, cells) run from the left, starting at zero. Omitted cells stay solid. Runs must stay inside the rectangle and cannot overlap. For Frost, specify the ice sheet explicitly in rows. Every room must contain more meltable ice cells (`i`) than fixed rock cells (`#`), excluding the decorative surround and sealed exits. In both Flame and Frost, fixed rock continues into the backdrop at the boundary without individual block faces. End the run at the intended edge of the bank and leave the outlet clear. Use the constructor for all campaign layouts. Keep level IDs, placement, resource profiles and glyph programs outside the grid builder.

## Optional solution search

The separate solution tool can replay the same deterministic generation settings and rank candidates. Search results never change the constructed grids. To check one existing room use TEMPLATE with INCLUDE_ORIGINAL=true and COUNT=1.


```sh
bin/flutter test -r expanded tool/search_rooms.dart
bin/flutter test -r expanded --dart-define=TEMPLATE=firstRime tool/search_rooms.dart
bin/flutter test -r expanded --dart-define=COUNT=1 --dart-define=ALL_SINGLES=true tool/search_rooms.dart
```

The default brief carves a Flame tunnel using The Siphon's resource and slot settings. It places timber and glass along the path and a matching material in a side pocket. Both trips start from the same initial material state. The return swaps start and goal without mirroring the puzzle. A template instead varies an existing room's start and interior walls, preserving its form, settings, machinery and outlets. Template searches run in the authored direction only.

### Try two ways through

Place lava under the barriers. Give spends Nib's heat while Transfer can draw on a nearby hot cell. With seed 17 this search kept two rooms with multiple route families in each direction and rejected two for shortcuts in the selected menu.

```sh
bin/flutter test -r expanded --dart-define=COUNT=4 --dart-define=FAMILIES=2 \
  --dart-define=LAVA=true \
  '--dart-define=MENU=give.flammable.ahead give.meltable.ahead transfer.hot.flammable.nearby transfer.hot.meltable.nearby' \
  tool/search_rooms.dart
```

### Set the brief

Pass options as `--dart-define=NAME=value`.

| Option | Meaning |
| --- | --- |
| SEED, COUNT | Random seed and proposals to try, initially 17 and 12 |
| BARRIERS, DECOYS | Tunnel material sequence to shuffle, such as BG or BBG, and extra matching cells. Defaults are BG and 1 |
| LAVA, BOTH | Put lava below the tunnel barriers or require both directions. Defaults are false and true |
| TEMPLATE | Level enum name such as firstBreath, openCircuit or throughStone |
| SECONDS | Offline simulation limit per attempt. Defaults to the forecast horizon (240 seconds). Every unfinished attempt still disqualifies the grid. |
| INCLUDE_ORIGINAL | With TEMPLATE, evaluate the catalog grid first under the same search rules. It counts toward COUNT. Use COUNT=1 to check just that grid. |
| MENU | Space-separated [glyph tags](../tool/glyph_choices.dart). Quote the entire argument. Defaults to Give targeting flammable or meltable with Ahead or Nearby, or the first recorded template strip's vocabulary |
| MIN, MAX | Slot bounds. Both default to 2 or the first template solution's occupied length |
| ALL_SINGLES | Try the entire form menu at length one, including marks outside MENU |
| REQUIRE | Comma-separated recorded action labels such as Give,Transfer. Reject wins bypassing any of them. Wait is not a contact |
| FAMILIES | Minimum distinct winning route signatures per trip, initially 1 |
| BUDGET | Upper limit on strip combinations per trip, initially 5000. Reduce MAX or MENU if exceeded |
| OUTPUT | New absolute JSON file for the complete ranking, grids and witnesses |

The [search](../tool/search_rooms.dart) checks the cavern outline and physical support, skips duplicate grids and runs the real engine from empty strips up through the first depth satisfying the brief. A shorter escape, action bypass or inconclusive simulation within those probes rejects a candidate. A failed search means the sampled budget found no match. **Minimum length is relative to the tested vocabulary.** Before publication, test broader glyph choices, earlier campaign solutions, stars and lesson order, then play the room.

[Route families](../tool/room_scores.dart) distinguish exits, loops, opened coils and action contacts. A direction scores its lowest observed family complexity plus one per additional family. The ranking adds both directions and shows distinct first solution pairs before repeats. Similar solutions can still arise from different grids. Inspect the witnesses for meaningful choices.

### Explicit targets

Use the same signs in a search as in Draw and Assemble. Each tag names the action, any source, the target and the reach in order. Only Drop and Wait stand alone. The constructor rejects incomplete tags and properties from another form. MENU can use any glyph in the profile’s drawing vocabulary. The search tests the selected menu. Check the [lesson order](../test/lesson_order.dart) for the choices already visible in Assemble.

| Example menu tag | Meaning |
| --- | --- |
| `push.loose.right` | Push a free object to the right. Fixed walls are skipped. |
| `pull.heavy.left` | Pull a heavy object or recoil toward a fixed wall. |
| `push.looseOrHeavy.ahead` | Use both signs to match either kind of object. |
| `pickUp.loose.down` | Scoop a free piece or liquid below Nib, including liquid held by a fixed object. |
| `give.chargeable.nearby` | Give charge to an empty capacitor in Spark. |
| `transfer.pressurized.refillable.downRight` | Move air or a pulse from a store to a receiver with space. |

Push and Pull act on [whole objects](03c-library.md#a-wet-object-and-its-contents). Wet describes the host. Its liquid is a separate loose part. A scoop can remove brine without moving the host. The [constructor tests](../test/constructor_test.dart) check the signs, tags and recorded strips for every campaign profile.

## Build a maze variant

```sh
python3 tool/construct_maze.py --seed 17 --swaps 2
```

This preserves the 125-room skeleton, opening, vertical links, form changes and engraved retreats. It moves repair shutters to other optional passages on their own floor. The [graph checker](../tool/check_hollow_cube.py) verifies reachability, completion from every reachable state, previous-room recovery and the documented walks. The default search tries up to ten variants.

To review both outputs together, use a fresh directory for the reports.

```sh
out=$(mktemp -d)
bin/flutter test -r expanded --dart-define=OUTPUT="$out/rooms.json" tool/search_rooms.dart
python3 tool/construct_maze.py --rooms "$out/rooms.json" --output "$out/maze.json"
```

The maze report includes floor diagrams, passage changes and optional two-way Flame puzzles for newly open passages reachable in Flame form. These are independent room simulations. The graph proof does not model persistent physical state across rooms or prove a fully playable Cube.
