# 04P · What else can the player do?

The current examples and room checks use [directional Transfer Ahead](02-glyphs.md). The historical audit below preserves its original measurements and programs.

[Design index](README.md) · [Play order](04o-campaign-order.md) · [Scores](04n-room-scores.md) · [Simulation](../tool/glyph_audit.dart)

**An unexpected result must have a cause the player can trace.** Before changing a room, identify the first different beat. Which material matched, which cell supplied the pulse, and what changed before the next slot? Replay with one change. Keep a valid shortcut and revise the score, or change the physical arrangement if the shortcut erases a choice.

## Current examples

- **03 First Light.** Transfer Liquid → Flammable Nearby draws heat from lava. Ahead misses both wells. In **09 The Siphon**, aim Transfer Hot → Liquid ↘ and Give Meltable Ahead.
- **10 The Last Grain.** Give Flammable Nearby shares the pulse with cork. Aim ↖ for timber. In **16 The Plug**, Pick up ↑ opens the braid. Drop frees cargo space for the sand on the next pass. In **19 The Shuttle**, aim ↖ before Pick up ←.
- **39 The Frozen Sill.** Use Transfer Hot → Meltable Nearby followed by Give Liquid Ahead to leave 52 heat in the lava. Give Meltable Ahead and Transfer Hot → Liquid ↘ use the upper well across Nib.
- **25 The Wet Fuse.** Empty the pool by scooping or escape without scooping. Give Wet + Flammable Nearby reaches wet flax before it falls. A dry beam also attracts ordinary Flammable. Both the targeted burn and the delivery still work.
- **100 The Last Crossing.** Loose pumice under the charcoal keeps the buoyant, absorbent block while leaving the fuel easy to identify. **98 Ember Stair** keeps the rush. Aim Take Flammable ↘ at the charcoal. Omitting the final Give restores the loop trap.
- **Spark in the original audit.** Heavy can replace a plain Push or Pull in 27 slots across 17 rooms while preserving escape. All 27 change the recorded interaction pattern and 26 change the exit time. A fixed wall still moves Nib by recoil. Compare the highlighted contact before treating two solutions as equivalent.

## Directional Transfer checks

At the time of this audit, the [campaign replay](../test/campaign_test.dart) covered 254 successful programs across 120 rooms. See the [score table](04n-room-scores.md) for individual results. The [star tests](../test/star_routes_test.dart) also check alternatives that earn different bonuses.

A separate sweep tried every [single instruction](../tool/glyph_choices.dart) in the nine rooms with revised boards or starting heat. None escaped within the 180-second forecast. An unresolved run is still in progress at that cutoff.

| Play | Room | Change | Attempts | Unresolved |
|---|---|---|---:|---:|
| 13 | The Heat Thief | Start the iron at 8 so Take ↓ can keep the ice solid. | 260 | 0 |
| 25 | The Wet Fuse | Align iron behind Nib and leave the dry beam above. | 334 | 0 |
| 40 | The Tap | Put copper behind Nib and glass ahead. | 334 | 0 |
| 42 | Three Chimneys | Lower the middle pane so water can supply it across Nib. Start with 42 heat. | 260 | 0 |
| 45 | The Chimney | Move the iron beside the knot for Nearby. | 334 | 0 |
| 46 | The Fork | Start with 12 heat so both exit timbers can burn. | 334 | 0 |
| 47 | The Dry Well | Align the iron and place the moss below the flax. Reward a three-slot escape. | 334 | 4 |
| 49 | Rekindling | Move the lower iron beside the knot and start with 13 heat. | 334 | 0 |
| 50 | The Pendulum | Start with 16 heat and reward leaving the iron hot. | 334 | 14 |

All 18 unresolved programs used Push or Pull. The [Kilns guide](04d-kilns.md) gives the revised routes and measurements in design order.

## Historical rebalancing and measurements

