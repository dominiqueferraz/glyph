# 04X · Lodestone · 201–250

[Standalone campaign](04g-campaign.md) · [Replay strips](../test/lodestone_routes.dart) · [Physics and Mastery checks](../test/lodestone_test.dart) · [Scores](04n-room-scores.md)

**Fifty rooms, 56 stars.** Play as Lodestone Nib throughout. Every room starts independently. An escape gives one star and records the fewest glyphs. The last two rooms have three more goals apiece. The [solution key](solutions.md#lodestone) spells out each strip in editor terms. Each run restores all batteries, magnets and one-shot contacts.

## What changes a crossing

**Spend a pulse.** Give fills a store, Take recovers what remains and Transfer moves the pulse between stores. Give needs Refillable, Take needs Pressurized and Transfer needs Pressurized on the left and Refillable on the right. Add a reach as in Gale. The route sketches abbreviate these properties. See [full inputs](solutions.md). Take and Give check adjacent cells. Nearby searches the surrounding square. A directed Transfer can straddle Nib. The violet meter reads 100 when full. A battery holds its pulse. A full white winding spends it over three seconds. A plus switch feeds copper ceiling windings.

**Read the walls.** Dark, faceted magnetite stays fixed and Heavy. Only the marked devices power a lift. Gale uses rounded pumice with small air pockets.

**Look for the bolts.** The two batteries in Waxwing hang from the ceiling. In Crown Fork the two rings attach to the sides of the central bank. A magnet can travel through a ring.

**Read the poles.** White arrows repel striped magnets. The double arrow covers the adjacent columns too. A copper ceiling draws plain iron and Nib up. Vertical fields reach four cells through rock. A magnet weighs 0.5 dry and 0.75 wet. The winding exerts 2.8 units of force against gravity of 4 per unit mass. That leaves 0.8 upward when dry and 0.2 downward when wet. Pick up the quarter measure to change the result.

**Read the pickup.** A striped magnet passing a violet ring upwards or a blue ring downwards trips it once. A stationary magnet cannot fire it. Contact requires speed of at least half a cell per second within 0.1 cell of alignment. The brake leaves 55% of the incoming vertical speed. The signal activates matching remote windings, or unlocks a pulse at a violet battery on the upstroke. A full relay lasts six seconds. The distributed signals and magnetic strengths are game rules. Hold a piece to inspect it.

This is a discrete induction model. The moving magnet supplies the signal and the relay supplies stored energy. It does not simulate continuous flux, a generator charging in proportion to speed, or a shared Spark wiring network. The original studies of a thawing conductive bridge, ceramic breakage and salt or brine switches are outside these layouts. The [Moon Foundry](hollow-cube-machines.md) takes up the generator, magnetic brake and induction furnace experiments in the Hollow Cube proposal.

## How the crossings build

Two Teeth starts with one pulse. Recover a second pulse before feeding the wide winding. Red Ends introduces a switch beyond Give’s reach. Featherweight and Across the Seam leave a dry route available while the other side asks for a scoop. In Iron Ballast both choices start wet. A single winding can cover a pair, but sharing a field does not equalise the mass of the pieces.

By Crown Fork, the inner magnet needs enough speed to trip a ring before the outer gate opens. Compare this with Falling Star, where the left ring responds only on the way down. Later a single ring can start two separate windings. In Clear Water the blue ring sits high enough that shoving the wet magnet past the lip no longer substitutes for a full ascent and return.

## Earlier replay comparison

The following figures describe the campaign before the new crossings. See [campaign order](04o-campaign-order.md) for the current room scores.

The [score tool](../tool/room_scores.dart) counts occupied slots, different effective actions and one point for waiting. The lowest demonstrated cost is C. V rewards distinct action and target combinations, exits, circuits and one rule acting at different places. Both depend on the strips tried. Neither measures human solve time.

| Form | Strips | Mean C | Mean V | Rooms with alternatives | Multi-exit rooms | C by page | Finale C |
|---|---:|---:|---:|---:|---:|---|---|
| Spark | 98 | 4.98 | 1.40 | 32 | 4 | 2.9, 3.1, 4.6, 6.8, 7.5 | 8, 7 |
| Gale | 93 | 6.88 | 1.66 | 30 | 5 | 4.1, 5.4, 7.6, 8.1, 9.2 | 11, 10 |
| Lodestone | 96 | 5.18 | 1.86 | 36 | 14 | 2.7, 3.7, 5.3, 6.3, 7.9 | 11, 9 |

The 95 replay families reach 64 exits. Rooms 201, 203, 205, 206, 210, 212, 215, 220, 221, 222, 230, 236, 240 and 250 each have two. In 209, 217 and 227 a four-cell circuit returns to the direct path. The last two detours reach an upper battery that the direct route leaves full.

Eight of the first ten rooms have distinct solutions, up from three. Five offer a choice of outlets. In that earlier layout, Red Ends at 204 used two glyphs between the short opening lifts. The first page averages 2.7 for complexity, just below Spark’s 2.9. The final page falls between Spark and Gale. The extra exits and circuits raise V even when a single diagonal still suffices.

| Form | Distinct solutions | Exits reached | Rooms with circuits | V by page |
|---|---:|---:|---:|---|
| Spark | 91 | 54 | 3 | 1.0, 1.3, 1.9, 1.1, 1.7 |
| Gale | 86 | 55 | 0 | 1.3, 1.4, 2.0, 1.6, 2.0 |
| Lodestone | 95 | 64 | 3 | 2.0, 1.9, 2.0, 1.7, 1.7 |

Nearby can transfer the whole pulse in 214. Drain the magnet as well to raise the pair. In 215, transfer to a winding and drain a magnet. In 216 a loaded magnet must be drained and the next lift needs a supply. Compare recovering from the first winding with taking the spare battery. Both programs use three of the four available slots.

## Reading the strips

G gives to Refillable, A takes from Pressurized and T transfers from Pressurized to Refillable. C picks up Loose and D drops. PA pushes and LA pulls with Loose or Heavy. PH and LH select Heavy. JH binds Heavy. A digit alone waits that many beats. The reaches are r →, l ←, u ↑, d ↓, q ↖, e ↗, z ↙, c ↘ and x Nearby. Read each strip left to right and repeat. A slash separates verified alternatives.

## 201–210 · The Compass Mines

| Room | Slots | Tested strips | Watch for |
|---|---:|---|---|
| 201 Through Stone | 1 | `Gc` / `Gz` | Open the right gallery with a pair or lift one magnet and drop on the left. |
| 202 Two Teeth | 2 | `Al Gd` / `Aq Gd` | Take from either full battery and feed the wide winding below Nib. |
| 203 Featherweight | 2 | `Cl Gz` / `Gc Cd` | Scoop from the left magnet to lift both stripes. The dry iron route turns down to the right. |
| 204 Red Ends | 3 | `Td` | Transfer down from the battery into the switch to lift both pieces of iron. |
| 205 Iron Ballast | 2 | `Cl Tq` / `Cr Tq` | Drain the chosen magnet and feed the switch diagonally through the rock. |
| 206 Across the Seam | 2 | `Cl Tz` / `Tc` | Transfer across Nib into the opposite winding. The left magnet also needs a scoop. |
| 207 The Wedge | 4 | `Au Cr Gc Ad` / `Td Cr Gc Ad` | Drain the near wedge and recover the pulse for the dry gate above the drop. Send the overhead charge straight down to the wide field, then reclaim it. |
| 208 Overhead | 3 | `Au Gd Cr` / `Tc Cr` | Lift the soaked gate by drawing from overhead or transferring across Nib. Both routes must remove water. |
| 209 Runout | 4 | `Cr Gc PHu` / `Cr Gc PHx` | The shaft turns downward beyond the wet gate. Push to circle the gate or go directly through. |
| 210 Twin Galleries | 4 | `Cl Ax Gz` / `Ax Gc Cr` | Scoop the wet magnet in the chosen pair. The two galleries draw from the same overhead battery. |

## 211–220 · The Ironwood

| Room | Slots | Tested strips | Watch for |
|---|---:|---|---|
| 211 Heartwood | 2 | `Cr Gu` / `Cl Gz` | Drain the near magnet. The ceiling switch lifts it alongside the plain iron. For the west exit, drain the single striped magnet and power its floor winding. |
| 212 Rain Seed | 2 | `Cl Td` / `Cr Td` | Drain one inner magnet. Transfer down from the bank to the buried wide winding. The rising magnet trips a ring to lift the outer pair. |
| 213 Full Shell | 2 | `Cl Tz` / `Cl Tx` | Drain the shell on the left while aiming across Nib from the bank on the right. Nearby feeds the switch instead. The ceiling pulls the drained shell up. |
| 214 Borrowed Lift | 3 | `Al Gu Cr` / `Tx Cr` | Transfer into the overhead switch or draw from the left bank. Scoop to lift the wet magnet beside the iron. |
| 215 Waxwing | 3 | `Au Cl Gz` / `Tc PAq` | The left pair needs a scoop. On the right, transfer to the winding and push against the upper bank. |
| 216 Two Mouths | 4 | `Cr Gc Cd Pl` / `Cr Gc Cd PHl` | Lighten the magnet, drain the braid on the right and push the granite left into the pit. |
| 217 Root Loop | 4 | `Ad Gz` / `Ax Gz PAx LAl` | The direct route draws from below. Circle right and up to draw from the second bank before returning to the start. |
| 218 Split Bark | 6 | `Al Gc Ad Cr` / `Al Gc Ae Cr` | Compare the spent winding with the upper reserve. Drain the final gate before the dogleg. |
| 219 The Graft | 4 | `Tz Cl Cd` | Drain the first slider so it trips the ring. Cross the relay gate and drain the braid beneath the far turn. |
| 220 Crown Fork | 4 | `Cl Gz Cd` / `Cr Gc Cu` | Lighten an inner magnet to open the outer gates. Drain the braid below on the left or above on the right. |

## 221–230 · Fault Lines

| Room | Slots | Tested strips | Watch for |
|---|---:|---|---|
| 221 Falling Star | 3 | `Cl Tu` / `Cr Tu` | Drain a magnet and transfer upward. The left contact fires on the fall and the right on the rise. |
| 222 Broken Ring | 3 | `Gz Cu` / `Gc Pr` | Climb through the left braid or push right to drive the magnet past the pickup. |
| 223 Backstroke | 2 | `Cr Tl` | Drain the wet magnet and transfer left. The blue contact waits for the return. |
| 224 Far Bank | 4 | `Cr Gc Tx` | The rising magnet charges a bank below. Transfer its pulse to the adjacent switch to lift the iron. |
| 225 Soft Landing | 6 | `Gz Au Gq` | Spend the relay bank at the copper switch. |
| 226 Breakaway | 6 | `Ax Cl Gz Aq D` / `Ax Cl Gz Aq` | One wide pulse covers a wet and dry pair at the far end. Keep both scoops or drop them. |
| 227 Old Footing | 6 | `Ad Gc Aq Cl Gz` / `Ax Gc Gz Cl PAr PHx` | Take the upper detour or go straight to the descent. The lower battery drives a wide paired lift. |
| 228 Narrow Window | 4 | `Gz Cr PAr` / `Gz Cr PHr` | Launch the magnet to the left. Use the shaft wall for recoil and drain the lower slider as the fall relay starts. |
| 229 Split Pulse | 6 | `Cr Gc Cd Au Gz` / `Cr Gc Cd Ad Gz` | Drain the trigger and the braid. Take from the relay bank overhead or recover a pulse from below for the return. |
| 230 The Fault | 6 | `Gz Cd` / `Cr Gc 1 PHr` | Descend left through the braid or climb right to push the granite into the pit. A short wait spaces the pushes. |

## 231–240 · Back through the Mines

| Room | Slots | Tested strips | Watch for |
|---|---:|---|---|
| 231 Copper Twin | 4 | `PAr Ax Cr Gc` / `PAr Au Cr Gc` / `PAr Tx Cr` | Push the granite into the pit before lifting a dry and wet pair with one field. |
| 232 Blind Shaft | 6 | `Ar Cl Gz Au Gc` / `Ar Cl Gz Gc` / `Ar Cl PAx Au Ge` | The upper magnet crosses the ring on the way up. Use the induced bank or push against the passage and reach diagonally for the switch. |
| 233 Long Slide | 4 | `Al Gc Aq Gz` / `Td Gc Aq Gz` | The upper pickup also prepares a bank downstairs. One wide field lifts both lower sliders. Transfer straight down through Nib to drive the lift from the side. |
| 234 Heavy Rain | 6 | `Al Cr Gc Aq Gz Cd` / `Al Cr Gc Td Cd` | One signal lifts a pair upstairs. Drain the braid in the descent. Bridge the lower relay bank and the wide winding without carrying the pulse. |
| 235 The Empty Husk | 6 | `Cr Gc Aq Cl Gz` / `Cr Gc D Aq Cl Gz` | Carry or drop the first scoop after the double relay and leave space for the lower magnet. |
| 236 Switch Yard | 6 | `Gz Cl D` / `Gc Cr D` | Either wet magnet triggers both pairs of lifts. Drain three magnets on the chosen side by dropping water between scoops. |
| 237 Second Pass | 3 | `Cr Gc PAr` / `Cr Gc PHr` | Dry the launch magnet, then push across the pit while its return triggers the pair. |
| 238 False Floor | 4 | `Cl Gz D PAr` | Lift the upper magnet, descend on the left and cross the lower relay before pushing the granite. |
| 239 The Long Way Up | 6 | `Al Cr Gc Au Cl Gz` / `Al Cr Gd Au Cl Gz` | Pass the paired relay before the descent. The same upward Take finds power at different stops. Use the switch under Nib to pull the first magnet through the ring. |
| 240 Two Ways Home | 6 | `Cl Gz Cu D` / `Gc Cd D Cl Gz` | Drain the wet magnet before climbing through two braids, or descend past the right braid and refill the lower winding. |

## 241–250 · The Returning Sea

| Room | Slots | Tested strips | Watch for |
|---|---:|---|---|
| 241 Across the Pool | 4 | `PAl Ax Cl Gz` / `PAl Au Cl Gz` / `PAl Tx Cl` | Push the stone first. Lighten the magnet before it rises to open the far relay. |
| 242 Clear Water | 3 | `Ar Cl Gz` / `Tx Cl` | Drain the launch magnet. Its return through the high blue ring lifts the lower gate. Transfer to the switch before the scoop. The ceiling releases the magnet back through the blue ring. |
| 243 Warm Span | 3 | `Cd Tx` | Drain the right shaft. Transfer from the bank to the switch below the iron and climb out on the left. |
| 244 Flood Line | 4 | `Gz PAl LAz Ad` / `Gz 3 PAl Cl` | Recover charge below the first magnet after pulling against the stone. Alternatively, delay the push and scoop the wet gate. |
| 245 Salt Tongue | 6 | `Cd Cr Gc Aq D Gz` | Drain both braids and the wet magnet. Drop water between scoops. Reuse Give on the two upper gates and power the last one to the left. |
| 246 The Last Pin | 6 | `Al Cr Gc Aq Cl Gz` / `Al Cr Gc Aq Cl Gu` | The switch is across the shaft from the induced bank. Reach down to move the wet magnet directly or power the switch above. |
| 247 Ice Seat | 8 | `Ar Cl D Gz Au Cr Gc` / `Ar Cl Gz Au Cr Gc` | Compare carrying both scoops with dropping them after the paired upper gate. |
| 248 The Underpass | 8 | `Al Cr D Gc Au Cl Gz Cd` / `Td Cr D Gc Au Cl Gz Cd` | Drain the braid on the descent. Use the wide winding on the final wet and dry pair. Transfer across the starting square to the wide field before draining the first magnet. |
| 249 The Bell Rope | 8 | `Cl Tz D Ac Cx PAr Gz 2` / `Cl D Ax Cx Pr Gz` / `Cl Tz D Ac Cd PAr Gz 2` | The first pair shares a field. The lower magnet recharges a bank Nib has passed. |
| 250 The Last Anchor | 8 | `Gz Pl Cr Au Gc` / `PAr Cl Gc JHz Gz Cd 3 D` | Choose the left sand pit or the right braid before the first push. |

## Two four-star finishes

**249 · The Bell Rope.** The first ring charges the bank below the last crossing. The lower magnet rises through another ring and refills that bank. Aim Take ↘ to recover the pulse as Nib passes. The six-glyph escape uses Push Loose to avoid the wall. For Discovery, take the returning pulse from the bank after the lower pickup fires and leave empty-handed. For Mastery, power a winding by Transfer, take the returning pulse and leave with water. Compare the last scoop in the two longer strips.

**250 · The Last Anchor.** Five glyphs on the left earn Ingenuity and Discovery. To earn Mastery, brake the magnet, take the right exit and leave empty-handed. The stone starts beside the right pit. The eight-glyph route clears the braid, waits three beats and drops the load. The [omission checks](../test/lodestone_test.dart) remove each slot from both Mastery strips. Each deletion loses Mastery. This establishes dependence within those strips without claiming global minimality.
