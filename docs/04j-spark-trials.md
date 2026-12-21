# Spark · Conducting walls

[Campaign](04g-campaign.md#the-copper-orchard-trial) · [Simulation](../lib/spark.dart)

The trials use design numbers. See [current play numbers and material introductions](04s-drowned-exchange.md#where-the-ideas-first-appear). In Series now crosses a striped rail from left to right. The Short Branch has an evaporating tray. Draw In feeds a salt braid.

## Nine circuit comparisons

These are current play numbers. The [regression tests](../test/spark_progression_test.dart) check which cells the pulse actually visits. Each pair spends one pulse per shutter without losing charge. Push and Pull target Loose unless marked Heavy. Give targets Chargeable and Take targets Charged. A bare number means Wait that many beats.

| Play | First strip | Second strip | What changes |
|---|---|---|---|
| 103 Buried Copper | Pull Nearby, 3, Push ← | Push →, 2, Push Nearby | The hollow jumper closes the left rail or the solid jumper closes the right. Both routes need to clear the exit lane. |
| 108 Afterthought | Pull →, 1, Push ← | 1, Push Heavy Nearby | Pull brings the jumper under the reed. The push on the second route takes the fixed return. |
| 109 Shelter | 2, Push →, Push Nearby | Push →, Push → | The hollow jumper feeds the sheltered shoe. The solid one feeds the exposed reed and the copper rim. |
| 129 Vanishing Film | Take ↘, Pull →, Give ↙ | 2, Push → | Move charge to the reserve under the tray or leave it in place and use the reed and salt stop. |
| 131 The Short Branch | Pull →, 2, Push →, Give Nearby | 3, Push →, Give ↘ | Reversing the jumper catches the near landing. A single outward push carries it to the farther one. |
| 138 The Relay | Pull ←, 1, Push Nearby, 3, Give ↓ | Pull ←, 1, Push Nearby, 2, Give Nearby | Launch from the centre and refill it or charge the reserve before the long path closes. The second strip preserves the original charge for the other shutter. |
| 140 Break Before Make | Take ↑, Push →, 3, Push ←, Give ↘, Give ↙ | Take ↑, Push ←, 3, Push →, Give ↙, Give ↘ | Both routes empty the ceiling store and charge the two floor stores. The first jumper to connect decides which shutter opens first. |
| 142 Passing Contact | Push Heavy →, Push →, 3, Give Nearby | 1, Push →, Push →, 3, Give Nearby | The same jumper carries both pulses. The second crosses the drying tray or passes beyond it to the far pad. |
| 145 Slack Water | Take ↗, Push ←, Push ←, Push →, 2, Give ↘ | Take ↗, Push ←, Push ←, 1, Give ↙ | Carry the ceiling charge to either floor store. Use recoil to reach the right jumper for the short path or feed the left jumper and reed for the long return. |

## Trial log

The original designs 102, 103, 105 and 110 below are preserved as [test fixtures](../test/spark_test.dart). Their timings and search counts describe those boards.

**Question.** Can the same steel wall carry a pulse, hold up a loose part and give Nib something to push against? A useful puzzle should make it possible to point to the connection that changes the outcome.

**Starting point.** The first three sketches treated the whole wall as insulated. Only the drawn copper and one jumper were in the graph. Push checked for that particular jumper. Give used a lightning icon. That makes it difficult to predict what will happen when another material shares a property.

**First experiment.** Connect every steel tile on its shared edges. Check the old rooms for permanent routes around the jumper before placing any insulation. Keep thermal and electrical conduction distinct. Use the existing Push, Give and Wait strokes and the existing directions and Nearby reach.

**What broke.** A shortest-path search with bare steel and the jumper removed still reached a coil in all three sketches. From the capacitor, the bypass took seven edges in 101, seven in 102 and ten in 103. The return around the right edge fed a shutter without using the gap. In 101 even the starting position joined the underside of the wall.

**Revision.** Put visible mica in the unwanted connections. Mica stays solid and Heavy. Use the two exposed pads on the top and bottom of the sliding jumper. Its housing insulates the sides. A bare steel cell conducts on every edge. Check that a diagonal never joins two circuits. Use two Loose jumpers so the reach, the available wall and the push timing determine the result.

**Two playable layouts.** In 104 both jumpers are Loose, Heavy and electrically conductive. The left pad leads through steel to the coil. The right pad reaches a separate wall with no coil. In 105 the right jumper begins on the short branch. The upper shutter depends on the left branch. Both jumpers have mass 1.35.

**First replays.** In 104 repeated Push ← overshot the pad and lost the pulse. Push ← followed by Wait 3 left it in contact. In 105 Push →, Wait 3, Push ←, Wait 3, Give sent the first pulse to the lower shutter on beat 4. Give reached the capacitor on beat 7. The left jumper met the steel on beat 8 and the upper coil fired on beat 14.

**Integration.** All ten grids live in the [level book](../lib/room_catalog.dart). The separate room picker, preset strip, scheduler and trial engine have been removed. The ordinary room owns editing, playback, inspection and completion. The circuit advances on the shared beat, including while Wait is active. Its conductive edges feed the [same component traversal](../lib/connected.dart) as water, lava and timber. The shortest path also needs the order of the edges.

**Wall finish.** The [renderer](../lib/spark_metal.dart) cuts the passages and exit shaft out of one continuous sheet. The renderer shades the steel first, then draws the wear on its surface. A few chips with clipped corners echo the jumpers. Paired scuffs and occasional rust-colored marks have a single light edge. The rivets and recesses use the same flat outlines as the circuit pieces. All marks stay fixed across replays. The wear crosses the grid boundary without revealing its outline. A recessed edge follows the openings. Rivets sit at exposed corners. [Rendering checks](../test/cavern_test.dart) compare both sides of internal cell boundaries and the outer grid edges at two sizes. Conductivity still follows the authored cells, so changing screen size leaves the circuit intact.

## What the player can verify

In **The Steel Return** enable the inspector and select the capacitor before moving. Both jumpers share the floor’s electrical connection. Tap the coil and trace its walls. Mica above the left jumper and glass above the right block the crossing. Step through Push ← and Wait 3. The left jumper slides beneath steel. Tap that cell again to see the floor and coil in the same group. The gold path covers six edges. Pushing right instead joins the wrong wall.

In **Break Before Make**, the charged store above Nib has no wire to either coil. Take its charge on beat one. On beat four, both floor stores fill. Pause on beat six to see which jumper carries the first pulse. The right jumper feeds the lower shutter and the left feeds the upper shutter. Both shutters open by beat 13. Without Wait, the moving contact breaks before the pulse crosses.

| Object | Physical target | Electrical behaviour |
|---|---|---|
| Fixed steel, copper | Heavy | Conduct across shared edges, including around bends |
| Mica, closed shutter | Heavy | Insulate. A shutter retracts after its coil fires |
| Copper jumper | Loose and Heavy | Conduct through the two exposed pads. The insulated sides cannot touch a neighbouring circuit |
| Capacitor | Heavy, Chargeable while empty, Charged while full | Holds one charge and launches it when a path exists |
| Coil | Heavy | Consumes the pulse, including after its shutter opens |

Hold a cell for a snapshot of its properties and the number of reachable cells. With the inspector enabled, tap a cell to track it. Gold outlines the selection, turquoise outlines everything a pulse can reach from it and the gold line shows the shortest complete route. The steel finish continues to the screen edges and both control bands. Only cells inside the grid have electrical neighbours. Extending the background cannot change which route wins on a taller or wider phone.

## Glyphs and limits

The strip reuses Push, Pull, Give, Take, Wait, Heavy, arrows and Nearby. Choose Chargeable for Give and Charged for Take. Add the Nearby ring or an arrow pointing at the capacitor. Each transfers one charge. Nib starts with room for the capacitor’s charge, holding up to one in single-shutter rooms and two in double-shutter rooms. The strip acts before automatic launch. Take can recover a stored charge even while another pulse travels. It cannot retrieve the travelling pulse. Push and Pull require a target in every form. The open curve selects Loose, including free heavy blocks. The square selects Heavy, including fixed walls. Draw both signs for Loose or Heavy to act on the first match in reach. In these route sketches, plain Push and Pull mean Loose, Give means Give Chargeable and Take means Take Charged.

The [property queries](../lib/properties.dart) distinguish electrical contact from thermal conductivity. A [single graph](../lib/spark.dart) drives the inspector, path preview, release and each subsequent crossing. Each pulse follows one route. It does not divide among parallel paths. The simulation uses a charged capacitor and, in some rooms, an empty reserve, latching shutters and one beat per edge regardless of material. It models neither resistance nor current heating. The editor offers the ordinary physical actions and reaches.

## Original replays and observations

The [simulation tests](../test/spark_test.dart) cover both successful and failed strips, charge accounting, shared edges, two matching contacts and the change in recoil when walls match Heavy. The [device test](../integration_test/spark_test.dart) programs all ten rooms from Home and inspects steel and mica.

The searches below used the initial limited sets of marks. They do not establish minimum solutions for the full editor. For 102 and 103 the choices were Push Right, Give Nearby and Wait 1–3. For 104 and 105 they included left and right pushes with Heavy or Loose, Give Nearby and Wait 1–3.

- After adding mica, repeating the search through four slots in 102 and 103 gave the same six and nine wins. In 104 the shortest strips observed were two slots. Push ← followed by Wait 3 succeeds with either property. Wait 2 instead of Wait 3 repeats the push too soon.
- In 105, eight of the 8 + 64 + 512 + 4,096 = 4,680 nonempty strips through four slots escaped within 1,800 simulation steps. None needed fewer than four slots. These reduced to two action orders with four Loose or Heavy combinations each. Both orders start with Push → and Give in either order, followed by Wait 3 and Push ←. The first Give misses the full capacitor. Repeating the strip supplies the second pulse.
- In 104, compare Push ←, Wait 3, Push →, Push → with all pushes Loose, then all Heavy. The same coil fires. Loose clears the exit in 742 steps. Heavy keeps pushing against the shaft and takes 2,779 steps. At 120 steps per second these are 6.18 and 23.16 seconds. A short search can miss a valid escape. Some Heavy strips continued moving after five simulated minutes. Pause or hold the playback button to reset the run. No time limit decides a loss.

## Original rooms 106–110

The [campaign table](04g-campaign.md#the-copper-orchard-trial) gives a strip for each room. The [replays](../test/spark_test.dart) use the same steps as the game and check the charge balance on every beat. These rooms change the geometry, mass and starting charge. They use the same properties, contacts and glyphs as the first five.

**106 · Draw In.** [Take Nearby, Wait 2, Pull →, Give Nearby](../test/spark_test.dart) holds both charges in Nib until beat 3. The lower coil fires on beat 7. Take withdraws the refill on that same beat, before it launches along the old route. Give launches on beat 9 through the shifted jumper. The upper coil fires on beat 13. Remove Take and the second pulse loses contact, leaving the upper shutter closed.

**Alternate solution.** Nib moves towards the left shaft. Pull → draws the jumper into the square Nib is leaving. Give ↓ reaches the capacitor on beat 2. The strip repeats in time to complete the move on beat 5. Adding Wait 3 after Give delays that repeat. The second pulse then sets out along the old branch and loses contact.

**107 · In Series.** The copper contact under the first jumper lets it conduct at rest. Push right and wait three beats for the pulse to climb the wall. Push Nearby loses the pulse.

**108 · Right of Way.** On beat 8 the first pulse is still going to the upper left coil. The gold line already points to the nearer coil on the right. When that line appears, compare the two destinations. Reverse the pushes and both pulses go to the right.

**109 · Follow Through.** The first sketch let Nib give charge from the starting square. Placing the capacitor three columns to the left of Nib makes the climb matter. In the listed replay, Give Nearby first succeeds on beat 20. On beat 22 the upper jumper reaches the lower one. Their exposed pads meet and conduct through both squares. With Give Nearby, Wait 2 still works. Wait 1 interrupts the first crossing.

**110 · The Relay.** An early version accepted the same strip as 108. Moving the right pad one cell farther and using the heavier jumpers makes the second push matter. A mica notch makes the first route 14 edges long, so the 12-edge crossing through both jumpers wins outright when it forms. The first pulse leaves on beat 7. Give ↖ misses the full capacitor the first time and refills it on beat 12. On beat 13 the shorter route appears. The upper coil fires on beat 21 and the second pulse leaves through the same left pad. The lower coil fires on beat 33. Change the five-beat wait to four and the jumpers overshoot. Wait six and the right jumper stops short.

### Short programs

An earlier search tried the empty strip and the original 64 single glyphs in each of the ten Orchard designs for up to 180 simulated seconds. Only 101 and 107 produced escapes. Some runs were still moving at the cutoff. For the wider search across fifty rooms, see the [Spark audit in play order](04n-room-scores.md#spark-audit--play-numbers-101150).

In 107, try a single **Push Heavy Nearby**. On beat 4 it selects the fixed mica at (5, 4). The right jumper stays under its pad. On beat 9 the left jumper slides past its own pad, safely behind the pulse. The coil fires on beat 16. Without Heavy, beat 4 pushes the right jumper again. The pulse reaches the gap on beat 12 and vanishes. The one-slot solution depends on the difference between physical weight and electrical contact.

For each new room, the next search tried all 1,110 nonempty strips of one to three slots made from Push and Pull aimed left, right or Nearby, Give Nearby and Wait 1–3. It stopped each attempt after 1,800 steps. An unfinished run at that point may still escape.

| Room | Escapes within 15 seconds | Still running at 15 seconds |
|---|---:|---:|
| 106 | 6 | 0 |
| 107 | 54 | 118 |
| 108 | 0 | 92 |
| 109 | 26 | 0 |
| 110 | 0 | 114 |

A second search in 110 used only Push ←, Push →, Give Nearby and Wait 1–3. Each strip included both pushes and Give. Of 108 four-slot and 1,230 five-slot strips, none escaped. Of 11,340 six-slot strips, 60 escaped. Every attempt in this second search finished within 1,800 steps. Other reaches, Heavy and Pull remain available in the editor, so this does not establish a minimum.