Allowing water at zero to supply Transfer initially produced 34 one-glyph rooms. The first layout changes reduced that to 26. The next two passes reduced the campaign count first to 23 and then to 15. Flame has 12. All eight newly revised rooms have two-glyph solutions. None of the 2,672 single-glyph trials in those rooms escaped within the forecast. Of those trials, 73 reached the time limit without a final outcome. The remaining single-glyph escapes in Flame are in 01–04, 06, 08, 10, 12, 14, 18, 22 and 36. Flame now opens with four simple rooms. From 05 onward no two adjacent Flame rooms have a demonstrated single-glyph escape. A direct route can still be a useful lesson alongside an optional loop.

| Play | Change | Decision preserved |
|---|---|---|
| 11 The Kickoff | Sand blocks the last bend. | Burn timber or push and wait before scooping. |
| 14 The Undercroft | The first bonus now rewards a four-cell circuit. | Give Meltable Nearby escapes. Add Push Nearby to circle back. |
| 16 The Plug | Sand rests on the braid and beside Nib. | Empty the load for the next scoop or use it to lift the rush. |
| 17 The Leak | Sand blocks both branches. A dry timber competes with the wet braid. | Join Wet and Flammable, move water, or time the upper scoop. |
| 19 The Shuttle | A cold iron seam draws heat from the upper rush. | Aim at timber and scoop sand, or make the delivery circuit. |
| 20 The Rain Room | A pocket above the comb leaves space to turn. | Go straight right, circle to that exit or clear the lower branch. |
| 21 Over the Crest | Sand lies beyond both gates. | Wait for water to reach the rush before scooping, or open the timber route. |
| 24 The Skating Hall | A rush guards the left passage and pitch guards the upper one. | Use water or time a burn to leave with sand. |
| 36 The Thaw Line | The lower outlet turns past a sand pile. | Melt the ice to wet the rush or heat the rush directly. |
| 28 The Drip | Sand closes both exits. | Reuse Drop and Pick up below or push before releasing the water on the left. |
| 30 The Copper Tree | Sand waits beyond both thermal paths. | Choose the pitch or ice and aim the next scoop. |
| 31 The Dry Span | A swollen braid closes the lower bend. | Heat the upper path or use a timed thaw, then remove water from the braid. |
| 32 The Wrong Bank | Timber and sand guard the left bank. | Keep the reserve by draining the braid above, or burn through to the left. |
| 33 The Copper Fork | Both branches lead to sand. | Release cargo on the lower route or clear the right branch. |
| 34 The Narrow Landing | A turn separates the glass and fuel from the return passage. | Follow the turn with Ahead or aim at each sand pile separately. |
| 53 A Cold Spark | Granite at the upper bend replaces ice. | Cut through the shelf or leave it intact. |
| 60 Breakwater | An extra water pocket changes the local supply. | Choose a channel or take the return circuit. |
| 65 Undertow | The upper bend widens beside granite. | All three exits and the lower circuit remain. |
| 73 Ice Raft | The lower shelf extends one cell farther left. | Swim underneath or release the lower block. |
| 89 The Two Wells | Granite bounds the upper well. | Split cooling between both wells and time the thaw. |

The 255 recorded solutions cover 245 different combinations of exits, contacts, circuits and shutter openings. 94 rooms have at least two such combinations. Ten retain routes with and without a circuit.

## Scope and results

For every room, the [menu generator](../tool/glyph_choices.dart) compiles all legal single marks for that form and editor. For the shortest recorded strip by occupied slots, take the first in a tie. Change one slot at a time while retaining its reach, using Nearby where the old slot had no reach. Include actions without reach and deduplicate identical strips. Single-slot references are covered by the solo pass. The simulation follows each attempt for up to 180 game seconds.

The room table covers the full campaign, including fresh simulations for every changed layout and reference strip.

| Trial | Attempts | Escaped |
|---|---:|---:|
| Single glyph | 34,244 | 48 |
| One replacement | 8,543 | 564 |

