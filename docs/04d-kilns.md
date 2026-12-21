# 39–50 · The Kilns

**What does the same glyph find the second time?** Nib repeats the strip in reading order. Each cast can change the target or the supply available on the next beat. A pore empties and fills again, a beam cools enough to remain a donor, or an obstacle moves and changes the next reach.

Numbers here refer to the original designs. See the [campaign index](04o-campaign-order.md) for their positions in the level book. See the [room data](../lib/room_catalog.dart), [replay tests](../test/kilns_test.dart) and [star goals](04c-stars.md). Rooms 39–48 have six slots. The two rooms that close Flame Nib have eight slots that wrap into two rows of four when space is tight.

Start the playtest with designs **43**, **45** and **48** (play **48**, **45** and **47**). Ask the player to point at the next target before the pulse. In 43 the answer moves one cell to the right. In 45 the answer depends on keeping a beam intact. In 48 a second transfer can keep the moss wet.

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

**Where the recipes matter.** In First Draw the flax refills after each scoop. In The Wet Fuse it can fall out of reach before a pulse lands. In The Fork resin warms the beams above and below.

## Reading the plans

Each symbol occupies one cell. `#` rock, `.` air, `P` Nib, `< > ^ v` exits. `W` water, `J` lamp wick, `A` pleated rush, `C` cork, `S` sand, `N` granite, `I` ice, `G` glass, `H` hot iron, `K` copper, `B` timber, `M` moss, `X` flax, `O` resin. Sand starts at 0.6. Hot iron starts with the listed heat. F denotes cold iron. Y is a wet cork braid and T is pitch. Seed 17 throughout.

Read the slots in order, repeating the strip. A slash separates slots. Pick up means Pick up Loose. Push and Pull use Loose or Heavy unless a narrower target is shown. In **Transfer**, the first property supplies the second. An omitted reach means Ahead. For Transfer this follows one straight line in the direction of travel. Use the [same offsets as a fixed arrow](02-glyphs.md). Wait numbers count 0.2 s beats. Times are simulation seconds from release. Most pairs are alternative programs for one exit. The two programs in 47 lead to different exits.

## 39 · First Draw

**Can an empty fibre be useful?** Drawing water leaves room for the pool to refill the flax. Drop frees Nib’s pocket and wets the folded rush below. A full fibre holds one eighth of a measure. The rush needs a quarter to retract completely.

```text
########
#####PS#
###WX..#
####TAT#
#####.S#
###....#
###.C.##
###.T###
###v####
```

Nib starts with 8 heat. Watch the fibre pale after each draw and darken again. Two immediate draws leave Nib stuck even though a gap has started to open. Nearby keeps picking up and returning water without escaping.

| Run | Program | Result |
|---|---|---|
| A | Pick up ← / Drop | Escape · 10.25s |
| B | Pick up ← / Wait 2 / Drop | Escape · 11.12s |
| Detour | Give Meltable ↘ / Pick up ↘ / Drop | Escape · 11.33s |
| Compare | Pick up Nearby / Drop | Loop · 14.40s |

The slower program lets the fibre fill between draws. A familiar wick works here too. Let the player recognise what flax shares with it.

**Detour.** Melt the pitch to the right and clear the sand to skirt the rush.

## 40 · The Tap

**Can the copper feed the glass?** The vein is one step behind Nib. The glass is one step ahead. Transfer Ahead connects them across Nib.

```text
#########
##HF.B.##
##HKPG.X>
####.S.##
#########
```

Nib starts with 4 heat. Each hot iron holds 21. The cold branch above the copper draws some of that heat. Heat the pane, then use it as a source for the flax farther along the same row.

| Run | Program | Result |
|---|---|---|
| A | Transfer Hot to Meltable / Transfer Hot to Meltable / Transfer Hot to Flammable | Escape · 11.03s |
| B | Transfer Hot to Meltable / Transfer Hot to Flammable | Escape · 11.43s |
| Detour | Pick up ↘ / Drop / Transfer Hot to Flammable Nearby | Escape · 6.91s |
| Compare | Transfer Hot to Meltable / Transfer Hot to Meltable | Stall · 8.20s |

The shorter strip saves transfers. Opening the glass alone leaves the flax in place.

**Detour.** Clear the sand below the pane. Use Nearby to transfer heat to fuel as Nib returns to the upper passage.

