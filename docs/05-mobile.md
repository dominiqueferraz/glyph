# 05 · Playing on phones and tablets

[Design index](README.md) · [Next — Technical design](06-technical.md)

## Opening Home

The first visit to 01 Kindling, 51 Borrowed Fire, 101 Open Circuit, 151 First Breath or 201 Through Stone opens the corresponding form introduction. Dismiss it to start editing. Remember the dismissal per form. Skip automatic introductions for completed opening rooms. Resetting progress clears the dismissals. How to Play offers all five screens under Reserves.

Set **Nib** above a smaller **and the**, with **Living Script** on the last line. Announce the full title as a single heading, **Nib and the Living Script**. Use **Nib** below the icon. At the smallest supported width, check that the descenders clear the five marks around Nib.

Show the landscape, title and Nib on the dark background as soon as possible. Keep the artwork in place while the groups, How to Play and Settings fade in. Place the Settings gear at the top right of the cover inside the safe area. Only show controls when they respond. Respect Reduce Motion and avoid a minimum display time.

The iOS launch storyboard and Flutter share the same two images. The valley fills the available width. The title and Nib keep their proportions. On Android, the system shows the same two-tone wisp on cream before Flutter draws the cover. Five marks around Nib represent Flame, Frost, Gale, Spark and Lodestone. Keep this artwork decorative and leave the playable forms distinct in rooms.

## How to Play

Place How to Play and Settings together at the top right of Home and the room header, including while editing. With **Tip mode** enabled in Settings, place a lightbulb beside How to Play in the room. Space the icons 36 points apart from centre to centre, with separate 48-point tap targets and clear space after the title. Remember this preference, initially off. The lightbulb pauses play and offers a separate hint for each star without changing progress or the draft. Open the same scrollable **How to Play** dialog from either screen. Pause playback and preserve the current glyph draft. Keep the close button visible while the player scrolls.

**Play** explains controls, forms, actions, targets and reach. **Materials** lists materials alphabetically and accepts searches by name or property. Green labels identify possible targets, including automatic matches. Other traits appear separately. **Properties** defines each trait and supports search. All tabs are available from the start. A long press on a room cell gives its current properties and readings.

## Typography

Use bold [Alegreya](../assets/fonts/Alegreya.ttf) to name rooms, screens and sections. Use the platform’s sans serif for text players read while solving, including controls, instructions and numbers. The cover keeps its three-line Alegreya artwork.

| Role | Typeface and weight | Size before text scaling |
|---|---|---|
| Screen, dialog and sheet titles | Alegreya bold | 24 |
| Room names and the inspector’s selected object | Alegreya bold | 22 |
| Section headings, including Personal bests | Alegreya bold | 20 |
| Body text and search fields | System regular | 16 |
| Goals and settings labels | System semibold | 16 |
| Buttons and primary prompts | System bold | 16 |
| Supporting text and short captions | System regular or semibold | 14 |
| Compact editor and inspector labels | System semibold, bold when active | 13 |
| Secondary editor details | System regular | 12 |
| Room numbers, group totals and playback speed | System bold | 16 |
| Counters, heat and inspector readings | System semibold or bold | 13–14 for compact readings, 16 for details, 20 for main values |
| Personal best values | System bold | 28 |

Use tabular digits to keep readings steady as the numbers change. A room number keeps its sans-serif numerals even inside an Alegreya title. Use amber in the level list, white on the room badge and darker ochre on paper. At large text sizes, allow labels to wrap and stack personal bests when they no longer fit side by side.

## Choosing a room

Arrange the twenty-five Home groups in two columns of rounded boxes beneath the cover. Use one column for large text. Each box shows a featured location as its title, starting with The Ember Caves, the form and room range underneath, and [stars](04c-stars.md) earned out of the available total. Use a hollow gold star beside the total on Home and on the group page. Fill it only when every star in the group has been earned. Let the boxes scroll on small screens or at large text sizes.

Tap a box to open a separate page with the same title, form, room range, star total and one continuous list of its rooms. Keep room numbers consistent across groups. Use the same gold star on every screen, filled for each earned goal and hollow for each remaining goal. Show **Resume** for a paused climb. Tap anywhere on a row to open the room. All rooms stay available.

| Group | Rooms | Available stars |
|---|---|---:|
| Flame | 01–10 | 26 |
| Flame | 11–20 | 32 |
| Flame | 21–30 | 34 |
| Flame | 31–40 | 30 |
| Flame | 41–50 | 34 |
| Frost | 51–60 | 31 |
| Frost | 61–70 | 31 |
| Frost | 71–80 | 31 |
| Frost | 81–90 | 31 |
| Frost | 91–100 | 32 |
| Spark | 101–110 | 12 |
| Spark | 111–120 | 12 |
| Spark | 121–130 | 12 |
| Spark | 131–140 | 10 |
| Spark | 141–150 | 18 |
| Gale | 151–160 | 10 |
| Gale | 161–170 | 10 |
| Gale | 171–180 | 10 |
| Gale | 181–190 | 10 |
| Gale | 191–200 | 16 |
| Lodestone | 201–210 | 10 |
| Lodestone | 211–220 | 10 |
| Lodestone | 221–230 | 10 |
| Lodestone | 231–240 | 10 |
| Lodestone | 241–250 | 16 |

