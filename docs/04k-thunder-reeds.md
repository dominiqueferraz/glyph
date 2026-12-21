# 04K · The Thunder Reeds

[Five forms of Nib](04g-campaign.md#spark--101150) · [The Copper Orchard](04j-spark-trials.md) · [Replay tests](../test/thunder_reeds_test.dart)

**Spark · rooms 111–120.** Each room has six slots, an Escape star and a fewest-glyphs record. In 115, 118 and 120, [two extra stars](04c-stars.md) reward alternative solutions. Tap either square of a reed before release to watch one wind cycle. The preview leaves the jumper, capacitor and program untouched. Hold a square to inspect it. Pause or slow playback to trace a pulse.

These are design numbers. The bonus rooms appear at 110 False Twin, 114 Round Again and 146 Eye of the Storm in [play order](04o-campaign-order.md#spark).

## What changes

A gust bends an anchored reed sideways. Its copper shoe leaves one socket before touching the next. Both sockets have top and bottom pads. A seated shoe conducts vertically. A moving shoe carries no current. The stem and the vent sit behind the circuit.

The wind repeats every 16 beats (3.2 seconds). Each reed takes one beat to move between seats. A mica hood keeps a sheltered reed upright. The green streaks show the gust direction. The [grid](../lib/room_catalog.dart) pairs a rest square `r` with a bent square `R` on its left or right. Each pair has a local vent with a fixed schedule. The gusts are listed in reading order of the rest squares. They affect the reeds alone.

The [same contact check](../lib/spark.dart) drives the route, the inspector and each pulse crossing. Take withdraws a stored charge before launch. Give refills an empty capacitor. After the strip acts, the capacitor launches automatically along the shortest available route. The pulse attempts one edge per beat and keeps its original route. A broken edge ahead costs the charge. A broken edge behind is safe. A coil can consume another pulse after its shutter opens.

- **Flexible** identifies a reed. The Gust reading shows a blocked vent or the wind schedule. Contact reports touching or separated pads. The coil reports the position of its shutter.
- **Bridging** means both vertical pads touch conductors. Follow the gold route to check whether that bridge leads to a coil.
- A mica sled (`V`) and a jumper (`J`) are both Loose and Heavy. Only the jumper conducts. The sled carries diagonal mica stripes. Reach and the Heavy filter work as in the Orchard.

## Ten escapes

Each comma separates slots. Arrows specify reach, Give uses Nearby and the numbers after Wait are beats. These are [working examples](../test/star_programs.dart). Other programs can escape.

**Route shorthand.** Give selects Chargeable and Take selects Charged. Push and Pull use Loose unless the strip names a different target. Pick up always uses Loose. Choose each property explicitly as shown in the [full solutions](solutions.md).

| Room | What to watch | Repeating strip |
|---|---|---|
| 111 · First Contact | Give the jumper time to settle. Wait 2 instead loses contact on beat 7. | Push →, Wait 3 |
| 112 · Crosswind | The wick fills the left branch first. Refill in flight for the later gust on the right. | Push ←, Wait 1, Push →, Give |
| 113 · Afterthought | Pull the jumper back under the bent reed. An immediate pull loses the pulse on beat 12. | Wait 1, Pull ← |
| 114 · Shelter | Time the hollow jumper under the sheltered shoe or use the wind to complete the long return. | Push ←, Wait 2 |
| 115 · False Twin | The mica sled on the right attracts an unfiltered push. Select the conducting jumper or aim left with Push ←, Wait 3. | Push Loose + Electrically conductive Nearby, Wait 1, Wait 3 |
| 116 · The Handoff | Pull the jumper into Nib’s old square. The first reed can open while the other still carries the pulse. | Wait 1, Pull → |
| 117 · In the Lee | Solder fixes the jumper as the lower shoe switches branches. The sheltered contact above it holds the longer route together. | Push →, Wait 3, Give |
| 118 · Round Again | Seat both feeds before climbing. The side pocket on the right leaves room for a return. | Push ←, Push →, Give |
| 119 · The Quiet Beat | Two stores share the floor. The right route runs through two rest sockets. Let the gusts pass before the pulse needs those pads. | Push →, Wait 3, Push ←, Give |
| 120 · Eye of the Storm | Open the lower shutter first so Nib climbs during the second crossing. | Push ←, Push ←, Wait 3, Wait 2, Push →, Give |

## A circuit in Round Again

Append **Push Heavy Nearby, Push ←, Push Heavy ↙** to the three-slot strip. Nib first circles right and returns to the starting square with the lower shutter open. Nib climbs into the shutter square and turns right into the pocket. The upper shutter opens as Nib turns back. After revisiting the pocket and the right jumper’s old square, Nib returns to the start with both shutters open. The shorter strip skips the pocket.

## Two orders in the finale

The left branch takes ten edges and the right takes eight. Both cross the shoe on edges 5 and 6. The inspector numbers the initial pose as 1. Counting elapsed beats from release, the pads close on beats 4–11 of the first cycle. Launching on 5 is safe. Launching on 6 is too late.

The six-slot route fires the left coil on beat 14 and the right on 28. Replace Wait 2 with Wait 1 and both pulses go left. The shorter program **Push →, Wait 1, Push ←, Give** fires the right coil on 13 and the left on 30. The right jumper slides beyond its pad, leaving the left path for the second gust. Waiting for the lower shutter costs Nib time even though the program occupies fewer slots.
