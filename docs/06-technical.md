# 06 · Technical design

[Design index](README.md) · [Next — Implementation plan](07-plan.md)

## Project foundation

Nib and the Living Script uses the Flutter game template for iOS and Android, with the shared identifier `group.kleinfour.games.glyph`. The [project README](../README.md) covers local development and builds. All 250 rooms run the same [fixed-step Dart simulation](../lib/engine.dart). Spark rooms add [electrical contacts](04j-spark-trials.md) to the same cast clock and draw a [continuous steel surface](../lib/spark_metal.dart) across the full chamber. Only the passage openings affect the shape of the steel. Each rock [background](../lib/cavern.dart) follows the wall study’s edge walk, bevels and locked material faces. The app bundles a [paper grain tile](../concepts/walls/grain/) for each seed. The [cover renderer](../tool/render_launch.dart) uses First Light’s tile to draw the hills in advance. [Sprites and effects](../lib/chamber.dart) move independently above the cached artwork.

The [room definitions](../lib/shaft.dart) map symbols to geometry, coefficients, source surfaces and appearances. The [route search](../lib/navigation.dart) minimises obstructed sections and then distance to an exit. Keep simulation independent of rendering and widgets. Each square remains a separate glyph target and inspection point, even when its neighbours form a continuous surface.

[Connected materials](../lib/connected.dart) follow shared faces as the room changes. A scoop or a boil at depth changes the waterline across the connected pool. A partial shelf closes its bottom face while liquid can still flow over it. Touching lava cells share their remaining heat in proportion to capacity. Timber carries support until the last fuel in a link burns away. Flames heat immediate neighbours. A corner alone connects none of these materials.

Moving blocks and bubbles change the available volume. Refill only the affected pools while the same faces remain open. Rebuild the connections when a shelf seals or thaws through. Recompute steering when Nib changes squares or the route changes, including between glyphs. A blocked smoke emitter needs one check per motion step because all its trapped puffs share the same exits. Retry on the next step so an opening can release them immediately. The [model checks](../test/model_invariants_test.dart) cover condensation, transported heat, changing collision faces and bank clearance.

The editor and simulation use the same Nib form. [Stroke recognition](../lib/recognizer.dart) is independent of the form. Draw and Assemble produce the same instruction. The [shared cast loop](../lib/engine.dart) handles Wait and impulses, then dispatches Give and Take using the form. In Spark a pulse advances before the strip acts. A charged capacitor tests for a route after the strip acts. Include the stored charge and the remaining route in loop detection. The failure forecast leaves time for the last crossing.

A heat rule stores an action, target property and reach. Transfer also stores a source property. Resolve the endpoints at each cast. Transfer needs two distinct cells. Use thermalEnergy > 0 for Hot and transferableHeat for the selected donor. Limit the debit to the sum accepted by recipients. [Frost Nib](../lib/frost.dart) shows cold as eight minus stored heat. Give reduces available cold and removes heat from the selected cells. Take adds heat to those cells and restores cold. The same thermal ledger handles both forms, including contact, saved records and conservation checks. Frost Give · Liquid and both forms of Transfer · Liquid use the same freezing limit. Flame Take still draws stored warmth. A full four-cold pulse freezes half a cold square if there is room for the ice. Resolve contact cooling after the glyphs, including during Wait. Record the occupied water square and consecutive beats in the progress check.

The [motion and cargo solver](../lib/mechanics.dart) applies a unit impulse divided by moving mass. It receives material properties from the decoder. The navigator follows a vector toward the next bend when impulses, moving faces or explicit exits can displace Nib. The original vertical shafts retain their axis-aligned approach when no such motion is present. The same collision checks apply to both. A program can pause for one to three beats. The cursor, delay, bodies, carried quantities and released portions participate in repetition checks. See [the Deepworks tests](../test/deepworks_test.dart) for room-independent fixtures and exit replays.

The [asset manifest](../pubspec.yaml) bundles selected sprite PNGs and the grain textures. The control previews, comparison boards, archived screenshots and downloadable sprite ZIP are reference material. The [room catalog](../lib/room_catalog.dart) supplies the playable grids. Each [level profile](../lib/shaft.dart) supplies the seed, resource settings and slot count. Campaign playback, forecasts and the [offline constructor](constructor.md) all use the same room plan and simulation.

