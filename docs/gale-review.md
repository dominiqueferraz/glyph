# Gale playtest audit · 151–200

[The Seed Vault](04t-seed-vault.md) · [The Organ Cliffs](04u-organ-cliffs.md) · [The Black Dunes](04v-black-dunes.md) · [The High Vents and The Storm Canopy](04w-gale-finale.md)

The redesigned routes are in the [current solution key](solutions.md#gale). The [Gale tests](../test/gale_test.dart) check all 50 empty strips, reference escapes, and air conservation. In Pipe Mouth, recover air from the lower vent to power the raised one. A single Pull Nearby with Loose, Wet or both fails. In Borrowed Breath, empty the scoop between the wet seeds. In High Register, the distant Transfer leaves a second gate to drain.

## Historical measurements before the room redesign

The results below describe the preceding layouts and their search budgets. See [campaign order](04o-campaign-order.md) for updated scores.

All 50 empty programs stall. The [reference set](../test/gale_routes.dart) contains 93 successful strips in 86 [route families](04n-room-scores.md) across 55 exits. The [simulation checks](../test/gale_test.dart) verify the air budget in Nib, the tanks and the exhaust.

## Difficulty across Gale

The [room scores](04n-room-scores.md) measure the least complex verified strip for each room. They count glyphs, different actions used and a timing bonus for Wait. They cannot predict how long a player will take to find the solution.

| Rooms | Before this pass | After this pass |
|---|---:|---:|
| 151–160 | 4.1 | 4.1 |
| 161–170 | 5.2 | 5.4 |
| 171–180 | 7.5 | 7.6 |
| 181–190 | 5.9 | 8.1 |
| 191–200 | 9.5 | 9.2 |

- **167 Upper Gallery.** On the return, Transfer must act before Take reaches the lower tank. Reversing the order stalls the reference route.
- **176 Dry Bank.** The braid fills the scoop before sand and water compete for it.
- **181–186.** Cork Spire compares cork with stone before a wet seed on the return. Two Speeds recovers air beneath the cork. The Plummet and Tight Weave use Transfer on opposite sides of a descent. Cross Stitch moves the supply to the approach to the sand. Under Pressure uses two diagonal refills on different floors.
- **196 Rainshadow.** The supply sits beside Nib. Take Nearby still works, while the diagonal refill from Under Pressure misses it.
- **198 Three Bends.** A wet seed follows the stone pit. The full-tank strip from 200 previously cleared the dune here. It now fails to escape.

## Finales

**199 Storm Ladder.** Transfer sends air from the overhead tank into the vent beneath the waxed seed. Take Nearby can withdraw that air on the same beat and cancel the launch. Take ↑ preserves the transfer. Removing Transfer from the Mastery strip stalls Nib at the first seed. Both cargo goals require that launch. For Ingenuity, Push Loose skips the wall and saves the wait. On the last floor, compare Pick up ↓ for an empty exit with Pick up Nearby for a water delivery.

**200 The Last Gale.** Push left or right to send a separate stone into each pit. The seven-glyph left route earns Discovery. The six-glyph right route earns Ingenuity. On the right, scoop through the braid. On the timed right route with Wait 2, Take ↗ leaves Nib full but still carrying water. Mastery requires both a full tank and an empty scoop. In the eight-glyph route with Take ↑, use Wait 3 then Drop. Changing the wait to two beats still escapes but leaves the meter at zero.

Compare [the four-star goals](04c-stars.md) with Flame 49–50, Frost 99–100 and Spark 149–150 in play order. The cheapest demonstrated escapes in 197–200 score 13, 14, 11 and 10. The final two Mastery routes score 15 and 14.

## Loose targeting check

The simulator tried the empty strip, all single glyphs, finale strips from both forms, and variations on the recorded solutions. It changed Push or Pull and the target at the same reach, then omitted up to two slots. The search included the earlier solutions. Each room counted an identical strip once.

| Room | Strips | Escapes | Forecast limit | Shortest escape observed |
|---|---:|---:|---:|---:|
| 199 Storm Ladder | 816 | 12 | 54 | 6 |
| 200 The Last Gale | 1,131 | 14 | 118 | 6 |
| 249 The Bell Rope | 1,285 | 9 | 183 | 6 |
| 250 The Last Anchor | 1,098 | 7 | 112 | 5 |

Only the compact left escape in The Last Anchor earned two optional stars together. The other three rooms separated all optional goals in this sample. The [regression checks](../test/lodestone_test.dart) cover the two returning magnets, the shortened braking attempt and reuse between corresponding finales. Runs at the forecast limit remain unresolved.

## Earlier search and limits

These overlap counts use the 86-strip reference set before the campaign review. The expanded set also tests direct Transfer in Stone Orchard and alternate refill targets in six rooms.

Run `bin/flutter test --no-pub tool/gale_audit.dart --name 'compare recurring|whole one-slot' -r expanded` for the current checks. The search tries a strip only where it fits. A room counts towards overlap if the same tested strip also escapes any lower-numbered Gale room.

| Search | Rooms with overlap | Most rooms cleared by one strip |
|---|---:|---:|
| 81 distinct strips before this balance pass | 18 | 4 |
| Same 81 strips after this balance pass | 13 | 3 |
| Updated 87 distinct strips after this balance pass | 15 | 3 |

The earlier search included the reference solutions from before explicit Loose targeting and additional common combinations. Take Nearby, Pick up →, Give ↘ clears 158, 160 and 171. Later solutions that happen to work in earlier rooms also count towards overlap. For example, a solution from 196 clears 180. Looking only at solutions taught earlier, none escaped a later room from 172 onwards within the forecast.

Each of the six earlier reference solutions for 199 and 200 escaped only its own room in that search. The short right route from 200 reached the time limit in 198 and 199. The two Mastery strips resolved in every room where they fit.

The one-slot search tried 104 glyphs in each room. It found escapes in 151, 153, 155, 161 and 163. Of 5,200 attempts, 838 reached the forecast limit. No one-slot escape was observed in the High Vents. A timeout leaves the result open.

The regression tests retain the physical shortcuts previously found in 171, 173, 175, 178 and 185, and the former shared routes through the late rooms. The larger physical-only and pair searches predate this pass. These checks do not establish minimum solution lengths.