Use [campaign order](04o-campaign-order.md) within each form. Show the location beneath each title, alongside Resume when paused.

Lodestone encloses each passage in dark violet magnetite. Give the walls flat facets and bevelled edges. Keep the fixed mineral distinct from striped magnets and iron. Violet Nib has a faceted outline. Paired arrows mark wide windings. Stripes distinguish permanent magnets from plain iron and arrows show which way a pickup fires. Hold a pickup to check its signal.

Show a bolted bracket across the supporting seam of each Gale and Lodestone fixture. Use brass in Gale and steel in Lodestone. Run a short arm from the side support to each pickup ring. Keep the arrow visible and the shaft open.

Gale’s walls are fixed pumice. Keep the small air pockets still and low in contrast. End every exit shaft in a rounded pocket just beyond its amber light. Moving mint dashes inside a passage show a working jet.

In Spark, fill unused chamber space up to the dividers with one continuous sheet of aged steel. Use short paired scuffs, flat chips and occasional rust accents. Give each mark one crisp light edge. Keep the circuit easy to trace. Bevel the openings and place rivets only at exposed corners. Carry the same soft reflections across the grid boundary. Keep the exit shaft clear up to the light. Spark Nib uses an 80% cell square. Centre the crest and charge sparks in that square. Keep the drawing and touch target centred in narrow passages while the simulation retains its casting distance. In Spark rooms, a gold bolt marks the charge count. Hold a steel cell to see its properties. The inspector highlights connected cells in turquoise. A gold line marks the shortest circuit. Each beat moves the pulse by one edge. Choose Chargeable for Give and Charged for Take. Both need a reach. A full capacitor ignores Give. In The Thunder Reeds, tap either reed square before release to preview a wind cycle. Hold a square to inspect its contact and schedule. In debug mode, taps select cells as usual.

Three blue channels show the remaining water in dripstone. A bead at the bottom disappears as the last drop falls. On charcoal, look for cracks that brighten as the block warms. Hold either square to inspect it.

Across Frost, frame flooded passages with continuous ice and light each exit beyond the grid. In Flame and Frost, where fixed rock reaches the grid boundary, carry the etched rock to the screen edge. Keep each exit tunnel open through the backdrop. Loose granite keeps its separate outline. Fit ice directly against rock. Let the chamber show through glass panes and the cut corners of glass, timber and iron. Keep the full square available for touch. In The Tide Caves, use jade water. Show water rising inside the sponge’s gold pores. Inspection shows its stored water and current mass.

In The Saltworks, the crystals at the surface show the solution’s concentration. Five mark saturation. The waist of each salt joint narrows as the binder dissolves. Three pores mark a joint that takes up water. Inspection distinguishes full pores from saturated brine.

In Frost, read the setting below each room title in the level list. Fit the whole glacier to the available space with square cells. Extend the sheet to both screen edges and follow the curved lines of the upper and lower control bands. Carve a narrow, uneven tunnel from each exit seal to the nearest edge. Place the orange exit light inside the tunnel. The ice beyond the grid is scenery. All four edges of the grid are playable. Use the same pale blue ice for walls, exit seals, new shelves and loose pieces. Draw connected ice as a continuous sheet. Use blue water and cool shafts of light beneath the ice, teal water and golden light in the wreck, and indigo water on the volcanic shelf. Clip the lava glow to the water and fade it as the lava cools. Trace only the exposed edges of the ice, including the tops of partial shelves. The outline follows the simulation as water freezes or ice melts. Cracks and glints show where a glyph or a neighbouring material heats the ice. Keep the individual squares selectable in the inspector. Follow a detached piece between squares and show Rising or Falling in its inspection state. Draw mobile blocks over the water so their displacement stays visible. Inspection shows connected liquid volume, shared lava heat or the number of burning squares in a run of fuel.

In Frost rooms the snowflake replaces the flame indicator. The bar starts at the room’s initial cold reserve. Give lowers it and Take restores it. A pause symbol marks a Take or Give limited by storage on that beat. Inspection distinguishes ice and liquid in one square and shows consecutive beats of immersion. A ring of crystals warns of freezing before the ice reaches Nib. Apply the selected failure delay to predicted freezing. Wrap the eight slots into two rows of four when needed. Keep the edited slot in place.