[Gale](../lib/gale.dart) and [Lodestone](../lib/lodestone.dart) use the same store actions. Give needs Refillable, Take needs Pressurized and Transfer needs Pressurized on the left and Refillable on the right. Every exchange needs a reach. Air drives jets and pulses power magnetic fields. The [meter](../lib/inspection_data.dart) reserves 0 and 100 for genuinely empty and full stores.

### Interface typography

[GameText](../lib/typography.dart) defines the [type scale](05-mobile.md#typography) in Flutter logical pixels. Choose a shared style by role and set the colour for its surface. Headings specify Alegreya with a serif fallback. Other styles inherit the platform sans serif from the theme. Keep room numbers in their own span when combining them with a title. Check the smallest phone layout and enlarged text when changing the scale.

### Keeping the title and launch in sync

Use the full game title for Flutter and the iOS bundle name. The iOS display name and Android launcher activity label are **Nib**. The Android application label carries the full title. Keep the existing Dart package, Xcode target, scheme and bundle identifiers stable across display changes.

The [renderer](../tool/render_launch.dart) loads the same bundled [Alegreya font](../assets/fonts/Alegreya.ttf) as the app. Keep its [licence](../assets/fonts/OFL.txt) in the bundle. Regenerate every scale with `bin/flutter test tool/render_launch.dart`. Check [launch continuity](../test/launch_test.dart) at phone, tablet and large text sizes, then cold-launch on a simulator. Look for an empty frame, a moving horizon or a title that changes size as the list appears.

## Responsibilities

| Part | Owns | Must never decide |
|---|---|---|
| Room authoring | Geometry, exit spans, composition, initial quantities, available vocabulary, display seed | Which instruction wins or what happens after Nib passes |
| Simulation | Positions, materials, fields, forces, energy, inventory and event order | Art frame, device refresh rate or UI layout |
| Navigation | Clearance, route candidates, intended heading and obstacle identity | A scripted solution or hidden dodge |
| Glyph interpreter | Ordered slots, matching, transfers and limits | Material-specific reactions or ad hoc room events |
| Presentation | Readable state, effects, sound, touch interaction and editor | Additional damage, heat, motion or authoritative timing |
| Attempt history | Initial state, effective edits, checkpoints, comparison and result | New outcomes during playback |
| Verification | Replay checks, conservation accounts, route and timing margins | Changes to game state in normal play |

Data should travel from a player action to a time-stamped decision, then to physical consequences, then to a presentation snapshot. For a heat thread, the amount the player sees moving is the amount the world accepted.

Resolve all recipients of a glyph before emitting vapour or releasing a pane. Apply those effects before checking the next slot. Redistribute water before matching the next glyph. Sensible heat travels with the water that moves. Keep the committed net change per cell in the inspector. Hide the pulse as soon as Nib moves out of reach. During a motion step, test every impact against the same incoming state. Combine the momentum of panes hitting Nib together and apply returning water to each pool after all contacts have been tested. Each film, pane and runoff drop records its own transitions. The painter samples those times alongside Nib’s interpolated position, so a second melt can begin while the first is still falling or draining. Pausing and changing speed affect the whole scene together.

In The Siphon, the [phase painter](../lib/phase_painter.dart) clips water to the current depth and draws bubbles at their own scale. The [vapour shader](../shaders/vapour.frag) follows the rising parcels in each open shaft with three translucent strokes from the [steam study](../concepts/sprites/png/steam.png). Water from boiling, a warming film or a falling drop shares this renderer. Opacity depends on water mass per plume length. Dividing a parcel into smaller ones preserves the same appearance. Condensation meets the drawn ceiling. A thin film gathers into uneven beads. Nib supplies the missing latent heat before glyph resolution. The [Wet property](03a-water.md) follows the parcel’s mass as it disperses, then clears when the last vapour leaves. New vapour stays gaseous against the warm surface. At an open exit, its mass and energy leave the chamber once. The ceiling offset affects drawing only and fades as the drop falls.

The [slag shader](../shaders/slag.frag) joins the softened pane, coating and draining drops into a moving surface. The pane’s diagonal bands follow the glass as it drains, narrowing to two amber facets on each drop. The [simulation](../lib/phases.dart) records surface impacts for one second. Both returning water and slag send ripples out from the point of contact. Only returning water restores liquid volume. The impact speed and size control the splash. Drops round off and slow in water, then flatten on the bed. The rim cools before the core as the pane loses heat. The effects follow game time and freeze on pause. At thaw, record the ice’s previous warmth, the scene step and the neighbouring water levels before the pool takes over its heat counters. The thaw takes two beats (0.4 seconds). The cracks finish opening in 0.05 seconds. Over the remaining 0.35 seconds the edges round off, trickles run down the face and the ice recedes into the rising water. Existing water starts at its previous depth. Later glyphs can already act on the water during this animation.

Smoke puffs vary in size, opacity and drift. Ash grains vary in size, spin and flutter. The [chamber painter](../lib/chamber.dart) derives the variation from each batch ID and interpolated height so it repeats on replay and freezes on pause. Inspection targets follow the rendered positions. Impacts use the original simulation coordinates.

At escape, lock the outcome, puzzle tick and Nib’s heat. Carry the unused portion of the display frame into Nib’s flight. Nib keeps its incoming velocity and slows to a stop at the light. The same clock advances vapour, runoff, slag, water and ash at the selected playback speed. The scene stops on the frame where the completion dialog opens.

## Room and material authoring

A room needs a stable identifier and revision, authored cell scale, solid outlines, initial body geometry, exits, Nib's starting conditions, material instances, accessible source faces, environmental boundaries, slot allowance and offered expressions. Keep trial variants explicit. Two versions with a colder ceiling should differ in that initial condition alone.

A material instance refers to a composition and a structure, plus local state. Use the [shared processes](03b-materials.md) to derive tags and changes. Keep a separate appearance mapping to [existing artwork](../concepts/sprites/states.json). A missing sprite may use a labelled diagnostic drawing in development. It cannot disable physics.

A room reviewer should be able to add a wet piece of bark without editing the interpreter, collision handler or renderer's timing. Test by substituting identical coefficients under another name. Record any new process separately with a second example that also uses it.

Keep artwork generation separate from puzzle generation. The [cavern study](../concepts/walls/README.md) stores layout, seed and generator version. Use authored physical outlines for movement, sight and targeting. Hold the drawn contour close enough to the physical boundary to explain every contact. Lock or simplify a decorative face if the silhouette contradicts a bounce. The renderer rejects isolated rock and enclosed pockets. When the top row has separate openings, the middle shaft reaches the skyline and the others end in daylight arches. The route search, vapour, crossing test and flight all respect the rock between openings. The layout and texture seed together determine the hills, depth of the cuts, spacing of facets and rounding of corners. Keep landings level. Draw a shallow rock lip over each material edge in the room. The lip leaves the centre of the cell clear and has no effect on collisions. The [support tests](../test/support_test.dart) check the campaign layouts across all 250 rooms.

In [Frost rooms](04-dungeons.md#how-to-read-the-rooms), use a nine-column grid with water in the passages. Trace every starting ice wall back to a boundary or fixed support through shared faces. Apply the same check when a shelf freezes solid. If melting cuts the last joint, release the loose squares. They displace water and rise when submerged, fall in air and thaw where they come to rest or while moving. See [support and buoyancy](03a-water.md#swimming-under-the-ice).

The [coast renderer](../lib/coast.dart) joins ice faces into one irregular outline. Keep the ice palette fixed throughout Frost. Water colour and lighting distinguish them. Extend the artwork to the curved control dividers. Draw a tunnel from each seal to its orange light. Only cells inside the authored grid participate in movement, targeting and heat exchange.

The [Etched stone outline](../lib/cavern.dart) follows each uninterrupted wall or ceiling across cell boundaries. It alternates rounded outcrops and hollows at irregular intervals. In a 144-unit cell the curve’s control points reach up to 32 units into air or 21 units into rock. A turn or a fixed material edge ends the profile. Condensation follows the drawn ceiling on either side of the grid line.

The room uses [woodcut hatching](../lib/etched_stone.dart). Groups of tapered strokes and broken lines along the rim stay inside the black rock. The study’s variation 17 and the room number determine the pattern. The paper seed still controls the grain and hills. Drawing uses a separate random sequence so the hatching cannot move a ledge or a condensation point. The [cavern tests](../test/cavern_test.dart) check profile variety, cell coverage and the painted result.

### Layout and material checks

[Attempt](../lib/shaft.dart) runs [validateLayout](../lib/suspension.dart) before play. A failure reports the room and the location of the first problem. The validation is active in release builds. Standalone physics fixtures can deliberately start with a loose object to test a fall.

1. Trace edge-connected rock from the cave boundary. Check that iron and copper touch rock or sit on a side or bottom boundary. Propagate support separately through rigid joints and ceiling-hung fibres.
2. Derive the [container walls](../lib/containment.dart) from the authored cells, bottom up. A seam at (x, y) lies between columns x − 1 and x. It needs a footing and enough height to hold the largest connected volume after any neighbouring ice plug thaws. Draw the faces on the board.
3. Run the spill check on the current state, including changed beds. Inspect left, right and bottom independently. The [route tests](../test/thaw_test.dart) and [single-glyph sweep](../test/thaw_sweep_test.dart) repeat this check at each beat.
4. Bound a grain by its own corridor before looking below it. Ash and molten glass use the same supporting faces. A settled sheet and its runoff share the heat of one pane. Check each contacted ice face or wet cell once per pane per beat, including during the exit flight. Charge the shared reserve and apply the gain through the ordinary phase change code. A splash timestamp controls animation only. Use the current depth for heat exchange, drag and the Spillable property of moving runoff. Keep the reserve in the progress snapshot while the exchange can still change the room. A pile must have clear space at its own position and a support in the next row. Retain individual grains through a thaw or the release of a glass pane so the inspector can follow them.

The [property tests](../test/properties_test.dart) include invalid layouts, a pane losing its strength, a shallow bank and a grain thrown toward a solid divider. See the [physical property table](03-world.md#physical-properties) for the current rules.

## Advancing an attempt

Use one integer motion-step clock and the [shared schedule](03-world.md#clocks-and-ordering). Record the effective simulation step of user actions. Use elapsed display time only to determine how many complete steps to process. A pause consumes no simulation time. Backgrounding pauses the running room. Returning to the same session preserves its state.

- Resolve near-simultaneous contacts in stable spatial and entity order. Use swept tests for thin walls, fast parcels and the exit plane. Break a motion interval at a critical contact when needed.
- Keep changes to neighbouring volumes in a separate balance until a material boundary. Each outgoing amount is reserved once. Commit exchanges together so traversal order cannot give an extra advantage to a left-hand cell.
- Retain fractional energy, mass and impulse across steps. Prefer scaled integer accounting for conserved resources with explicit remainders. Quantise target distances only at the defined comparison precision. Keep animation randomness isolated.
- Update connectivity when an opening crosses the clearance threshold or structure changes. Recompute a route when that or Nib's displacement invalidates the current route. Keep the inexpensive local steering active every step.
- A long frame may delay presentation. Keep every required simulation step in order. Reduce visual work first. If the app cannot keep up, pause visibly and preserve the attempt for diagnosis.

[Gravity](../lib/suspension.dart) checks lava clearance below every cell on every physics step. Update lower cells first. Keep fractional height for drawing and collision. When the occupied row changes, release the previous square, mark the new one and replan. Rebuild thermal contacts as cells move. Include each moving source’s position and speed in progress checks. Test both an unsupported stack and a bed that burns through.

[Lateral flow](../lib/spreading.dart) runs once per beat, including during exit flight. Process only the cells present at the start of the beat. A new water cell is a dry bed before levelling. A new lava cell gets part of the parent's capacity and heat. Rebuild contact and support records and update routing after expansion. A glyph pulse shares its draw across the pool that was molten at the start of that pulse. Recheck phase before the next glyph. The [flow tests](../test/spreading_test.dart) cover temperature, drainage, dissolved salt and heat conservation.

### Progress checks

In static heat puzzles, [check whether the first barrier can open](../lib/stall.dart) before the first motion step. Expand the reachable area as more cells could receive heat. Include conduction, indirect donors, newly thawed sources and alternative routes. Allow Nib to move into range. On the casting beat measure each endpoint separately from Nib’s cell using the larger absolute grid offset. Count empty cells. Glyphs work through walls. Ahead and arrows reach one cell for Give and Take or three for Transfer. Transfer Ahead uses the current navigation leg as its arrow direction, including while blocked. Check possible future directions when predicting stalls. An aimed Transfer accepts ordered source and target offsets (1, 2), (1, 3), (2, 3) and (−1, 1) along its direction from Nib. Apply the same geometry to casting, visible pulses and stall diagnostics. Nearby requires both ends to fit inside the 3×3. After a thaw, recheck a stationary Nib for unreachable fuel even when no glass has melted. A pool that can only warm the fuel below ignition cannot open that route. If no route can open, keep the board at step zero during the feedback delay. During play, resolve extinction and escape first. Recheck after two quiet beats and while Nib waits at an obstacle. A later locked gate can end a futile exchange after two beats at rest. Give active combustion, ash and draining glass time to finish. A quiet scan by itself never ends play.

When playback starts, [forecast the outcome](../lib/forecast.dart) in a background isolate. Replay the same level and ordered instructions with the normal fixed-step engine. Cache the failure and the step of the last successful cast on that attempt. Apply the saved minimum playback time to both predictions and live failures, including blocked releases. Count zero, one (default) or five real seconds of active playback from release. Pause freezes this clock. Resume uses the current preference and counts time already played. Reset starts a new clock. Keep simulating a confirmed loop during the wait, but hold a terminal failure on its final board. If the forecast includes casts, play through the last cast and its full beat before skipping any idle time. A live outcome takes precedence, including the final transfer and extinction animation. Escapes play normally. A forecast of `StallReason.frozen` also leaves the live timeline intact so the player sees the crystal warning and the ice reaching Nib. Limit the forecast to 180 simulated seconds or roughly 500 ms of worker time. An inconclusive forecast leaves live checks in charge. Manual stepping stays on the live timeline.

Include submerged slag when checking whether a pool can open. When only passive exchange can heat identical water cells, only heat above the boiling temperature can evaporate additional water. A closed group of cold fuel touching only water cannot ignite by conduction when even the lowest ignition threshold is at or above the water’s boiling temperature. These bounds let the game stop at an impossible gate while water elsewhere is still cooling.

Otherwise sample the [progress monitor](../lib/progress.dart) on cast boundaries, which also align the burn clock. Compare immutable snapshots including the remaining route, velocities, stores, parent identities, moisture, contact delays, runoff and deposits. If a pass reverses itself, report an unavoidable locked gate first. Otherwise exact repeats signal a stall if nothing changed or a loop after intervening changes. Keep the first sample, 32 recent samples and one doubling checkpoint for longer cycles. Clear history on irreversible vaporisation and at completion. Wall time and interpolation never decide a result.

## Reproducibility and recovery

**Current behaviour.** Each room keeps its program and paused attempt in memory for the session. [Settings](../lib/settings.dart) persists stars, exit history and personal bests in one room-name map under `roomStars`. Store Tip mode separately under `tipMode`. A room without a record shows all stars hollow. Load the legacy `completedLevels` list as Escape stars. [Score](../lib/stars.dart) the live attempt at escape before advancing the flight. Record successful interactions on their simulation beats. Store progress for distinct exits even if that escape earned no new star. A retry starts the current room over with its marks intact. **Reset levels** waits for pending saves, clears both progress keys and the last room, then discards attempts and returns Home. Preserve debug mode, glyph lines and the failure delay.

**Proposed replay records**

| Stored record | Contents |
|---|---|
| Room selection | Identifier, content revision, material definitions revision, simulation version and visual seed |
| Start of attempt | Starting snapshot or reproducible room reference, initial rule list, stable entity sequence |
| Effective input history | Step numbers and accepted program revisions, including branch origin |
| Checkpoint | Clock phase, positions, navigation state, fields, material fractions, contacts, attached masses, reservoirs, delayed exchanges, transfers from the current pass, pending program and all numerical remainders |
| Outcome | Last step, result, resource account, intended and actual route, checks at selected steps |

Start by recording enough to replay from the beginning. At Build 4 add periodic checkpoints, initially one per second plus major events. Seek from the previous checkpoint and advance deterministically. Retain the original branch while reviewing an alternative. Snapshotting mid-pulse must restore the remaining fraction of the existing pulse.

Keep recent attempts and favourite solutions on device. Preserve the user's saved programs through upgrades. If the physics or room revision changes, keep the old result labelled with its version and offer a fresh run of the saved program. Never silently claim that a different trajectory reproduces the old attempt. Keep a runnable previous trial build and its compatible data outside the active save location.

## Performance questions to answer on a phone

Run `bin/test tool/engine_benchmark.dart -r expanded` to measure the [campaign replays](../tool/engine_benchmark.dart). After a warmup, each route runs three times. Each batch advances up to eight simulation steps, equivalent to one frame at 4× speed and 60 Hz. The test checks repeatable escape times and reports mean, 99th percentile and worst batch costs. It excludes rendering, forecasts and room setup.

Aim initially at 60 rendered frames per second with a 120-step motion clock. This gives about 16.7 ms per displayed frame for the complete pipeline. Measure simulation, drawing, UI and memory separately. Inspect occasional slow frames and sustained heat after repeated trials, especially during steam, showers and rewind. Do not infer device performance from a simulator.

| Stress case | First optimisation to try | Check after the change |
|---|---|---|
| Many static wall cells | Cache artwork and inactive regions | Heating a neighbour wakes the right region. |
| Heavy rain and fine ash | Spatial neighbourhoods, representative parcels and conservative merging | Same mass, energy, drag and useful clearance. |
| Large vapour gradient | Refine only active volumes using a repeatable criterion | Same return order and comparable droplet times in a finer reference run. |
| Many glyph candidates | Reuse the spatial index and derived tags | Stable targets and skip reasons. |
| Rewind memory grows | Limit in-memory checkpoints and re-simulate from older ones | Exact reconstruction on both sides of a contact. |

## Verification ladder

Check [play numbers](04o-campaign-order.md) against `Level.campaign` and design numbers against `Level.values`. Replay the [campaign programs](../test/campaign_test.dart) and compare `bin/test tool/room_scores.dart -r expanded` with the [score table](04n-room-scores.md#room-scores) by title. Use the [star routes](../test/star_routes_test.dart) for the [solution key](solutions.md). Run `bin/test tool/check_solutions.dart` to parse the printed glyphs, replay the escapes and verify the cumulative star count. Carry each successful record forward within the room and start fresh in the next one. The two suites answer different questions.

For Spark, cover [pulse timing](../test/spark_test.dart), [reeds](../test/thunder_reeds_test.dart), [impact](../test/glass_desert_test.dart), [wet contacts](../test/electric_reef_test.dart) and [multiple stores](../test/drowned_exchange_test.dart). For [Gale](../test/gale_test.dart) and [Lodestone](../test/lodestone_test.dart), include the four-star finales.

For changes to shared properties, start with [connected materials](../test/connected_test.dart), [Frozen Coast routes](../test/frost_test.dart), [Tide Caves routes](../test/tide_caves_test.dart), [Saltworks routes](../test/saltworks_test.dart) and [Frost finale routes](../test/glacier_test.dart). Replay [the campaign](../test/campaign_test.dart) and [star goals](../test/star_routes_test.dart) to catch changes in earlier rooms. Check the [cavern geometry](../test/cavern_test.dart) and run [The Frozen Coast on device](../integration_test/frozen_coast_test.dart) and [The Tide Caves on device](../integration_test/tide_caves_test.dart) for changes to Frost controls or rendering. Check [The Saltworks](../integration_test/saltworks_test.dart) and [the Frost finale](../integration_test/glacier_test.dart) as well. Every Frost grid uses a submerged start, connected water cells and an ice surround. Clip fixed rock to the grid. For drifting blocks, resolve vertical clearance before checking the horizontal move against newly exposed corners.

1. **Physical samples.** Isolate heating, phase boundaries, equivalent masses, a finite hot source, a falling drop, one rebound, ash parting and a draining film. In a closed sample account for all mass and energy, including chemical and phase energy. In an open sample record every boundary flux.
2. **Convergence.** Compare smaller motion and material steps or finer parcels in controlled cases. Explain large differences in opening time or drag distance before using them as a puzzle hinge. The reference run may cost more than real time.
3. **Program traces.** Check a completely skipped cycle, a broken half-pulse, contested targets, ties, structure loss, a full core and an edit applied exactly on a decision boundary.
4. **Room replays.** Keep reproducible programs and outcomes for each room, including failures and alternatives. Compare uninterrupted, paused and reduced-speed runs. Rewind remains a proposal.
5. **Devices.** Replay the same timed decisions at several display rates. Require the same winning targets, outcome and resource account. Compare state checkpoints on a given simulation version. Investigate numerical drift before claiming cross-device replay compatibility.
6. **Player experience.** Test touch bounds, interruption, large text, mute, pause and retry on both mobile platforms. Confirm the feature is legible in a screenshot of the actual build.

Use the project commands for analysis, tests and platform builds. Keep a consistent test simulator per platform where possible and leave the player's own trial device free. Use a separate physical device for sustained performance checks when available. Record untested configurations honestly.
