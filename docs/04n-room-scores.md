# 04N · Comparing all 120 rooms

Room numbers here refer to the original designs. Look up the [playable order by form and complexity](04o-campaign-order.md).

[Design index](README.md) · [Previous review](04m-progression.md) · [Replay tool](../tool/room_scores.dart) · [Stars](04c-stars.md)

## Results

The [glyph audit](04p-glyph-audit.md) found 12 Flame rooms with a single-glyph escape. All eight rooms revised in the latest pass have a two-glyph solution and two working exits. In The Rain Room, compare `Br Cr` with `Br PHx Cr Pl` to see a circuit to the same exit. In The Narrow Landing, compare `GWx Mu` with `Cu Mu` to open the top route with heat or a scoop. The Kickoff adds sand near the outlet, The Leak places sand along both routes, and The Dry Span uses the earlier wet braid. In The Undercroft, `Mx Px` takes a circuit and `Mx` exits directly.

The previous 228 successful strips covered 220 distinct solutions by the test below. The updated book has **255 successful strips and 245 distinct solutions**. Rooms with at least two distinct solutions rose from 89 to 94. The number of rooms with a demonstrated circuit rose from four to ten. Each also has a reference escape without that circuit. The number of observed outlets stayed at 160. Some gains come from discovering new ways through the same layouts. These counts measure demonstrated choices in the reference set, not every possible solution.

| Room | Change and check |
|---|---|
| 03 First Light | Three Take Liquid Nearby slots then Give Flammable Ahead alongside direct Transfer. The reserve and immediate donor differ. |
| 33 The Shuttle | `Cz Pl D Pr` moves water, turns around the braid and exits below. Keep both the original timed delivery and the quick left exit. |
| 46 The Wet Fuse | A dry beam over Nib competes with wet flax. `THM THM GWx B` heats the flax before the fall. Replacing GWx with GFx spends the reserve on dry fuel. A downward cast after the fall still allows an escape without the new star. |
| 54 A Foothold and 91 Banked Fire | Teach Take as warming fuel. Preserve the direct swim and the choice to spare charcoal. |
| 60 Breakwater | `Pr GLl AM PHd` returns through the lower channel as cold changes. Both original exit goals remain. |
| 62 Ballast and 64 Cross Current | `GLd AM PWr` and `GLu AM PWx` act on wet loose pieces. In 64 an unfiltered nearby push can recoil from a wall. Retain the old 62 circuit. |
| 70 Undertow | Compare `PHe GLu Pz AMd` and `GLu Pc Pq AMd`. The paths circle opposite sides of the junction before escaping below. All three exits remain. |
| 102 The Short Branch | Take can withdraw the initial charge. Try the wrong direction and see the pulse launch. A reversal only works before launch. |
| 106 Draw In | `Wx 2 Lr Qx` holds the second charge between beats. Removing Take loses a pulse. The original three-slot route earns a separate star. |
| 107 In Series | A one-slot Heavy wall solution and two separate jumper pushes are both valid. The simpler solution explains the drop in measured complexity. |
| 109 Follow Through | Show the reason to climb. `Pr 1 Qx` loses contact while `Pr 2 Qx` keeps it. Preserve the directional refill. |
| 115 False Twin | Mica now competes on the opposite side. `PEx 1 3` and `Pl 3` work. Unqualified `Px 1 3` stalls and `PHx 1 3` loops. The two wins move the same piece. The metric counts one physical family even though targeting differs. |
| 118 Round Again | The new side gap permits a four-cell circuit through the lower shutter. `Pl Pr Qx PHx Pl PHz` comes back with the upper gate open. Keep `Pl Pr Qx` for the compact solution. |
| 120 Eye of the Storm | The two opening orders have separate stars. `Pr 1 Pl Qx` opens the upper shutter first. The longer lower-first strip exits sooner. |

Codes follow [the replay parser](../test/deepworks_test.dart). GW selects Wet + Flammable, PW selects Loose + Wet and PE selects Loose + Electrically conductive. W withdraws charge and Q gives it. Lowercase x means Nearby. The [detour search](../tool/find_returns.dart) explores seeded impulse and wait changes. Only winning routes added to the campaign references contribute here.

## How to use the two measures

