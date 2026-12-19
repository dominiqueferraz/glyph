# 04N · Comparing all 250 rooms

Room numbers refer to the original designs except in the Spark audit and page summaries, which follow play order. Look up the [playable order by form and complexity](04o-campaign-order.md).

[Design index](README.md) · [Previous review](04m-progression.md) · [Replay tool](../tool/room_scores.dart) · [Stars](04c-stars.md)

## Results

The [glyph audit](04p-glyph-audit.md) found 12 Flame rooms with a single-glyph escape. All eight rooms revised in the latest pass have a two-glyph solution and two working exits. In The Rain Room, compare `Br Cr` with `Br Px Cr L` to see a circuit to the same exit. In The Narrow Landing, compare `GWx Mu` with `Cu Mu` to open the top route with heat or a scoop. The Kickoff adds sand near the outlet, The Leak places sand along both routes, and The Dry Span uses the earlier wet braid. In The Undercroft, `Mx Px` takes a circuit and `Mx` exits directly.

Compared with the preceding 505-strip set, cheaper escapes lowered C in 25 rooms. The campaign replay verified **536 successful strips and 512 distinct solutions**. There are 189 rooms with demonstrated alternatives, fourteen with a circuit and 313 observed outlets. These counts measure the [reference set](../test/campaign_test.dart). Other solutions may exist.

| Room | Change and check |
|---|---|
| 03 First Light | Three Take Liquid Nearby slots then Give Flammable Ahead alongside direct Transfer. The reserve and immediate donor differ. |
| 33 The Shuttle | `Cz Pl D Pr` moves water, turns around the braid and exits below. Keep both the original timed delivery and the quick left exit. |
| 46 The Wet Fuse | A dry beam over Nib competes with wet flax. `THM THM THM GWx B` heats the flax before the fall. Replacing GWx with GFx spends the reserve on dry fuel. A downward cast after the fall still allows an escape without the new star. |
| 54 A Foothold and 91 Banked Fire | Teach Take as warming fuel. Preserve the direct swim and the choice to spare charcoal. |
| 60 Breakwater | `PHd GLz AMd` returns through the lower channel as cold changes. Both original exit goals remain. |
| 62 Ballast and 64 Cross Current | `GLd AM Pr` pushes right in Ballast. Cross Current adds Loose + Wet with `GLu AM PWx`. In 64 an unfiltered nearby push can recoil from a wall. Retain the old 62 circuit. |
| 70 Undertow | Try `GLu Pc Pl AMd` for a return through the junction. All three exits remain. |
| 102 The Short Branch | Take can withdraw the initial charge. Try the wrong direction and see the pulse launch. A reversal only works before launch. |
| 106 Draw In | `Wx 2 Lr Qx` holds the second charge between beats. Removing Take loses a pulse. The original three-slot route earns a separate star. |
| 107 In Series | A one-slot Heavy wall solution and two separate jumper pushes are both valid. The simpler solution explains the drop in measured complexity. |
| 109 Follow Through | Show the reason to climb. `Pr 1 Qx` loses contact while `Pr 2 Qx` keeps it. Preserve the directional refill. |
| 115 False Twin | Mica now competes on the opposite side. `PEx 1 3` and `Pl 3` work. Unqualified `Px 1 3` stalls and `PHx 1 3` loops. Those two wins move the same piece. Across all three retained strips the metric counts two physical families. |
| 118 Round Again | The new side gap permits a four-cell circuit through the lower shutter. `Pl Pr Qx PHx Pl PHz` comes back with the upper gate open. Keep `Pl Pr Qx` for the compact solution. |
| 120 Eye of the Storm | The two opening orders have separate stars. `Pr 1 Pl Qx` opens the upper shutter first. The longer lower-first strip exits sooner. |

Codes follow [the replay parser](../test/deepworks_test.dart). GW selects Wet + Flammable, PW selects Loose + Wet and PE selects Loose + Electrically conductive. W withdraws charge and Q gives it. Lowercase x means Nearby. The [detour search](../tool/find_returns.dart) explores seeded impulse and wait changes. Only winning routes added to the campaign references contribute here.

