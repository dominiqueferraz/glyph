# 04Q · The Electric Reef

[The Glass Desert](04r-glass-desert.md) · [Campaign order](04o-campaign-order.md) · [Flow and route tests](../test/electric_reef_test.dart)

**Spark · designs 131–140.** The tables use play numbers. The [Spark key](solutions.md#spark) gives both numbers and spells out every reach. Each room has six slots, one Escape star and a fewest-glyphs record. These rooms use the existing Pick up action to drain wet contacts. Take still draws charge.

The [Exchange](04s-drowned-exchange.md) reuses these thresholds. Its guided contacts respond to fill or dissolution instead of salt conductivity.

## Follow the water

A contact conducts when it holds **at least 2/8 of a cell of water** and its dissolved salt reaches **at least 25% of saturation**. Both thresholds are inclusive. The gold rim marks a conducting pad. Blue fill shows water, the white diamond shows salt and arrows show flow. Hold a pad to inspect both readings.

A full tank starts with eight eighths of brine at 50% saturation. Each beat moves up to one eighth with its share of dissolved salt. Grates pass drips without storing them. Blind pads retain water. A through pad passes water above its first two eighths down on the next beat. A wick draws brine up and retains the same amount before feeding another wick. A draining pad empties into the pad below. Tanks and grates insulate.

Flow advances before the travelling pulse checks its next edge. Then Nib casts and the capacitor can launch. Pick up removes up to a quarter cell, subject to the usual half-cell cargo limit. That water and salt travel with Nib. Draining behind the pulse can stop a second charge from going to the same coil. Draining ahead can lose the pulse.

## Playtest key

Give and Take use Nearby. Each comma separates slots. Wait counts beats.

**Route shorthand.** Give selects Chargeable and Take selects Charged. Push and Pull use Loose unless the strip names a different target. Pick up always uses Loose. Choose each property explicitly as shown in the [full solutions](solutions.md).

| Room | Decision | Verified strip |
|---|---|---|
| 118 Sea Fan | Carry charge from the left into the empty store before moving the jumper. One drip passes through the grate and the other tank floods the vented shell. | Take ↙, Give ↘, Push → |
| 113 Twin Pools | Find the pad that retains a scoop and feeds the next square. | Push ↙ |
| 124 Reef Crest | Let the wick fill and catch the bent reed. | Wait 3, Wait 1, Push Loose + Electrically conductive Nearby |
| 122 Salt Lace | Compare two equally wet braids. Only the salty one carries the pulse. | Wait 3, Push Loose + Electrically conductive Nearby |
| 143 Ebb Line | Drain the braid after the pulse leaves it. Wait 2 instead and the crossing fails. | Push →, Wait 3, Pick up ←, Give |
| 145 Slack Water | Take the ceiling charge. Recoil from the left jumper brings the right one within reach. Both returns cross the wet pad. | Take ↗, Push ←, Push ←, Push →, Wait 2, Give ↘ |
| 137 Backwash | Drain the near branch after the first crossing. | Push ←, Wait 3, Push →, Wait 3, Pick up ↙, Give |
| 147 Rain Fork | Intercept the draining pad before the second pulse takes the short path. | Push ←, Wait 3, Wait 1, Pick up →, Give |
| 133 The Rip Current | Watch brine restore the right branch above the solder. | Push →, Give |
| 144 Two Tides | Time the left jumper for the rising float. Charge the right reserve while the wick fills. | Wait 1, Push ←, Wait 1, Push →, Give ↘ |

In **Backwash**, the diagonal scoop lands on beat seven. Try Pick up ↓, Push ←, Wait 2, Push Heavy ↓, Push →, Give. Nib takes a scoop from the left square on beat ten and returns to the starting cell with the near branch dry. Push →, Wait 1, Push ←, Give makes the same return without carrying water. In **Two Tides**, the first pulse leaves the centre store on beat seven. It crosses the left jumper and travels through the upper seat to the lower coil. The second pulse starts under the right jumper and crosses the wick to reach the upper coil.