Return from play to the same group, keeping the scroll position and refreshing the stars. Back from the group page returns to Home. Save the last room’s identifier and bring that room into view when its group next opens, even after a relaunch or a change in room order. Save stars as soon as Nib escapes and keep them through retries, edits, later losses and relaunches. Glyphs and paused climbs last only for the session.

Offer **Reset levels** in Settings from Home and during play. Ask before clearing stars, exit history, personal bests, the last room, glyphs and paused climbs across all rooms. Cancel keeps progress intact. Confirm returns to the top of Home with the opening tutorials ready to replay. Keep both display preferences.

## Protect the view of the dungeon

Line up the dry pleated rush and lamp wick at both cell edges. The rush keeps its top edge fixed and folds up as it takes in water.

Use the portrait cutaway, cream interior, near-black stone and orange light already established in the [cavern study](../concepts/walls/comparison.png). Preserve the negative space that lets the eye travel up. Keep the complete playable route, including the starting point, outlet and returning water, visible together.

### Wide windows

Stack the glyphs below the board in portrait. Use side-by-side play in landscape, square windows or windows spanning a vertical fold or hinge when the safe area is at least 600 × 500 logical pixels. Measure orientation before subtracting camera and system insets. Put the level on the left and its controls on the right by default. Enable **Glyphs on the left** in Settings to swap sides. Remember the choice across launches and keep the selected side regardless of camera position. Fit the entire route and its exit lights inside the safe area. Reserve the board-side inset first. Give the glyph panel 44% of the remaining width, counting any camera inset on its side toward that share. Keep the usable controls between 320 and 480 logical pixels wide.

Align the glyph grid, inspection readings and playback controls to the same 16-point margins. Centre a single glyph and arrange longer programs in two rows. In a short debug panel, fit four glyphs in a single row. Draw and Assemble replace the sequence. Tapping the level cancels editing.

Overlay hints on the existing layout. Showing or hiding a hint keeps the board, glyphs, drawing pad and controls in place. Keep inspection sheets and results on the control side. Preserve unsaved strokes, assembly choices and the current attempt when the window resizes or the device folds.

### Compact windows

| Area | At rest | In motion | Paused or inspecting |
|---|---|---|---|
| Top safe area | Back arrow, level number and room name | Keep the arrow available | Keep the title visible |
| Below the top divider | Nib’s indicators at left and all star goals at right | Update the indicators | Hold the readings at the selected moment |
| Chamber | Nib, destination, materials, first intended bend on request | Motion and physical effects dominate | Selected surfaces, flow direction or past contact |
| Below chamber | Current sequence and Release | Successful signs, speed and Pause | Resume, editing and a replay strip when available |
| Temporary detail | Property sheet above controls | No persistent explanatory sheet | Selected object, last change and cause |

Draw the chamber, paper panels and etched lines across the full width. Apply side insets to controls and text inside them. Centre the complete route between the two bars. Measure the outer edges of the playable cells and include the full exit light that Nib reaches. Ignore surrounding rows and columns of solid rock, the hillside and decorative hatching. Match the left and right gaps and the top and bottom gaps independently. Keep the frame fixed as materials move. Keep the same framing when a one-sided cutout changes the control insets. The grid, moving bodies, effects and inspection targets share a transform.

Before the room name, show the white level number inside a dark brown circle with a thin amber border. Keep the badge visible while editing. Include the level number in the accessible title and the star goals sheet. Continue the sky and open exit shafts to the curved divider above or below. Carry solid rock to the line wherever the cavern is closed. The footer needs extra space for the glyph marker. Reserve space for controls before fitting the chamber. On short screens, collapse descriptive text before shrinking playable objects. Let the glyph editor cover the lower part of the chamber without moving or rescaling it. Keep exit light and HUD symbols visually distinct.

Compare the framing in three rooms in the [level book](04o-campaign-order.md).

| Play | Room | What to check |
|---|---|---|
| 09 | The Siphon | Four slots. The pool recedes under the low ledge. Nib starts with 64 heat. |
| 49 | Rekindling | Eight slots in reading order. The strip repeats as one program even when it wraps. |
| 52 | First Rime | The snowflake starts at 8. Follow the right exit through the ice. |

## Control study · First Light and The Siphon

