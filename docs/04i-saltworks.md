# 04I · The Saltworks

[Campaign](04g-campaign.md) · [Room grids](../lib/shaft.dart) · [Simulation tests](../test/saltworks_test.dart) · [Solubility and saturation](03-world.md#physical-properties)

**Playable rooms 71–80 · 31 stars.** Frost Pip starts with zero heat, has room for eight heat and repeats up to eight glyphs. Fresh water and brine both match Liquid. Reach decides which supply Pip uses. Pick up still takes only a reach.

## Reading a room

The grid uses `W` and `w` for full and half-full fresh wells, `b` and `h` for full and half-full brine. The room gives each brine well its starting concentration. The number of crystals on the waterline rises with saturation. Five means no further uptake. Press and hold a pool to see the current percentage. Details show how much can freeze or dissolve.

Salt mortar has a soluble binder. The porous joint `m` has three visible pores. The dense joint `E` has a line across its face. Both lose binder on contact with water. The middle narrows as the joint dissolves. Water inside the pores falls free when the joint opens. It can still carry dissolved salt to another joint.

The [shared rules](../lib/solution.dart) use one solute. One measure of fresh water can dissolve one measure of binder. Salt tracks capacity and reduces the amount of water available to freeze. It adds no extra cargo weight. Pore fullness and solution saturation are independent. [Material tests](../test/solution_test.dart) cover a thaw, pooled water, wick flow, a dripping sponge and a soluble pane.

## Playtest key

Read each strip from left to right. **K** takes from Liquid, **M** gives to Meltable, **THM** transfers from Hot to Meltable, **PH** pushes Heavy, **C** picks up and **D** drops. A number waits that many beats. No suffix means Ahead. The letters **l r u d** select left, right, up and down. **q e z c** select the four diagonals in reading order. **x** means Nearby.

The first two strips earn different [bonus stars](04c-stars.md). The third stalls. [Campaign replays](../test/campaign_test.dart) also test each exit through the Release button.

| Room | Ingenuity | Discovery | Miss |
|---|---|---|---|
| 71 The Salt Line | `Kl M` | `Kl M Cx` | `Kr M` |
| 72 The Shallows | `Kr M` | `Kr M 2` | `Kd M` |
| 73 Split Pan | `Kz Ml` | `Kz Mr` | `Kc Ml` |
| 74 First Wash | `Cr D Kl M` | `Cl D Kr M` | `Cr D Kr M` |
| 75 The Salt Wheel | `Kx M PHx Kx` | `Kx M PHq` | `Kx M` |
| 76 White Mortar | `Cl Cr D Cl` | `Cl Cr D Kr` | `Cl Cl D` |
| 77 Brine Lock | `Kl M` | `THM Kx M` | `Kl Md` |
| 78 Salt Marsh | `Kl Cr D M` | `Kl Cr D M Cz D` | `Cr D Kx M` |
| 79 Double Wash | `Cl Cl D Kr M` | `Cl Cr D Kr M` | `Cr D Kl M` |
| 80 Mother Liquor | `Cr Cr D Kr M` | `Cr D Kl M` | `Cr D Kx M` |

**Mastery in 80** uses `Cr D Kz Kc Md`. The downward diagonals freeze both side approaches at the fork. Give Down spends the heat at the lower seal.

## What to watch

**71–73 · Which water?** In 71 the fresh well pays four heat for a half-height shelf. The 75% brine pays two for a quarter-height shelf. The failed rightward Take in 71 is the winning reach in 72. It leaves the brine channel open. A two-beat wait changes how much ice reforms behind Pip. In 73 the same diagonal supply works for both exits. Aiming Give picks the passage.

**74 · First Wash.** Choose which of two wells to pour and which to freeze. The left holds a whole measure of half-saturated water. The right has half a measure of fresh water. Both have the capacity to dissolve the joint if Pip leaves enough water for Drop.

**75 · The Salt Wheel.** The ⅞-saturated well sits on iron with 20 heat. Push Nearby takes Pip from (3,2) around (3,1), (4,1), (4,2) and back to (3,2). Evaporation has saturated the well by the return. Pip holds eight heat for the last pair of pitch plugs. Condensation refills the well during the descent. The diagonal push takes a shorter route. The bend puts the last two plugs out of Transfer range from the well.

**76 · White Mortar.** The fresh and saturated wells swap sides at the second landing. A quarter measure from each side leaves capacity for ¼ measure of binder. The joint contains 5/16, so it needs more water. The repeating strip `Cl Cr D` clears both in 14.38 s. Separate drops also work. Two left scoops per pass leave ⅛ of binder below. Two right scoops leave the upper joint intact. Nearby loops.

At half saturation the left-only route works. Pip can recover the first joint’s solution and wet the second before drawing from either lower well. With supplies cut to ¼ measure each, a 75% well gives the mixture exactly enough capacity. The first joint opens at 7.2 s, compared with 2.4 s at 62.5%. These are [controlled replays](../test/saltworks_test.dart) of the same room.

**77–79 · Reuse the water.** In 77 saturated brine touches dense mortar without weakening it. Melt the adjoining ice to supply fresh water from the side. In 78 a wet sponge supplies the upper joint. The released solution can fold the rush below, leaving the second sponge wet. In 79 a pitch plug separates two washes. The brine starts at 62.5% saturation. Drawing heat from it alone leaves Pip one heat short of melting the pitch.

**80 · Mother Liquor.** After the first wash, the same Take that missed a saturated well can freeze a passage in the flooded junction. Reach left, right and bottom on separate escapes.
