# 39–50 · The Kilns

**What does the same glyph find the second time?** Nib repeats the strip in reading order. Each cast can change the target or the supply available on the next beat. A pore empties and fills again, a beam cools enough to remain a donor, or an obstacle moves and changes the next reach.

These twelve rooms are playable from Home. See the [room data](../lib/shaft.dart), [replay tests](../test/kilns_test.dart) and [star goals](04c-stars.md). Rooms 39–48 have six slots. The two rooms that close Flame Nib have eight slots in two rows of four.

Start the playtest with **43**, **45** and **48**. Ask the player to point at the next target before the pulse. In 43 the answer moves one cell to the right. In 45 the answer depends on keeping a beam intact. In 48 the best move is to leave some heat where it leaked.

## Two material recipes

The flax shows a wet edge across fine fibres. A bead in a timber joint marks the resin. Each occupies a square cell. Their [material definitions](../lib/shaft.dart) use the shared water and combustion rules.

| Existing body field | X · Flax thread | O · Resin knot |
|---|---|---|
| Primary property | Flammable | Flammable |
| Ignition heat · mass | 4 · 1 | 8 · 2 |
| Fuel heat · burn batches | 4 · 2 | 40 · 32 |
| Residue · flame share | 0.05 · 0.7 | 0.05 · 0.7 |
| Pore capacity | ⅛ | 0 |
| Pool intake · transfer to adjacent pores per beat | 1/16 · 1/32 | 0 · 0 |
| Support | Rests on its bed | Fitted socket |

**What a glyph can select.** Both fuels match Flammable. Hot depends on current heat. The [shared property queries](../lib/properties.dart) also distinguish Wet, Porous, Absorbent, Saturated and Capillary. These are available to the simulation and inspector. The glyph menu keeps its existing choices.

**How a fibre refills.** A scoop frees pore space. Every beat a porous cell can pass retained water to a neighbour, then draw from a touching pool. Each shared edge is limited by the intake rate, remaining space and available water. The pool loses exactly the amount the cell gains. In First Draw, an empty thread fills in two beats if left alone. Start the pool with just ⅛ measure and the same program stalls after delivering that water.

**When the recipes earn their place.** In 39 a lamp wick works too. In 40 rope works too. In 46 flax passes water into the rush before it falls. Moss can replace the knots in 44 but fails the first programs in 45, 47 and 48. Timber costs too much to ignite with those programs. These are substitutions using the same program. They leave open the possibility of other solutions.

## Reading the plans

Each symbol occupies one cell. `#` rock, `.` air, `P` Nib, `< > ^ v` exits. `W` water, `J` lamp wick, `A` pleated rush, `C` cork, `S` sand, `N` granite, `I` ice, `G` glass, `H` hot iron, `K` copper, `B` timber, `M` moss, `X` flax, `O` resin. Sand starts at 0.6. Each iron cell starts with the listed iron heat. Seed 17 throughout.

Read the slots in order, repeating the strip. A slash separates slots. In **Transfer**, the first property supplies the second. An omitted reach means Ahead. Wait numbers count 0.2 s beats. Times are simulation seconds from release. Most pairs are alternative programs for one exit. The two programs in 47 lead to different exits.

## 39 · First Draw

**Can an empty fibre be useful?** Drawing water leaves room for the pool to refill the flax. Drop frees Nib’s pocket and wets the folded rush below. A full fibre holds one eighth of a measure. The rush needs a quarter to retract completely.

```text
########
#####P##
###WX.##
#####A##
#####.##
#####v##
```

Nib starts with 8 heat. Watch the fibre pale after each draw and darken again. Two immediate draws leave Nib stuck even though a gap has started to open. Nearby keeps picking up and returning water without escaping.

| Run | Program | Result |
|---|---|---|
| A | Pick up ← / Drop | Escape · 5.52s |
| B | Pick up ← / Wait 2 / Drop | Escape · 6.38s |
| Compare | Pick up Nearby / Drop | Loop · 4.60s |

The slower program lets the fibre fill between draws. A familiar wick works here too. Let the player recognise what flax shares with it.

## 40 · The Tap

**Why is the glass stuck?** The copper vein draws heat from two iron cells beyond Nib’s transfer range. The glass leaks heat into the flax. On the next beat that warm flax becomes the nearer Hot donor. One transfer keeps putting the leak back. A second can draw fresh heat from the copper.

```text
#########
H########
HK..PGX.>
#########
```

Nib starts with 4 heat. Each iron cell holds 23. Watch the donor pulse switch sides. Glass clears at 1.60 s, then the same Ahead reach finds fuel and clears it at 2.10 s. Remove one transfer to the glass and the program loops.

