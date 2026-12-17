# 04E · Fourth stars

Six rooms join rooms 49, 50, 70, 80, 90, 99 and 100 in offering a fourth star. It can light up on the first escape, even if the second and third stars stay hollow. Each counts towards the [309 stars](04c-stars.md). Earlier saves keep all earned stars. Only a qualifying escape earns the new one.

## The six goals

| Room | Goal | What the player discovers |
|---|---|---|
| 07 The Foundry | Escape without Transfer | Pip can carry the iron’s heat between casts. This gives Take a purpose alongside the existing Transfer-only challenge. |
| 14 Three Chimneys | Use heat from water to melt the middle pane | The ice changes from a heat sink into a source. The player can put the heat back to work in the next shaft. |
| 19 The Elbow | Melt the glass and spare the timber | Both earlier solutions burn the timber. Keeping it cool opens a path straight down through the glass. |
| 28 The Cathedral | Exit left with the sand pile restored | Pip can scoop sand out of the way and put it back after crossing. The timing of the return matters even when the exit stays the same. |
| 38 The Conservatory | Move all the sand above the rush and exit left | A whole pile can travel farther than Pip can carry it. The pile ends up across the room while Pip goes the other way. |
| 47 The Fork | Burn the timber at both exits | Split the heat between the two branches and still free Pip from the centre. |

In 14 the middle pane must melt after receiving heat from water. In 38 an amber target marks the cell immediately above the rush after the first escape.

## Checks in the running game

The [route checks](../test/star_routes_test.dart) start with the variation in each of these six rooms, then replay the original solutions to check the star stays lit. The [mobile tests](../integration_test/stars_test.dart) start each room with fresh progress and check the first result and the goals after Retry. A separate exploration of rooms 03–48 used 429 distinct room and program combinations, including known solutions. Of those, 272 escaped within 40 simulated seconds and 28 were still running at the cutoff. The rest stalled, looped or extinguished Pip. This was a targeted search. It cannot rule out other solutions.

The examples below describe the board at the moment Pip escapes.

<details>
<summary>Show the winning programs and comparisons</summary>

Each slash separates slots. Use Ahead unless an arrow or Nearby specifies the reach. For Transfer, the first property supplies the second.

| Room | Winning program | What changes |
|---|---|---|
| 07 | Give Flammable / Give Meltable / Take Hot ↓ | Pip draws from the iron underneath and finishes with 34 heat. Aim Take right instead and Pip finishes with 12 heat, also earning the iron reserve star. Remove Take and Pip goes out. |
| 14 | Transfer Hot to Meltable Nearby / Transfer Liquid to Meltable / Give Meltable / Give Flammable | Heat flows from the thawed cell to the middle pane. Pip exits through the middle with 19 heat. Remove the Liquid transfer and the same exit leaves 11 heat. Count a positive transfer from water into the middle pane and require that pane to melt. |
| 19 | Give Meltable ↓ / Transfer Flammable to Meltable Nearby | The timber sends heat back into the glass seven times. Replacing Transfer with Take Flammable Nearby also works. Give Meltable ↓ alone exhausts Pip. |
| 28 | Give Flammable ← / Pick up ← / Wait 2 / Drop | The pile falls from 0.6 to 0.1 and returns to 0.6 in its original cell. Wait 3 also works. Wait 1 still gets Pip out left but empties the pile. Check that sand actually left the pile before crediting its return. |
| 38 | Give Flammable ← / Pull ← / Pick up ← / Drop | The reunited pile slides four cells right, ending directly above the rush with all 0.6 mass. Insert Wait 1 before Drop and only 0.35 reaches that cell. Without Drop, Pip carries 0.5 out. |
| 47 | Give Flammable → / Give Flammable → / Transfer Flammable to Flammable ↗ / Transfer Flammable to Flammable ↘ / Transfer Hot to Flammable / Transfer Hot to Flammable | Both outer timbers burn and Pip escapes above. Removing the final transfer still burns both but strands Pip. Using Flammable as the source for both final transfers also wins. The two inner beams are separate from the exit timbers. |

</details>

## Other variations considered

- **01–04** introduce the controls. The one-slot lessons have little room for a separate discovery.
- **06, 08, 12 and 34** allow both obstacles to give way. Combining the two familiar actions is enough in the examples tested. In 34 either order works.
- **20, 23 and 24** have attractive alternatives. Room 20 already rewards returning the sand through its full-pile goal. Carrying a full load to the right in 23 only changes the aim of one cast. Burning straight down in 24 leaves the pitch intact with a single Give.
- **48** allows a five-slot escape with water left in the moss by aiming Pick up down. Both existing bonuses already recognise that result.
- In the remaining rooms, the search found no variation as compelling as the six above. A tighter target for heat, slots or action count alone would add little.
