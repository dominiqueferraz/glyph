# 04T · The Seed Vault

[Campaign](04g-campaign.md#gale--151200) · [Playtest audit](gale-review.md) · [Reference strips](../test/gale_routes.dart) · [Simulation checks](../test/gale_test.dart)

## Where the air goes

Draw a vertical wave for **Give**, a valley for **Take** or a horizontal wave for **Transfer**. Give needs Refillable, Take needs Pressurized and Transfer needs Pressurized on the left and Refillable on the right. Add a reach. The route sketches abbreviate these properties. Pick up always uses Loose. See [full inputs](solutions.md).

- **Give** sends air from Nib to the nearest eligible tank in reach. An open vent blows immediately. A capped tank holds the air.
- **Take** draws the unspent air into Nib. Emptying a live vent cuts the jet. Air already blown away is gone.
- **Transfer** moves air between two different tanks without using Nib’s reserve. The arrow points from source to receiver. They can straddle Nib or both lie ahead within the three-cell span. Nearby searches the surrounding 3×3 square.

The wind meter shows how much air Nib holds, from 0 to 100. The inspector shows the same percentage for Nib and each tank. The pumice walls stay fixed.

Only the amount that fits moves. A full vent runs for three seconds. A half charge produces the same thrust for half as long. The first solid above the vent catches the jet and shelters the space above it. Falling drops pass through. A dry seed weighs 0.5 and rises. A porous seed can hold 0.25 of water, enough to keep it down. Pick up that water to lighten the seed and give Nib ballast. Wax keeps a seed dry.

## Playing the rooms

Read each row as a repeating strip. The [Gale solution key](solutions.md#gale) includes alternative escapes from the star tests. Rooms 151 and 153 have a single slot. Rooms 152 and 154–156 have two, 157–158 have three, and 159–160 have four. Each awards one Escape star and records the fewest glyphs. A recess above and to the left of the waxed seed gives Twin Lift a wider lower bend. The second drop lies beyond the seed. In Split Sky, both outer shafts lead down to exits. Either exit counts.

| Room | Try | What to watch |
|---|---|---|
| 151 First Breath | Give ↘ | Compare Give ↙ under the stone. Only the dry seed rises. |
| 152 Air Pocket | Take ↗, Give ← | Draw from the two caps overhead as Nib moves left. The first Give misses. The next fills the vent. |
| 153 Cross Draft | Transfer → | Send air across Nib to the vent under the seed. The vent below Nib stays empty. |
| 154 Wet Husk | Pick up →, Give ↘ | The seed rises with its water in Nib’s hands. |
| 155 Short Gust | Transfer ↙, Pick up ← | Rise into the bend. When Nib lines up between the cap and the vent, the same beat starts the jet and drains the seed. |
| 156 Seed Exchange | Take ↓, Give ↙ | Recover what remains under Nib. |
| 157 Ballast Return | Pick up →, Take ↖, Give ↙ | Drain the seed over the active vent. Take air from the capped tank on the bend, then carry the scoop down to the lower crossing. Alternatively, Take ↓ at the base of the shaft supplies the same vent. |
| 158 Catch the Gust | Take ↓, Pick up →, Give ↘ | Rescue a partial charge before draining the husk. |
| 159 Twin Lift | Transfer ↘, Take ↓, Give ↙ | The gap beside the upper vent gives Nib room to turn. Lift the porous seed before it soaks. Take the lower supply on the bend and lift the waxed twin on the way back. |
| 160 Split Sky | Take Nearby, Give ↙, Pick up ← | Drain one seed on the left. On the right, drain two with Take ↑, Give ↘, Pick up →, Take ↓. Reuse the supply for both lifts. |

Run `bin/flutter test --no-pub test/gale_test.dart tool/gale_audit.dart -r expanded` to check the routes, the air budget and the one-slot search. A forecast that runs out of time leaves the outcome open.
