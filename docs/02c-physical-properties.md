# 02C · Which properties deserve a glyph?

This study predates the expanded material matches. [Combining properties](02a-composition.md#combining-properties) describes the three playable combinations. See the [current glyph audit](04p-glyph-audit.md) for replay results and the [campaign order](04o-campaign-order.md) for play numbers.

**Baseline before the 120-room update.** See [current scores and implemented changes](04n-room-scores.md) for the expanded route set, new combinations and retuned rooms. Earlier test counts below refer to the previous campaign.

[Design index](README.md) · [Campaign review](02b-vocabulary-review.md) · [Material studies](03c-library.md)

Design trials only. No rule or drawing changes. This revises the earlier recommendation to trial Frozen first.

## One heat vocabulary

Use Hot only for positive thermal energy. A cell can supply energy by freezing without matching Hot. Ice content still matters for support, swimming and melting. Even a single square can contain ice and liquid. Show that boundary on the board. Defer both Cold and Frozen as marks.

Give Flammable warms fuel with Flame and cools it with Frost. Take Flammable with Frost can light the charcoal in 93. The player already knows the material and has to reason backwards about the exchange. Try the same reversal with an additional constraint on the fuel.

Spark can Give and Take charge. A wire carries a pulse. A store can hold one. Select a store with space for Give and a store with charge for Take. The [withdrawal in 106](04j-spark-trials.md) delays launch until the jumper moves. Save electrical conduction for a choice between paths or moving contacts.

## When two marks earn their space

Start with three objects. One has A, one has B, one has both. Can a player see why each single mark would also affect the wrong object? Does an earlier action change which object qualifies on the next pass? If the verb already requires A, let the player draw just B. If every B always has A, drop A.

Both tests apply to the same object in either order. Recheck on each cast. Keep Transfer's ordered source and destination separate. Test decisions in a room before assigning strokes or changing the editor.

[Replay probe](../tool/property_pairs.dart) · Run `bin/flutter test --no-pub tool/property_pairs.dart -r expanded`. Across 228 successful reference routes in 120 rooms, sample the starting position and each beat boundary. Count a room once if a single 3×3 neighbourhood around Nib includes a match. The last column also requires both kinds of decoy at that instant. The probe checks in-place bodies, sources, fixed walls and fixed contacts. It skips carried loads, loose drops, occlusion, cast timing and action restrictions. These are opportunities for a layout trial. Winning a room with a new mark remains untested.

| Pair | Rooms with a match | Rooms with both decoys |
| --- | ---: | ---: |
| Porous + Wet | 44 | 8 · 25, 32, 35, 82, 84, 85, 90, 98 |
| Loose + Wet | 24 | 8 · 35, 42, 43, 49, 63, 64, 66, 67 |
| Heavy + Loose | 70 | 6 · 20, 23, 41, 42, 50, 64 |
| Flammable + Hot | 37 | 6 · 8, 12, 23, 50, 55, 92 |
| Loose + Meltable | 18 | 5 · 28, 63, 67, 68, 88 |
| Loose + Electrically conductive | 20 | 1 · 115 |
| Flammable + Wet | 5 | 0 |
| Porous + Soluble | 8 | 0 |
| Porous + Saturated | 35 | 0 |

Saturated already requires pores. Wet includes water in a pool, water held inside a body and surface droplets. A lone bead could switch a filter on. Check readability at that limit before exposing Wet.

## Three room experiments

- **46 · The Wet Fuse.** Place damp flax, dry fuel and wet nonflammable pumice within the same reach. Repeat Give Flammable + Wet with Flame. Can a player dry the flax and leave the dry fuel intact? Test whether the last dose ignites the flax or residual heat carries it over the threshold. Then exchange Flame for Frost and try Take with the same target. Check how melting affects the Wet test. Keep the experiment only if the result is visible before the next cast.
- **64 · Cross Current.** Use a wall, cork and a sponge. The sponge gains mass as it drinks. First it crosses the carrying limit, later it can sink. Try selecting Heavy + Loose between those events. Compare with Loose alone and a timed directional push. Retain the combination if a changing current makes the reusable rule useful on a second pass.
- **115 · False Twin.** Put fixed steel, loose copper and loose mica together. A pulse runs through steel and copper. A shove can move copper and mica. Let the wrong shove park mica in the gap. Try Push with electrical conduction as the sole explicit qualifier for loose objects. Recheck the existing Push Heavy Nearby shortcut and keep a deliberate directional solution.

## Other physical distinctions worth exploring

| Candidate | What the player can observe | Trial and counterexample |
| --- | --- | --- |
| **Buoyant in water** | A fully immersed free body rises when released. Compare total mass with the water its volume displaces. | A large wet sponge can be Heavy and rise. A small dense chip can be carryable and sink. In 61 let the same sponge lose buoyancy as it fills. Specify the fluid before using this in brine. |
| **Permeable to water** | Feed one face and see water emerge from the far face. | A grate passes water and holds little. A cup with blind pores holds water and passes none. A through-pored block does both. Try Porous + Permeable to feed a lower wick and retain a return supply. |
| **Capillary** | A rising wet edge climbs above the waterline. | A wick draws a puddle uphill. A coarse drain lets it fall. Burn a section of a flammable wick to interrupt the climb. Check the existing capillary simulation before adding any new behaviour. |
| **Elastic** | A compressed object regains its shape after release. | Squeeze a sponge, a sealed rubber bulb and a rigid porous ceramic. Only the sponge both yields and holds water. Try releasing a measured dose by compression. Rebound distance also depends on energy loss. |
| **Brittle** | A sharp impact cracks a piece before it visibly bends. | A slow push moves a ceramic shell intact. A fast collision breaks it. Compare equal-mass padded cargo. Combine with Loose to spare a brittle fixed support. Show the likely impact in the forecast. |
| **Under tension** | A slack cord straightens under load and recoils when cut. | Two flammable cords share a flame's reach. Only one bears a load. Moving the load swaps which cord is taut. Burning the taut one releases the weight and changes the next cast. |
| **Magnetic response** | An iron piece turns or moves towards a magnet. | Iron and copper both carry current. Only iron responds strongly to the magnet. Add an insulating ferrite piece to make Magnetic + Electrically conductive meaningful. Reserve for a room with a visible field. |

Try **Wet** first using existing state. Prototype **buoyancy** next using existing mass and displacement. **Tension** offers a new way to connect movement, fire and persistent changes across a loop, with a larger simulation and artwork cost. Keep other responses as material behaviour until players have a reason to select them.