## Balance by ten-room page

Each column runs from the first page of a form to its last. C measures the least expensive known escape. V counts physical differences among the retained solutions. The final column counts rooms with two or more families on each page. Adding a replay can change either score without changing the room.

| Form | Mean C by page | Mean V by page | Rooms with alternatives by page |
|---|---|---|---|
| Flame | 2.4, 3.3, 3.5, 3.6, 6.8 | 1.3, 3.9, 3.1, 2.3, 2.1 | 6, 10, 9, 9, 7 |
| Frost | 3.8, 4.0, 4.0, 4.2, 4.2 | 3.0, 3.3, 3.1, 2.9, 3.2 | 10, 10, 10, 10, 10 |
| Spark | 2.9, 3.1, 4.6, 6.8, 7.5 | 1.0, 1.3, 1.9, 1.1, 1.7 | 4, 4, 9, 7, 8 |
| Gale | 4.1, 5.4, 7.6, 8.1, 9.6 | 1.3, 1.4, 2.0, 1.6, 2.0 | 5, 5, 8, 6, 6 |
| Lodestone | 2.7, 3.7, 5.3, 6.3, 8.3 | 2.0, 1.9, 2.0, 1.7, 1.7 | 8, 8, 8, 6, 6 |

- **Flame.** Moving The Cathedral to 26 and The Thaw Line to 36 removes the dip between pages three and four. The four-point rise at 48 leads into three deliveries in The Pump, followed by the two eight-slot challenges.
- **Frost.** Shorter escapes in 19 rooms exposed a long plateau. The [pair check](../tool/frost_pairs.dart) tries twelve common freeze and thaw programs in each room. In the previous order four programs each escaped ten rooms in succession. The new maximum in this sample is three. A single pair can still clear 31 rooms in total. Judge later puzzles by their exits, deliveries and extra stars too. The Undertide and The Last Crossing finish the form.
- **Spark.** Backwash now follows Cut Loose at 137, so the braid lesson returns immediately. Passing Contact at 142 separates the later flooded rooms. A four-slot escape in The Final Split uses `Wz 3 Qz Qc`.
- **Gale.** Short Gust precedes Seed Exchange, Echo Chamber precedes Counterflow and The Last Ledge precedes Three Bends. Stone Orchard can transfer directly using `Pr Tx Cr`. This shortcut leaves a four-point rise at 195, where Over Under combines two lifts with draining and dropping cargo. Gale still has the longest programs.
- **Lodestone.** Red Ends breaks up the opening one-glyph run. Waxwing prepares the wet lift in Two Mouths. Blind Shaft can reuse the leftward Take downstairs, so it precedes Long Slide.

To probe for cheaper escapes, run `bin/flutter test --no-pub tool/campaign_shortcuts.dart tool/frost_pairs.dart -r expanded`. The first check tries blank strips, single deletions and earlier references from the same form that fit. Each PROBE line gives the room, attempts, unresolved attempts and escapes. The 180-second limit leaves some runs unresolved. Neither search proves minimum cost or predicts human solve time.

## How to use the two measures

- **Complexity C** is the lowest observed sum of occupied slots, distinct actions that actually change a target or exchange a resource, and one timing point if the strip uses Wait. Count each active verb once even if it repeats. Wait already takes a slot. A high score suggests a planning burden. A low score may reward a clever shortcut. This is an upper bound on the cheapest solution under this formula.
- **Variety V** is a proxy for interestingness, from 0 to 8. Count one point per extra physical solution family up to three, one per extra exit up to two, two for a spatial circuit and one when the same instruction reaches a different target set on a later beat. A single recorded solution provides limited evidence. Aim precision, humour, surprise, visual clarity and perceived difficulty still require playtesting.
- **Family** groups successful runs by exit, whether they circle back, the order shutters open and the set of action and target contacts. Thermal contacts use object identities and donor. Physical contacts use cell coordinates. Air and magnetic transfers record both endpoints. Timing differences alone usually collapse. One sliding object can also cross several contact cells. **Switch** includes a changed donor or a moving contact. A **loop** closes a contiguous path containing at least four distinct cells. Bare reversals and failed endless loops do not count.

