# 04U · The Organ Cliffs

[Air rules](04t-seed-vault.md) · [Playtest audit](gale-review.md) · [Reference strips](../test/gale_routes.dart) · [Campaign order](04o-campaign-order.md)

The first three rooms reward precision. The [solution key](solutions.md#161170) lists the alternate strips alongside the main routes. Pipe Mouth and High Register each have four slots. Borrowed Breath gives you six slots. Empty the scoop before the second wet seed. In 162 and 163, aim along the lower row while Nib is still level with the tanks. Later rooms give more space for cargo, recovery and timing. Every room awards one Escape star and records the fewest glyphs.

## Verified routes

Read each strip from left to right and let it repeat. Arrows after Transfer point from the donor to the receiver.

**Route shorthand.** Give uses Refillable, Take uses Pressurized and Transfer uses Pressurized to Refillable. Push and Pull use Loose or Heavy unless the strip names a different target. Pick up always uses Loose. Choose each property explicitly as shown in the [full solutions](solutions.md).

| Room | Slots | Strip | What changes |
|---|---:|---|---|
| 161 Pipe Mouth | 4 | Transfer ←, Pick up ←, Take ↓, Give ← | Transfer across Nib to the first pipe. Drain the wet seed and reclaim air from below. Aim left at the raised vent under the waxed seed. |
| 162 Borrowed Breath | 6 | Transfer →, Pick up →, Drop, Take ↓, Give → | Recover air from the first pipe as you pass over it. The raised pipe feeds the seed under the rain. The lower vent diverts a diagonal Give. |
| 163 High Register | 4 | Transfer ←, Take ↑, Give ↙, Pick up ← | Aim through the wall, then draw from above. The dry seed in the middle can now absorb water. |
| 164 Echo Chamber | 3 | Give ←, Take ↓, Pick up ← | Feed each vent from the step below, then draw back air as Nib passes over it. Drain the wet seed at the top of the stairs. |
| 165 Counterflow | 3 | Take Nearby, Pick up ←, Give ↙ | Lift the waxed seed, recover the remaining air and drain the second seed. For the right exit, Take ↑, Pick up →, Give ↘ drains the nearer seed. |
| 166 Rain Organ | 4 | Take Nearby, Pick up ←, Give ↙, Drop | Scoop to the left before feeding the lower tank. Release the load for the descent. |
| 167 Upper Gallery | 4 | Transfer ↙, Take ↗, Pick up →, Give ↘ | Take air on the climb. On the lower return, Transfer must reach the supply before Take draws it away. |
| 168 Third Stop | 6 | Take Nearby, Pick up →, Give ↘, Drop | Three soaked seeds block the passage. Removing Drop stalls the run. |
| 169 Off Beat | 4 | Pick up ↓, Take ↑, Give ↘, Give ↙ | Drain the braid on the descent. Refill above the first seed and aim left at the vent on the return. |
| 170 Full Chorus | 4 | Pick up ←, Give ↙, Pick up ↓, Drop | Drain the seed and power its vent. Scoop both braids after the turn. For the top exit use Pick up →, Give ↘, Pick up ↑, Drop. Either set works in any order. |

## Checks

Run `bin/flutter test --no-pub test/gale_test.dart tool/gale_audit.dart tool/room_scores.dart -r expanded`. The reference tests check empty programs, conservation of air, both exits and the effect of removing Drop. The audit reports single glyphs, recurring strips and ordered pairs of air actions and Pick up. A forecast that runs out of time leaves the outcome open.