## 41 · The Hopper

**What if the next load falls into reach?** A stone sits between three pockets of sand. Empty the lower pocket and the granite drops. Sand from above moves into the square where Nib was previously reaching for a stone too heavy to lift. Each scoop changes what gravity delivers next.

```text
########
###S####
#SSSTC##
<S.NP..#
###S..##
####.###
########
```

Nib starts with 6 heat. The first two leftward reaches find nothing Nib can carry. The first successful one comes on beat three. Diagonal alone removes the bottom support and stalls. Left alone never starts.

| Run | Program | Result |
|---|---|---|
| A | Pick up ← / Pick up ↙ / Drop | Escape · 6.11s |
| B | Pick up ↙ / Pick up ← / Drop | Escape · 6.11s |
| Detour | Give Meltable ↑ / Pick up ← / Drop | Escape · 8.62s |
| Compare | Pick up ↙ / Drop | Stall · 2.00s |

Both orders work. The decision is where to reach. Let the falling grains and the separate square of granite explain the change.

**Detour.** Melt the pitch above Nib. The dip below the starting cell brings the supporting sand within a leftward reach.

## 42 · Low Tide

**Can Nib move the cork without emptying the pool?** Pick up from below the cork and return water over the other side. The cork sinks while successive loads are in flight. It bottoms out on beat eight as Nib crosses above it, then rises again.

```text
#####^###
##N.PC..#
##.JWW#.#
##J####C#
#########
```

Nib starts with 4 heat. Watch the waterline and the gap beside the cork. In the fast escape the pool crosses its passability threshold and reverses repeatedly from 0.80 s. Holding each scoop for one or two beats loops.

| Run | Program | Result |
|---|---|---|
| A | Pick up ↘ / Drop | Escape · 3.85s |
| B | Pick up ↓ / Push → / Wait 2 / Drop | Escape · 5.74s |
| Compare | Pick up ↘ / Wait 1 / Drop | Loop · 13.40s |

The slower solution pushes the cork while loaded and waits before releasing. Use the ordinary wick on the left. It gives the pool the same spare capacity as flax.

## 43 · The Pump

**When does a push change its target?** Nib pushes off the first rush to reach the pool, then drifts back with a quarter measure. The bottom rush takes part of each delivery away from the upper pair. As the first obstruction retracts, Nib travels farther. The very same Push now hits the far rush.

```text
#############
#####TTSS####
##...PAA....>
###W#JJJ#..##
#####A###.###
#########C###
#############
```

Nib starts with 12 heat. The first three loaded drops land at 2.80, 5.60 and 8.40 s. The push changes targets at 8.60 s. The far rush clears at 9.80 s. Moving the pickup into the delay strands the water on the wrong side.

| Run | Program | Result |
|---|---|---|
| A | Pick up ↙ / Push → / Push → / Wait 3 / Wait 3 / Drop | Escape · 20.00s |
| B | Pick up ↙ / Wait 3 / Wait 3 / Drop / Push → / Push → | Escape · 22.50s |
| Detour | Give Meltable ↑ / Give Meltable ↗ / Pick up → / Pick up ↓ / Drop | Escape · 10.94s |
| Compare | Push → / Push → / Wait 3 / Pick up ↙ / Wait 3 / Drop | Loop · 11.00s |

Two water deliveries clear the first upper rush but give no escape within 50 s. Three suffice. The later pickup from a wick is incidental. The other solution shifts the pushes to the end of the strip.

**Detour.** Melt the two pitch seals above the rushes. Scoop ahead to clear the ridge, then down to rejoin the passage.

## 44 · Return Flame

**Can the same beam supply and receive heat?** Ignite the overhead knot. It warms the first beam, which supplies the next knot through a directed transfer. That knot now heats the first beam from the other side. Once the knot ignites, the directed transfer reaches the far timber instead.

```text
###########
#J.O.######
##PBOB....>
######.TTT#
######....#
###########
```

Nib starts with 9 heat. Follow the glow from above, across, then back into the near beam. Compare the far timber with the wick on the left. Stopping after two successful transfer beats leaves the second knot cold enough to block escape.

