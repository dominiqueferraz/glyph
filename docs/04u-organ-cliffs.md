# 04U · The Organ Cliffs

[Air rules](04t-seed-vault.md) · [Playtest audit](gale-review.md) · [Reference strips](../test/gale_routes.dart) · [Campaign order](04o-campaign-order.md)

The first three rooms reward precision. The [solution key](solutions.md#161170) lists the alternate strips alongside the main routes. Pipe Mouth and Borrowed Breath have two slots each. High Register has one. In 162 and 163, aim along the lower row while Nib is still level with the tanks. Later rooms give more space for cargo, recovery and timing. Every room awards one Escape star and records the fewest glyphs.

## Verified routes

Read each strip from left to right and let it repeat. Arrows after Transfer point from the donor to the receiver.

**Route shorthand.** Give uses Refillable, Take uses Pressurized and Transfer uses Pressurized to Refillable. Push and Pull use Loose or Heavy unless the strip names a different target. Pick up always uses Loose. Choose each property explicitly as shown in the [full solutions](solutions.md).

| Room | Slots | Strip | What changes |
|---|---:|---|---|
| 161 Pipe Mouth | 2 | Pick up →, Transfer ↘ | Drain the seed and send air across Nib. A separate one-slot escape uses Pull with Loose + Wet and Nearby. |
| 162 Borrowed Breath | 2 | Transfer →, Pick up → | Send air along the floor before the vent runs dry. Drain the wet seed as it comes within reach. |
| 163 High Register | 1 | Transfer ← | A capped supply and a vent sit beyond a wall. The receiver is three cells away. |
| 164 Echo Chamber | 2 | Take Nearby, Give ↘ | Reuse the pair across three lifts. Look for the extra supply above the passage. |
| 165 Counterflow | 3 | Take Nearby, Pick up ←, Give ↙ | Lift the waxed seed, recover the remaining air and drain the second seed. |
| 166 Rain Organ | 4 | Transfer ←, Take ↑, Give ↙, Pick up ← | Transfer left before the rain. Pick up water from the second seed. |
| 167 Upper Gallery | 4 | Transfer ↙, Take ↗, Pick up →, Give ↘ | Take air on the climb. On the lower return, Transfer must reach the supply before Take draws it away. |
| 168 Third Stop | 6 | Take Nearby, Pick up →, Give ↘, Drop | Three soaked seeds block the passage. Removing Drop stalls the run. |
| 169 Off Beat | 4 | Pick up ↑, Take Nearby, Give ↙ | Scoop upwards to open the braid. Refill between the waxed seeds. |
| 170 Full Chorus | 4 | Take ↑, Give ↙, Pick up ← | Escape left via three lifts. To exit right use Take Nearby, Give ↘, Pick up →, Drop. All three seeds on the right need draining. |

## Checks

Run `bin/flutter test --no-pub test/gale_test.dart tool/gale_audit.dart tool/room_scores.dart -r expanded`. The reference tests check empty programs, conservation of air, both exits and the effect of removing Drop. The audit reports single glyphs, recurring strips and ordered pairs of air actions and Pick up. A forecast that runs out of time leaves the outcome open.
