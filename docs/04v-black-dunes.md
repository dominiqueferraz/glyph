# 04V · The Black Dunes

[Air rules](04t-seed-vault.md) · [Replay audit](gale-review.md) · [Reference strips](../test/gale_routes.dart) · [Simulation checks](../test/gale_test.dart)

## Sand and air

In Sand Lift the dune starts at 0.96. Each scoop removes 0.25. After one scoop the pile weighs 0.71 and stays down. After two it weighs 0.46 and rises in the jet. Take back air as Nib crosses the first vent. The waxed seed ahead needs a second lift.

Dropping the sand frees the scoop but leaves the waxed gate closed without air. In Dry Bank, sand and water also compete for the same cargo space. In the turning passages, the next vent lies in the opposite direction. Look at where Nib will be when a slot repeats.

## Verified routes

See the [tested alternatives](solutions.md#171180) for the same rooms in play order.

Every room awards one Escape star and records fewest glyphs. In Dune Divide either lower exit counts.

**Route shorthand.** Give uses Refillable, Take uses Pressurized and Transfer uses Pressurized to Refillable. Push and Pull use Loose or Heavy unless the strip names a different target. Pick up always uses Loose. Choose each property explicitly as shown in the [full solutions](solutions.md).

| Room | Slots | Repeating strip | What to watch |
|---|---:|---|---|
| 171 Sand Lift | 3 | Pick up →, Give ↘, Take ↓ | Lighten the dune. Recover air underfoot or use the capped tank with Pick up →, Give ↘, Take ↑. |
| 172 Stone Skip | 3 | Push →, Wait 2, Pick up → | The stone falls into the pit. Try replacing the pause and scoop with Pick up →, Drop. |
| 173 Dust Line | 4 | Pick up ←, Transfer ↙, Drop | The diagonal reaches both pairs of tanks. Release sand before taking water from the seed. |
| 174 Wind Stair | 6 | Pick up →, Drop, Take Nearby, Give ↙, Pick up ← | Cross the dune, clear the scoop and drain the seed on the return. |
| 175 Stone Sieve | 6 | Push ←, Pick up ←, Drop, Take Nearby, Give ↙ | Tip the stone into the pit and drain and lift the wet seed beyond it. Another route uses Pick up ←, Give ↙, Push Heavy ←, Drop, Take Nearby. |
| 176 Dry Bank | 6 | Pick up ↓, Drop, Take Nearby, Pick up →, Give ↘ | Drain the braid and empty the scoop between sand and water. For a directed refill use Pick up ↓, Drop, Take ↑, Pick up →, Give ↘, Take ↓. |
| 177 Reverse Drift | 6 | Pick up ←, Drop, Take Nearby, Give ↘, Pick up → | Switch from sand to water on the return. For a direct transfer try Pick up ←, Transfer ↙, Drop, Take ↑, Pick up →, Give ↘. |
| 178 Sandglass | 6 | Pick up ←, Drop, Take Nearby, Pick up →, Give ↘ | Empty the scoop after the falling sand. Aim right at the soaked seed below. Transfer Nearby from the floor tank can replace Take and Give. |
| 179 Brake Dust | 6 | Push →, Pick up →, Give ↘, Drop | Watch the stone fall after the first seed lifts. Compare Push Heavy →, Pick up →, Give ↘, Take ↓, Drop. |
| 180 Dune Divide | 6 | Pick up ←, Drop, Take ↑, Pick up ↓, Give ↘, Pick up → | Turn left and drain the braid on the descent. For the right route try Pick up →, Give ↘, Drop, Pick up ↓, Take ↑, Give ↙. |
