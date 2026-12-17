# The Saltworks · early simulations

[Campaign](04g-campaign.md) · [Simulation tests](../test/saltworks_test.dart) · [Solubility and saturation](03-world.md#physical-properties) · [Frost rules](04f-frozen-coast.md#frost-nib)

**Historical replays.** These layouts preceded the [playable chapter and current solutions](04i-saltworks.md). In the final Salt Wheel the pitch plugs are separated by a bend. This puts the second pair beyond Transfer range from the hot well. The original timings below refer to the earlier straight corridor.

## One target, two possible outcomes

Fresh water and brine both match Liquid. In this trial the salt amount measures how much water must stay liquid. A full cold well with ¾ salt can freeze at most ¼ of a square. Freezing leaves the salt in the liquid. Evaporation leaves it in the bed. Once the remaining water is saturated, Give can still remove sensible heat.

This is a puzzle rule. For a phone trial, show a crystalline rim as concentration rises and a distinct crust at saturation. Let the player inspect the freezable fraction before release. Keep the existing glyphs, eight slots and eight starting cold.

In the layouts, `#` is rock, `.` air, `P` Nib, `W` fresh water and `S` brine. Read the strips in order. Give targets Liquid, Take targets Meltable, Push targets Heavy and Pick up uses only a reach.

## 71 · The Salt Line

```text
#########
##WPS####
###i#####
###~~~~~→
#########
```

The wells are full. The left well holds fresh water and the right starts at ¾ saturation. A single Give to the left spends four cold and builds a half-height shelf. The same pulse on the right spends two cold and leaves a quarter-height shelf. Nib needs 0.56 square to swim across. Only the second shelf leaves that much clearance.

- **Give ← / Take Ahead** opens the ice under Nib, then follows the water to the right seal. Escape in 8.38 s.
- **Give → / Take Ahead** stalls at the first ice. Changing only the left well to brine also defeats the first strip.
- **Give Nearby / Take Ahead** reaches both wells, but does not get Nib out. Aim matters again once the floor melts.

Keep the two readings visible. This layout tests fuel choice. A later room should make Nib swim directly over the thinner shelf.

## 75 · The Salt Wheel

```text
#########
#...TTTT>
#..P.####
####S####
####H####
```

The iron below the well starts with 20 heat. The full well starts at ⅞ saturation. Four pitch plugs each need four heat. Nib can hold eight.

**Give Nearby / Take Ahead / Push Nearby / Give Nearby** escapes in 10.95 s. Nib visits (3,2), (3,1), (4,1), (4,2) and (3,2), counting from the top left at zero. By the return, the first two plugs have opened, the well has reached saturation and Nib has room to take eight cold from the last pair.

| Comparison | Result |
|---|---|
| Give Nearby / Take Ahead | Nib leaves the well too early and stalls after 13.40 s. |
| Remove only the last Give | No escape or terminal failure within 180 s. |
| Replace the brine with fresh water | The four-glyph strip still escapes. |

Keep the circuit. Rework the final heat budget before shipping. A player should be able to see why the last plug stays shut. The present result is sensitive to small differences in heat transfer, and a forecast timeout is inconclusive.

## 76 · White Mortar

```text
#########
##WPS####
###A#####
###..####
####.####
###S.W###
####A####
####....>
#########
```

Each well holds ½ measure. The two wells swap sides between landings. Both match Liquid. One holds fresh water and the other holds fully saturated brine. The two joints `A` share the same properties. Each has ½ measure of pore space, 5/16 measure of soluble binder and a fresh-water dissolution rate of ⅛ measure per beat.

A quarter scoop from each side gives Nib ½ measure of water carrying ¼ measure of salt. That leaves capacity for ¼ measure of binder. The first load alone leaves 1/16 in the joint. Another delivery can rest on the wet surface and finish the job. Once the joint gives way, the water in its pores falls free. Nib can pick it up again.

| Repeating strip | Result |
|---|---|
| Pick up ← twice / Drop | Opens the upper joint. The lower one keeps ⅛ measure of binder. |
| Pick up → twice / Drop | Leaves the upper joint intact. |
| Pick up ← / Pick up → / Drop | Opens both. Escape in 13.78 s. Reversing the scoop order works too. |
| Pick up ← / Drop / Pick up → / Drop | Opens the upper joint a beat earlier. Escape in 13.78 s. |
| Pick up → / Drop / Pick up ← / Drop | Escape in 13.58 s. |
| Pick up Nearby / Drop | Loops. Adding a second Nearby scoop also loops. |
| Pick up ← / Pick up → / Drop / Wait 3 / Wait 3 / Wait 3 | Opens both. Escape in 16.02 s. |

**Why use fully saturated brine?** At half saturation the left-only strip can reuse liquid from the first joint and escape. Raising saturation keeps the second landing relevant. Keep this comparison when adjusting the room.

**How much water matters?** Reduce each well to one ¼-measure scoop and repeat Pick up ← / Pick up → / Drop. Only one load is available at the first joint.

| Brine well saturation | First opening | Outcome |
|---|---|---|
| 0% | 1.4 s | Escape |
| 25% | 1.6 s | Escape |
| 50% | 2.0 s | Escape |
| 62.5% | 2.4 s | Escape |
| 75% | 7.2 s | Escape |
| 100% | 1/16 measure of binder remains | Stall |

At 75% the mixture has just enough capacity. The last grains dissolve slowly as saturation approaches 100%. This long tail needs a visible cue in a playable room. Show the joint thinning as water takes up binder, and let the player see the falling solution after it opens.

## Scope

[Shared simulation tests](../test/solution_test.dart) cover a thaw, a neighbouring pool, a dripping sponge, a wick, a soluble pane and the distinction between full pores and saturated water. The room replays check heat, water and salt after every beat. The model uses a single solute. Salt counts toward solution capacity and freezing, with no extra cargo weight.

The study has no campaign entry yet. Try the falling solution as a clue before requiring the player to recover it.
