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

Each comma separates slots. Arrows specify reach. Give uses Nearby unless an arrow follows it. The numbers after Wait are beats. These are [working examples](../test/star_programs.dart). Other programs can escape.

**Route shorthand.** Give selects Chargeable and Take selects Charged. Push and Pull use Loose unless the strip names a different target. Pick up always uses Loose. Choose each property explicitly as shown in the [full solutions](solutions.md).

| Room | What to watch | Repeating strip |
|---|---|---|
| 111 · First Contact | Wait for the hollow jumper. A single beat of waiting loses the pulse on beat 10. | Wait 3, Push ↙ |
| 112 · Crosswind | The wick fills the left branch first. Refill in flight for the later gust on the right. | Push ←, Wait 1, Push →, Give |
| 113 · Afterthought | An immediate push to the right loses the pulse on beat 7. | Pull →, Wait 1, Push ← |
| 114 · Shelter | Time the hollow jumper under the sheltered shoe or use the wind to complete the long return. | Wait 2, Push →, Push Nearby |
| 115 · False Twin | The mica sled on the left also responds to Push Loose. Select the conducting jumper on the right. | Push Loose + Electrically conductive Nearby, Push Loose →, Wait 3 |
| 116 · The Handoff | Pull the jumper into Nib’s old square. The first reed can open while the other still carries the pulse. | Wait 1, Pull → |
| 117 · In the Lee | Solder fixes the jumper as the lower shoe switches branches. The sheltered contact above it holds the longer route together. | Push →, Wait 3, Give |
| 118 · Round Again | Two jumpers start to the left of Nib. Circle through the lower shutter while the upper feed connects. | Push Heavy →, Push Heavy Nearby, Give Nearby |
| 119 · The Quiet Beat | Use one jumper for both circuits. Let the first pulse clear the salt stop before pushing the jumper across the floor. | Pull Loose →, Wait 3, Push Heavy Nearby, Push Loose →, Give ↘ |
| 120 · Eye of the Storm | Take the overhead charge and let the first gust pass to open the lower shutter first. | Take Charged ↗, Wait 3, Push →, Give ↘, Push ←, Give ↙ |

## A circuit in Round Again

Use **Push Loose ←, Push Heavy ←, Give Chargeable Nearby, Push Heavy Nearby, Push Loose ←, Push Heavy ↙**. While the upper shutter is still closed, Nib crosses the launch square, turns right and climbs back through the lower shutter. The short route skips that circuit.

## One jumper in The Quiet Beat

Pull the jumper towards Nib to keep it under the salt stop. The first pulse leaves the charged floor store on beat 6 and reaches the left coil on beat 11. Without the pause, the jumper moves out of contact during the crossing.

Push the jumper to the right and charge the other floor store. When the jumper reaches the far pad, the second pulse passes through both reeds between gusts. It reaches the upper coil on beat 37. Replacing Push Heavy Nearby with Pull Heavy ↑ also works.

## Two orders in the finale

The upper capacitor sits over the right jumper. Take its charge before moving the jumper. The two floor stores are separated by mica, so each needs its own Give. The right reed bends on beats 7–13 and the left on beats 14–4 across the end of the cycle.

With **Wait 3** after Take, the right jumper misses the first crossing. The left pulse launches on beat 14 and opens the lower shutter on 23. The right pulse then reaches the upper coil on 30. Shorten the wait by one beat and the right pulse launches too late to cross the reed.

For the upper shutter first, use **Take Charged ↗, Push Loose →, Give Chargeable ↘, Wait 1, Push Loose ←, Give Chargeable ↙**. The right pulse launches on beat 7 and opens the upper shutter on 14. The left pulse opens the lower shutter on 23.
