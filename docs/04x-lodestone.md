# 04X · Lodestone · 201–250

[Standalone campaign](04g-campaign.md) · [Replay strips](../test/lodestone_routes.dart) · [Physics and Mastery checks](../test/lodestone_test.dart) · [Scores](04n-room-scores.md)

**Fifty rooms, 56 stars.** Play as Lodestone Nib throughout. Every room starts independently. An escape gives one star and records the fewest glyphs. The last two rooms have three more goals apiece. The [solution key](solutions.md#lodestone) spells out each strip in editor terms. Each run restores all batteries, magnets and one-shot contacts.

## What changes a crossing

**Spend a pulse.** Give fills a store, Take recovers what remains and Transfer moves the pulse between stores. Give needs Refillable, Take needs Pressurized and Transfer needs Pressurized on the left and Refillable on the right. Add a reach as in Gale. The route sketches abbreviate these properties. See [full inputs](solutions.md). Take and Give check adjacent cells. Nearby searches the surrounding square. A directed Transfer can straddle Nib. The violet meter reads 100 when full. A battery holds its pulse. A full white winding spends it over three seconds. A plus switch feeds copper ceiling windings.

**Read the poles.** White arrows repel striped magnets. The double arrow covers the adjacent columns too. A copper ceiling draws plain iron and Nib up. Vertical fields reach four cells through rock. A magnet weighs 0.5 dry and 0.75 wet. The winding exerts 2.8 units of force against gravity of 4 per unit mass. That leaves 0.8 upward when dry and 0.2 downward when wet. Pick up the quarter measure to change the result.

**Read the pickup.** A striped magnet passing a violet ring upwards or a blue ring downwards trips it once. A stationary magnet cannot fire it. Contact requires speed of at least half a cell per second within 0.1 cell of alignment. The brake leaves 55% of the incoming vertical speed. The signal activates matching remote windings, or unlocks a pulse at a violet battery on the upstroke. A full relay lasts six seconds. The distributed signals and magnetic strengths are game rules. Hold a piece to inspect it.

This is a discrete induction model. The moving magnet supplies the signal and the relay supplies stored energy. It does not simulate continuous flux, a generator charging in proportion to speed, or a shared Spark wiring network. The original studies of a thawing conductive bridge, ceramic breakage and salt or brine switches are outside these layouts. The [Moon Foundry](hollow-cube-machines.md) takes up the generator, magnetic brake and induction furnace experiments in the Hollow Cube proposal.

## How the crossings build

The six introductory rooms retain their original layouts. The other 44 combine the existing materials in new arrangements. Featherweight and Across the Seam leave a dry route available while the other side asks for a scoop. In Iron Ballast both choices start wet. A single winding can cover a pair, but sharing a field does not equalise the mass of the pieces.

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

Eight of the first ten rooms have distinct solutions, up from three. Five offer a choice of outlets. Red Ends at 204 uses two glyphs between the short opening lifts. The first page averages 2.7 for complexity, just below Spark’s 2.9. The final page falls between Spark and Gale. The extra exits and circuits raise V even when a single diagonal still suffices.

| Form | Distinct solutions | Exits reached | Rooms with circuits | V by page |
|---|---:|---:|---:|---|
| Spark | 91 | 54 | 3 | 1.0, 1.3, 1.9, 1.1, 1.7 |
| Gale | 86 | 55 | 0 | 1.3, 1.4, 2.0, 1.6, 2.0 |
| Lodestone | 95 | 64 | 3 | 2.0, 1.9, 2.0, 1.7, 1.7 |

Nearby can transfer the whole pulse in 214. Drain the magnet as well to raise the pair. In 215, transfer to a winding and drain a magnet. In 216 a loaded magnet must be drained and the next lift needs a supply. Compare recovering from the first winding with taking the spare battery. Both programs use three of the four available slots.

## Reading the strips

G gives to Refillable, A takes from Pressurized and T transfers from Pressurized to Refillable. C picks up Loose and D drops. PA pushes and LA pulls with Loose or Heavy. PH and LH select Heavy. A digit alone waits that many beats. The reaches are r →, l ←, u ↑, d ↓, q ↖, e ↗, z ↙, c ↘ and x Nearby. Read each strip left to right and repeat. A slash separates verified alternatives.

## 201–210 · The Compass Mines

| Room | Slots | Tested strips | Watch for |
|---|---:|---|---|
| 201 Through Stone | 1 | `Gc` / `Gz` | Open the right gallery with a pair or lift one magnet and drop on the left. |
| 202 Two Teeth | 2 | `Al Gc` / `Au Gc` / `Tx` | Use the rear bank, the upper bank or a direct transfer before the drop. |
| 203 Featherweight | 2 | `Cl Gz` / `Gc` | Scoop from the left magnet to lift both stripes. The dry iron route turns down to the right. |
| 204 Red Ends | 3 | `Al Gc` | The floor switch feeds both copper ceilings. |
| 205 Iron Ballast | 2 | `Cl Gz` / `Cr Gc` | Both inner pieces start wet. Drain the chosen side, then repel the left magnet or attract the right pair. |
| 206 Across the Seam | 2 | `Cl Tz` / `Tc` | Transfer across Nib into the opposite winding. The left magnet also needs a scoop. |
| 207 The Wedge | 4 | `Au Cr Gc Ad` | Drain the near wedge and recover the pulse for the dry gate above the drop. |
| 208 Overhead | 3 | `Au Gd Cr` / `Tc Cr` | Lift the soaked gate by drawing from overhead or transferring across Nib. Both routes must remove water. |
| 209 Runout | 4 | `Cr Gc` / `Cr Gc PHr PHx` | The shaft turns downward beyond the wet gate. Push to circle the gate or go directly through. |
| 210 Twin Galleries | 4 | `Cl Au Gz` / `Cr Tc` / `Au Gc Cr` | Raise the left pair together or transfer through the right gallery. Each side has one soaked magnet. |

## 211–220 · The Ironwood

| Room | Slots | Tested strips | Watch for |
|---|---:|---|---|
| 211 Heartwood | 2 | `Cr Gu` | Drain the near magnet. The ceiling switch lifts it alongside the plain iron. |
| 212 Rain Seed | 2 | `Cl Gz` / `Cr Gc` | Two wide fields cover two pairs. Choose which inner magnet to lighten before the fork. |
| 213 Full Shell | 2 | `Cl Tz` | Drain the shell on the left while aiming across Nib from the bank on the right. |
| 214 Borrowed Lift | 3 | `Ar Gu Cl` / `Tx Cl` | Transfer into the overhead switch or draw from the right bank. Scoop to lift the wet magnet beside the iron. |
| 215 Waxwing | 3 | `Au Cl Gz` / `Au Cr Gc` / `Tc Cr` | One winding covers the right pair. Transfer there directly or use the top reserve on either side. |
| 216 Two Mouths | 4 | `Cr Gc Ad` / `Cr Gc Au` | Recover from below or take the fresh pulse overhead before rounding the second elbow. |
| 217 Root Loop | 4 | `Ad Gc` / `Ax Gc PAx LAr` | Circle up to the spare battery or use the lower bank directly. Both paths descend beyond the gate. |
| 218 Split Bark | 6 | `Ar Gz Ad Cl` / `Ar Gz Aq Cl` | Compare the spent winding with the upper reserve. Drain the final gate before the dogleg. |
| 219 The Graft | 4 | `Tc Cr` / `Aq Gc Cr` | Drain the first slider so it can reach the pickup. |
| 220 Crown Fork | 4 | `Cl Au Gz` / `Cr Au Gc` | Drain one inner magnet so it can rise through its ring and lift the outside gates. |

## 221–230 · Fault Lines

| Room | Slots | Tested strips | Watch for |
|---|---:|---|---|
| 221 Falling Star | 3 | `Cl Gz` / `Cr Gc` | Dry the chosen side. The left relay waits for the fall and the right fires on the rise. |
| 222 Broken Ring | 3 | `Ad Gz` / `Ad Cr Gc` | The rising magnet releases a double gate on the left. The right has a separate wet slider. |
| 223 Backstroke | 2 | `Al Gc` | The upward pass leaves the blue contact armed. |
| 224 Far Bank | 4 | `Al Cr Gc Ad` / `Al Cr Gc Au` | Drain the first lift. A single rise in the middle raises both far magnets. |
| 225 Soft Landing | 6 | `Gc Au Ge` | Spend the relay bank at the copper switch. |
| 226 Breakaway | 6 | `Ar Cl Gz Aq D` / `Ar Cl Gz Aq` | One wide pulse covers a wet and dry pair at the far end. Keep both scoops or drop them. |
| 227 Old Footing | 6 | `Ad Gc Aq Cl Gz` / `Ax Gc Gz Cl PAr PHx` | Take the upper detour or go straight to the descent. The lower battery drives a wide paired lift. |
| 228 Narrow Window | 4 | `Al Gc Ae` / `Al Gc Ad` | The middle pair shares one signal. Recover a pulse or use the newly charged bank to clear the last gate. |
| 229 Split Pulse | 6 | `Al Gc Ad Cr` / `Al Gc Ae Cr` | The relay starts two windings together. Lighten the wet half before the last launch. |
| 230 The Fault | 6 | `Au Gz Cl` / `Au Gc Cr` / `Tz Cl` | Choose a downstroke, then drain the wet member of the paired relay gate. |

## 231–240 · Back through the Mines

| Room | Slots | Tested strips | Watch for |
|---|---:|---|---|
| 231 Copper Twin | 4 | `PAr Ax Cr Gc` / `PAr Au Cr Gc` / `PAr Tx Cr` | Push the granite into the pit before lifting a dry and wet pair with one field. |
| 232 Blind Shaft | 6 | `Al Cr Gc Au Gz` / `Al Cr Gc Gz` | Scoop before the first lift to reach the high ring. The signal prepares the lower bank. |
| 233 Long Slide | 4 | `Al Gc Aq Gz` | The upper pickup also prepares a bank downstairs. One wide field lifts both lower sliders. |
| 234 Heavy Rain | 6 | `Al Cr Gc Aq Gz Cd` | One signal lifts a pair upstairs. Drain the braid in the descent. |
| 235 The Empty Husk | 6 | `Cr Gc Aq Cl Gz` / `Cr Gc D Aq Cl Gz` | Carry or drop the first scoop after the double relay and leave space for the lower magnet. |
| 236 Switch Yard | 6 | `Au Gz Cl` / `Au Gc Cr` | Either wet magnet can trigger both pairs of far lifts. |
| 237 Second Pass | 3 | `Cr Gc PAr` / `Cr Gc PHr` | Dry the launch magnet, then push across the pit while its return triggers the pair. |
| 238 False Floor | 4 | `Gc Ad Cr` / `Gc Au Cr` | The middle pair shares a relay. Recover the first winding or spend the bank near the wet gate. |
| 239 The Long Way Up | 6 | `Al Cr Gc Au Cl Gz` | Pass the paired relay before the descent. The same upward Take finds power at different stops. |
| 240 Two Ways Home | 6 | `Au Cl Gz` / `Au Gc Cr` / `Tz Cl` | Choose a bank for the left pair or raise the right magnet into its ring to open the wet gate. |

## 241–250 · The Returning Sea

| Room | Slots | Tested strips | Watch for |
|---|---:|---|---|
| 241 Across the Pool | 4 | `PAr Ax Cr Gc` / `PAr Au Cr Gc` / `PAr Tx Cr` | Push the stone first. Lighten the magnet before it rises to open the far relay. |
| 242 Clear Water | 3 | `Al Cr Gc` | Drain the launch magnet. Its return through the high blue ring lifts the lower gate. |
| 243 Warm Span | 3 | `Cr Gc Ad` / `Cr Gc Au` | Power the middle slider from below or overhead. Its rise clears the last pair together. |
| 244 Flood Line | 4 | `Gc PAr Cr Ad` | Push the granite towards the sand pit. Recover power before the wet gate. |
| 245 Salt Tongue | 6 | `Al Cr Gc Ae D` / `Al Cr Gc Ae` | Keep space for a second scoop at the final wide winding. |
| 246 The Last Pin | 6 | `Al Cr Gc Aq Cl Gz` | The first rise lifts two magnets upstairs and supplies the lower bank. |
| 247 Ice Seat | 8 | `Al Cr D Gc Au Cl Gz` / `Al Cr Gc Au Cl Gz` | Compare carrying both scoops with dropping them after the paired upper gate. |
| 248 The Underpass | 8 | `Al Cr D Gc Au Cl Gz Cd` | Drain the braid on the descent. Use the wide winding on the final wet and dry pair. |
| 249 The Bell Rope | 8 | `Cl Tz D Ac Cx PAr Gz 2` / `Cl D Ax Cx Pr Gz` / `Cl Tz D Ac Cd PAr Gz 2` | The first pair shares a field. The lower magnet recharges a bank Nib has passed. |
| 250 The Last Anchor | 8 | `Gz Pl Cr Au Gc` / `PAr Cl Gc Au Gz Cd 3 D` | Choose the left sand pit or the right braid before the first push. |

## Two four-star finishes

**249 · The Bell Rope.** The first ring charges the bank below the last crossing. The lower magnet rises through another ring and refills that bank. Aim Take ↘ to recover the pulse as Nib passes. The six-glyph escape uses Push Loose to avoid the wall. For Discovery, finish fully charged and empty-handed. For Mastery, power a winding by Transfer and leave fully charged with water. Compare the last scoop in the two longer strips.

**250 · The Last Anchor.** Five glyphs on the left earn Ingenuity and Discovery. To earn Mastery, brake the magnet, take the right exit and leave empty-handed. The stone starts beside the right pit. The eight-glyph route clears the braid, waits three beats and drops the load. The [omission checks](../test/lodestone_test.dart) remove each slot from both Mastery strips. Each deletion loses Mastery. This establishes dependence within those strips without claiming global minimality.