| Run | Program | Result |
|---|---|---|
| A | Transfer Hot to Meltable / Transfer Hot to Meltable / Transfer Hot to Flammable | Escape · 6.69s |
| B | Transfer Flammable to Meltable / Transfer Hot to Meltable / Transfer Hot to Flammable | Escape · 6.89s |
| Compare | Transfer Hot to Meltable / Transfer Hot to Flammable | Loop · 5.60s |

The alternate explicitly drains Flammable first. Rope can replace flax here. A wick leaves a plug after the glass clears.

## 41 · The Hopper

**What if the next load falls into reach?** A stone sits between three pockets of sand. Empty the lower pocket and the granite drops. Sand from above moves into the square where Nib was previously reaching for a stone too heavy to lift. Each scoop changes what gravity delivers next.

```text
########
###S####
###S####
<..NP..#
###S.###
####.###
########
```

Nib starts with 6 heat. The first two leftward reaches find nothing Nib can carry. The first successful one comes on beat three. Diagonal alone removes the bottom support and stalls. Left alone never starts.

| Run | Program | Result |
|---|---|---|
| A | Pick up ← / Pick up ↙ / Drop | Escape · 5.92s |
| B | Pick up ↙ / Pick up ← / Drop | Escape · 5.92s |
| Compare | Pick up ↙ / Drop | Stall · 2.00s |

Both orders work. The decision is where to reach. Let the falling grains and the separate square of granite explain the change.

## 42 · Low Tide

**Can Nib move the cork without emptying the pool?** Pick up from below the cork and return water over the other side. The cork sinks while successive loads are in flight. It bottoms out on beat eight as Nib crosses above it, then rises again.

```text
#####^##
###.PC##
###JWW##
########
```

Nib starts with 4 heat. Watch the waterline and the gap beside the cork. In the fast escape the pool crosses its passability threshold and reverses repeatedly from 0.80 s. Holding each scoop for one or two beats loops.

| Run | Program | Result |
|---|---|---|
| A | Pick up ↘ / Drop | Escape · 3.85s |
| B | Pick up ↓ / Push → / Wait 2 / Drop | Escape · 5.93s |
| Compare | Pick up ↘ / Wait 1 / Drop | Loop · 13.40s |

The slower solution pushes the cork while loaded and waits before releasing. Use the ordinary wick on the left. It gives the pool the same spare capacity as flax.

## 43 · The Pump

**When does a push change its target?** Nib pushes off the first rush to reach the pool, then drifts back with a quarter measure. The bottom rush takes part of each delivery away from the upper pair. As the first obstruction retracts, Nib travels farther. The very same Push now hits the far rush.

```text
##########
##########
##...PAA.>
###W#JJJ##
#####A####
##########
```

Nib starts with 12 heat. The first three loaded drops land at 2.80, 5.60 and 8.40 s. The push changes targets at 8.60 s. The far rush clears at 9.80 s. Moving the pickup into the delay strands the water on the wrong side.

| Run | Program | Result |
|---|---|---|
| A | Pick up ↙ / Push → / Push → / Wait 3 / Wait 3 / Drop | Escape · 15.71s |
| B | Pick up ↙ / Wait 3 / Wait 3 / Drop / Push → / Push → | Escape · 18.63s |
| Compare | Push → / Push → / Wait 3 / Pick up ↙ / Wait 3 / Drop | Loop · 11.00s |

Two water deliveries clear the first upper rush but give no escape within 50 s. Three suffice. The later pickup from a wick is incidental. The other solution shifts the pushes to the end of the strip.

## 44 · Return Flame

**Can the same beam supply and receive heat?** Ignite the overhead knot. It warms the first beam, which supplies the next knot through a directed transfer. That knot now heats the first beam from the other side. Once the knot ignites, the directed transfer reaches the far timber instead.

```text
#########
###O#####
##PBOB..>
#########
```

Nib starts with 9 heat. Follow the glow from above, across, then back into the near beam. The far timber lights on beat six. Stopping after two successful transfer beats leaves the second knot cold enough to block escape.

| Run | Program | Result |
|---|---|---|
| A | Give Flammable ↗ / Give Flammable ↗ / Transfer Flammable to Flammable → | Escape · 9.74s |
| B | Give Flammable ↗ / Give Flammable ↗ / Transfer Flammable to Flammable → / Wait 2 | Escape · 9.59s |
| Compare | Give Flammable ↗ / Give Flammable ↗ / Transfer Flammable to Flammable → / Wait 3 | Loop · 14.20s |

Wait 2 works and Wait 3 loops. Moss can stand in for both knots here. The next room tests how long the heat lasts.

## 45 · The Chimney