Run `bin/flutter test --no-pub tool/room_scores.dart -r expanded` from the worktree. It checks every reference escape and prints room, C, V, strips, families, exits, loop and switch. Use the same sample before and after a physics change. When adding a new route, distinguish the improvement in coverage from a change in the board. The left values in the table preserve the original review baseline. RISE flags a jump of four or more complexity points from the preceding room. Check chapter introductions separately before treating a jump as a problem.

The biggest jump in the Desert is 125 to 126, where two films and two shutters require a timed refill. Room 135 adds a timed scoop after Salt Lace. The jump from 139 to 140 is four points. In 139 the first jumper already bridges a gap. In 140 Nib must position both jumpers and wait for the two reeds. The five-slot upper-first route and the six-slot lower-first route both work.

## Spark audit · play numbers 101–150

The [campaign replays](../test/campaign_test.dart) now cover **98 strips, 91 families and 54 exits** across Spark. The earlier set had 61 strips, 59 families and 50 exits. Rooms with at least two families rose from 8 to 32. A changed target during a single run can raise V even when only one family is known. A second family can also be a small variation, such as pushing both contacts instead of one.

Run `bin/flutter test --no-pub tool/spark_audit.dart -r expanded`. The [search](../tool/spark_audit.dart) tries idle, all 94 single glyphs, one replacement or insertion at every legal position, moving one slot, subsequences of the main strip and a leading Nearby scoop on each nonempty subsequence that leaves room. It retains a cheapest example per signature. The final layouts produced 35,418 distinct room and strip pairs. Of those, 795 were unresolved at the 180-second forecast horizon. The search cannot establish uniqueness or global minima.