Across both passes, 1,415 attempts reached the time limit. These remain unresolved. 210 escapes use an essential mark absent from the room’s references. A trapped loop repeats a state or a pattern of impulses without progress. A successful circuit revisits a cell after at least four different cells and still reaches an exit.

The [extra-slot pass](../tool/glyph_context.dart) inserts a Nearby or reachless mark before or after a short reference. It samples combinations without enumerating every possible strip.

Try Push Nearby before Give Flammable Nearby in 14 The Undercroft, or Give Liquid Nearby before Give Liquid ↑ and Take Meltable Ahead in 61 Cross Current. Both insertions lead to a different exit.

## How Nib directs Transfer in the original audit

[Focused replays](../tool/thermal_probes.dart) separate passive conduction from a directed glyph. Nib follows the direction chosen by the player. Available heat at the source and free capacity at the target limit the pulse. Equal or reversed temperature differences still allow a transfer.

- In The Leak, Wait 3 followed by Pick up ↓ also reaches the lower exit. Timing lets the scoop act on different materials as Nib moves.
- In The Kickoff, try Transfer Liquid → Flammable Ahead followed by Pick up →. Freezing water can now supply heat to fuel without a lava well.
- In White Mortar, Give Liquid ← / Pick up ← / Transfer Liquid → Meltable Ahead also escapes. In Ballast, try Give Liquid ↓ / Transfer Liquid → Meltable Ahead / Pull Heavy ↗. These routes change the recorded contacts while retaining the original star routes.
- In First Rime, Transfer Liquid → Meltable Nearby cools water below 0 and divides the released heat between two ice faces. With one full recipient, two full pulses take the pair from 0 / −8 through −4 / −4 to −8 / 0.
- Give Liquid ↑ followed by Take Meltable Nearby can leave two ice cells at −6. Hot skips both. Transfer Meltable → Meltable can recover the two units already absorbed by one and deliver them to the other. Explicitly choosing Meltable also lets the player transfer that energy into warmer water.
- The [conservation audit](../tool/transfer_audit.dart) checked all 4,000 single Liquid-source transfers in the 100 thermal rooms, sampling each beat and the final step. A returning drop in The Skating Hall exposed a full-pool overflow. Reopening adjacent shelf space fixed it. No mass or energy discrepancies remained in this pass.
- In Cold Shoulder, Give Flammable ←, Give Flammable Nearby and Transfer Flammable → Flammable Nearby move timber from 2 and 6 to 0 and 8. This is a directed transfer. Contact alone follows the temperature gradient.

## Room results

These are the play numbers at the time of the original audit. Match by title in the [current order](04o-campaign-order.md) before trying an example.

Numbers follow Home. **Solo** and **Swap** show escapes / attempts. **Contact** counts single marks that applied a pulse or physical action. **Limit** counts unresolved solo and swap attempts. **Other** counts escapes using an essential mark absent from the room’s references. The last column gives one such strip in execution order. Each dot joins the parts of a single instruction in this notation. A space starts another slot. In Draw, keep Transfer endpoints separate and touch only the properties of a joined sign.