**What if the beam must survive?** The glass is above Nib. The first transfer draws from iron below. Once the knot catches, the timber beside it becomes the nearer Hot donor. Drawing from it keeps it below ignition, leaving it available for the next pulse of heat.

```text
###^###
###.###
###G###
###P###
##BO###
###.###
###H###
#######
```

Nib starts with 12 heat. Each iron cell holds 12. The beam sends 3½ heat per beat into the glass. With Wait 2 it burns away at 2.55 s, and the glass stays shut. Look for a beam that glows and cools without catching fire.

| Run | Program | Result |
|---|---|---|
| A | Give Flammable ↓ / Give Flammable ↓ / Transfer Hot to Meltable | Escape · 8.20s |
| B | Give Flammable ↓ / Give Flammable ↓ / Transfer Hot to Meltable / Transfer Hot to Meltable | Escape · 7.80s |
| Compare | Give Flammable ↓ / Give Flammable ↓ / Transfer Hot to Meltable / Wait 2 | Stall · 14.00s |

Double the transfer to reach the glass threshold sooner. Moss runs out too early. This reverses the lesson of Return Flame.

## 46 · The Wet Fuse

**Burn the flax here or follow it down?** A dry overhead beam competes with the wet flax. Give Wet + Flammable Nearby skips the beam and heats both the flax and the damp rush. Give Flammable Ahead finishes the burn. A broad Nearby cast spends the reserve on the beam before Nib reaches the fibre.

```text
#########
H###B####
HK..PGXW#
######A##
######.##
######v##
```

Nib starts with 22 heat. Each iron cell holds 28. The heat from burning flax dries the rush, so a sideways cast after a scoop can leave the rush blocking the shaft. To keep at least 21 heat, wait one beat before transferring heat to fuel on the right. Drop water into the rush until it folds away.

| Run | Program | Result |
|---|---|---|
| A | Transfer Hot to Meltable / Transfer Hot to Meltable / Pick up → / Drop / Wait 1 / Transfer Hot to Flammable → | Escape · 10.47s |
| B | Transfer Hot to Meltable / Transfer Hot to Meltable / Give Flammable ↓ | Escape · 8.88s |
| Wet fuel | Transfer Hot to Meltable / Transfer Hot to Meltable / Give Wet + Flammable Nearby / Give Flammable Ahead | Escape · 8.25s |
| Compare | Transfer Hot to Meltable / Transfer Hot to Meltable / Give Flammable → / Give Flammable → | Stall · 14.00s |

On route B the rush retracts before the flax burns. Nib follows the falling flax and fires down without scooping. Adding Give Wet + Flammable ↓ before that last cast heats the fibre too late for the fourth star.

## 47 · The Fork

**Where should the heat come back?** One central fire warms two beams. A diagonal transfer draws from one beam to light the knot beyond it. The drained beam still bars the chosen corridor. A second transfer must heat that beam again.

```text
#######
#######
###.OB>
###B###
##PO###
###B###
###.OB>
#######
```

Nib starts with 9 heat. For the upper exit, heat comes back from the far upper timber on beat nine. For the lower exit, Nearby borrows from the upper beam and replenishes the lower one after each draw. Omit the last transfer and both routes stall.

| Run | Program | Result |
|---|---|---|
| Upper | Give Flammable → / Give Flammable → / Transfer Flammable to Flammable ↗ / Transfer Hot to Flammable | Escape · 11.50s |
| Lower | Give Flammable → / Give Flammable → / Transfer Flammable to Flammable ↘ / Transfer Flammable to Flammable Nearby | Escape · 8.63s |
| Compare | Give Flammable → / Give Flammable → / Transfer Flammable to Flammable ↗ | Stall · 13.80s |

The lower route escapes sooner. Give both mouths equal visual weight. Let the player predict which branch will light before pressing play.

## 48 · The Dry Well

**When is more heat transfer worse?** Resin replenishes the beam. The glass sends heat into moss and ice. With one transfer per pass the moss stays warm long enough for the flax beneath it to burn. The moss falls, takes up meltwater and becomes the source for the last Drop.

```text
#########
##BO#####
H..PGM.##
####IX.##
######A##
######.##
######v##
```

Nib starts with 10 heat. Each iron cell holds 20. With two transfers, Nib repeatedly pulls heat back out of the moss. The flax wets instead of burning, and the glass never clears. With one, the flax clears at 2.30 s, the glass at 6.40 s and the rush at 10.81 s. Once the rush folds away, Give Flammable ↑ skips it on the descent.

