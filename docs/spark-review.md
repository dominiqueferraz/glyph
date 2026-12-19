# Spark playtest review

Historical play order at `f7be2c7`. Some badges have moved. Twin Pools is now 113 and Turnstile is 115. Match by title in the [current campaign](04o-campaign-order.md#spark) or use the [Spark solutions](solutions.md#spark).

## What to revisit first

1. **148 Ebb Return.** Push Heavy Nearby, Push right, Give Nearby escapes in 2,451 ticks. It loops and gives only at (5,6). The six-slot reference takes from (3,6), gives at both stores and escapes in 1,285 ticks. The long detour is an interesting trade for fewer slots. Keep it if the aim is to reward recoil. If this room must teach recovery before 150, give recovery its own goal. The observed score falls from 7 to 5, making the drop from 147 four points, beyond the campaign's three-point spacing.
2. **114 and 126.** Both accept the same direct and looping pair below. Even the looping contacts, shutter sequence and 3,084-tick finish match. Make expansion change the timing in 126 before adding more puzzles with this layout. Also compare 144 and 146, where the same six-slot strip opens the left shutter first.
3. **103–106 and 118–121.** Each run has four consecutive one-slot escapes. Of 13 such rooms, all appear before 122. Keep the first demonstrations. Revisit 103 and 120 first because each accepts over 40 reference strips. Preserve 120's second outlet. In 115 and 116 the same left push wins back to back.
4. **141 The Quiet Beat.** The four-slot solution below reaches the same shutters and Give cell in exactly the same 1,475 ticks as the five-slot reference. Count the cheaper solution when rescoring. Its score drops from 8 to 7.

The five ten-room totals are 27, 29, 46, 69 and 74 at the best observed costs. The largest upward steps are three points (114, 130, 135, 149). These measure program complexity only. The jump at 130 leads into 131, where just one cross-play strip wins. Test that transition with players before changing it.

## Evidence

Run both commands from the project root.

```
bin/flutter test --no-pub tool/spark_audit.dart -r expanded
bin/flutter test --no-pub tool/spark_replay.dart -r expanded
```

The [local search](../tool/spark_audit.dart) tried 34,648 room and strip pairs including blank, all single marks, reference subsets, edits and reorderings. 800 reached the 180-second limit. The [cross-play check](../tool/spark_replay.dart) tried each of 76 distinct campaign strips wherever it fit, verified the authored wins and found 524 escapes and 92 timeouts. The searches overlap. Timeouts remain unresolved. A long strip can win before its later slots matter. For example, `Pr 1 Pl Qx` wins in 16 rooms, including 142, 146 and 148.

Cost is slots plus distinct successful action labels plus one for any Wait. The table compares published and lowest observed cost. [Notation](../test/deepworks_test.dart) uses P for Push, L for Pull, C for Pick up, W for Take, Q for Give, H for Heavy and E for loose conductors. Directions follow the letter, x means Nearby and digits are waits.

The second strip must change the exit (including top crossing column), a four-cell loop or shutter opening sequence. Eleven rooms met that test. A dash leaves the question open. Different power sources or cargo can still matter on the same path. Cross wins count successful reference strips, limits count unresolved local probes. Neither search proves optimality.

| Play room | Cost | Example | Different route | Cross wins | Limits |
|---|---|---|---|---:|---:|
| 101 Open Circuit | 2 → 2 | `Pr` | — | 28 | 27 |
| 102 The Steel Return | 4 → 4 | `Pl 3` | — | 17 | 21 |
| 103 Buried Copper | 2 → 2 | `Pr` | — | 44 | 24 |
| 104 In Series | 2 → 2 | `PHx` | — | 9 | 39 |
| 105 Soft Stop | 2 → 2 | `PHx` | `Pr PHz` | 9 | 40 |
| 106 Second Skin | 2 → 2 | `Pr` | — | 11 | 31 |
| 107 First Contact | 4 → 4 | `Pr 3` | — | 21 | 29 |
| 108 Afterthought | 3 → 3 | `Pr Pr` | — | 6 | 38 |
| 109 Shelter | 2 → 2 | `Pl` | — | 10 | 34 |
| 110 False Twin | 4 → 4 | `Pl 3` | — | 15 | 11 |
| 111 The Handoff | 4 → 4 | `1 Lr` | — | 2 | 32 |
| 112 Twin Vaults | 4 → 4 | `Wz Qc` | — | 5 | 24 |
| 113 Turnstile | 2 → 2 | `Qc` | — | 12 | 4 |
| 114 Round Again | 5 → 5 | `Pl Pr Qx` | `PHx Pr Qx` | 5 | 25 |
| 115 Twin Pools | 2 → 2 | `Pl` | — | 32 | 23 |
| 116 High Bell | 2 → 2 | `Pl` | — | 4 | 25 |
| 117 Hot Wire | 4 → 4 | `Pr Qx` | — | 12 | 35 |
| 118 Sea Fan | 2 → 2 | `Pr` | — | 17 | 27 |
| 119 Ballast Bell | 2 → 2 | `Qr` | — | 29 | 0 |
| 120 Empty Shell | 2 → 2 | `Pr` | `PHz Pr` | 43 | 17 |
| 121 Glass Hook | 2 → 2 | `Pl` | — | 28 | 25 |
| 122 Salt Lace | 4 → 4 | `3 PEx` | — | 4 | 11 |
| 123 Draw In | 5 → 5 | `LHq Lr Qd` | — | 3 | 2 |
| 124 Reef Crest | 4 → 4 | `3 Pc` | — | 4 | 13 |
| 125 In the Lee | 6 → 6 | `Pr 3 Qx` | — | 12 | 8 |
| 126 Return Span | 5 → 5 | `Pl Pr Qx` | `PHx Pr Qx` | 7 | 27 |
| 127 Crosswind | 7 → 7 | `Pl 1 Pr Qx` | — | 7 | 8 |
| 128 Salt Pin | 4 → 4 | `Pz 2` | — | 19 | 14 |
| 129 Vanishing Film | 3 → 3 | `Pr Pr` | — | 5 | 35 |
| 130 Follow Through | 6 → 6 | `Pr 3 Qc` | — | 24 | 10 |
| 131 The Short Branch | 7 → 7 | `3 Pr 3 Qx` | — | 1 | 0 |
| 132 Right of Way | 7 → 7 | `Pl 3 Pr Qx` | — | 3 | 16 |
| 133 The Rip Current | 4 → 4 | `Pr Qx` | `Pr PHz Qx LHq` | 6 | 30 |
| 134 Oil Slick | 5 → 5 | `3 3 Qd` | — | 9 | 0 |
| 135 Slow Lane | 8 → 8 | `Pr 3 Pl 2 Qx` | — | 4 | 8 |
| 136 Cut Loose | 6 → 6 | `3 Cl Qd` | — | 5 | 0 |
| 137 Passing Contact | 8 → 8 | `3 Pr Pr 3 Qx` | — | 1 | 0 |
| 138 The Relay | 9 → 9 | `Pl Pr 3 2 Pr Qq` | — | 1 | 11 |
| 139 Silver Seam | 7 → 7 | `Pr 3 Pl Qx` | — | 7 | 8 |
| 140 Break Before Make | 8 → 8 | `Pr 3 Pl 3 Qx` | — | 3 | 0 |
| 141 The Quiet Beat | 8 → 7 | `Pr 3 Pl Qx` | — | 7 | 8 |
| 142 Backwash | 7 → 7 | `Pr 1 Pl Qx` | `Wz Pl Pr Qz PHx Qc` | 4 | 7 |
| 143 Ebb Line | 8 → 8 | `Pr 3 Cl Qx` | — | 2 | 11 |
| 144 Two Tides | 8 → 8 | `Pr 3 Pl 3 Qx` | `Pl Pl 3 2 Pr Qx` | 4 | 9 |
| 145 Slack Water | 6 → 6 | `Wx 2 Qx` | — | 2 | 0 |
| 146 Eye of the Storm | 7 → 7 | `Pr 1 Pl Qx` | `Pl Pl 3 2 Pr Qx` | 2 | 8 |
| 147 Rain Fork | 9 → 9 | `Pl 3 1 Cr Qx` | — | 2 | 1 |
| 148 Ebb Return | 7 → 5 | `PHx Pr Qx` | `Pl Pr 3 Qc` | 9 | 15 |
| 149 Last Spark | 8 → 8 | `Pr 3 Cl Qx` | `Pr 1 2 PHx PHx Cl Qx LHq` | 4 | 9 |
| 150 The Final Split | 9 → 9 | `Wz Qc 3 3 Qz 3` | `Wz 3 3 Qz 3 Qc` | 4 | 0 |

## Recheck after the Spark changes

The table above records the original rooms. I ran both searches again in a disposable copy of the `codex/spark-rebalance` worktree with the audit tools from this branch. This run places Twin Pools at 113 and Turnstile at 115. All 50 published costs match the cheapest solutions observed. Page totals rise from 29 to 31, 46, 69 and 76. The 35,418 local trials left 795 unresolved. The revised pool of 78 reference strips produced 492 escapes and 87 unresolved runs. Because the pool changed, compare individual solutions before drawing conclusions from the counts.

| Room | Verified change |
|---|---|
| 103 Buried Copper | `Pr 2` works. The one-slot escape is gone within the search horizon. 32 reference strips win. |
| 113–116 | The simple left pushes in Twin Pools and High Bell are separated by Round Again and Turnstile. Hot Wire stays at 117. |
| 120 Empty Shell | `1 Pr` and `1 Pr PHz PHz` reach different exits. Nine reference strips win. This and 103 bring the one-slot room count down to eleven. |
| 126 Return Span | `PHx Pr Qx` now exits directly in 1,643 ticks. The same strip loops in 114. Both rooms still allow `Pl PHx Qx` to loop, with different contacts. |
| 141 The Quiet Beat | The four-slot route is now the reference. |
| 144 Two Tides | `Pl 3 2 Pr Qx` opens the left shutter first. `3 Pr Pr Pl 2 Qx` opens the right first. The old shared strip still wins in 146. |
| 148 Ebb Return | The earlier cost-5 escape no longer wins. `Pl Pr 3 Qc` exits directly at cost 7. `Wz Pl Pr Qz PHx Qc` loops and uses both stores. |

The revised rooms still allow multiple ways to reuse a program. In particular, 104–106 remain a run of three one-slot rooms. Playtesting should check whether players notice the different reasons those programs work.