- **Shortcuts.** One glyph worked in 101, 104–106, 109, 113, 115–116, 118–119 and 121. In 119, Give → reaches the store on a later pass. Compare it with Wait 3 then Give ↗. Try `Pr Qx` in 117, `LHq Lr Qd` in 123, `3 PEx` in 124 and `Pl Pr 3 Qc` in 148.
- **Exits.** In 105, `Pr 2` leaves on the left and `Pr PHz` on the right. In 120 compare `1 Pr` with `1 Pr PHz PHz`. In 133 compare `Pr Qx` with `Pr PHz Qx LHq`. Push Heavy ↙ and Pull Heavy ↖ change the recoil at the fork. Both lights follow the same Escape goal. In 149 the right light also awards Mastery when Nib carries brine.
- **Loops.** In 114, `PHx Pr Qx` closes a circuit in the same three slots as the direct `Pl Pr Qx`. In 126 the later gust makes that same Heavy strip go straight. Add `PHx Pl PHz` to the direct strip for the loop. The two rooms still share a second three-slot circuit, `Pl PHx Qx`. In 148 the loop uses six slots against four on the direct route. See [Ebb Return](04s-drowned-exchange.md#verified-strips).
- **Balance.** In 128, moving the left stop back one cell lets a repeated push overshoot. Try `Pz 2` or `PHx 2`. In 150, moving the shallow drain below the stores prevents `Cx Qc` from splitting them immediately. The [pulse checks](../test/drowned_exchange_test.dart) still verify both crossings. The strip `Wz 3 3 Qz 3 Qc` reverses the opening order relative to the main route.
- **One family in the retained set.** 101, 103, 106–109, 111–112, 115–116, 118–119, 129, 131, 138, 140, 142 and 145. Some probes only add incidental wall contacts. Keep the simple introductions short. The late rooms worth testing next are 131, 138, 140, 142 and 145.

## Original ordering review

The observations below predate the reorder. The replay tool now prints play numbers and checks the complexity used to compare all five forms. The Glass Desert and the Reef now interleave with other Spark locations. The current jumps of four or more points occur at play 48 The Pump and 195 Over Under, both from 6 to 10.

- **22 and 26** jump sharply in complexity. Check whether early players can predict drop timing and braking after the simpler scoop in 20. Keep 28 as the four-exit synthesis even though a short escape exists.
- **43** jumps from 4 to 10 and drops to 5 in 44. Trial The Pump after The Chimney in a playtest sequence, preserving the first resin lesson before its reuse. The numerical jump alone does not justify renumbering saves.
- **55, 102, 105 and 108** rise at least four points. Check that the previous room taught the required aim or delay. In Spark compare 104 before 102 as a teaching experiment. A two-jumper puzzle can teach motion before a second pulse introduces timing.
- **25** remains a delivery and dry-exit comparison. The bounded search did not produce a convincing return here. Use 33 for the first demonstrated circuit. **39, 41 and 115** have several reference strips but a single observed family. Look for a different physical outcome before adding more timing variants.

## Room scores

This table uses design numbers. [Play order](04o-campaign-order.md) uses the numbers shown in the app. C and V show before → after where changed. The other columns describe current references.

| Room | C | V | Strips | Families | Exits | Loop | Switch |
|---|---:|---:|---:|---:|---:|---|---|
| 01 Kindling | 2 | 0 | 1 | 1 | 1 | – | – |
| 02 Thin Glass | 2 | 0 | 1 | 1 | 1 | – | – |
| 03 First Light | 2 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 04 The Siphon | 4 | 0 → 1 | 1 | 1 | 1 | – | yes |
| 05 The Frozen Sill | 4 | 1 | 2 | 2 | 1 | – | – |
| 06 The Other Diamond | 3 | 2 | 2 | 2 | 1 | – | yes |
| 07 The Foundry | 4 | 1 | 2 | 2 | 1 | – | – |
| 08 Cold Shoulder | 4 | 2 | 2 | 2 | 1 | – | yes |
| 09 The Long Fuse | 4 → 3 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 10 The Cistern | 3 | 2 | 2 | 2 | 1 | – | yes |
| 11 The Thirsty Banks | 4 → 3 | 2 → 1 | 2 | 2 | 1 | – | – |
| 12 The Firebreak | 4 | 2 | 2 | 2 | 1 | – | yes |
| 13 The Heat Thief | 3 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 14 Three Chimneys | 5 | 6 | 5 | 5 | 3 | – | yes |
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
| 27 The Copper Tree | 2 → 4 | 3 → 2 | 2 | 2 | 2 | – | – |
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
| 40 The Tap | 4 → 3 | 1 → 0 | 2 | 1 | 1 | – | – |
| 41 The Hopper | 5 | 0 | 2 | 1 | 1 | – | – |
| 42 Low Tide | 4 | 2 | 2 | 2 | 1 | – | yes |
| 43 The Pump | 10 | 1 | 2 | 1 | 1 | – | yes |
| 44 Return Flame | 5 | 2 | 2 | 2 | 1 | – | yes |
| 45 The Chimney | 5 → 4 | 1 | 3 | 1 | 1 | – | yes |
| 46 The Wet Fuse | 5 → 4 | 3 → 4 | 5 | 4 | 1 | – | yes |
| 47 The Fork | 6 | 2 → 3 | 2 | 2 | 2 | – | yes |
| 48 The Dry Well | 9 → 6 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 49 The Pendulum | 12 | 2 | 2 | 2 | 1 | – | yes |
| 50 Rekindling | 11 | 2 | 2 | 2 | 1 | – | yes |
| 51 First Rime | 4 | 2 | 2 | 2 | 1 | – | yes |
| 52 A Cold Spark | 4 | 2 | 2 | 2 | 1 | – | yes |
| 53 The Two Wells | 6 → 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 54 A Foothold | 4 | 2 | 2 | 2 | 1 | – | yes |
| 55 The Last Degree | 8 → 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 56 Let It Sink | 4 | 2 | 2 | 2 | 1 | – | yes |
| 57 Trading Places | 4 | 3 | 2 | 2 | 2 | – | yes |
| 58 The Short Pool | 4 | 2 | 2 | 2 | 1 | – | yes |
| 59 Borrowed Fire | 2 | 2 | 2 | 2 | 1 | – | yes |
| 60 Breakwater | 4 | 3 → 6 | 3 | 3 | 2 | yes | yes |
| 61 Buoyancy | 4 | 2 | 2 | 2 | 1 | – | yes |
| 62 Ballast | 6 → 4 | 4 → 6 | 4 | 4 | 1 | yes | yes |
| 63 A Competing Supply | 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 64 Cross Current | 4 | 3 → 4 | 3 | 3 | 2 | – | yes |
| 65 Hot Spring | 4 | 2 | 2 | 2 | 1 | – | yes |
| 66 Slipstream | 6 → 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 67 Twin Bells | 4 | 3 | 2 | 2 | 2 | – | yes |
| 68 The Keel | 4 | 3 | 2 | 2 | 2 | – | yes |
| 69 The Loom | 5 → 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 70 Undertow | 4 | 5 → 8 | 4 | 4 | 3 | yes | yes |
| 71 The Salt Line | 4 | 2 | 2 | 2 | 1 | – | yes |
| 72 The Shallows | 6 → 4 | 2 | 2 | 2 | 1 | – | yes |
| 73 Split Pan | 4 | 3 | 2 | 2 | 2 | – | yes |
| 74 First Wash | 6 → 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 75 The Salt Wheel | 6 → 4 | 4 → 5 | 3 | 3 | 1 | yes | yes |
| 76 White Mortar | 6 → 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 77 Brine Lock | 5 → 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 78 Salt Marsh | 5 → 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 79 Double Wash | 4 | 2 | 2 | 2 | 1 | – | yes |
| 80 Mother Liquor | 4 | 5 | 3 | 3 | 3 | – | yes |
| 81 First Drops | 4 | 2 | 2 | 2 | 1 | – | yes |
| 82 Rain Shadow | 4 | 2 | 2 | 2 | 1 | – | yes |
| 83 High Water | 4 | 3 | 2 | 2 | 2 | – | yes |
| 84 The Catch Basin | 6 → 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 85 Twin Falls | 5 → 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 86 Thin Neck | 5 → 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 87 Ice Raft | 4 | 2 | 2 | 2 | 1 | – | yes |
| 88 The Calving | 4 | 3 | 2 | 2 | 2 | – | yes |
| 89 Cold Storage | 5 → 4 | 2 | 3 | 2 | 1 | – | yes |
| 90 The Icefall | 4 | 7 → 5 | 3 | 3 | 3 | – | yes |
| 91 Banked Fire | 5 | 2 | 2 | 2 | 1 | – | yes |
| 92 The Long Burn | 5 | 3 | 2 | 2 | 2 | – | yes |
| 93 Fire Tongue | 4 | 2 | 2 | 2 | 1 | – | yes |
| 94 The Flue | 6 → 5 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 95 Hot Coals | 6 → 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 96 The Kiln Mouth | 5 → 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 97 Cinder Lake | 4 | 3 | 2 | 2 | 2 | – | yes |
| 98 Ember Stair | 6 → 5 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 99 The Undertide | 4 | 6 | 3 | 3 | 2 | yes | yes |
| 100 The Last Crossing | 4 | 4 | 3 | 3 | 2 | – | yes |
| 101 Open Circuit | 2 | 0 | 1 | 1 | 1 | – | – |
| 102 The Short Branch | 7 | 0 | 1 | 1 | 1 | – | – |
| 103 Passing Contact | 8 | 0 | 1 | 1 | 1 | – | – |
| 104 The Steel Return | 4 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 105 Break Before Make | 8 | 0 | 1 | 1 | 1 | – | – |
| 106 Draw In | 6 → 5 | 1 → 3 | 3 | 3 | 1 | – | yes |
| 107 In Series | 5 → 2 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 108 Right of Way | 7 | 0 → 1 | 2 | 2 | 1 | – | – |
| 109 Follow Through | 6 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 110 The Relay | 9 | 0 | 1 | 1 | 1 | – | – |
| 111 First Contact | 4 | 0 | 1 | 1 | 1 | – | – |
| 112 Crosswind | 7 | 0 → 1 | 2 | 2 | 1 | – | – |
| 113 Afterthought | 3 | 0 | 1 | 1 | 1 | – | – |
| 114 Shelter | 3 → 2 | 0 | 1 | 1 | 1 | – | – |
| 115 False Twin | 4 | 0 → 2 | 3 | 2 | 1 | – | yes |
| 116 The Handoff | 4 | 1 | 1 | 1 | 1 | – | yes |
| 117 In the Lee | 6 | 0 → 1 | 2 | 2 | 1 | – | – |
| 118 Round Again | 5 | 0 → 5 | 3 | 3 | 1 | yes | yes |
| 119 The Quiet Beat | 8 → 7 | 0 → 1 | 2 | 2 | 1 | – | – |
| 120 Eye of the Storm | 9 → 7 | 0 → 1 | 2 | 2 | 1 | – | – |
| 121 Buried Copper | 2 → 4 | 0 | 1 | 1 | 1 | – | – |
| 122 Glass Hook | 2 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 123 Soft Stop | 4 → 2 | 0 → 4 | 3 | 3 | 2 | – | yes |
| 124 Second Skin | 2 | 0 | 1 | 1 | 1 | – | – |
| 125 Empty Shell | 2 → 4 | 0 → 3 | 2 | 2 | 2 | – | yes |
| 126 Slow Lane | 8 | 0 → 1 | 2 | 2 | 1 | – | – |
| 127 Vanishing Film | 3 | 0 | 1 | 1 | 1 | – | – |
| 128 Hot Wire | 5 → 4 | 0 → 2 | 4 | 3 | 1 | – | – |
| 129 Return Span | 5 | 4 → 5 | 3 | 3 | 1 | yes | yes |
| 130 Silver Seam | 7 | 0 → 1 | 2 | 2 | 1 | – | – |
| 131 Sea Fan | 2 | 0 | 1 | 1 | 1 | – | – |
| 132 Twin Pools | 2 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 133 Reef Crest | 4 | 0 → 1 | 3 | 2 | 1 | – | – |
| 134 Salt Lace | 4 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 135 Ebb Line | 8 | 0 → 1 | 2 | 2 | 1 | – | – |
| 136 Slack Water | 6 | 0 | 1 | 1 | 1 | – | – |
| 137 Backwash | 7 | 3 | 3 | 3 | 1 | – | yes |
| 138 Rain Fork | 9 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 139 The Rip Current | 4 | 0 → 3 | 2 | 2 | 2 | – | yes |
| 140 Two Tides | 8 | 1 | 2 | 2 | 1 | – | – |
| 141 Oil Slick | 5 | 0 → 1 | 2 | 2 | 1 | – | – |
| 142 High Bell | 2 | 0 | 1 | 1 | 1 | – | – |
| 143 Ballast Bell | 4 → 2 | 0 | 2 | 1 | 1 | – | – |
| 144 Salt Pin | 4 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 145 Twin Vaults | 4 | 0 | 1 | 1 | 1 | – | – |
| 146 Turnstile | 2 | 0 | 1 | 1 | 1 | – | – |
| 147 Ebb Return | 9 → 7 | 4 → 5 | 3 | 3 | 1 | yes | yes |
| 148 Cut Loose | 6 | 0 → 1 | 2 | 2 | 1 | – | – |
| 149 Last Spark | 8 | 0 → 5 | 4 | 4 | 2 | – | yes |
| 150 The Final Split | 9 → 7 | 1 | 5 | 2 | 1 | – | – |
| 151 First Breath | 2 | 0 | 1 | 1 | 1 | – | – |
| 152 Air Pocket | 4 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 153 Cross Draft | 2 | 0 | 1 | 1 | 1 | – | – |
| 154 Wet Husk | 4 | 0 | 2 | 1 | 1 | – | – |
| 155 Short Gust | 2 | 0 | 1 | 1 | 1 | – | – |
| 156 Seed Exchange | 4 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 157 Ballast Return | 6 | 0 | 2 | 1 | 1 | – | – |
| 158 Catch the Gust | 6 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 159 Twin Lift | 5 | 3 | 3 | 3 | 1 | – | yes |
| 160 Split Sky | 6 | 4 | 3 | 3 | 2 | – | yes |
| 161 Pipe Mouth | 2 | 2 | 2 | 2 | 1 | – | yes |
| 162 Borrowed Breath | 4 | 0 | 1 | 1 | 1 | – | – |
| 163 High Register | 2 | 0 | 1 | 1 | 1 | – | – |
| 164 Echo Chamber | 4 | 1 | 1 | 1 | 1 | – | yes |
| 165 Counterflow | 6 | 1 | 1 | 1 | 1 | – | yes |
| 166 Rain Organ | 8 | 2 | 2 | 2 | 1 | – | yes |
| 167 Upper Gallery | 8 | 0 → 2 | 3 | 2 | 1 | – | yes |
| 168 Third Stop | 8 | 1 | 2 | 1 | 1 | – | yes |
| 169 Off Beat | 6 | 2 | 2 | 2 | 1 | – | yes |
| 170 Full Chorus | 6 | 3 | 2 | 2 | 2 | – | yes |
| 171 Sand Lift | 6 | 2 | 2 | 2 | 1 | – | yes |
| 172 Stone Skip | 6 | 2 | 2 | 2 | 1 | – | yes |
| 173 Dust Line | 4 | 1 | 1 | 1 | 1 | – | yes |
| 174 Wind Stair | 7 | 2 | 2 | 2 | 1 | – | yes |
| 175 Stone Sieve | 10 | 2 | 2 | 2 | 1 | – | yes |
| 176 Dry Bank | 9 | 2 | 2 | 2 | 1 | – | yes |
| 177 Reverse Drift | 9 | 2 | 2 | 2 | 1 | – | yes |
| 178 Sandglass | 8 | 1 | 1 | 1 | 1 | – | yes |
| 179 Brake Dust | 8 | 2 | 2 | 2 | 1 | – | yes |
| 180 Dune Divide | 9 | 4 | 3 | 3 | 2 | – | yes |
| 181 Cork Spire | 7 | 2 | 2 | 2 | 1 | – | yes |
| 182 Two Speeds | 6 | 2 | 2 | 2 | 1 | – | yes |
| 183 The Plummet | 8 | 2 | 2 | 2 | 1 | – | yes |
| 184 Tight Weave | 9 | 0 | 1 | 1 | 1 | – | – |
| 185 Cross Stitch | 9 | 2 | 2 | 2 | 1 | – | yes |
| 186 Under Pressure | 10 | 1 | 1 | 1 | 1 | – | yes |
| 187 High Shelf | 6 | 1 | 1 | 1 | 1 | – | yes |
| 188 Needle Eye | 7 | 2 | 2 | 2 | 1 | – | yes |
| 189 Crosswind Cut | 10 | 1 | 1 | 1 | 1 | – | yes |
| 190 Forked Spire | 9 | 3 | 2 | 2 | 2 | – | yes |
| 191 Rain Screen | 6 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 192 The Downpour | 6 | 2 | 2 | 2 | 1 | – | yes |
| 193 Windfall | 6 | 1 | 1 | 1 | 1 | – | yes |
| 194 Stone Orchard | 8 → 6 | 1 → 3 | 4 | 3 | 1 | – | yes |
| 195 Over Under | 10 | 1 | 2 | 1 | 1 | – | yes |
| 196 Rainshadow | 10 | 1 | 1 | 1 | 1 | – | yes |
| 197 The Last Ledge | 13 | 2 | 2 | 2 | 1 | – | yes |
| 198 Three Bends | 14 | 1 | 2 | 1 | 1 | – | yes |
| 199 Storm Ladder | 13 | 3 | 3 | 3 | 1 | – | yes |
| 200 The Last Gale | 12 | 4 | 3 | 3 | 2 | – | yes |
| 201 Through Stone | 2 | 2 | 2 | 2 | 2 | – | – |
| 202 Two Teeth | 2 | 3 | 3 | 3 | 1 | – | yes |
| 203 Featherweight | 2 | 2 | 2 | 2 | 2 | – | – |
| 204 Red Ends | 4 | 0 | 1 | 1 | 1 | – | – |
| 205 Iron Ballast | 2 | 2 | 2 | 2 | 2 | – | – |
| 206 Across the Seam | 2 | 2 | 2 | 2 | 2 | – | – |
| 207 The Wedge | 5 | 1 | 1 | 1 | 1 | – | yes |
| 208 Overhead | 2 | 1 | 2 | 2 | 1 | – | – |
| 209 Runout | 4 | 4 | 2 | 2 | 1 | yes | yes |
| 210 Twin Galleries | 2 | 3 | 3 | 3 | 2 | – | – |
| 211 Heartwood | 2 | 0 | 1 | 1 | 1 | – | – |
| 212 Rain Seed | 4 | 2 | 2 | 2 | 2 | – | – |
| 213 Full Shell | 2 | 0 | 1 | 1 | 1 | – | – |
| 214 Borrowed Lift | 2 | 1 | 2 | 2 | 1 | – | – |
| 215 Waxwing | 4 | 4 | 3 | 3 | 2 | – | yes |
| 216 Two Mouths | 6 | 2 | 2 | 2 | 1 | – | yes |
| 217 Root Loop | 4 | 4 | 2 | 2 | 1 | yes | yes |
| 218 Split Bark | 7 | 2 | 2 | 2 | 1 | – | yes |
| 219 The Graft | 4 | 1 | 2 | 2 | 1 | – | – |
| 220 Crown Fork | 2 | 3 | 3 | 3 | 2 | – | – |
| 221 Falling Star | 2 | 2 | 2 | 2 | 2 | – | – |
| 222 Broken Ring | 4 | 3 | 2 | 2 | 2 | – | yes |
| 223 Backstroke | 4 | 0 | 1 | 1 | 1 | – | – |
| 224 Far Bank | 7 | 2 | 2 | 2 | 1 | – | yes |
| 225 Soft Landing | 5 | 0 | 1 | 1 | 1 | – | – |
| 226 Breakaway | 7 | 2 | 2 | 2 | 1 | – | yes |
| 227 Old Footing | 8 | 4 | 2 | 2 | 1 | yes | yes |
| 228 Narrow Window | 5 | 2 | 2 | 2 | 1 | – | yes |
| 229 Split Pulse | 7 | 2 | 2 | 2 | 1 | – | yes |
| 230 The Fault | 4 | 3 | 3 | 3 | 2 | – | – |
| 231 Copper Twin | 6 | 3 | 3 | 3 | 1 | – | yes |
| 232 Blind Shaft | 6 → 5 | 1 | 2 | 1 | 1 | – | yes |
| 233 Long Slide | 6 | 0 | 1 | 1 | 1 | – | – |
| 234 Heavy Rain | 9 | 0 | 1 | 1 | 1 | – | – |
| 235 The Empty Husk | 8 | 2 | 2 | 2 | 1 | – | yes |
| 236 Switch Yard | 6 | 2 | 2 | 2 | 2 | – | – |
| 237 Second Pass | 4 | 2 | 2 | 2 | 1 | – | yes |
| 238 False Floor | 6 | 2 | 2 | 2 | 1 | – | yes |
| 239 The Long Way Up | 9 | 1 | 1 | 1 | 1 | – | yes |
| 240 Two Ways Home | 4 | 4 | 3 | 3 | 2 | – | yes |
| 241 Across the Pool | 4 | 3 | 3 | 3 | 1 | – | yes |
| 242 Clear Water | 4 | 0 | 1 | 1 | 1 | – | – |
| 243 Warm Span | 6 | 2 | 2 | 2 | 1 | – | yes |
| 244 Flood Line | 8 | 1 | 1 | 1 | 1 | – | yes |
| 245 Salt Tongue | 7 | 2 | 2 | 2 | 1 | – | yes |
| 246 The Last Pin | 9 | 0 | 1 | 1 | 1 | – | – |
| 247 Ice Seat | 9 | 2 | 2 | 2 | 1 | – | yes |
| 248 The Underpass | 12 | 1 | 1 | 1 | 1 | – | yes |
| 249 The Bell Rope | 13 | 3 | 3 | 3 | 1 | – | yes |
| 250 The Last Anchor | 11 | 3 | 2 | 2 | 2 | – | yes |