| Run | Program | Result |
|---|---|---|
| A | Give Flammable ↑ / Give Flammable ↑ / Transfer Hot to Meltable / Pick up ← / Drop | Escape · 14.88s |
| B | Give Flammable ↑ / Give Flammable ↑ / Transfer Hot to Meltable / Pick up ↙ / Drop | Escape · 14.57s |
| Compare | Give Flammable ↑ / Give Flammable ↑ / Transfer Hot to Meltable / Transfer Hot to Meltable / Pick up ← / Drop | Loop · 13.80s |

A diagonal draw catches the water earlier. One delivery suffices on the leftward route. The necessary repetition is in the heat transfer. Replacing flax with wick or resin with moss breaks the primary escape.

## 49 · The Pendulum

**Can one glyph melt both obstacles?** A pair of pushes sends Nib back toward the ice. Pick up checks for water before Give heats the ice, so Nib returns for the first scoop on a later pass. The two waits let Nib drift back over the wick before releasing the load.

```text
#######^#
#######.#
#######G#
#######.H
##...PA.#
###I#JJ##
#########
```

Nib starts with 11 heat. The iron holds 24. On route A the ice melts at 4.40 s and the first drop lands on the wick after release at 8.40 s. The rush opens at 9.80 s. Transfer draws on the iron, then the same Nearby glyph that melted ice helps finish the glass. Nib has 0.24 heat when it clears at 17.00 s.

| Run | Program | Result |
|---|---|---|
| A | Pick up ↙ / Give Meltable Nearby / Push → / Push → / Wait 3 / Wait 3 / Drop / Transfer Hot to Meltable | Escape · 23.49 s · 8 scoops |
| B | Give Meltable Nearby / Pick up ↙ / Wait 1 / Drop / Push → / Transfer Hot to Meltable | Escape · 24.73 s · 16 scoops |
| Mastery | Pick up ↙ / Give Meltable Nearby / Push → / Drop / Push ← / Transfer Hot to Meltable | Escape · 26.33 s · no Wait |
| Compare | Swap the first two slots of A | Extinguished · 14.20 s |

The opposing pushes in the Mastery route replace the delay. Route B earns the six-glyph star. Route A earns the scoop star. Count successful pickups from the fibres as well as the pool.

## 50 · Rekindling

**Which timber should burn?** Ignite the lower resin in one beat. Transfer draws first from iron, then repeatedly from the timber beside the burning knot. The timber stays intact and the glass opens at 1.80 s.

```text
######^##
####S#BO#
####S#.##
##..N..H#
##..S####
##G######
##P######
#BO######
##.######
##H######
#########
```

Nib starts with 11 heat. Each iron holds 8. Pick up ↘ removes the sand supporting the granite. Pick up → catches sand that falls into the passage as the granite sinks. Drop frees the pocket. On route A the upper iron supplies eight heat. Transfer also recovers heat leaking into the upper knot. At 14.40 s Give lights the last timber, just as in Kindling.

| Run | Program | Result |
|---|---|---|
| A | Give Flammable ↓ / Give Flammable ↓ / Transfer Hot to Meltable / Pick up → / Pick up ↘ / Drop / Transfer Hot to Flammable / Give Flammable | Escape · 20.78 s · upper resin intact |
| B | Give Flammable ↓ / Give Flammable ↓ / Transfer Hot to Meltable / Pick up → / Pick up ↘ / Drop / Give Flammable ↗ | Escape · 21.77 s · both knots burned |
| Mastery | Insert Take Hot ↘ before the last Give of B | Escape · 21.77 s · 8 heat taken from the upper iron |
| Compare | Omit the last Give in A | Loop · 16.00 s |

Route B lights the upper knot to ignite the timber indirectly. Omitting only the seventh slot of A exhausts Nib at the timber.

## What the replays establish

- The [simulation tests](../test/kilns_test.dart) replay the 24 primary escapes, the twelve comparisons and the empty strip. The [campaign tests](../test/campaign_test.dart) run the escapes through Release and check completion. The [star tests](../test/star_routes_test.dart) cover every bonus, including the fourth stars in The Fork, The Pendulum and Rekindling.
- For each escape, keep the first successful beat of Pick up in 39 and 41–43, or Transfer in 40 and 44–50. Mute later occurrences of that action while preserving the program order and waits. All 24 lose the escape. The Pump loops, The Fork and The Pendulum extinguish Nib and the other rooms stall. A beat can include multiple slots. This limit applies only in the tests.
- In The Pump, two loads open only the first upper rush. Three let Nib through. In The Dry Well the extra transfer leaves both flax and glass intact.
- Removing any single glyph from either eight-glyph solution loses the escape within the 50 s test window. The shorter alternatives change the program.
- These checks establish that repetition matters for the listed solutions. Other solutions may exist. On a phone, check whether players can see the cork dip and identify the change of heat donor in 48.