| Play | Room | Solo | Contact | Swap | Limit | Other | Example |
|---:|---|---:|---:|---:|---:|---:|---|
| 01 | Kindling | 3 / 260 | 3 | – | 0 | 2 | `give.flammable.nearby` |
| 02 | Thin Glass | 3 / 260 | 3 | – | 0 | 2 | `give.meltable.nearby` |
| 03 | First Light | 4 / 260 | 9 | – | 0 | 3 | `transfer.liquid.flammable.ahead` |
| 04 | The Cork Lift | 3 / 334 | 27 | – | 1 | 2 | `push.ahead` |
| 05 | The Other Diamond | 0 / 260 | 8 | 2 / 50 | 0 | 2 | `give.meltable.ahead transfer.liquid.flammable.ahead` |
| 06 | The Interval | 2 / 334 | 30 | – | 6 | 1 | `push.nearby` |
| 07 | The Cistern | 0 / 260 | 5 | 0 / 50 | 0 | 0 | – |
| 08 | The Drawbridge | 4 / 334 | 38 | – | 10 | 3 | `give.flammable.ahead` |
| 09 | The Siphon | 0 / 260 | 10 | 1 / 50 | 0 | 1 | `transfer.liquid.liquid.ahead give.meltable.ahead` |
| 10 | The Last Grain | 4 / 334 | 31 | – | 11 | 2 | `pickUp.ahead` |
| 11 | The Kickoff | 0 / 334 | 47 | 1 / 72 | 15 | 1 | `transfer.liquid.flammable.ahead pickUp.right` |
| 12 | The Spillway | 4 / 334 | 48 | – | 14 | 3 | `give.flammable.nearby` |
| 13 | The Heat Thief | 0 / 260 | 7 | 9 / 50 | 2 | 8 | `give.hot.ahead give.meltable.ahead` |
| 14 | The Undercroft | 5 / 334 | 29 | – | 16 | 3 | `give.flammable.down` |
| 15 | The Counterweight | 0 / 334 | 29 | 0 / 72 | 10 | 0 | – |
| 16 | The Plug | 0 / 334 | 39 | 0 / 72 | 12 | 0 | – |
| 17 | The Leak | 0 / 334 | 59 | 2 / 72 | 17 | 1 | `wait3 pickUp.down` |
| 18 | The Elbow | 2 / 334 | 25 | – | 12 | 1 | `give.flammable.downLeft` |
| 19 | The Shuttle | 0 / 334 | 53 | 0 / 72 | 20 | 0 | – |
| 20 | The Rain Room | 0 / 334 | 44 | 0 / 72 | 24 | 0 | – |
| 21 | Over the Crest | 0 / 334 | 30 | 0 / 72 | 8 | 0 | – |
| 22 | The Conservatory | 3 / 334 | 54 | – | 14 | 2 | `give.flammable.downRight` |
| 23 | First Draw | 0 / 334 | 58 | 0 / 72 | 18 | 0 | – |
| 24 | The Skating Hall | 0 / 334 | 51 | 0 / 72 | 15 | 0 | – |
| 25 | The Wet Fuse | 0 / 334 | 35 | 14 / 108 | 15 | 12 | `transfer.flammable.meltable.ahead transfer.hot.meltable.ahead give.flammable.down` |
| 26 | The Thaw Line | 0 / 334 | 41 | 0 / 72 | 10 | 0 | – |
| 27 | The Foundry | 0 / 260 | 5 | 1 / 50 | 0 | 0 | – |
| 28 | The Drip | 0 / 334 | 39 | 0 / 72 | 10 | 0 | – |
| 29 | Cold Shoulder | 0 / 260 | 15 | 1 / 50 | 0 | 1 | `transfer.hot.hot.ahead give.meltable.ahead` |
| 30 | The Copper Tree | 0 / 334 | 63 | 2 / 72 | 19 | 2 | `give.flammable.downRight pickUp.right` |
| 31 | The Dry Span | 0 / 334 | 39 | 0 / 72 | 12 | 0 | – |
| 32 | The Wrong Bank | 0 / 334 | 37 | 0 / 72 | 2 | 0 | – |
| 33 | The Copper Fork | 0 / 334 | 37 | 0 / 72 | 24 | 0 | – |
| 34 | The Narrow Landing | 0 / 334 | 38 | 4 / 72 | 4 | 4 | `give.flammable.up give.meltable.up` |
| 35 | The Long Fuse | 0 / 260 | 5 | 3 / 50 | 0 | 3 | `take.meltable.ahead give.meltable.ahead` |
| 36 | The Cathedral | 3 / 334 | 38 | – | 4 | 2 | `give.flammable.nearby` |
| 37 | The Thirsty Banks | 0 / 260 | 14 | 4 / 50 | 0 | 3 | `transfer.liquid.liquid.ahead give.flammable.ahead` |
| 38 | The Firebreak | 0 / 260 | 14 | 5 / 50 | 0 | 5 | `transfer.liquid.flammable.nearby give.flammable.ahead` |
| 39 | The Frozen Sill | 0 / 260 | 11 | 3 / 50 | 0 | 2 | `transfer.liquid.meltable.ahead give.liquid.ahead` |
| 40 | The Tap | 0 / 334 | 32 | 12 / 108 | 14 | 11 | `transfer.flammable.hot.ahead transfer.hot.meltable.ahead transfer.hot.flammable.ahead` |
| 41 | Low Tide | 0 / 334 | 40 | 1 / 72 | 14 | 1 | `pickUp.downRight push.looseWet.nearby` |
| 42 | Three Chimneys | 0 / 260 | 7 | 7 / 75 | 0 | 6 | `take.flammable.nearby give.meltable.ahead give.flammable.nearby` |
| 43 | The Hopper | 0 / 334 | 30 | 2 / 108 | 24 | 2 | `pickUp.left pull.downLeft drop` |
| 44 | Return Flame | 0 / 334 | 28 | 5 / 108 | 2 | 5 | `give.hot.upRight give.flammable.upRight transfer.flammable.flammable.right` |
| 45 | The Chimney | 0 / 334 | 31 | 0 / 108 | 2 | 0 | – |
| 46 | The Fork | 0 / 334 | 29 | 8 / 144 | 4 | 8 | `give.hot.right give.flammable.right transfer.flammable.flammable.upRight transfer.hot.flammable.ahead` |
| 47 | The Dry Well | 0 / 334 | 36 | 1 / 180 | 17 | 1 | `give.flammable.up give.hot.up transfer.hot.meltable.ahead pickUp.left drop` |
| 48 | The Pump | 0 / 334 | 34 | 2 / 216 | 76 | 2 | `pickUp.downLeft push.heavy.right push.right wait3 wait3 drop` |
| 49 | Rekindling | 0 / 334 | 31 | 0 / 252 | 14 | 0 | – |
| 50 | The Pendulum | 0 / 334 | 34 | 3 / 216 | 142 | 3 | `give.meltable.nearby pickUp.downLeft wait1 drop push.heavy.right transfer.hot.meltable.ahead` |
| 51 | Borrowed Fire | 3 / 334 | 101 | – | 6 | 2 | `transfer.liquid.meltable.ahead` |
| 52 | First Rime | 0 / 334 | 89 | 0 / 72 | 15 | 0 | – |
| 53 | A Cold Spark | 0 / 334 | 81 | 0 / 72 | 12 | 0 | – |
| 54 | A Foothold | 0 / 334 | 94 | 0 / 72 | 10 | 0 | – |
| 55 | Let It Sink | 0 / 334 | 103 | 0 / 72 | 6 | 0 | – |
| 56 | Trading Places | 0 / 334 | 129 | 0 / 72 | 14 | 0 | – |
| 57 | The Short Pool | 0 / 334 | 148 | 0 / 72 | 14 | 0 | – |
| 58 | Breakwater | 0 / 334 | 180 | 1 / 72 | 17 | 1 | `pickUp.up take.meltable.ahead` |
| 59 | Buoyancy | 0 / 334 | 96 | 0 / 72 | 13 | 0 | – |
| 60 | A Competing Supply | 0 / 334 | 96 | 0 / 72 | 8 | 0 | – |
| 61 | Cross Current | 0 / 334 | 108 | 0 / 72 | 7 | 0 | – |
| 62 | Hot Spring | 0 / 334 | 121 | 0 / 72 | 8 | 0 | – |
| 63 | Twin Bells | 0 / 334 | 97 | 0 / 72 | 34 | 0 | – |
| 64 | The Keel | 0 / 334 | 150 | 0 / 72 | 12 | 0 | – |
| 65 | Undertow | 0 / 334 | 95 | 0 / 72 | 21 | 0 | – |
| 66 | The Salt Line | 0 / 334 | 67 | 0 / 72 | 8 | 0 | – |
| 67 | Split Pan | 0 / 334 | 79 | 0 / 72 | 8 | 0 | – |
| 68 | Double Wash | 0 / 334 | 87 | 0 / 72 | 19 | 0 | – |
| 69 | Mother Liquor | 0 / 334 | 95 | 0 / 72 | 18 | 0 | – |
| 70 | First Drops | 0 / 334 | 82 | 0 / 72 | 13 | 0 | – |
| 71 | Rain Shadow | 0 / 334 | 85 | 0 / 72 | 9 | 0 | – |
| 72 | High Water | 0 / 334 | 70 | 0 / 72 | 13 | 0 | – |
| 73 | Ice Raft | 0 / 334 | 88 | 0 / 72 | 14 | 0 | – |
| 74 | The Calving | 0 / 334 | 97 | 0 / 72 | 19 | 0 | – |
| 75 | The Icefall | 0 / 334 | 98 | 0 / 72 | 15 | 0 | – |
| 76 | Fire Tongue | 0 / 334 | 88 | 0 / 72 | 8 | 0 | – |
| 77 | Cinder Lake | 0 / 334 | 97 | 0 / 72 | 14 | 0 | – |
| 78 | The Undertide | 0 / 334 | 117 | 0 / 72 | 70 | 0 | – |
| 79 | The Last Crossing | 0 / 334 | 139 | 0 / 72 | 12 | 0 | – |
| 80 | The Loom | 0 / 334 | 103 | 29 / 108 | 19 | 0 | – |
| 81 | Brine Lock | 0 / 334 | 72 | 0 / 108 | 8 | 0 | – |
| 82 | Salt Marsh | 0 / 334 | 102 | 30 / 108 | 15 | 0 | – |
| 83 | Twin Falls | 0 / 334 | 91 | 27 / 108 | 15 | 0 | – |
| 84 | Thin Neck | 0 / 334 | 89 | 1 / 108 | 15 | 1 | `give.liquid.left take.meltable.ahead pickUp.downLeft` |
| 85 | Cold Storage | 0 / 334 | 88 | 30 / 108 | 8 | 0 | – |
| 86 | Banked Fire | 0 / 334 | 57 | 0 / 108 | 10 | 0 | – |
| 87 | The Long Burn | 0 / 334 | 55 | 0 / 108 | 4 | 0 | – |
| 88 | The Kiln Mouth | 0 / 334 | 82 | 0 / 108 | 14 | 0 | – |
| 89 | The Two Wells | 0 / 334 | 94 | 60 / 144 | 6 | 0 | – |
| 90 | Ballast | 0 / 334 | 89 | 4 / 108 | 16 | 4 | `give.liquid.down transfer.liquid.meltable.ahead pull.heavy.upRight` |
| 91 | Slipstream | 0 / 334 | 87 | 0 / 108 | 10 | 0 | – |
| 92 | The Shallows | 0 / 334 | 88 | 57 / 144 | 6 | 1 | `give.liquid.right transfer.liquid.meltable.ahead give.liquid.left pickUp.nearby` |
| 93 | First Wash | 0 / 334 | 83 | 27 / 108 | 12 | 0 | – |
| 94 | The Salt Wheel | 0 / 334 | 89 | 7 / 108 | 18 | 7 | `give.liquid.down transfer.liquid.meltable.ahead pull.heavy.upRight` |
| 95 | White Mortar | 0 / 334 | 87 | 31 / 108 | 14 | 1 | `give.liquid.left pickUp.left transfer.liquid.meltable.ahead` |
| 96 | The Catch Basin | 0 / 334 | 81 | 29 / 108 | 17 | 0 | – |
| 97 | The Flue | 0 / 334 | 54 | 28 / 144 | 12 | 0 | – |
| 98 | Hot Coals | 0 / 334 | 122 | 28 / 108 | 10 | 0 | – |
| 99 | Ember Stair | 0 / 334 | 79 | 2 / 144 | 13 | 2 | `give.liquid.right take.flammable.downRight take.meltable.ahead transfer.liquid.meltable.up` |
| 100 | The Last Degree | 0 / 334 | 110 | 5 / 144 | 5 | 5 | `give.flammable.nearby give.liquid.nearby take.meltable.right push.left` |
| 101 | Open Circuit | 4 / 94 | 24 | – | 5 | 3 | `push.nearby` |
| 102 | In Series | 1 / 94 | 40 | – | 11 | 0 | – |
| 103 | Afterthought | 0 / 94 | 34 | 4 / 24 | 13 | 4 | `push.heavy.right push.right` |
| 104 | Shelter | 0 / 94 | 34 | 6 / 24 | 13 | 6 | `push.heavy.left push.left` |
| 105 | The Steel Return | 0 / 94 | 42 | 2 / 24 | 11 | 2 | `push.heavy.left wait3` |
| 106 | First Contact | 0 / 94 | 34 | 2 / 24 | 16 | 2 | `push.heavy.right wait3` |
| 107 | False Twin | 0 / 94 | 38 | 2 / 24 | 13 | 2 | `push.heavy.left wait3` |
| 108 | The Handoff | 0 / 94 | 31 | 2 / 24 | 13 | 2 | `wait1 pull.heavy.right` |
| 109 | Round Again | 0 / 94 | 26 | 2 / 36 | 2 | 2 | `push.looseElectrical.left push.right give.chargeable.nearby` |
| 110 | Draw In | 0 / 94 | 33 | 2 / 36 | 0 | 2 | `wait1 pull.heavy.right give.chargeable.down` |
| 111 | Follow Through | 0 / 94 | 26 | 3 / 36 | 0 | 3 | `push.heavy.right wait3 give.chargeable.downRight` |
| 112 | In the Lee | 0 / 94 | 22 | 4 / 36 | 0 | 4 | `push.heavy.right wait3 give.chargeable.nearby` |
| 113 | The Short Branch | 0 / 94 | 28 | 4 / 48 | 0 | 4 | `wait1 push.right wait3 give.chargeable.nearby` |
| 114 | Right of Way | 0 / 94 | 26 | 4 / 48 | 0 | 4 | `push.heavy.left wait3 push.right give.chargeable.nearby` |
| 115 | Crosswind | 0 / 94 | 26 | 6 / 48 | 0 | 6 | `push.heavy.left wait1 push.right give.chargeable.nearby` |
| 116 | Eye of the Storm | 0 / 94 | 26 | 5 / 48 | 0 | 4 | `push.heavy.right wait1 push.left give.chargeable.nearby` |
| 117 | Passing Contact | 0 / 94 | 28 | 8 / 60 | 0 | 7 | `wait1 push.right push.right wait3 give.chargeable.nearby` |
| 118 | Break Before Make | 0 / 94 | 32 | 8 / 60 | 0 | 8 | `push.heavy.right wait3 push.left wait3 give.chargeable.nearby` |
| 119 | The Quiet Beat | 0 / 94 | 26 | 5 / 60 | 0 | 5 | `wait1 push.heavy.right wait2 push.left give.chargeable.nearby` |
| 120 | The Relay | 0 / 94 | 26 | 6 / 72 | 0 | 6 | `push.heavy.left push.right wait3 wait2 push.right give.chargeable.upLeft` |

## Repeat the review

Run `bin/flutter test --no-pub tool/glyph_audit.dart -r expanded`. To isolate a room, add `--dart-define=ROOMS=firstLight,siphon` with the required enum names. Each AUDIT record contains the reference strips, outcomes and example programs. Add `--dart-define=CONTEXT=true` to record the extra-slot comparisons. Run `bin/flutter test --no-pub tool/room_scores.dart tool/thermal_probes.dart tool/transfer_audit.dart -r expanded` for the reference scores and directed heat examples.
