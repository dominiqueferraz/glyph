# 04X · Lodestone · 201–250

[Standalone campaign](04g-campaign.md) · [Replay strips](../test/lodestone_routes.dart) · [Physics and Mastery checks](../test/lodestone_test.dart) · [Scores](04n-room-scores.md)

**Fifty rooms, 56 stars.** Play as Lodestone Nib throughout. Every room starts independently. An escape gives one star and records the fewest glyphs. The last two rooms have three more goals apiece. The [solution key](solutions.md#lodestone) spells out each strip in editor terms. Each run restores all batteries, magnets and one-shot contacts.

## What changes a crossing

**Spend a pulse.** Give fills a store, Take recovers what remains and Transfer moves the pulse between stores. Give needs Refillable, Take needs Pressurized and Transfer needs Pressurized on the left and Refillable on the right. Add a reach as in Gale. The route sketches abbreviate these properties. See [full inputs](solutions.md). Take and Give check adjacent cells. Nearby searches the surrounding square. A directed Transfer can straddle Nib. The violet meter reads 100 when full. A battery holds its pulse. A full white winding spends it over three seconds. A plus switch feeds copper ceiling windings.

**Read the poles.** White arrows repel striped magnets. The double arrow covers the adjacent columns too. A copper ceiling draws plain iron and Nib up. Vertical fields reach four cells through rock. A magnet weighs 0.5 dry and 0.75 wet. The winding exerts 2.8 units of force against gravity of 4 per unit mass. That leaves 0.8 upward when dry and 0.2 downward when wet. Pick up the quarter measure to change the result.

**Read the pickup.** A striped magnet passing a violet ring upwards or a blue ring downwards trips it once. A stationary magnet cannot fire it. Contact requires speed of at least half a cell per second within 0.1 cell of alignment. The brake leaves 55% of the incoming vertical speed. The signal activates matching remote windings, or unlocks a pulse at a violet battery on the upstroke. A full relay lasts six seconds. The distributed signals and magnetic strengths are game rules. Hold a piece to inspect it.

This is a discrete induction model. The moving magnet supplies the signal and the relay supplies stored energy. It does not simulate continuous flux, a generator charging in proportion to speed, or a shared Spark wiring network. The original studies of a thawing conductive bridge, ceramic breakage and salt or brine switches are outside these layouts. The [Moon Foundry](hollow-cube-machines.md) takes up the generator, magnetic brake and induction furnace experiments in the Hollow Cube proposal.

## Replay comparison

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

Nearby can transfer the whole pulse in 214. In 215, transfer to a winding and drain a magnet. In 216 a loaded magnet must be drained and the next lift needs a supply. Compare recovering from the first winding with taking the spare battery. Both programs use three of the four available slots.

## Reading the strips

G gives to Refillable, A takes from Pressurized and T transfers from Pressurized to Refillable. C picks up Loose and D drops. PA pushes and LA pulls with Loose or Heavy. PH and LH select Heavy. A digit alone waits that many beats. The reaches are r →, l ←, u ↑, d ↓, q ↖, e ↗, z ↙, c ↘ and x Nearby. Read each strip left to right and repeat. A slash separates verified alternatives.

## 201–210 · The Compass Mines

| Room | Slots | Tested strips | Watch for |
|---|---:|---|---|
| 201 Through Stone | 1 | `Gc` / `Gz` | Open the right gallery with a pair or lift one magnet and drop on the left. |
| 202 Two Teeth | 2 | `Al Gc` / `Au Gc` / `Tx` | Use the rear bank, the upper bank or a direct transfer before the drop. |
| 203 Featherweight | 1 | `Gz` / `Gc` | Repel the pair on the left or pull iron up to reach the right shaft. |
| 204 Red Ends | 3 | `Al Gc` | The floor switch feeds both copper ceilings. |
| 205 Iron Ballast | 2 | `Cl Gz` / `Gc` | Drain the left magnet or power the copper ceiling over the iron. |
| 206 Across the Seam | 1 | `Tz` / `Tc` | Aim across Nib from the opposite bank to pick a gallery. |
| 207 The Wedge | 3 | `Au Gc Ad` | Recover the first pulse to open the gate above the drop. |
| 208 Overhead | 2 | `Au Gd` / `Tc` | Compare two exchanges with a single Transfer before the descent. |
| 209 Runout | 4 | `Cr Gc` / `Cr Gc PHr PHx` | Drain the slider. Push to circle the rising gate or cross directly. |
| 210 Twin Galleries | 4 | `Au Gz` / `Tz` / `Au Gc` | Choose which side to raise. |

## 211–220 · The Ironwood

| Room | Slots | Tested strips | Watch for |
|---|---:|---|---|
| 211 Heartwood | 2 | `Gu` | Power the plus above Nib. |
| 212 Rain Seed | 2 | `Cl Gz` / `Cr Gc` | Scoop on the side you want to open. The right path drops. |
| 213 Full Shell | 1 | `Tz` | The bank sits behind Nib on the right. |
| 214 Borrowed Lift | 2 | `Ar Gq` / `Tx` | Try the nearby shortcut to the switch. |
| 215 Waxwing | 3 | `Au Cl Gz` / `Au Cr Gc` / `Tc Cr` | Take from overhead to open either side or transfer into the right winding. |
| 216 Two Mouths | 4 | `Cr Gc Ad` / `Cr Gc Au` | Recover below or take a fresh pulse overhead. |
| 217 Root Loop | 4 | `Ad Gc` / `Ax Gc PAx LAr` | Draw from below or push and pull around the left pocket to tap the upper battery. |
| 218 Split Bark | 6 | `Ar Gz Ad Cl` / `Ar Gz Aq Cl` | Compare the spent winding with the upper reserve. |
| 219 The Graft | 4 | `Tc Cr` / `Aq Gc Cr` | Drain the first slider so it can reach the pickup. |
| 220 Crown Fork | 4 | `Au Gz` / `Au Gc` / `Tz` | Aim at the wide winding on the chosen side. |

## 221–230 · Fault Lines

| Room | Slots | Tested strips | Watch for |
|---|---:|---|---|
| 221 Falling Star | 3 | `Gz` / `Gc` | The left relay waits for the fall. The right fires on the rise. |
| 222 Broken Ring | 3 | `Ad Gz` / `Ad Cr Gc` | Trigger the left relay or drain the wet magnet on the right. |
| 223 Backstroke | 2 | `Al Gc` | The upward pass leaves the blue contact armed. |
| 224 Far Bank | 4 | `Al Cr Gc Ad` / `Al Cr Gc Au` | Use the middle magnet to open the last gate. |
| 225 Soft Landing | 6 | `Gc Au Ge` | Spend the relay bank at the copper switch. |
| 226 Breakaway | 6 | `Ar Cl Gz Aq D` / `Ar Cl Gz Aq` | Compare carrying both scoops with dropping them. |
| 227 Old Footing | 6 | `Ad Gc Aq Cl Gz` / `Ax Gc Gz Cl PAr PHx` | Circle up to a spare battery or go straight to the descent. Use the relay bank below. |
| 228 Narrow Window | 4 | `Al Gc Ae` / `Al Gc Ad` | Pass the third gate with recovered or stored power. |
| 229 Split Pulse | 6 | `Al Gc Ad Cr` / `Al Gc Ae Cr` | Lighten the relay load before the last launch. |
| 230 The Fault | 6 | `Au Gz Cl` / `Au Gc Cr` / `Tz Cl` | Choose a downstroke and drain its far gate. |

## 231–240 · Back through the Mines

| Room | Slots | Tested strips | Watch for |
|---|---:|---|---|
| 231 Copper Twin | 4 | `PAr Ax Cr Gc` / `PAr Au Cr Gc` / `PAr Tx Cr` | Push the granite into the pit before lifting the wet magnet. |
| 232 Blind Shaft | 4 | `Al Gc Au Gz` / `Al Gc Gz` | Reach the deeper ring before descending. |
| 233 Long Slide | 4 | `Al Gc Aq Gz` | The upper pickup also prepares a bank downstairs. |
| 234 Heavy Rain | 6 | `Al Cr Gc Aq Gz Cd` | Drain the braid between the two passages. |
| 235 The Empty Husk | 6 | `Cr Gc Aq Cl Gz` / `Cr Gc D Aq Cl Gz` | Keep or discard the first scoop on the way down. |
| 236 Switch Yard | 6 | `Au Gz Cl` / `Au Gc Cr` | Either wet magnet can trip the two far lifts. |
| 237 Second Pass | 3 | `Gc PAr` / `Gc PHr` | Push across the pit while the slider returns. |
| 238 False Floor | 4 | `Gc Ad Cr` / `Gc Au Cr` | Recover the first winding or spend the bank near the last gate. |
| 239 The Long Way Up | 6 | `Al Cr Gc Au Cl Gz` | The same upward Take finds power at different stops. |
| 240 Two Ways Home | 6 | `Au Cl Gz` / `Au Gc Cr` / `Tz Cl` | The two sides use different sources. |

## 241–250 · The Returning Sea

| Room | Slots | Tested strips | Watch for |
|---|---:|---|---|
| 241 Across the Pool | 3 | `PAr Ax Gc` / `PAr Au Gc` / `PAr Tx` | Push first, then try transferring directly. |
| 242 Clear Water | 3 | `Al Gc` | Follow the delayed lift down to the lower exit. |
| 243 Warm Span | 3 | `Cr Gc Ad` / `Cr Gc Au` | Power the middle slider from below or overhead. |
| 244 Flood Line | 4 | `Gc PAr Cr Ad` | Recover power while passing the stone. |
| 245 Salt Tongue | 6 | `Al Cr Gc Ae D` / `Al Cr Gc Ae` | A second wet magnet tests remaining scoop space. |
| 246 The Last Pin | 6 | `Al Cr Gc Aq Cl Gz` | The first rise supplies both floors. |
| 247 Ice Seat | 8 | `Al Cr D Gc Au Cl Gz` / `Al Cr Gc Au Cl Gz` | Compare carrying both scoops with dropping them. |
| 248 The Underpass | 8 | `Al Cr D Gc Au Cl Gz Cd` | Drain the braid before the two lower gates. |
| 249 The Bell Rope | 8 | `Cl Tz D Ac Cx PAr Gz 2` / `Cl D Ax Cx Pr Gz` / `Cl Tz D Ac Cd PAr Gz 2` | The lower magnet can recharge a bank that Nib has already passed. |
| 250 The Last Anchor | 8 | `Gz Pl Cr Au Gc` / `PAr Cl Gc Au Gz Cd 3 D` | Choose a descent before the first push. |

## Two four-star finishes

**249 · The Bell Rope.** The first ring charges the bank below the last crossing. The lower magnet rises through another ring and refills that bank. Aim Take ↘ to recover the pulse as Nib passes. The six-glyph escape uses Push Loose to avoid the wall. For Discovery, finish fully charged and empty-handed. For Mastery, power a winding by Transfer and leave fully charged with water. Compare the last scoop in the two longer strips.

**250 · The Last Anchor.** Five glyphs on the left earn Ingenuity and Discovery. To earn Mastery, brake the magnet, take the right exit and leave empty-handed. The stone starts beside the right pit. The eight-glyph route clears the braid, waits three beats and drops the load. The [omission checks](../test/lodestone_test.dart) remove each slot from both Mastery strips. Each deletion loses Mastery. This establishes dependence within those strips without claiming global minimality.