| Run | Program | Result |
|---|---|---|
| A | Give Flammable ↗ / Give Flammable ↗ / Transfer Flammable to Flammable → | Escape · 12.23s |
| B | Give Flammable ↗ / Give Flammable ↗ / Transfer Flammable to Flammable → / Wait 2 | Escape · 12.21s |
| Compare | Give Flammable ↗ / Give Flammable ↗ / Transfer Flammable to Flammable → / Wait 3 | Stall · 14.20s |

Wait 2 works and Wait 3 stalls. The next room tests how long the heat lasts.

## 45 · The Chimney

**Can the beam stay intact?** Ignite the knot below Nib. Nearby reaches the beam below and the glass above as the iron warms the joint.

```text
####^####
###..####
##..#####
##TG#####
###P#####
##BOH####
#########
```

Nib starts with 12 heat. The iron holds 20. Compare the reserve after one Transfer slot and two.

| Run | Program | Result |
|---|---|---|
| A | Give Flammable ↓ / Give Flammable ↓ / Transfer Hot to Meltable Nearby | Escape · 10.13s |
| B | Give Flammable ↓ / Give Flammable ↓ / Transfer Hot to Meltable Nearby / Transfer Hot to Meltable Nearby | Escape · 9.53s |
| Compare | Give Flammable ↓ / Give Flammable ↓ / Transfer Hot to Meltable Nearby / Wait 2 | Stall · 5.60s |

Route A leaves 11 heat in the iron. Route B empties it. Add Give Flammable ← to B to light the timber as well.

## 46 · The Wet Fuse

**Burn the flax here or follow it down?** A dry overhead beam competes with the wet flax. Give Wet + Flammable Nearby skips the beam and heats both the flax and the damp rush. Give Flammable Ahead finishes the burn. A broad Nearby cast spends the reserve on the beam before Nib reaches the fibre.

```text
#########
####B####
##HHPGXW#
######A##
####TS..#
####..v.#
```

Nib starts with 22 heat. Each hot iron holds 28. The heat from burning flax dries the rush, so a sideways cast after a scoop can leave the rush blocking the shaft. To empty the pool, wait one beat before transferring heat to fuel on the right. Drop water into the rush until it folds away.

| Run | Program | Result |
|---|---|---|
| A | Transfer Hot to Meltable / Transfer Hot to Meltable / Pick up → / Drop / Wait 1 / Transfer Hot to Flammable → | Escape · 8.87s |
| B | Transfer Hot to Meltable / Transfer Hot to Meltable / Give Flammable ↓ | Escape · 8.29s |
| Wet fuel | Transfer Hot to Meltable / Transfer Hot to Meltable / Transfer Hot to Meltable / Give Wet + Flammable Nearby / Give Flammable Ahead | Escape · 7.03s |
| Compare | Transfer Hot to Meltable / Transfer Hot to Meltable / Give Flammable → / Give Flammable → | Stall · 4.40s |

On route B the rush retracts before the flax burns. Nib follows the falling flax and fires down without scooping. Using ↓ instead of Nearby on Wet + Flammable and ↓ for the final Give heats the fibre too late for the fourth star.

## 47 · The Fork

**Where should the heat come back?** One central fire warms two beams. A diagonal transfer draws from one beam to light the knot beyond it. The drained beam still bars the chosen corridor. A second transfer must heat that beam again.

```text
##########
##.#######
##J.OB...>
###B####.#
##PO###T.#
###B######
###.OB...>
######.#T#
######.###
```

Nib starts with 12 heat. Light the central knot with two rightward pulses. For the upper exit, take heat from nearby fuel and use Transfer Ahead. For the lower exit, aim ↘ and then use Nearby.

| Run | Program | Result |
|---|---|---|
| Upper | Give Flammable → / Give Flammable → / Take Flammable Nearby / Transfer Hot to Flammable | Escape · 15.29s |
| Lower | Give Flammable → / Give Flammable → / Transfer Flammable to Flammable ↘ / Transfer Flammable to Flammable Nearby | Escape · 11.63s |
| Compare | Give Flammable → / Give Flammable → / Transfer Flammable to Flammable ↗ | Stall · 13.80s |

The lower route escapes sooner. Give both mouths equal visual weight. Let the player predict which branch will light before pressing play.

## 48 · The Dry Well

**Can the moss keep some water?** The aligned iron cells supply the glass across Nib. The ice below melts. Carry water to the rush on the right.

```text
#########
##BO##.##
HHHPGX..#
####IM.A#
######A.#
######.T#
######v##
```