- **Complexity C** is the lowest observed sum of occupied slots, distinct actions that actually change a target or exchange a resource, and one timing point if the strip uses Wait. Count each active verb once even if it repeats. Wait already takes a slot. A high score suggests a planning burden. A low score may reward a clever shortcut. This is an upper bound on the cheapest solution under this formula.
- **Variety V** is a proxy for interestingness, from 0 to 8. Count one point per extra physical solution family up to three, one per extra exit up to two, two for a spatial circuit and one when the same instruction reaches a different target set on a later beat. A single recorded solution provides limited evidence. Aim precision, humour, surprise, visual clarity and perceived difficulty still require playtesting.
- **Family** groups successful runs by exit, whether they circle back, the order shutters open and the set of action and target contacts. Thermal contacts use object identities and donor. Physical contacts use cell coordinates. Timing differences alone usually collapse. One sliding object can also cross several contact cells. **Switch** includes a changed donor or a moving contact. A **loop** closes a contiguous path containing at least four distinct cells. Bare reversals and failed endless loops do not count.

Run `bin/flutter test --no-pub tool/room_scores.dart -r expanded` from the worktree. It checks every reference escape and prints room, C, V, strips, families, exits, loop and switch. Use the same sample before and after a physics change. When adding a new route, distinguish the improvement in coverage from a change in the board. The left values in the table preserve the original review baseline. RISE flags a jump of four or more complexity points from the preceding room. Check chapter introductions separately before treating a jump as a problem.

## Original ordering review

The observations below predate the reorder. The replay tool now prints play numbers and checks the complexity used to pace Flame and sort the other forms.

- **22 and 26** jump sharply in complexity. Check whether early players can predict drop timing and braking after the simpler scoop in 20. Keep 28 as the four-exit synthesis even though a short escape exists.
- **43** jumps from 4 to 10 and drops to 5 in 44. Trial The Pump after The Chimney in a playtest sequence, preserving the first resin lesson before its reuse. The numerical jump alone does not justify renumbering saves.
- **55, 102, 105 and 108** rise at least four points. Check that the previous room taught the required aim or delay. In Spark compare 104 before 102 as a teaching experiment. A two-jumper puzzle can teach motion before a second pulse introduces timing.
- **25** remains a delivery and dry-exit comparison. The bounded search did not produce a convincing return here. Use 33 for the first demonstrated circuit. **39, 41 and 115** have several reference strips but a single observed family. Look for a different physical outcome before adding more timing variants.

## Room scores

C and V show before → after where changed. The other columns describe current references.