The [original control studies](../concepts/controls/preview.html) explore texture and spacing with scripted motion. Use the [current controls](#what-a-touch-does) for playtests. The orange button starts, pauses and resumes a run. Returning to the room list pauses the attempt for this session.

Frame both control bands with curved gold lines 2.5 logical pixels thick. A one-pixel charcoal edge separates each line from the sky and ice. Keep the faint square grid inside the tunnel and the orange fissure above the lava.

Keep ledges and floors on the grid even as the seed varies the walls. Anchor settled ash to the bottom of its cell and grow it upward as grains arrive. The debug outline and tap target cover that same cell.

The fine paper grain stays fixed to the rock, clear of Nib, the interactive cells and the controls. Align the back arrow with the settings gear. The cargo pips and release button share a right margin. Centre a lone glyph in the chamber. In a sequence, reserve space below the signs for each transfer amount.

[Compare the textures](../concepts/controls/textures.html) · [Wall details](../concepts/controls/textures-detail.png) · [First Light](../concepts/controls/textures-first.png) · [The Siphon](../concepts/controls/textures.png)

Tap a slot to edit its [strokes](02a-composition.md#choosing-reach-in-the-siphon). An amber halo marks each successful sign. Debug mode shows the heat change below each sign.

On the first escape, show every earned star in its own slot. The fourth can light up while the second and third remain hollow. Reserve room for four stars in rooms 18, 19, 22, 25, 26, 27, 42, 46, 49, 50, 60, 70, 80, 90, 99, 100, 149, 150, 199, 200, 249 and 250 in play order. From the first visit, tap the stars at the upper right of the chamber to pause and review the goals. Use one gold fill for all earned stars across escapes and a hollow star for each unfinished goal. Place any new personal bests below the completion heading, above the stars. Show the previous best followed by an arrow and the new value. Announce both to screen readers. Keep Retry and Levels visible while long results scroll. Reserve both corners from the start. If a cell or an exit would overlap a control, shift the board down by the available space before reducing its scale. The Rain Room has an exit in this corner. Keep the stars clear of the tutorial below the board and move them beside the level badge in place of the title during editing.

Group Nib’s reserve, momentum and cargo in a rounded bar at the upper left. Align its top with the star bar, ten points below the divider’s baseline and ten points from each safe edge in all five forms. Show only filled and hollow stars in the star bar. Hide both groups while editing. Give the reserve an 88 × 52 tap target and momentum and cargo a 48 × 52 target each. Both control bands and the glyph editor toolbar share the neutral charcoal base of the cave grain.

**Reserve** pairs a 19-point symbol with a vertically centered bar. The fill shows the fraction of heat, cold, charge, air or pulses remaining. Inspect Nib for the values. Tap for details in debug mode.

**Momentum** uses three thick, evenly spaced horizontal chevrons. More light up in place as Nib gains speed. The trail shows direction. Pausing holds the reading and quarter speed leaves it unchanged.

**Cargo** uses three outlined slots. Each active Bind replaces one pip with a link. In debug mode show the remaining mass and volume limits alongside the load, including when a bond occupies a slot. Mention the cost in the reserve reading only where Assemble offers Bind. Show the fuller of the mass and volume gauges. In 10 The Last Grain, aim Pick up Loose ← at the sand. A quarter measure fills half the gauge and two such scoops fill it. Hold Nib to inspect the load.

Pause 09 The Siphon and hold a cell to inspect it. In Debug mode, use **Next tick** to reach the next cast boundary or **Step** to advance by 1/120 second.

**Review question.** Can a player see which glyph fired, which comes next and where the heat went without opening a sheet?

The [earlier iOS capture](images/flame-and-frost.png) predates the reorder and shows the old numbers 04, 50 and 51. The [control](../concepts/controls/live.png), [cargo](../concepts/controls/cargo.png), [pause](../concepts/controls/during.png) and [inspection](../concepts/controls/inspect.png) studies use scripted paths and heat transfers from the [room proposals](04-dungeons.md). Changing a prepared instruction resets the preview. The [three layouts](../concepts/controls/compare.html), [earlier colour studies](../concepts/controls/palette.html) and [wall, dial and card studies](../concepts/controls/instruments.html) remain available for comparison.

## What a touch does

Place the room eraser at the far left of the bottom bar and speed and Play on the right. In side-by-side play these controls sit below the glyph grid. The eraser clears every glyph in this room and restarts the attempt. Disable it when all slots are empty. While editing, Cancel takes its place and the editor eraser clears only the draft. In stacked layouts, centre the glyphs between the eraser and the speed button. Keep adjacent glyph centres at most 48 logical pixels apart and leave spare space outside the brackets. Leave at least four logical pixels on each side of the strip. Fit six or eight glyphs in one row when each slot and all three controls have at least 48 logical pixels of width. Keep the slots in place while editing. In original design numbering, rooms 03–22 have a single row of four glyphs. Rooms 23–48 have six glyphs and rooms 49–100 have eight. When they wrap, use two equal rows in reading order. Rooms 101–102 use four slots and 103–148 use six. Rooms 149–150 have eight slots. Gale slot counts follow the room guides for [The Seed Vault](04t-seed-vault.md), [The Organ Cliffs](04u-organ-cliffs.md), [The Black Dunes](04v-black-dunes.md) and [the final twenty rooms](04w-gale-finale.md). See the [individual slots](solutions.md#lodestone) for Lodestone. Red Ends, Iron Ballast, Across the Seam and Overhead differ from the corresponding Gale rooms. Rooms 197–200 and 247–250 have eight slots. Enclose the entire program in one pair of square brackets in the room and editor, including the tablet side panel. Stack speed above Play on the right only when eight glyphs wrap and the paired tools no longer fit. While editing, dim the other slots and mark the active slot with an amber plus until the first stroke. Show the countdown as dots directly below the active glyph. Clear one filled dot per beat. Keep the text equivalent in the accessible value of the slot. Centre each mark or empty plus on its tap target. Keep the dots and costs below it without shifting it. Use the same centre for the coloured drawing preview, the saved mark and the assembly preview. Kindling, Thin Glass, First Light and The Siphon guide editing and playback from the first visit. Show the next sign beside its name and describe the stroke in Draw. Follow the actual action and accept either endpoint first. Leave the paper blank. Explain the completed glyph the player made. Drawing errors remain visible on every visit. In other rooms, show a short bubble above the empty slots when a sign or combination becomes useful. Hide it on edit, inspection or release. Leave all slots empty and accept any solution.

Follow the [play order](04o-campaign-order.md). Reserve automatic prompts for new signs and interactions that are hard to infer from motion alone. Leave repeat applications to inspection and optional star tips. At the first Push, Wait, Pull, Pick up and Drop lessons, show the action alone above blank paper until the program uses it. Show the combined property in The Leak, Cross Current and False Twin. After the relevant action, demonstrate Loose, capacitor or air properties when introduced. When only reach is missing, show the arch for Push and Pick up, the arrow for Pull and the reach choices for the other target lessons. Clear the prompt after any valid reach. Keep familiar rooms quiet. Show [bonus lessons](04c-stars.md#what-the-player-sees) in the room on return visits or after closing Star goals. These cover Wait at 06, reach at 09, doubled glyphs at 11, return paths at 14 and loose conductors at 110. At 17 The Leak, explain how to join the signs. Leave The Conservatory and The Wet Fuse unprompted.

Frost introduces cold, combined targeting and changes inside wet or salty materials. Spark introduces circuit behaviour, charge and moving contacts. Gale introduces air stores and jets. Lodestone reuses the store signs and explains magnetic fields and pickups.

Use the same dark fill, amber outline, rounded corners and bold paper lettering for control tooltips and single-line tutorial labels. Directed prompts add a tail. When a prompt has a second line, use an amber heading and paper detail.

Keep complete solutions out of room tips, empty slots, accessibility hints and editor prompts. Teach what each part does. Give feedback on the actual drawing or selection. Keep numerical thresholds, rates and pulse amounts out of guidance. Meters, debug readings and star requirements retain their values.

- Hold any object in either mode to inspect it. While editing, a hold preserves the draft and a tap still cancels it. During an ending, freeze the animation until the sheet closes, then resume it before showing the result. Capture the target, time, properties and all readings at first contact. Pause immediately when the hold is recognised, even if the target has moved or disappeared. Keep the original name and time above the Properties, Details and Heat tabs. Omit empty tabs and hide the tab bar when only Properties remains. Pair Heavy, Flammable, Hot, Liquid and Meltable with their signs from Assemble. Use plain labels for everything else. Show current heat separately from capacity or the ignition or melting threshold. For water, show signed thermal energy, available heat and the depths of liquid and ice. Wrap readings across two rows where needed. Include absorbed water in the mass of a sponge. In Spark, explain that Heavy can select a wall for recoil. In Heat, show amounts added and removed by glyphs this beat, the signed change and each slot’s contribution. Keep cumulative exchanges with neighbours separate. Browse objects opens the searchable list in both modes. Selecting another object reads it at the paused step. Closing the sheet during play leaves the room paused at that later step and preserves the debug selection. Dragging away cancels the hold.
- In normal play, taps on objects and meters leave playback uninterrupted. Before release, tap a reed to preview its gust. In debug mode, tap a material to inspect it. During motion this pauses the entire room at a confirmed step. Use the object list to select an obscured part of the scene.
- In debug mode, tap Nib to inspect core heat, voluntary payload, attached material, intended direction, actual motion and recent transfers. There is no drag handle on Nib.
- With glyph lines on, mark the endpoints that exchanged heat. A neighbour warmed only by contact receives no glyph outline. For physical actions, draw one thread per contact during the pulse. Point Push away from Nib and Pull inward. Move a bead toward Nib for Pick up. Leave a short ripple at the Drop position. Pulse Wait once as it starts, then let its dots count down. Keep the amber slot glow for every successful action even with lines off. With reduced motion, hold each mark still.
- Tap Release to begin. A consistent primary control toggles pause and resume. Hold the same button to return to the starting position with the current program. Tap Play after a run ends to replay it. Clear an individual mark in its editor.
- Tap the speed control to cycle through 1× → 2× → 4× → ¼× → ½× → 1×. Changing speed leaves playback running or paused as it was.
- Open **Settings** from Home or the gear in the room. Opening Settings pauses the room. **Glyph lines** controls heat threads, physical action cues, endpoint markers and target outlines together. **Debug mode** shows them all while preserving the normal setting. Select a body in the chamber or use the object list to reach overlapping grains and smoke. **Next tick** advances to the next glyph boundary. **Step** advances one physics step. Selection follows the same object through contact, loss of support and export. The proposed Build 4 scrubber is outside the current controls.
- A completed run stays visible. An attempt has 30 seconds of simulation time, including Wait. Speed changes how quickly that time passes on screen. Pausing stops it. A forecast can report a missed deadline early when a 10-second window covers less than 10% of the remaining route and the complete replay confirms the failure. The **Show loops and failures** selector offers **Immediately**, **After 1s** (default), **After 5s** and **Until Loop**. Fixed delays count active playback from release at any speed. **Until Loop** shows three seconds of the repeating action and uses the five-second delay for other failures. Keep a loop moving during the wait. Apply the deadline to every forecast, including freezing and reserve failures. If the live run already ended, hold its final pose until the deadline. An escape never waits. For a blocked path, announce the obstacle and reason and offer **Edit glyph**. Play again, change the program or try the next room. Show the result in a dismissible dialog above the unchanged board. Close it to view the final state.

## Show enough to explain a failure

Use a compact default presentation with an optional precise view. The player who wants to reason in pictures can follow silhouettes, trails and changes of state. A player checking a near miss can read actual quantities.

### Inspecting a surface

Use the same [thermal energy scale](03-world.md#thermal-energy-in-the-inspector) in the cell sheet and live inspector. Show remaining heat needed as a positive cost. Keep the sign visible for fractional values near zero.

Show a plain-language description, its matching properties, what is happening now and the most recent cause. For a wet mat, an example is “Wet, Porous, Flammable” with “Still drying” underneath. Details can show retained water, remaining pore volume and energy still needed to dry. A hidden numerical margin should become inspectable after the first failure.

### Inspecting Nib

Show whole numbers for every form’s reserve in screen reader announcements and inspection, including debug mode. Preserve two decimals for small loads and volumes. Round only for display. Show <1 for positive quantities and >−1 for negative energy that would round to zero. Show elapsed time in milliseconds and velocity as a percentage of a cell per second. Pulse the reserve meter when the rounded reading changes and ease the momentum chevrons. In debug mode, pulse the cost below the glyph on each cast. Reduce Motion skips this feedback.

In The Siphon, Nib tucks the flame in to cross under the pillar. Keep the smaller flame centred between the stone and the local waterline, even if the pool boils dry. Return to full size on the climb out. Show changes in available heat through flame intensity and the numerical readout. At zero, close Nib’s eyes, cool the flame to charcoal and leave a curl of smoke. A separate edge mark shows cargo fullness. Adhering matter appears physically on the flame's surface, so an unwanted drop is distinguishable from stored cargo.

### Proposed replay account

This example uses the 48-heat [early vent sketch](04-dungeons.md#08--the-siphon-revisited). The playable Siphon starts with 64 and has two lava wells. The proposed account would show **7 remaining**.

| Change | Heat |
|---|---:|
| Started with | 48 |
| Drew from the vent | +40 |
| Warmed the pool and made vapour | −44 |
| Warmed and evaporated falling water | −5 |
| Softened the pane until it fell | −32 |

In this proposal, tapping a line selects that interval in replay. For a long attempt group consecutive equal causes and keep the individual events underneath. Show the direction of passive transfer even when it helps Nib.

## Art direction for cause and effect

![The existing state vocabulary for the material library](../concepts/sprites/states.png)

*Existing state studies. The simulation selects each visible condition. The catalogue includes materials outside the first collection.*

| Cause | Motion and appearance | Sound |
|---|---|---|
| A rule finds a pair | The glyph pulses. With lines enabled, the target lights up and a thread joins it to the donor. Brightness and size reflect the amount delivered. | One soft onset and a sustained tone while linked. |
| A rule skips | The glyph stays unlit. In the paused view show the reason. | Keep quiet. Five failed checks a second should not become an alarm. |
| Nib rebounds | Core follows the real contact normal. Flame and eyes recover on different timescales. | A short hollow note scaled by normal impact. |
| Ice absorbs heat | In air, beads run down the ice as cracks spread. A wet edge grows with the heat absorbed. Keep the beads still with Reduce Motion. Underwater, a glint and branching cracks spread through the heated patch. The square stays solid until it thaws. | — |
| Timber loses support | Grain glows from the heated side, splits at weakened fibres, then sheds residue. Fine soot rises, coarse ash parts around Nib. | A dry crack followed by grains brushing the flame. |
| The pool returns | Air curls into a cold pocket. The rock darkens, beads join, a drop pulls away and ripples mark where it lands. | Tiny ticks gather into a splash. A hotter core adds a hiss on wet contact. |
| Slag catches Nib | The neck stretches, a heavy lobe follows its momentum, a film follows Nib and the trailing edge drains as the load decreases. | A low sliding tone follows contact force and fades at separation. |
| Nib escapes | The remaining flame briefly echoes the exit light. Keep the state reachable for replay. | Resolve the transfer motif without delaying Retry. |

Visuals should answer “Where did that go?” Ash disappears behind a silhouette only if it emerges on the appropriate side or accumulates. Steam becomes visible where mist forms. A cooling surface keeps the beads that lead to a later drip. Shadows, accents and particles must preserve the actual clear width of the passage.

Keep each instance’s visual variant across changes of state, so the timber grain remains recognisable while it burns. Use the [sprite library](../concepts/sprites/README.md) at its authored full-cell bounds. Place state overlays on the same anchor. Use the core for contacts and keep the flame tips decorative. Deform or articulate moving material according to the actual body, surface or parcel positions. Show the film deforming continuously between state changes.

## Editing and replay

### Tap a glyph

Tap a slot to pause the chamber. The panel opens on the saved mark. An empty slot opens with blank paper and an empty assembly in every room. **Draw** leaves the whole sheet available for ink. The strip fits the ink to the width and height of its square with a constant pen width. **Show drawings as assembled glyphs** uses the Assemble layout for complete drawings in the strip and during play. Incomplete marks still show the ink. The pad always retains the original strokes. Keep recognised strokes coloured in both the drawing and the handwritten preview for the entire edit. Heat turns orange, Flammable red, Liquid, Meltable and Hot teal, and reach violet. On lift, briefly highlight the recognised stroke and show its name above the pad. Restore the current prompt as the highlight fades. Leave unrecognised ink plain. Saving the drawing returns its slot to neutral ink. During playback the same amber halo surrounds a firing glyph whether drawn or assembled. Keep the ink neutral throughout.

For Wet + Flammable, join the double-loop Wet sign and the peaks. Bridge small gaps between those properties in Draw. Keep the action and reach visibly separate, including in the small preview and saved slots. Stack Wet on the middle peak in Assemble. Give and Take use this pair as one target. Keep Transfer signs apart and show the direction with a right arrow.

Show the Loose curve on free objects and liquids. In the inspector, list stored water or brine separately from the wet host, with its own Loose and Liquid signs. Push and Pull always operate on the whole object. Pick up always requires the Loose curve.

**Assemble** follows campaign order. Start with Give, Flammable and Ahead. Add Meltable in 02, then Take, Transfer, Hot, Liquid, Nearby and arrows in 03. Introduce Push with Loose, Heavy and Loose or Heavy in 04, Wait in 06, Pull in 08, Pick up with Loose in 10 Drop in 12 and Bind in 14. Add Wet and Wet + Flammable in 17, Loose + Wet in 65, capacitor properties in 101, Electrically conductive and Loose + Electrically conductive in 110 and store properties in 151. Replay uses the same room and form limits, even after later completions. Designs 01–14 remain heat-only. Keep the full reference in How to Play and recognise freehand strokes independently of suggestions.

**Assemble** keeps the editable parts on the left. Highlight the current part and show its choices on the right. Open Action immediately for a new glyph. Each pick advances to the first missing part. Keep the small glyph preview in the slot and show the large preview when complete. Tap any part to revise it. Only the check saves the glyph. Orange marks show the action. A vertical wave gives Nib’s resource, a V takes it back and a horizontal wave transfers heat, air or a pulse between cells. Three red peaks identify **Flammable**. A teal drop, diamond or triangle selects **Liquid**, **Meltable** or **Hot**. A dark arch means Ahead. For Transfer it acts like an arrow that turns with Nib. A circle means Nearby. An arrow follows one of eight fixed directions. For Transfer it points from source to target within the next three cells or across Nib between opposite neighbours. Show Transfer pulses straight from the source cell centre to the target cell centre so water depth cannot change the displayed direction. Centre it above the other signs. For Transfer, balance the two materials below a single horizontal wave. Keep inner signs legible at slot size with a consistent pen width. Flame and Frost share three thermal actions, four individual target properties, the wet fuel combination and ten reaches. Gale and Lodestone share store properties. Give needs Refillable, Take needs Pressurized and Transfer needs Pressurized on the left and Refillable on the right. Spark requires Chargeable for Give and Charged for Take. Transfer adds **Source** above **Target**. Show the selected properties as **From** and **To**. List Ahead and Nearby above the compass for every action, including tutorial examples. Arrange the arrows around the range. Show one cell for Give and Take, three for Transfer. Nearby keeps every endpoint in Nib’s 3×3. Show moving lava at its actual height and identify it as flowing in the inspector. Wrap suggestions above the paper on narrow screens. Keep the choices free of tutorial arrows. No prompt changes the size of the chamber, pad or palette. Once a glyph is complete, describe the actual combination. During play, show a caption above the glyphs showing who supplies the resource, what receives it and the effect of the last pulse. In guided rooms, show two distinct transfers in order, one per line. For identical summaries, show the effect once and confirm that both glyphs fired. For longer sequences, explain that each glyph sees changes made by earlier ones. The inspector takes the place of this caption in debug mode. Draw the source on the left and the target on the right, including in the small saved glyph. With Glyph lines on, Nearby shows the 3×3 area at the instant of the pulse and outlines each matching cell. Mark the actual donor and run the pulse towards the recipients. For Take the pulse travels towards Nib.

Long press a line to erase a single stroke. Highlight the closest stroke under the finger, favouring the most recent stroke at a crossing. Dragging draws as usual. **Undo** reverses an edit and the eraser clears the active draft. Use the cross or tap the selected glyph to cancel. Confirm a change to restart the attempt. Only playback shows which objects actually received heat. Use one amber halo for a successful glyph. Let the last pulse finish for non-loop failures. A forecast loop stops playback once the selected delay or loop preview has elapsed. Move the heat bead at constant speed and fade it at both ends of each pulse. Give each line a dark edge and a bright centre so it stays visible across materials. A small transfer gives a fainter glow than a full pulse. Time the glow to the transfer line, including when a frame arrives late. A bright edge marks each recipient only when glyph lines are visible. Each successful transfer gets its own pulse, with a gap before the next beat even for the same recipient. With reduced motion enabled, use a steady highlight during consecutive matches. Cut the line and glow immediately when Nib moves out of alignment or range. A well with a trace of heat still shows a glimmer. Pausing lets the light fade.

[Earlier tap-only editor study](../concepts/controls/editor-stages.png)

### Playtest plan

**First Light and The Siphon.** Use the same ruled control band during editing and play. Keep the toolbar and slots fixed as the paper grows upwards. Keep Assemble the same height as Draw. Let the parts and choices scroll separately for large text. Give Draw a compact, steady canvas while the prompt changes. Centre the slots and leave their targets unspecified. A small diamond marks each occupied slot. In debug mode the heat transferred replaces the active diamond. Use a fixed control height through play, inspection and either ending. After clearing the opening, Nib fades into the light. On extinction, let the last transfer finish before Nib’s eyes close. If progress stalls or repeats, leave Nib lit and offer **Edit glyph**. For an unreadable drawing, identify the missing sign or unrecognised line. Reopen that drawing with all its ink intact, even when an earlier slot is blank. Show the result dialog after the animation. On escape, give each star a single short description. Show any record improvements above the stars. Debug mode adds live inspection. Tap the heat meter to learn how Nib spends and recovers heat. Tap timber, Nib or a settled ash pile for quantities. A selected grain follows its pile on landing.

**Input study.** Compare selecting prepared meanings, assembling components and drawing. Give all candidates the same tasks and starting program. Check that players can revise a stroke and use the equivalent assembly controls independently.

**Rewind study for Build 4.** Drag the timeline while paused. Show the previous program, transfers and contact state at the selected instant. Offer Replay from here and Change from here. The first follows the old recording. The second starts a new attempt from that state, retaining the original. Returning to an earlier step cannot refund a cost while preserving the effect it bought.

## Accessibility and comfort

Use targets of at least 48 logical units for primary actions with independent touch bounds for small artwork. Offer labelled actions for reordering and stepping without dragging. Provide a spatially ordered, readable inventory and a concise description of Nib's current obstacle. Announce significant changes on request or at pause, avoiding a stream of per-tick announcements.

Pair colour with shape and direction. Keep text scalable and heat values available without distinguishing shades of orange. Reduced motion suppresses shake, flicker and decorative particles while preserving contact, actual trajectories and timing. Sound and haptics each have independent switches. Every trial should remain understandable muted.

## Visual review per build

Capture the running room before release, at the new interaction and at the result. For short events, include consecutive frames of the same attempt. Check small and tall portrait screens, large text, interrupted playback and a muted run. The important frame in the water trial shows the cause of the heat loss, including the cold lip, the falling bead and the change to the core.