Nib starts with 10 heat. Each hot iron holds 21. The cold branch above the copper draws some of that heat. Watch the moss below the flax.

| Run | Program | Result |
|---|---|---|
| A | Transfer Hot to Meltable / Pick up ← / Drop | Escape · 15.25s |
| B | Transfer Hot to Meltable Nearby / Transfer Hot to Meltable Nearby / Pick up ← / Drop | Escape · 14.25s |
| Compare | Give Flammable ↑ / Give Flammable ↑ / Transfer Hot to Meltable / Pick up ← / Drop | Stall · 21.00s |

The three-slot route burns the moss. A second transfer leaves it holding 1/16 measure of water.

## 49 · The Pendulum

**Can one glyph melt both obstacles?** A pair of pushes sends Nib back toward the ice. Pick up checks for water before Give heats the ice, so Nib returns for the first scoop on a later pass. The two waits let Nib drift back over the wick before releasing the load.

```text
########^##
#######..##
#######G###
##.Y###.H##
##...PA.###
###I#JJ####
###########
```

Nib starts with 16 heat. The iron holds 24. At the top, Transfer Nearby reaches the iron beside the path and the glass above.

| Run | Program | Result |
|---|---|---|
| A | Pick up ↙ / Give Meltable Nearby / Push → / Push → / Wait 3 / Wait 3 / Drop / Transfer Hot to Meltable Nearby | Escape · 32.64 s · 10 scoops |
| B | Give Meltable Nearby / Pick up ↙ / Wait 1 / Drop / Push → / Transfer Hot to Meltable Nearby | Escape · 26.32 s · 17 scoops |
| Mastery | Pick up ↙ / Give Meltable Nearby / Push → / Drop / Push ← / Transfer Hot to Meltable Nearby | Escape · 28.81 s · no Wait |
| Compare | Omit the last Transfer of A | Extinguished · 19.80 s |

The opposing pushes in the Mastery route replace the delay. Route B earns the six-glyph star. Both A and B leave the iron hot. Add Take Hot Nearby to the end of B to empty the iron instead.

## 50 · Rekindling

**Which timber should burn?** Ignite the lower resin in one beat. Nearby can draw on the material around the knot to melt the glass above.

```text
######^##
##.#S#BO#
##Y.S#.##
##..N..H#
##..S####
##G######
##P######
#BOH#####
#########
#########
#########
```

Nib starts with 13 heat. Each iron holds 8. Scoop the sand to lower the granite. After the turn, aim Take ↗ to spare the upper knot or Give ↗ to light it.

| Run | Program | Result |
|---|---|---|
| A | Give Flammable ↓ / Give Flammable ↓ / Transfer Hot to Meltable Nearby / Pick up → / Pick up ↘ / Drop / Take Hot ↗ / Give Flammable | Escape · 18.50 s · upper resin intact |
| B | Give Flammable ↓ / Give Flammable ↓ / Transfer Hot to Meltable Nearby / Pick up → / Pick up ↘ / Drop / Give Flammable ↗ | Escape · 18.95 s · both knots burned |
| Mastery | Insert Take Hot ↘ before the last Give in B | Escape · 18.95 s · heat drawn from the upper iron |
| Compare | Replace the last two slots of A with Transfer Hot to Flammable Ahead | Stall · 13.40 s |

Route B lights the upper knot to ignite the timber indirectly. Omitting only the seventh slot of A exhausts Nib at the timber.

## What the replays establish

- The [simulation tests](../test/kilns_test.dart) replay the 24 primary escapes, the twelve comparisons and the empty strip. The [campaign tests](../test/campaign_test.dart) run the escapes through Release and check completion. The [star tests](../test/star_routes_test.dart) cover every bonus, including the fourth stars in The Fork, The Pendulum and Rekindling.
- The repetition check keeps only the first productive beat of Pick up in 39 and 41–43, Give on the upper Fork route and Transfer elsewhere. All 24 routes lose the escape. A beat can include multiple slots.
- In The Pump, two loads open only the first upper rush. Three let Nib through. In The Dry Well the extra transfer keeps the moss wet.
- Removing any single glyph from either eight-glyph solution loses the escape within the 50 s test window. The shorter alternatives change the program.
- These checks establish that repetition matters for the listed solutions. Other solutions may exist. On a phone, check whether players can see the cork dip and identify the change of heat donor in 48.
