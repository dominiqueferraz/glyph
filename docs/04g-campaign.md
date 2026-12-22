# 04G · Five forms of Nib

[Design index](README.md) · [Playable rooms](04-dungeons.md) · [Material studies](03c-library.md)

**Campaign · 250 playable rooms.** Each form has fifty rooms. Location tables use design numbers. Find each room by its badge in the [play order](04o-campaign-order.md) or [solution key](solutions.md).

See the [property register](03d-register.md), [room-by-room teaching plan](04l-property-plan.md) and [earlier review of 120 designs](04m-progression.md). The [Draw In replay](04j-spark-trials.md) shows how Take delays a pulse.

## Solution duration

Every authored escape must finish within **30 seconds at 1×**. Count simulation steps from release through the step that registers escape, including Wait and repeated passes. Exclude editing, pause time and the exit animation. The authored routes must also cut the best remaining distance by at least 10% in every full ten-second window. The [progress audit](../tool/solution_progress.dart) replays all three solution sets. A slower solution calls for a room redesign. The same limit applies during play, including manual steps. A slow stretch can trigger a [forecast](06-technical.md#progress-checks), but never stops a run that will escape on time. Only offline diagnostic replays can run longer.

The [campaign tests](../test/campaign_test.dart), [star routes](../test/star_routes_test.dart), [Bind examples](../test/binding_test.dart), [solution key](../tool/check_solutions.dart) and [balance study](../tool/balanced_routes.dart) share the [same limit](../test/lesson_order.dart). See the [timing review](04n-room-scores.md#solution-duration).

## One player, five questions

Nib still seeks an exit. The player still programs a repeating strip. A reach selects a place, a property selects a valid target, and a missed action skips. A change of form should let the player see a new use for something they already understand.

**Give** sends heat as Flame, cold as Frost, charge as Spark, compressed air as Gale and a pulse as Lodestone. Take recovers the current resource where available. The property determines the eligible cell. Transfer moves heat between cells in Flame and Frost, compressed air between tanks in Gale or a pulse between stores in Lodestone. See the [glyph rules](02-glyphs.md#what-give-sends).

| Rooms | Nib | What the player decides | A familiar object seen differently |
|---|---|---|---|
| 01–50 | Flame | Where can I afford to spend heat? | Melt the ice under a load so it falls. |
| 51–100 | Frost | Where can I take back the cold I give? | Freeze a pool to catch that same load. |
| 101–150 | Spark | Which contacts should be joined when the pulse arrives? | A falling load can complete a circuit and then break it. |
| 151–200 | Gale | What else will travel in the current I make? | Keep the load aloft while a second object passes beneath. |
| 201–250 | Lodestone | What else will move if I power this winding? | Aim left to open the drop or right to lift the pair. |

**Keep powers and places independent.** Each room initially fixes Nib’s form. A place determines which materials, forces and supplies are present. A frozen room can contain a working kiln. A wind tunnel can contain a live circuit. Those systems keep working even when Nib has no direct power over them. Mixed rooms count once, under the form the player controls.

**Keep familiar actions legible.** Push and Pull still exchange momentum with a face. A wall remains Heavy. Carrying changes the response to the same impulse. A quarter scoop and the half-unit mass and volume limits still matter. Reserve Give, Take and Transfer for something that can actually move between stores. A sustained current or magnetic field needs a visible source, direction and end. Test the wording and glyphs for those powers before committing to them.

## Flame · 01–50

The first four designs establish the strip at play numbers 01, 02, 03 and 09. The Thaw (05–14) changes materials, The Deepworks (15–28) adds motion and cargo, The Wickworks (29–38) moves water through neighbours, and The Kilns (39–50) makes repeated casts change the next target. Keep the playable sequence intact.

### 49–50 · A two-part grand finale

[The Pendulum and Rekindling](04d-kilns.md) each have eight slots. In play order, Rekindling is 49 and The Pendulum is 50. In The Pendulum, a single Give can melt two different materials as the room changes. Try leaving the iron hot or escaping without Wait. In Rekindling, choose which timber to keep and which to light. Compare the routes that preserve the upper resin, burn both knots or take heat from the upper iron. The [star routes](04c-stars.md) show how to earn each goal.

## Frost · 51–100

**First sight.** Water fills tunnels cut through the [Frozen Coast](04f-frozen-coast.md). Give cold to water above Nib, then follow the channel or melt through its wall. Ice, wreckage, lava and waterlogged sponges shape the first ten rooms. The table uses design numbers. Play opens with 51 Borrowed Fire, then 52 First Rime. See [play order](04o-campaign-order.md#frost) for the mixed pages. Water and meltable ice remain the terrain through room 100. Meltable ice outnumbers fixed rock in every Frost room. Short rock ribs limit which walls Nib can thaw.

Frost starts with a [room-specific reserve](04o-campaign-order.md#frost). A full Give spends four cold. Take warms the target and restores cold. Zero or overflow ends the run, including between glyphs.

| Rooms | Place | Central challenge |
|---|---|---|
| 51–60 | The Frozen Coast | Beneath the Ice, split a freeze between two wells. In the Frozen Wreck, breach the hull or cross the hold. On the Volcanic Shelf, follow a warm channel or cut through ice. |
| 61–70 | [The Tide Caves](04h-tide-caves.md) | A sponge becomes Heavy while it still floats. Cross above it on a second pass, free a folded rush or choose among three exits in Undertow. |
| 71–80 | [The Saltworks](04i-saltworks.md) | Watch fresh water mix with brine. Circle through a dissolved joint, wash out a salt joint with meltwater and reach three exits in Mother Liquor. |
| 81–90 | [The Hanging Glacier](04g-frost-finale.md#the-hanging-glacier) | Scoop from a dripstone or freeze the water below. Cut the middle of a hanging glacier to release the block underneath. Find three exits in The Icefall. |
| 91–100 | [The Thermal Divide](04g-frost-finale.md#the-thermal-divide) | **Glacier × Kilns.** Choose charcoal or resin and decide where to take cold back after freezing the water. |

The earlier Flame study of sponge and black sand used retired room numbers. All ten Tide Caves rooms have [simulation replays](../test/tide_caves_test.dart). Keep targets property-based. Give occasional decoys a shared property and a different response, such as loose and fixed Heavy objects. Bring Nib back around a loop when a changing room gives the next pass a different outcome. Try a finite tidal inlet only after player-driven water movement has been explored.

### 99–100 · A two-part grand finale

[The Undertide and The Last Crossing](04g-frost-finale.md#two-part-finale) each have eight slots and four stars. The Undertide brings buoyancy, dissolving supports and freezing together. Compare a dive through the lower seal with a return trip from that same seal. For Mastery, circle back through the joint at the far end of the brine channel.

The Last Crossing combines two fuels. Spare both, transfer heat to resin or burn the charcoal and carry water out.

## Spark · 101–150

**First sight.** Two bright copper ends sit one cell apart. A loose contact rests above the gap. Push it into place and a stored pulse crosses to a coil, lifting a shutter. Keep the contact there and the next pulse drains into the same shutter, leaving a second path dark.

The table groups original designs by location. The [play order](04o-campaign-order.md#spark) mixes these locations from the start.

Spark can charge a store and discharge it through touching conductors. Show the connected path before a pulse and the remaining charge afterwards. Model electrical conductivity separately from thermal conductivity. An iron block can participate in both systems.

| Rooms | Place | Central challenge |
|---|---|---|
| 101–110 | The Copper Orchard | Complete a broken branch with a loose contact. Then break the easy branch so the next pulse reaches the far coil. |
| 111–120 | [The Thunder Reeds](04k-thunder-reeds.md) | Watch a passing gust bend a reed. Choose which branch to connect and keep it intact until the pulse clears the reed. |
| 121–130 | [The Glass Desert](04r-glass-desert.md) | Control impact speed, wait for evaporation and heat the next connection. |
| 131–140 | [The Electric Reef](04q-electric-reef.md) | Use a wick to wet a path. Drain a salty braid behind the first pulse to isolate a branch. |
| 141–150 | [The Drowned Exchange](04s-drowned-exchange.md) | **Reef × Saltworks.** A falling waterline splits one circuit into two. In 150 charge the far store before the split and use the near store afterwards. |

### 149–150 · A two-part grand finale

[Last Spark and The Final Split](04s-drowned-exchange.md#two-part-finale) each have eight slots and four stars. In 149, a scoop cuts the spent branch and changes Nib’s recoil. Choose whether to drop the load or carry it into the right shaft. In 150, a falling waterline separates two stores. The pad beside the lower coil drains next. Recover a refill and send it across before the next automatic launch.

### The Copper Orchard trial

**Designs 101–110 are playable in the level book.** They use the regular Draw and Assemble editor, physics, repeating strip, playback, inspector and completion screen. Each has an Escape star and a fewest-glyphs record. Each two-shutter room gives Nib one spare charge. Rooms 101, 104 and 107 have one shutter and rely on the capacitor alone. Push and Pull require a target in every form. The open curve selects Loose, including free heavy blocks. The square selects Heavy, including fixed walls. Draw both signs for Loose or Heavy to act on the first match in reach. The jumper occupies one square and is too heavy to carry.

- **Spark Nib.** A gold lightning crest distinguishes Spark in the chamber and on the result screen. A gold bolt marks the charge count. Two small sparks disappear when Nib gives away the spare charge.
- **Walls.** One weathered steel sheet surrounds the passages. Steel is Heavy and conducts on all four edges. Striped mica is Heavy and insulates. Hold a steel cell for its properties and connected cell count. With the inspector enabled, select it to highlight the whole connected group. See the [wall experiments](04j-spark-trials.md).
- **Contact.** Fixed copper runs along the walls. A jumper connects the panels above and below its centre through its exposed pads. Its sides are insulated. Only shared edges conduct. The gold line shows the shortest complete path to a coil. Equal paths prefer up, right, down, then left.
- **Charge.** A capacitor starts full and holds one pulse. Give targets Chargeable. Take targets Charged. Nib starts with space for one withdrawal. The wave gives charge and the V takes it. Add a reach, such as the Nearby ring, to refill an empty capacitor in range. When no pulse is travelling, the capacitor releases its charge as soon as it has a complete path. It can hold a second charge while the first travels.
- **Timing.** Every 0.2 seconds the pulse attempts the next edge of its original path. Losing either end of that edge consumes the pulse. Disconnecting behind it is safe. Arrival lifts the shutter on the same row for the rest of that attempt. An open coil still draws charge. The strip acts after the crossing and before the next launch.

| Room | What to compare | One escape |
|---|---|---|
| 101 · Open Circuit | The capacitor waits until the moving jumper closes the gap. | Push → |
| 102 · The Short Branch | Feed the upper coil through the drying tray. Bring the jumper back for the lower coil. | Pull →, Wait 2, Push →, Give Nearby |
| 103 · Passing Contact | Use the starting contact for the lower shutter. The next charge can cross the near tray or go around it. | Push Heavy →, Push Loose →, Wait 3, Give Nearby |
| 104 · The Steel Return | Both jumpers move. Which one connects the floor to the wall with the coil? | Push ←, Wait 3 |
| 105 · Break Before Make | Recover the charge trapped above Nib. Feed both floor stores as the jumpers slide apart. | Take ↑, Push →, Wait 3, Push ←, Give ↘, Give ↙ |
| 106 · Draw In | Pull the jumper into Nib’s old square as Nib moves left. The strip repeats before the next pulse leaves. | Wait 1, Pull →, Give ↓ |
| 107 · In Series | The first jumper can carry the pulse at rest. Close the other gap. | Push ←, Push →, Wait 3 |
| 108 · Right of Way | Start along the longer branch before the nearer coil comes into contact. | Push ←, Wait 3, Push →, Give Nearby |
| 109 · Follow Through | Follow the jumper until the capacitor comes within reach. Stack the two contacts to complete the second path. | Push →, Wait 3, Give ↘ |
| 110 · The Relay | Launch through the wet return. Refill the central store for the short crossing. | Wait 2, Push ←, Wait 3, Push →, Give Nearby |

See [two approaches per revised room](04j-spark-trials.md#nine-circuit-comparisons). The original circuit timing trials remain as [fixed test boards](../test/spark_test.dart).

These ten layouts use a single initially charged capacitor. Some also have an empty reserve. See [the Spark teaching order](04s-drowned-exchange.md#where-the-ideas-first-appear) for early encounters with glass, films, salt and directional contacts.

## Gale · 151–200

**Playable in 151–200.** Compare the two vents in First Breath. A three-second jet lifts the dry seed and leaves the stone grounded. A solid shelters the space above it. Take can stop a jet and recover the remaining air.

| Rooms | Place | Central challenge |
|---|---|---|
| 151–160 | [The Seed Vault](04t-seed-vault.md) | Drain a soaked seed and reuse one supply for successive lifts. |
| 161–170 | [The Organ Cliffs](04u-organ-cliffs.md) | Route air across a wall, drain three seeds and clear two braids after the turn in Full Chorus. |
| 171–180 | [The Black Dunes](04v-black-dunes.md) | Scoop enough sand for an updraft to lift it, send a stone into a pit and reverse direction under the first crossing. |
| 181–190 | [The High Vents](04w-gale-finale.md) | Lift cork, drain braid and choose a side in Forked Spire. |
| 191–200 | [The Storm Canopy](04w-gale-finale.md) | Manage rain and falling loads. Cross three floors, then choose a descent and finish with air to spare. |

## Lodestone · 201–250

[Standalone routes and finale goals](04x-lodestone.md) · Four places, fifty rooms. The first room has two wide windings. One lifts a single magnet over a drop and the other lifts a pair. Later, a moving magnet triggers a distant winding and a pickup brakes its travel.

| Rooms | Place | Central challenge |
|---|---|---|
| 201–210 | The Compass Mines | Compare a wide field with a single winding. Lift iron from above. |
| 211–220 | The Ironwood | Lighten a magnet and trigger the first pickup. |
| 221–230 | Fault Lines | Use the downstroke of a magnet to trigger a second lift. |
| 231–240 | Back through the mines | Revisit familiar places with changed loads, contacts and paths. |
| 241–250 | The Returning Sea | Cross a stone pit, drain a braid and carry a pulse into the last descent. |

## When worlds meet

The mixed settings below are proposals. Each playable room currently fixes Nib’s form.

**Bring back a place before changing its rules.** Reuse one recognisable arrangement of cells. The player should be able to point to the old solution and explain why the new form offers a different one. Teach each environmental effect alone before combining it with another. Keep a place in the combination only when removing it changes an actual decision.

## The Hollow Cube

The proposed [Hollow Cube](04j-hollow-cube.md) connects all 125 rooms through 300 paired passages. [Every entrance](04j-hollow-cube.md#four-rules-for-every-entrance) shelters all forms. Previous room returns Nib to the last departure landing and keeps permanent progress. Each landing carries a [piece of a story](04j-hollow-cube.md#what-the-neighbours-remember). [Rosette marks](04j-hollow-cube.md#traversal-and-recovery) lead back to a plinth within five crossings after the first shoot. Nib starts beside the only way out as Flame. The [three restored marks](04j-hollow-cube.md#finding-the-light) combine into the glyph from Kindling. [Four one-time repairs](04j-hollow-cube.md#waking-the-chambers) restore Frost, Gale, Spark and Lodestone at all five stations. Each transformation reveals a little more of the energy that once powered the winter nursery. [The nursery wakes](04m-the-nursery-wakes.md) shows the first shoot lifting a shutter, the cup chain carrying water and ripe seeds drifting towards the North Door. Each repair leaves a visible trace on the return journey. [The child who named a flame](04j-hollow-cube.md#the-child-who-named-a-flame) ties the door puzzle to Nib’s origin and hides a handwritten message along the side paths. The room atlas includes spoilers.

The 250 standalone rooms keep their original layouts and starting conditions. In the Cube, revisit [Ballast in Cork Loft and the Thermal Divide in Eastern Descent](04j-hollow-cube.md#returning-to-a-familiar-room). One changes while Nib is away. The other gives two forms different uses for the same shelf. The [Moon Foundry](04j-hollow-cube.md#the-moon-foundry) shares the Cube’s existing rooms.

### How Nib got a name

In the proposed nursery story, the keeper’s child holds a reed pen against the lamp glass. The flame leans over until its forked tip touches the reflection of the split nib. From then on the child calls the flame Nib.

The three [light puzzles](04j-hollow-cube.md#finding-the-light) reveal the child’s handwriting. A tipping cup uncovers **N**, three open slats align to form **I**, and a rising shutter completes **B**. The letters appear beside the lamp at fixed heights. Read from root to tip, they spell **NIB** in any repair order. Keep them in the margin so the working glyph stays legible.

## What to test first

1. **49 and 50.** Replay both endings with and without the last two slots. Check whether a player can explain the changed second pass before it happens.
2. **51 and 95.** Compare opening a channel in cold water and beside a fire. Track heat, water and Nib’s position on every beat.
3. **101, 151 and 201.** Compare Push → in Open Circuit with Give ↘ in First Breath and Through Stone. Ask what carries the charge, what catches the updraft and which piece responds to the winding.
4. **One mixed room.** Try the gust and the reeds with the contact held fixed, then with airflow held fixed. The full version should demand a decision about both systems. Verify the visual explanation at phone size with sound off.