| Room | C | V | Strips | Families | Exits | Loop | Switch |
|---|---:|---:|---:|---:|---:|---|---|
| 01 Kindling | 2 | 0 | 1 | 1 | 1 | – | – |
| 02 Thin Glass | 2 | 0 | 1 | 1 | 1 | – | – |
| 03 First Light | 2 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 04 The Siphon | 4 | 0 | 1 | 1 | 1 | – | – |
| 05 The Frozen Sill | 4 | 1 | 2 | 2 | 1 | – | – |
| 06 The Other Diamond | 3 | 2 | 2 | 2 | 1 | – | yes |
| 07 The Foundry | 4 | 1 | 2 | 2 | 1 | – | – |
| 08 Cold Shoulder | 4 | 2 | 2 | 2 | 1 | – | yes |
| 09 The Long Fuse | 4 | 2 | 2 | 2 | 1 | – | yes |
| 10 The Cistern | 3 | 2 | 2 | 2 | 1 | – | yes |
| 11 The Thirsty Banks | 4 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 12 The Firebreak | 4 | 2 | 2 | 2 | 1 | – | yes |
| 13 The Heat Thief | 3 | 1 | 2 | 2 | 1 | – | – |
| 14 Three Chimneys | 5 | 6 | 6 | 5 | 3 | – | yes |
| 15 The Cork Lift | 2 | 2 | 2 | 2 | 1 | – | yes |
| 16 The Interval | 2 | 2 | 2 | 2 | 1 | – | yes |
| 17 The Kickoff | 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 18 The Drawbridge | 2 | 1 | 2 | 1 | 1 | – | yes |
| 19 The Elbow | 2 | 2 | 2 | 2 | 1 | – | yes |
| 20 The Last Grain | 2 | 1 | 2 | 2 | 1 | – | – |
| 21 The Dry Span | 2 → 4 | 2 | 2 | 2 | 1 | – | yes |
| 22 The Spillway | 6 → 2 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 23 The Counterweight | 4 | 3 | 2 | 2 | 2 | – | yes |
| 24 The Undercroft | 6 → 2 | 3 → 7 | 4 | 4 | 2 | yes | yes |
| 25 The Rain Room | 2 → 4 | 3 → 6 | 3 | 3 | 2 | yes | yes |
| 26 The Skating Hall | 8 → 3 | 3 → 5 | 4 | 4 | 2 | – | yes |
| 27 The Copper Tree | 2 → 4 | 3 → 4 | 3 | 3 | 2 | – | yes |
| 28 The Cathedral | 2 | 6 | 4 | 4 | 4 | – | yes |
| 29 The Plug | 4 | 2 → 3 | 2 | 2 | 2 | – | yes |
| 30 The Leak | 2 → 4 | 2 → 4 | 3 | 3 | 2 | – | yes |
| 31 The Thaw Line | 2 → 4 | 2 → 4 | 3 | 3 | 2 | – | yes |
| 32 The Drip | 2 → 4 | 3 | 2 | 2 | 2 | – | yes |
| 33 The Shuttle | 4 | 3 → 6 | 3 | 3 | 2 | yes | yes |
| 34 Over the Crest | 2 → 4 | 2 | 2 | 2 | 2 | – | – |
| 35 The Wrong Bank | 2 → 4 | 2 → 3 | 2 | 2 | 2 | – | yes |
| 36 The Copper Fork | 2 → 4 | 2 → 3 | 2 | 2 | 2 | – | yes |
| 37 The Narrow Landing | 2 → 3 | 3 → 4 | 3 | 3 | 2 | – | yes |
| 38 The Conservatory | 4 → 2 | 5 → 6 | 5 | 5 | 3 | – | yes |
| 39 First Draw | 4 | 0 | 2 | 1 | 1 | – | – |
| 40 The Tap | 4 | 1 | 2 | 1 | 1 | – | yes |
| 41 The Hopper | 5 | 0 | 2 | 1 | 1 | – | – |
| 42 Low Tide | 4 | 2 | 2 | 2 | 1 | – | yes |
| 43 The Pump | 10 | 1 | 2 | 1 | 1 | – | yes |
| 44 Return Flame | 5 | 2 | 2 | 2 | 1 | – | yes |
| 45 The Chimney | 5 | 1 | 2 | 1 | 1 | – | yes |
| 46 The Wet Fuse | 5 | 2 → 3 | 4 | 3 | 1 | – | yes |
| 47 The Fork | 6 | 2 | 2 | 2 | 2 | – | – |
| 48 The Dry Well | 9 | 1 | 2 | 1 | 1 | – | yes |
| 49 The Pendulum | 12 | 2 | 2 | 2 | 1 | – | yes |
| 50 Rekindling | 11 | 2 | 2 | 2 | 1 | – | yes |
| 51 First Rime | 4 | 2 | 2 | 2 | 1 | – | yes |
| 52 A Cold Spark | 4 | 2 | 2 | 2 | 1 | – | yes |
| 53 The Two Wells | 6 | 2 | 2 | 2 | 1 | – | yes |
| 54 A Foothold | 4 | 2 | 2 | 2 | 1 | – | yes |
| 55 The Last Degree | 8 | 2 | 2 | 2 | 1 | – | yes |
| 56 Let It Sink | 4 | 2 | 2 | 2 | 1 | – | yes |
| 57 Trading Places | 4 | 3 | 2 | 2 | 2 | – | yes |
| 58 The Short Pool | 4 | 2 | 2 | 2 | 1 | – | yes |
| 59 Borrowed Fire | 2 | 2 | 2 | 2 | 1 | – | yes |
| 60 Breakwater | 4 | 3 → 6 | 3 | 3 | 2 | yes | yes |
| 61 Buoyancy | 4 | 2 | 2 | 2 | 1 | – | yes |
| 62 Ballast | 6 | 4 → 5 | 3 | 3 | 1 | yes | yes |
| 63 A Competing Supply | 4 | 2 | 2 | 2 | 1 | – | yes |
| 64 Cross Current | 4 | 3 → 4 | 3 | 3 | 2 | – | yes |
| 65 Hot Spring | 4 | 2 | 2 | 2 | 1 | – | yes |
| 66 Slipstream | 6 | 2 | 2 | 2 | 1 | – | yes |
| 67 Twin Bells | 4 | 3 | 2 | 2 | 2 | – | yes |
| 68 The Keel | 4 | 3 | 2 | 2 | 2 | – | yes |
| 69 The Loom | 5 | 2 | 2 | 2 | 1 | – | yes |
| 70 Undertow | 4 | 5 → 8 | 5 | 5 | 3 | yes | yes |
| 71 The Salt Line | 4 | 2 | 2 | 2 | 1 | – | yes |
| 72 The Shallows | 6 | 2 | 2 | 2 | 1 | – | yes |
| 73 Split Pan | 4 | 3 | 2 | 2 | 2 | – | yes |
| 74 First Wash | 6 | 2 | 2 | 2 | 1 | – | yes |
| 75 The Salt Wheel | 6 | 4 | 2 | 2 | 1 | yes | yes |
| 76 White Mortar | 6 | 2 | 2 | 2 | 1 | – | yes |
| 77 Brine Lock | 5 | 2 | 2 | 2 | 1 | – | yes |
| 78 Salt Marsh | 5 | 2 | 2 | 2 | 1 | – | yes |
| 79 Double Wash | 4 | 2 | 2 | 2 | 1 | – | yes |
| 80 Mother Liquor | 4 | 5 | 3 | 3 | 3 | – | yes |
| 81 First Drops | 4 | 2 | 2 | 2 | 1 | – | yes |
| 82 Rain Shadow | 4 | 2 | 2 | 2 | 1 | – | yes |
| 83 High Water | 4 | 3 | 2 | 2 | 2 | – | yes |
| 84 The Catch Basin | 6 | 2 | 2 | 2 | 1 | – | yes |
| 85 Twin Falls | 5 | 2 | 2 | 2 | 1 | – | yes |
| 86 Thin Neck | 5 | 2 | 2 | 2 | 1 | – | yes |
| 87 Ice Raft | 4 | 2 | 2 | 2 | 1 | – | yes |
| 88 The Calving | 4 | 3 | 2 | 2 | 2 | – | yes |
| 89 Cold Storage | 5 | 2 | 2 | 2 | 1 | – | yes |
| 90 The Icefall | 4 | 7 | 3 | 3 | 3 | yes | yes |
| 91 Banked Fire | 5 | 2 | 2 | 2 | 1 | – | yes |
| 92 The Long Burn | 5 | 3 | 2 | 2 | 2 | – | yes |
| 93 Fire Tongue | 4 | 2 | 2 | 2 | 1 | – | yes |
| 94 The Flue | 6 | 2 | 2 | 2 | 1 | – | yes |
| 95 Hot Coals | 6 | 2 | 2 | 2 | 1 | – | yes |
| 96 The Kiln Mouth | 5 | 2 | 2 | 2 | 1 | – | yes |
| 97 Cinder Lake | 4 | 3 | 2 | 2 | 2 | – | yes |
| 98 Ember Stair | 6 | 2 | 2 | 2 | 1 | – | yes |
| 99 The Undertide | 4 | 6 | 3 | 3 | 2 | yes | yes |
| 100 The Last Crossing | 4 | 4 | 3 | 3 | 2 | – | yes |
| 101 Open Circuit | 2 | 0 | 1 | 1 | 1 | – | – |
| 102 The Short Branch | 7 | 0 | 1 | 1 | 1 | – | – |
| 103 Passing Contact | 8 | 0 | 1 | 1 | 1 | – | – |
| 104 The Steel Return | 4 | 0 | 1 | 1 | 1 | – | – |
| 105 Break Before Make | 8 | 0 | 1 | 1 | 1 | – | – |
| 106 Draw In | 6 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 107 In Series | 5 → 2 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 108 Right of Way | 7 | 0 | 1 | 1 | 1 | – | – |
| 109 Follow Through | 6 | 1 | 1 | 1 | 1 | – | yes |
| 110 The Relay | 9 | 0 | 1 | 1 | 1 | – | – |
| 111 First Contact | 4 | 0 | 1 | 1 | 1 | – | – |
| 112 Crosswind | 7 | 0 | 1 | 1 | 1 | – | – |
| 113 Afterthought | 3 | 0 | 1 | 1 | 1 | – | – |
| 114 Shelter | 3 | 0 | 1 | 1 | 1 | – | – |
| 115 False Twin | 4 | 0 | 2 | 1 | 1 | – | – |
| 116 The Handoff | 4 | 1 | 1 | 1 | 1 | – | yes |
| 117 In the Lee | 6 | 0 | 1 | 1 | 1 | – | – |
| 118 Round Again | 5 | 0 → 4 | 2 | 2 | 1 | yes | yes |
| 119 The Quiet Beat | 8 | 0 | 1 | 1 | 1 | – | – |
| 120 Eye of the Storm | 9 → 7 | 0 → 1 | 2 | 2 | 1 | – | – |
