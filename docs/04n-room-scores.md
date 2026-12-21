# 04N · Comparing all 250 rooms

Room numbers refer to the original designs except in the page summaries and the play numbers below, which follow play order. Look up the [playable order by form and complexity](04o-campaign-order.md).

[Design index](README.md) · [Previous review](04m-progression.md) · [Replay tool](../tool/room_scores.dart) · [Stars](04c-stars.md)

## Results

The [reference set](../test/campaign_test.dart) covers 565 successful strips in 536 families across 314 exits. In 220 rooms, at least two families escape. Verified circuits occur in 14, 19, 20, 54, 75, 114, 126, 148, 209, 217 and 227.

## Balance by ten-room page

Each column runs from the first page of a form to its last. C measures the least expensive known escape. V counts physical differences among the retained solutions. The final column counts rooms with two or more families on each page. Adding a replay can change either score without changing the room.

| Form | Mean C by page | Mean V by page | Rooms with alternatives by page |
|---|---|---|---|
| Flame | 2.5, 3.3, 3.8, 4.2, 6.6 | 1.3, 3.9, 3.3, 2.3, 2.5 | 6, 10, 10, 10, 10 |
| Frost | 4.1, 4.3, 4.3, 4.6, 4.8 | 2.8, 2.9, 3.3, 2.8, 2.7 | 10, 10, 10, 10, 10 |
| Spark | 3.1, 4.0, 5.1, 6.5, 7.3 | 1.5, 1.8, 2.1, 1.4, 2.0 | 7, 7, 10, 10, 10 |
| Gale | 4.3, 7.1, 7.8, 9.4, 9.4 | 1.4, 2.1, 2.0, 1.7, 2.3 | 5, 9, 8, 6, 9 |
| Lodestone | 3.5, 4.8, 5.6, 7.0, 8.2 | 2.5, 2.2, 1.7, 2.2, 1.9 | 9, 10, 7, 9, 8 |

## How to use the two measures

- **Complexity C** is the lowest observed sum of occupied slots, distinct actions that actually change a target or exchange a resource, and one timing point if the strip uses Wait. Count each active verb once even if it repeats. Wait already takes a slot. A high score suggests a planning burden. A low score may reward a clever shortcut. This is an upper bound on the cheapest solution under this formula.
- **Variety V** is a proxy for interestingness, from 0 to 8. Count one point per extra physical solution family up to three, one per extra exit up to two, two for a spatial circuit and one when the same instruction reaches a different target set on a later beat. A single recorded solution provides limited evidence. Aim precision, humour, surprise, visual clarity and perceived difficulty still require playtesting.
- **Family** groups successful runs by exit, whether they circle back, the order shutters open and the set of action and target contacts. Thermal contacts use object identities and donor. Physical contacts use cell coordinates. Air and magnetic transfers record both endpoints. Timing differences alone usually collapse. One sliding object can also cross several contact cells. **Switch** includes a changed donor or a moving contact. A **loop** closes a contiguous path containing at least four distinct cells. Bare reversals and failed endless loops do not count.

Run `bin/flutter test --no-pub tool/room_scores.dart -r expanded` from the worktree. It checks every reference escape and prints room, C, V, strips, families, exits, loop and switch. Use the same sample before and after a physics change. When adding a new route, distinguish the improvement in coverage from a change in the board. The left values in the table give the scores immediately before this redesign. RISE flags a jump of four or more complexity points from the preceding room. Check chapter introductions separately before treating a jump as a problem.

The Wedge and Heavy Rain each rise five complexity points from the preceding room. Silt Fork, The Downpour and Flood Line each rise four.

## Checking shortcuts

### Staged routes

The [room lab](room-lab.md#separating-glyphs-by-when-they-work) replays the
new Narrow Landing, Sand Lift, High Shelf and Two Ways Home. No earlier
reference escaped in 75, 38, 74 and 66 trials respectively. Silt Fork
rejected all 109 eligible strips from the other Frost rooms. High Water
now comes before Silt Fork. All 62 later trials of its two strips finished
without escaping, including the loops in The Salt Wheel and Banked Fire.
The 11 rooms with verified circuits retain their layouts and programs.

### Reusing earlier solutions across all five forms

The [variety audit](../tool/solution_variety.dart) replays each distinct earlier reference strip from the same form when the player has learned the glyphs and the strip fits. One repeat is one strip escaping one later room. By default the audit stops after 240 simulated seconds and reports open attempts separately. Add `--dart-define=REPLAY_SECONDS=1800` to continue earlier strips for up to 30 simulated minutes and list their outcomes under `extended`. The deletion and permutation checks keep the original horizon. An open attempt could still escape.

The current campaign has **468 confirmed repeats in 11,668 trials** (4.01%).
Of 250 rooms, 133 accepted an earlier strip. Another 105 rejected every
eligible strip or had none to try. Twelve had no known repeat but at least
one open trial. All nine adopted rooms rejected all 592 eligible earlier
strips. Brine Switchback and Granite Ledge account for 99 and 101 of
those trials. Mother Liquor keeps its three exits.

| Form | Trials | Repeats | Rooms accepting an earlier strip | Open |
|---|---:|---:|---:|---:|
| Flame | 2,663 | 65 | 27 | 33 |
| Frost | 2,758 | 154 | 30 | 23 |
| Spark | 2,173 | 105 | 27 | 5 |
| Gale | 2,282 | 34 | 16 | 0 |
| Lodestone | 1,792 | 110 | 33 | 4 |
| Total | 11,668 | 468 | 133 | 65 |

This run used `--dart-define=REPLAY_SECONDS=1800`. Of the 143 trials
extended past 240 seconds, 56 looped, 21 stalled, one extinguished and
one escaped in Low Tide. The remaining 64 and one earlier stop were open.
Four of the 65 open trials reached the mist sample limit, one in The Heat
Thief and three in Three Chimneys. The open Salt Wheel strip was Ballast’s
`AM PHx PHx LHe`, separate from the resolved High Water replay.

Of 565 reference strips, 382 failed on every single deletion, 181 still
escaped after at least one deletion and two had an open deletion with no
known shorter win. These tests use the original slot order and 240 seconds.

The largest concentrations outside the protected circuits are The Icefall
(23), Mother Liquor (20) and Hot Coals (14). Take Meltable Ahead occurs
in 135 of 154 Frost repeats. Give Refillable Down Right occurs in 85 of
110 Lodestone repeats. Occurrence alone does not prove a glyph is needed.

### Earlier geometry audit

The following comparison predates the staged replacements and Sea Fan.

The baseline here is the campaign immediately before adopting the five geometry trials. For the fixed comparison, replay the original strips against the new boards. The final two columns describe the 18-board pass before Full Chorus and include changes to the solution key, so later rooms may see different strips.

| Form | Earlier trials | Earlier wins | Same strips on revised boards | Revised trials | Revised wins |
|---|---:|---:|---:|---:|---:|
| Flame | 2,647 | 69 | 68 | 2,647 | 68 |
| Frost | 2,789 | 171 | 168 | 2,789 | 168 |
| Spark | 2,141 | 118 | 115 | 2,141 | 115 |
| Gale | 2,261 | 68 | 40 | 2,201 | 42 |
| Lodestone | 1,799 | 251 | 110 | 1,804 | 118 |
| Total | 11,637 | 677 | 501 | 11,582 | 511 |

Across the campaign, 142 rooms accept an earlier strip, down from 150. Open attempts changed from 151 to 155. Of the 568 reference strips, 384 fail on every single deletion. Previously 369 of 576 did. The reference set covers 539 physical families, down from 547. All 315 exits and all 11 verified circuits remain reachable.

### Full Chorus follow-up

Replaying rooms 170–200 after replacing Full Chorus changed the earlier-strip
count from 20 wins in 1,889 trials to 14 in 1,909. Full Chorus fell from
7/36 to 0/36. Its new left strip also escapes in Cross Stitch, adding one
repeat there. All seven open trials in this range at 240 seconds looped
by 815.4 seconds. Combining this range with the unchanged earlier results gives 505 known wins in 11,602 trials. The counts above remain a snapshot of the earlier pass.
The [phase study](room-lab.md#separating-glyphs-by-when-they-work) checks
both new routes, all orders and every shorter ordered selection.

### Following up the 155 open campaign trials

Of the 155 earlier strips still active at 240 seconds, 154 were replayed
for up to 1,800 simulated seconds. One escaped, 55 looped, 21 stalled,
two extinguished and 75 reached the longer limit. In Low Tide, Give
Meltable Nearby with Push Loose or Heavy Nearby escaped on tick 33,497
(279.14 seconds). That brings the combined count to 506 confirmed wins
in 11,602 trials, with 76 unresolved. These are cross-room strip matches,
separate from the physical families counted above.

| Form | Open at 240 s | Later escapes | Loops | Stalls | Extinguished | Still open |
|---|---:|---:|---:|---:|---:|---:|
| Flame | 50 | 1 | 16 | 0 | 0 | 33 |
| Frost | 80 | 0 | 23 | 21 | 2 | 34 |
| Spark | 8 | 0 | 3 | 0 | 0 | 5 |
| Gale | 7 | 0 | 7 | 0 | 0 | 0 |
| Lodestone | 10 | 0 | 6 | 0 | 0 | 4 |

The remaining Flame case is included in the 33 still open. In The Heat
Thief the simulator retained very large steam snapshots. The extended
replay was stopped for memory use. The variety tool now stops a replay
after one million cumulative mist particle samples at beat boundaries and
reports its strip under `limitedByMist`. Such a stop can precede the time
horizon. This safeguard applies only to the offline audit.

### Adopted geometry changes

The [template generator](../tool/construct_rooms.dart) moves Nib and opens or closes one pocket. It leaves devices and exits in place. These 18 [hand-built layouts](../lib/room_catalog.dart) explore changes to the paths, obstacles and equipment. The five original trials are now ordinary campaign rooms. Play numbers and save IDs stay fixed.

| Play | Earlier wins | Same strips | Current wins | Open at 240 s |
|---|---:|---:|---:|---:|
| 26 The Cathedral | 10 | 9 | 9 | 2 |
| 78 The Keel | 11 | 8 | 8 | 1 |
| 118 Sea Fan | 13 | 10 | 10 | 1 |
| 169 Off Beat | 9 | 0 | 0 | 0 |
| 171 Sand Lift | 9 | 0 | 0 | 0 |
| 187 High Shelf | 5 | 0 | 0 | 0 |
| 192 The Downpour | 5 | 0 | 0 | 0 |
| 216 Two Mouths | 6 | 0 | 0 | 0 |
| 219 The Graft | 10 | 0 | 2 | 0 |
| 220 Crown Fork | 14 | 0 | 0 | 1 |
| 222 Broken Ring | 11 | 0 | 1 | 0 |
| 224 Far Bank | 7 | 0 | 0 | 0 |
| 228 Narrow Window | 11 | 0 | 0 | 0 |
| 229 Split Pulse | 12 | 0 | 0 | 1 |
| 230 The Fault | 17 | 1 | 2 | 0 |
| 238 False Floor | 16 | 0 | 0 | 0 |
| 243 Warm Span | 16 | 0 | 0 | 0 |
| 245 Salt Tongue | 22 | 0 | 0 | 2 |
| Total | 204 | 28 | 32 | 8 |

On the 18 boards, the same 758 trials yield 176 fewer escapes. The updated key gives 32 escapes in 757 trials. Two Mouths contributes two new repeats in The Graft. The Graft contributes one in Broken Ring and Crown Fork contributes one in The Fault. The 15 Gale and Lodestone boards account for 165 of the 172 fewer wins with the updated key. Each of their 23 reference strips fails on every single deletion.

Long strips can be flexible. Both The Downpour and Salt Tongue accept all 720 orders of their six reference glyphs. The upper exit in The Fault accepts 13 of 24 orders. Count a necessary set of actions as a useful constraint even when their order is flexible.

Extending the eight open runs to 900 seconds found repeating states in Sea Fan, Crown Fork, Split Pulse and both runs in Salt Tongue. Two runs in The Cathedral and one in The Keel were still open. None of these eight escaped during the extension.

Run `bin/flutter test --no-pub -r expanded tool/solution_variety.dart` to reproduce the current comparison. To check every order of the six-glyph examples and the fork, add `--dart-define=ROOMS=192,230,245 --dart-define=ORDER_LIMIT=720`.

### Earlier ice and relay pass

Before the geometry changes, the ice and relay pass reduced earlier wins from 746 to 663 on 11,583 fixed trials. Updating the key gave 677 wins on 11,637 trials. Salt Tongue accepted 22 earlier strips at that point. In Frost the ice and relay pass counted 2,525 ice cells and 208 fixed rock cells. The Keel now has one additional ice cell above the granite. Ice still outnumbers fixed rock in all 50 rooms.

### Frost escape routes

The [replays](../test/campaign_test.dart) include escapes without pairing Give and Take in 34 of 50 Frost rooms. Excluding seven lessons, that count rose from 29 to 32 of 43. Ten rooms can omit both actions, up from six. Ten have a Bind route, up from eight.

### Earlier comparison of nine Frost crossings

This comparison predates the return to ice walls and uses play numbers. The [variety audit](../tool/solution_variety.dart) replays the same 72 distinct earlier Frost programs from rooms 51–81 against each of nine destinations. Drop the BEFORE flag to include all preceding Frost rooms for each destination.

```sh
bin/flutter test --no-pub -r expanded --dart-define=VARIETY=true --dart-define=ROOMS=82,83,84,85,86,87,94,96,98 --dart-define=BEFORE=82 tool/campaign_shortcuts.dart
```

| At 240 seconds | Before | After |
|---|---:|---:|
| Borrowed programs escaping | 61/648 | 8/648 |
| Borrowed programs still active | 28 | 27 |
| Rooms accepting an earlier program | 9/9 | 4/9 |
| Rooms accepting the original Salt Marsh trio | 7/9 | 0/9 |
| Rooms with an escape avoiding the Give/Take pair | 5/9 | 8/9 |
| Rooms with an escape using neither action | 0/9 | 4/9 |
| Routes where at least one reorder failed | 5/21 | 10/22 |
| Reference routes and distinct physical families within rooms | 21 and 21 | 22 and 22 |
| Routes where every single deletion failed conclusively | 12/21 | 22/22 |
| Escapes after removing one glyph | 10/59 | 0/68 |
| Escapes after changing glyph order | 107/131 | 90/171 |

One earlier deletion was unresolved. Every reorder finished. The audit tries distinct permutations except the original, capped at 120 per route. No route reached the cap. A family records exit, circuit presence, opened cells and contacts. These measures cannot determine the shortest solution or whether two puzzles feel alike. Twelve of the 22 current strips still work in every order. All nine rooms have at least two different action sets. Banked Fire, Twin Falls, Cold Storage and The Flue can omit both Give and Take. In that sample only the former Kiln Mouth paired them on every reference route.

Extending the 27 active borrowed runs to 900 seconds produced 17 stalls, two loops, one extinction and no further escapes. Seven remained active, one in The Catch Basin and three each in Banked Fire and Ember Stair.

The separate campaign forecast comparison at 900 seconds allowed all 709 escapes and predicted all 708 failures across 1,417 runs. The forecast studies below used the earlier layouts.

### Frost Push and Pull forecasts

In Twin Bells, two Push sweeps miss repeatedly, four Push strips hit intermittently and one Pull keeps the cork bobbing. All seven still had distinct exact states at 900 seconds. Repeated bounded motion now ends them in 32–57.6 seconds of simulated time. In Trading Places, water and ice keep changing. With full history one strip reaches an exact repeat after 195.8 seconds and twelve after 241, down from 230.2 and 435 seconds. All thirteen have a 25-second cycle and stayed trapped through 900 seconds when allowed to continue. Frost strips consisting entirely of Push and Pull get up to 450 simulated seconds within a five-second computation budget. A timeout leaves the run live.

A control replay covered 5,000 single Push and Pull strips across all 50 Frost rooms. It recorded 374 impulse predictions within 180 simulated seconds and continued those runs with the impulse stop disabled. By 900 seconds, 120 had looped, 16 had stalled and 238 were still running. None escaped. The 238 open cases limit what this check proves. Another 208 strips had no prediction or terminal outcome by 180 seconds, including the 13 Trading Places cases above. The [regression tests](../test/forecast_test.dart) also preserve two delayed Low Tide escapes.

### Horizontal recoil audit

#### Phase comparison

The [new monitor](06-technical.md#progress-checks) checks the motion at each slot and uses the two-minute rule for sustained repetition. All 29 formerly open variants now have outcomes in the simulation. Ballast escapes and the other 28 loop. Times in the following table are simulated seconds. The two identical Pendulum omissions now settle sooner under the [water rule](02-glyphs.md).

| Room | Omitted slot | Outcome |
|---|---:|---|
| 34 The Narrow Landing | 3 | Loop at 132 |
| 48 The Pump | 4 or 5 | Loop at 127.6 |
| 50 The Pendulum | 5 or 6 | Loop at 140.4 |
| 54 Ballast | 4 | Escape at 26.8 |
| 75 The Salt Wheel | 1 | Loop at 129.2 |
| 87 Thin Neck | 2 | Loop at 134 |
| 99 The Undertide | 2 | Loop at 139.8 |
| 172 Stone Skip | 2 | Loop at 127 |
| 198 Three Bends | 4 | Loop at 140.8 |

The 18 horizontal cases below already resolved sooner. Two layout changes preserve their intended routes. Ballast now supports the left block on a ledge. Twin Lift opens a cell beside the upper vent, cutting the late escape from 242.3 to 57.1 seconds. A trial wick in Low Tide created a single pickup shortcut and another escape that looked like a loop near the outlet. The original room remains in use. The [regression tests](../test/forecast_test.dart) also exercise the discarded layout.

The default forecast caught all 702 failures across 1,412 campaign replays. All 710 escapes played through. No run remained open at 900 seconds. White Mortar and Fire Tongue now stall at 6 and 9.8 seconds on their slow detours, down from 529.8 and 169.4 seconds.

In The Pendulum, settling reduces detection from 418 to 140.4 seconds. The repeat starts at 20.2 seconds. Before settling, one of three drops moved until 297.2 seconds. The monitor confirmed repetition from 297.8 to 418 seconds. Ignoring that drop’s position in the comparison alone would have triggered at 159.6 seconds while it was still moving. Ignoring either other position had no effect.

The [settling threshold](06-technical.md) changed only the two identical omissions in the campaign audit. The remaining 1,410 replays kept their outcome and finish tick. At that point The Undertide was the longest loop at 224.6 seconds.

The [Frost phase check](06-technical.md#progress-checks) now counts repeated motion during passive replenishment. In The Undertide, omitting the downward thaw leaves Nib pushing down in the left pocket. The last water and block changes occur at 18.8 seconds. Repeated motion starts at 19.6 seconds, well before replenishment finishes. The loop is confirmed at 139.8 seconds instead of 224.6. In The Salt Wheel the same change cuts detection from 150.4 to 129.2 seconds. The other 1,410 finish ticks and all outcomes stayed the same. At that point Silver Seam and The Quiet Beat tied for the longest loop at 182.4 seconds.

A separate comparison replayed 2,876 distinct Push and Pull strips, including omissions and substitutions. All 430 observed escapes survived. Only two strips triggered settling, both in The Pendulum. The second replaces the wait in route B with Push Right. Its loop fell from 143.2 to 75.8 seconds. With the phase stop disabled the first stayed trapped through 3,600 seconds and the second repeated exactly at 75.8 seconds. Of 297 phase flags, none escaped by 900 seconds. Of these, 267 were still active at that cutoff. This is a finite check.

A Frost control replay covered 406 Push and Pull variants. All 49 observed escapes survived. With the phase stop disabled, 26 flagged runs continued for up to one simulated hour. Three subsequently repeated, two stalled and 21 were still running. None escaped. Three variants with a previous phase flag took 1.2 to 1.6 seconds longer to flag.

#### Full history and replenishment cycles

The [exact monitor](06-technical.md#progress-checks) keeps all cast boundaries for the current attempt. The first return to the same reserve, circuit, movement and instruction phase now ends the run. For the 1,412 campaign replays, this caught 14 loops and 11 stalls earlier than the original 32-beat window with a doubling checkpoint. All 702 failures were forecast and the 710 escapes kept their finish times. The longest loop is The Narrow Landing at 161.6 seconds.

| Spark room | Cycle (s) | Previous detection (s) | Full history (s) |
|---|---:|---:|---:|
| Right of Way | 20 | 45.6 | 23.8 |
| The Relay | 20 | 45.6 | 25.4 |
| Break Before Make | 20 | 45.6 | 24.0 |
| Silver Seam | 80 | 182.4 | 86.2 |
| The Quiet Beat | 80 | 182.4 | 85.0 |

All 25 earlier detections were replayed with progress stops disabled after the exact match. None escaped within 900 simulated seconds. A separate check replayed 704 Spark programs, including omissions and adjacent swaps. All 311 escapes survived. None of the 226 exact matches led to an escape when continued through 900 seconds.

#### Previous horizontal-only check


Run `bin/test --no-pub -r expanded tool/forecast_audit.dart` to test the default worker against live playback. The [audit](../tool/forecast_audit.dart) includes all 575 retained routes and 837 variants made by removing one instruction from each room’s first route. Slot numbers below start at one. Identical adjacent waits can produce identical variants.

Before phase comparison, in the default-budget run all 709 escapes played through, including 134 successful omissions. The worker predicted 688 of 692 live failures by 900 simulated seconds. The remaining 11 runs were still moving. High Water and Fire Tongue reached the 500 ms worker budget during this check.

The 240-second horizon covers four failures beyond the former 180-second limit. Silver Seam and The Quiet Beat repeat at 182.4 seconds. Rain Shadow stalls at 198 seconds and First Wash at 223.4. Two stalls still exceed the new limit, White Mortar at 529.8 seconds and The Narrow Landing at 694.6. Worker timeouts can leave other runs live.

The old monitor left 29 variants open at 900 seconds. Replaying them to 3,600 seconds confirmed one escape and one stall. The other 27 kept moving. Every variant still used Push during seconds 840–900. Only The Bell Rope also dropped and picked up cargo. The stricter check catches 18 of the 29 in 23.8–71.8 simulated seconds, with a median of 32.7 seconds.

| Room | Removed slot | Push hits during final minute of 900s | Outcome or reason for continued playback |
|---|---:|---:|---|
| 6 The Interval | 2 | 128 | Loop at 27.2 |
| 11 The Kickoff | 2 | 128 | Loop at 25.0 |
| 11 The Kickoff | 3 | 100 | Loop at 33.2 |
| 34 The Narrow Landing | 3 | 129 | Prior angled contact |
| 48 The Pump | 4 | 118 | Two pushes on one beat |
| 48 The Pump | 5 | 118 | Two pushes on one beat |
| 50 The Pendulum | 5 | 128 | Two pushes and changing targets |
| 50 The Pendulum | 6 | 128 | Two pushes and changing targets |
| 54 Ballast | 4 | 600 | Escape at 1,597.02 |
| 75 The Salt Wheel | 1 | 300 | Stall at 3,461 |
| 87 Thin Neck | 2 | 300 | Alternating targets |
| 99 The Undertide | 2 | 132 | Vertical recoil |
| 172 Stone Skip | 2 | 134 | Angled recoil with cargo |
| 172 Stone Skip | 3 | 124 | Loop at 32.2 |
| 175 Stone Sieve | 5 | 129 | Loop at 44.8 |
| 179 Brake Dust | 3 | 129 | Loop at 27.0 |
| 179 Brake Dust | 4 | 132 | Loop at 67.8 |
| 194 Stone Orchard | 3 | 129 | Loop at 38.4 |
| 194 Stone Orchard | 4 | 127 | Loop at 31.6 |
| 197 The Last Ledge | 2 | 129 | Loop at 54.0 |
| 198 Three Bends | 2 | 128 | Loop at 65.8 |
| 198 Three Bends | 4 | 100 | Angled recoil with a wait |
| 198 Three Bends | 7 | 100 | Loop at 71.8 |
| 231 Copper Twin | 3 | 129 | Loop at 36.0 |
| 231 Copper Twin | 4 | 126 | Loop at 23.8 |
| 237 Second Pass | 2 | 126 | Loop at 26.6 |
| 241 Across the Pool | 4 | 127 | Loop at 31.4 |
| 244 Flood Line | 1 | 128 | Loop at 26.6 |
| 249 The Bell Rope | 8 | 130 | Loop at 40.2 |

#### Direction and timing

The engine moves and resolves contacts at 120 Hz, then checks the strip every 24 ticks. A wait delays the next cast. Other instructions on the same beat run in order without intervening movement. The aim chooses a cell. The displacement to the actual target determines the unit impulse, and Nib’s mass including cargo scales its velocity change. A cell crossing can switch a hit to a miss while steering continues between casts. For instance, The Interval had 128 hits in 300 beats. The Kickoff without pickup hit exactly every third beat.

Three isolated experiments changed one quantity after 240 seconds of normal playback, then ran to 900 seconds. The shipping physics stayed unchanged.

- Delaying Nib’s velocity change by one tick, while leaving target response and casting on schedule, made Ballast stall at 594.4 seconds and The Undertide stall at 291.4 seconds. The other 27 were still running. Delaying recoil would lose a genuine escape.
- Snapping each impulse to its nearest axis left 19 final positions unchanged. It changed the other ten, including The Salt Wheel (loop at 289 seconds) and The Undertide (stall at 337.2 seconds).
- The nominal cell centre and the collision face centre differed on some hits in eight variants across The Kickoff, The Pump, The Pendulum, Stone Skip and Brake Dust. Using the face centre instead produced two loops in The Pump at 620.8 seconds. Six variants still ran to 900 seconds.

Replaying all 1,412 programs with each proposed change applied from the start gave the following results at 900 seconds. The count of escapes alone conceals lost solutions. Using collision centres removed wins in The Pump and The Pendulum while two identical omissions of a wait in The Pendulum became escapes. None of the three changes was adopted.

| Physics | Reference escapes lost | All escapes lost | New escapes | Still active |
|---|---:|---:|---:|---:|
| Current | 0 | 0 | 0 | 11 |
| Apply force at collision face centre | 2 | 2 | 2 | 11 |
| Round Nib’s position and velocity to nine decimals after motion | 2 | 2 | 1 | 10 |
| Use the chosen axis for cardinal Push and Pull | 8 | 9 | 2 | 11 |

The [regression tests](../test/forecast_test.dart) preserve the delayed Ballast escape and four wins that an earlier, broader recoil rule interrupted in First Draw, Twin Lift and The Bell Rope. The normal forecast and live run share their detector. A separate control recorded proposed stops and continued the simulation with only the new stop disabled. Among 2,383 horizontal Push variants in Flame, Gale and Lodestone, 460 triggered the new check by 240 seconds. Of those, 111 looped independently within 900 seconds and 349 were still moving at 3,600 seconds. None escaped. The latter group still lacks a proof of eternal repetition.

The earlier shortcut samples below predate the reserve change. Their timings and results describe the previous builds.

### Historical shortcut samples

The 202 rooms without guided play, material lessons or star lessons have 480 reference strips. The other 48 rooms kept their layouts. Counts below use Home numbers and include only the 202 rooms. A repeat matches a complete strip recorded in an earlier room of the same form, including aim and timing.

| Form | Rooms | One glyph | At most two glyphs | Repeated strip |
|---|---:|---:|---:|---:|
| Flame | 36 | 3 → 1 | 28 → 27 | 8 → 5 |
| Frost | 43 | 0 → 0 | 39 → 24 | 33 → 11 |
| Spark | 34 | 5 → 0 | 12 → 11 | 8 → 8 |
| Gale | 45 | 3 → 0 | 6 → 1 | 2 → 2 |
| Lodestone | 44 | 10 → 2 | 20 → 17 | 14 → 15 |
| Total | 202 | 21 → 3 | 105 → 80 | 65 → 41 |

### Earlier Frost escape routes

The 43 unguided rooms use fixed rock alongside meltable ice. The [starting reserve](04o-campaign-order.md#frost) varies in 22 rooms. All seven lessons retain eight cold. Ahead behaves as before. In The Two Wells, picking up water on both sides and dropping it replaces the thermal route. In Undertow, transferring heat down opens the lower exit. In Cold Storage the donor and recipient can both be liquid.

The [campaign replays](../test/campaign_test.dart) demonstrate an escape without the Give and Take pair in 22 rooms, up from six. Of 110 reference programs, 88 still include both actions. Three escapes use Give without Take, 14 use Take without Give and five use neither. Two of the 22 are basic escapes in A Cold Spark and The Shallows. The other 20 earn bonus stars.

The [combination tests](../test/frost_test.dart) check that each slot acts and that removing one action type prevents the escape. A separate check removed each slot individually from the 22 programs above. Of 50 shorter strips, 49 stalled. Ice Raft without Give was still active after 900 seconds.

All 43 idle attempts stalled. Across 20,812 single-glyph attempts at 180 seconds, 20,050 stalled, 276 looped and 486 were still active. None escaped.

Replaying the same 4,364 borrowed programs over the same 180-second window produced 528 escapes, up from 499. Of the previous wins, 486 survived and 42 new wins appeared. Escape counts rose in 12 rooms, fell in three and held steady in 28. The Icefall gained nine and Twin Bells gained six. These totals measure reuse of known solutions, not all possible escapes.

Using the updated reference set, 466 of 4,534 borrowed attempts escaped, 3,717 stalled, 136 looped and 215 remained active. Of the 466 escapes, 463 used both Give and Take. Only Ballast, The Short Pool and Cinder Lake accepted a borrowed program without that pair. The two pools contain different programs.

### Previous seven-room comparison

Replaying the same 662 borrowed programs on seven revised boards reduced escapes from 289 to 59. Of the old wins, 51 still worked. Eight former stalls became wins. Each pair below compares the same inputs and counts escapes within 900 seconds.

| Play | Room | Attempts | Before | After | Still running after 900s |
|---|---|---:|---:|---:|---:|
| 55 | A Cold Spark | 96 | 37 | 8 | 6 |
| 63 | Let It Sink | 96 | 31 | 8 | 2 |
| 69 | Twin Bells | 96 | 46 | 5 | 4 |
| 75 | The Salt Wheel | 95 | 32 | 3 | 3 |
| 88 | The Calving | 96 | 59 | 9 | 3 |
| 99 | The Undertide | 95 | 53 | 14 | 2 |
| 115 | Turnstile | 88 | 31 | 12 | 1 |

Using the updated reference set gave 57 wins in 680 trials. The five programs that once escaped all six Frost rooms then succeeded in at most three. The [campaign test](../test/campaign_test.dart) checks these programs separately. Idle and 3,038 single-glyph runs produced no escapes. Of 64 single-glyph runs still active at 180 seconds, 11 looped and one stalled by 900 seconds. The other 52 remained unresolved.

### Before the Frost exit changes

At 180 seconds, 1,442 of 16,694 attempts had escaped and 815 were still active. Each room received the distinct reference strips from other rooms in the same form that fit its slots, excluding its own references. Frost accounted for 760 wins in 4,277 trials. Take Flammable Ahead, Take Meltable Ahead, Give Liquid ↙ worked in 23 other Frost rooms. A successful strip may contain unused glyphs.

The largest counts were in Undertow (79 of 98), Trading Places (70 of 100), Breakwater (56 of 99) and First Rime (49 of 100). The seven revised boards above are included in this sweep. The other rooms use the shorter 180-second limit only.

### Earlier alternative routes across the campaign

All 202 non-tutorial rooms then had at least two demonstrated families, up from 170. The 38 added escapes cover four Flame, six Frost, three Spark, fourteen Gale and eleven Lodestone rooms. The Frost rooms already had alternatives. Each added Frost route reached a cell the earlier routes missed. Counterflow and Heartwood each gained an exit.

In the 32 rooms that had only one family, no idle run or single glyph escaped in 180 seconds. Of 5,938 single-glyph runs, ten were still active. Seven looped by 900 seconds. One run each in The Tap, The Hopper and High Shelf remained unresolved.

Across the 38 rooms, 360 of 2,843 borrowed strips escaped. Each trial used a distinct reference from another room of the same form that fit the slots and was absent from the destination’s reference set. Of 157 attempts still active after 180 seconds, eight looped by 900 seconds and 149 remained unresolved.

The six Frost rooms accounted for 258 escapes in 574 trials. Five strips each worked in all six rooms. For example, Give Liquid ←, Pick up Loose ←, Take Meltable Ahead escaped in 55, 63, 69, 75, 88 and 99. This shared shortcut prompted the seven revisions above.

### Earlier Spark pass

The [nine circuit comparisons](04j-spark-trials.md#nine-circuit-comparisons) cover the nine Spark rooms that previously scored zero for variety. The 34 non-tutorial Spark rooms then had 31 rooms with multiple demonstrated families, up from 22. Their mean C moved from 5.88 to 5.82 and their mean V from 1.38 to 1.76. Eight reused an earlier reference, up from six.

The [local search](../tool/spark_audit.dart) tried 9,960 strips across the nine boards. No idle or single-glyph run escaped. Of 232 unresolved strips after 180 seconds, 66 looped and 12 escaped by 900 seconds. The other 154 were still running. Two single-glyph runs in Vanishing Film needed 199.2 seconds to register a loop. Both used Pull Nearby. The 12 late wins came from Buried Copper and Vanishing Film.

### First redesign audit

The comparisons below use the layouts before the second Spark pass. The reference sets changed. To check the same inputs on both layouts, replay the 439 original non-tutorial strips from `1bf59cc`. In the revised rooms, 336 still escaped, 93 stalled, two went out and eight looped. The [recoil check](06-technical.md#progress-checks) caught all six earlier timeouts in 13.6 to 31.8 seconds. One was in The Conservatory, two in Second Pass and three in Across the Pool. Every old strip still escaped in 141 rooms. Of the remaining 61, 18 retained some original escapes and 43 retained none within the forecast.

For the 17 rooms that lost a recorded one-glyph solution, all 3,088 single glyphs from the [available choices](../tool/glyph_choices.dart) were checked against the revised layouts. None escaped within 180 seconds. The exact monitor alone left 322 attempts in progress at the limit. The recoil check caught 193 of those in 12 to 30 seconds, leaving 129 in progress. All 2,766 earlier outcomes within the limit were preserved.

Extending the original monitor to 900 seconds found 143 exact loops among the 322. The recoil check caught 106 of those within 180 seconds. It also caught 87 of the 179 that had no exact result even at 900 seconds. Of the remaining 129, 37 reached exact loops and 92 had no outcome in the longer comparison. A timeout alone says nothing about whether an escape is possible.

The [wobble check](06-technical.md#progress-checks) subsequently caught all 129. Detection took 19.4 to 134.6 seconds of game time, with a median of 26.4 seconds. Of these, 125 finished within 47.2 seconds. The two Falling Star cases took 83.4 seconds and the two Twin Galleries cases took 134.6 seconds. All 3,088 single glyphs now resolve within the forecast. The 2,766 originally resolved runs kept their outcomes, with 85 loops detected at different times. All 529 reference routes across 250 rooms still escape. In Low Tide, Push Loose Nearby and Push Loose or Heavy Nearby still escape at ticks 25,558 and 33,497, well beyond the 180-second forecast.

The Elbow at 18 rewards a broad cast but asks for a different approach to brake the descent. Shelter at 109 depends on the mass of the jumper. Featherweight at 203 and Across the Seam at 206 keep a short dry crossing alongside a wet route. A short solution can be a useful comparison when a change in aim or material has a visible consequence.

## Room scores

This table uses design numbers. [Play order](04o-campaign-order.md) uses the numbers shown in the app. C and V show before → after where changed. The other columns describe current references.

| Room | C | V | Strips | Families | Exits | Loop | Switch |
|---|---:|---:|---:|---:|---:|---|---|
| 01 Kindling | 2 | 0 | 1 | 1 | 1 | – | – |
| 02 Thin Glass | 2 | 0 | 1 | 1 | 1 | – | – |
| 03 First Light | 2 | 2 | 2 | 2 | 1 | – | yes |
| 04 The Siphon | 4 | 1 | 1 | 1 | 1 | – | yes |
| 05 The Frozen Sill | 4 | 1 | 2 | 2 | 1 | – | – |
| 06 The Other Diamond | 4 | 2 | 2 | 2 | 1 | – | yes |
| 07 The Foundry | 4 | 1 | 2 | 2 | 1 | – | – |
| 08 Cold Shoulder | 4 | 2 | 2 | 2 | 1 | – | yes |
| 09 The Long Fuse | 3 | 3 | 3 | 3 | 1 | – | yes |
| 10 The Cistern | 3 | 2 | 2 | 2 | 1 | – | yes |
| 11 The Thirsty Banks | 3 | 1 | 2 | 2 | 1 | – | – |
| 12 The Firebreak | 4 | 2 | 2 | 2 | 1 | – | yes |
| 13 The Heat Thief | 3 | 2 | 2 | 2 | 1 | – | yes |
| 14 Three Chimneys | 5 | 6 | 5 | 5 | 3 | – | yes |
| 15 The Cork Lift | 2 | 2 | 2 | 2 | 1 | – | yes |
| 16 The Interval | 2 | 2 | 2 | 2 | 1 | – | yes |
| 17 The Kickoff | 4 | 3 | 3 | 3 | 1 | – | yes |
| 18 The Drawbridge | 2 | 1 | 2 | 1 | 1 | – | yes |
| 19 The Elbow | 2 | 2 | 2 | 2 | 1 | – | yes |
| 20 The Last Grain | 2 | 1 | 2 | 2 | 1 | – | – |
| 21 The Dry Span | 4 | 2 | 2 | 2 | 1 | – | yes |
| 22 The Spillway | 2 | 3 | 3 | 3 | 1 | – | yes |
| 23 The Counterweight | 4 | 3 | 2 | 2 | 2 | – | yes |
| 24 The Undercroft | 2 | 7 | 4 | 4 | 2 | yes | yes |
| 25 The Rain Room | 4 | 6 | 3 | 3 | 2 | yes | yes |
| 26 The Skating Hall | 3 | 5 | 4 | 4 | 2 | – | yes |
| 27 The Copper Tree | 4 | 2 | 2 | 2 | 2 | – | – |
| 28 The Cathedral | 2 → 4 | 6 | 4 | 4 | 4 | – | yes |
| 29 The Plug | 4 | 3 | 2 | 2 | 2 | – | yes |
| 30 The Leak | 4 | 4 | 3 | 3 | 2 | – | yes |
| 31 The Thaw Line | 4 | 4 | 3 | 3 | 2 | – | yes |
| 32 The Drip | 4 | 3 | 2 | 2 | 2 | – | yes |
| 33 The Shuttle | 4 | 6 | 3 | 3 | 2 | yes | yes |
| 34 Over the Crest | 4 | 2 | 2 | 2 | 2 | – | – |
| 35 The Wrong Bank | 4 | 3 | 2 | 2 | 2 | – | yes |
| 36 The Copper Fork | 4 → 6 | 3 | 2 | 2 | 2 | – | yes |
| 37 The Narrow Landing | 7 | 2 | 2 | 2 | 1 | – | yes |
| 38 The Conservatory | 2 → 3 | 6 | 4 | 4 | 3 | – | yes |
| 39 First Draw | 4 | 0 → 2 | 3 | 2 | 1 | – | yes |
| 40 The Tap | 3 | 0 → 2 | 3 | 2 | 1 | – | yes |
| 41 The Hopper | 5 | 0 → 2 | 3 | 2 | 1 | – | yes |
| 42 Low Tide | 4 | 2 | 2 | 2 | 1 | – | yes |
| 43 The Pump | 10 → 8 | 1 → 2 | 3 | 2 | 1 | – | yes |
| 44 Return Flame | 5 | 2 | 2 | 2 | 1 | – | yes |
| 45 The Chimney | 4 | 1 → 2 | 3 | 2 | 1 | – | yes |
| 46 The Wet Fuse | 4 | 4 | 5 | 4 | 1 | – | yes |
| 47 The Fork | 6 | 3 | 2 | 2 | 2 | – | yes |
| 48 The Dry Well | 6 | 2 | 2 | 2 | 1 | – | yes |
| 49 The Pendulum | 12 | 2 | 2 | 2 | 1 | – | yes |
| 50 Rekindling | 11 | 2 | 2 | 2 | 1 | – | yes |
| 51 First Rime | 4 → 3 | 2 | 2 | 2 | 1 | – | yes |
| 52 A Cold Spark | 4 | 2 | 2 | 2 | 1 | – | yes |
| 53 The Two Wells | 4 | 3 | 3 | 3 | 1 | – | yes |
| 54 A Foothold | 4 → 6 | 2 | 2 | 2 | 1 | – | yes |
| 55 The Last Degree | 4 → 6 | 3 → 2 | 2 | 2 | 1 | – | yes |
| 56 Let It Sink | 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 57 Trading Places | 4 | 3 | 2 | 2 | 2 | – | yes |
| 58 The Short Pool | 4 | 2 | 2 | 2 | 1 | – | yes |
| 59 Borrowed Fire | 2 | 2 | 2 | 2 | 1 | – | yes |
| 60 Breakwater | 4 | 6 → 4 | 3 | 3 | 2 | – | yes |
| 61 Buoyancy | 4 | 2 | 2 | 2 | 1 | – | yes |
| 62 Ballast | 4 | 6 | 4 | 4 | 1 | yes | yes |
| 63 A Competing Supply | 4 → 3 | 3 | 3 | 3 | 1 | – | yes |
| 64 Cross Current | 4 | 4 | 3 | 3 | 2 | – | yes |
| 65 Hot Spring | 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 66 Slipstream | 4 → 6 | 3 → 2 | 2 | 2 | 1 | – | yes |
| 67 Silt Fork | 8 | 3 | 2 | 2 | 2 | – | yes |
| 68 The Keel | 4 | 3 → 4 | 3 | 3 | 2 | – | yes |
| 69 The Loom | 4 → 6 | 3 → 2 | 2 | 2 | 1 | – | yes |
| 70 Undertow | 4 | 8 → 5 | 3 | 3 | 3 | – | yes |
| 71 The Salt Line | 4 | 2 | 2 | 2 | 1 | – | yes |
| 72 The Shallows | 4 | 2 | 2 | 2 | 1 | – | yes |
| 73 Split Pan | 4 | 3 | 2 | 2 | 2 | – | yes |
| 74 First Wash | 4 | 3 | 3 | 3 | 1 | – | yes |
| 75 The Salt Wheel | 4 → 6 | 5 | 3 | 3 | 1 | yes | yes |
| 76 White Mortar | 4 | 3 | 3 | 3 | 1 | – | yes |
| 77 Brine Lock | 4 | 3 | 3 | 3 | 1 | – | yes |
| 78 Salt Marsh | 4 → 5 | 3 | 3 | 3 | 1 | – | yes |
| 79 Brine Switchback | 4 → 6 | 2 | 2 | 2 | 1 | – | yes |
| 80 Mother Liquor | 4 | 5 | 3 | 3 | 3 | – | yes |
| 81 First Drops | 4 | 2 | 2 | 2 | 1 | – | yes |
| 82 Rain Shadow | 4 | 2 → 3 | 3 | 3 | 1 | – | yes |
| 83 High Water | 4 → 6 | 3 → 2 | 2 | 2 | 1 | – | yes |
| 84 The Catch Basin | 4 | 3 → 2 | 2 | 2 | 1 | – | yes |
| 85 Twin Falls | 4 → 3 | 3 | 3 | 3 | 1 | – | yes |
| 86 Thin Neck | 4 → 3 | 3 → 4 | 3 | 3 | 2 | – | yes |
| 87 Ice Raft | 4 → 3 | 2 → 1 | 2 | 2 | 1 | – | – |
| 88 The Calving | 4 | 3 | 2 | 2 | 2 | – | yes |
| 89 Cold Storage | 4 → 6 | 2 | 2 | 2 | 1 | – | yes |
| 90 The Icefall | 4 | 5 | 3 | 3 | 3 | – | yes |
| 91 Banked Fire | 5 → 7 | 2 | 2 | 2 | 1 | – | yes |
| 92 The Long Burn | 5 → 4 | 3 | 2 | 2 | 2 | – | yes |
| 93 Fire Tongue | 4 → 6 | 2 | 2 | 2 | 1 | – | yes |
| 94 The Flue | 5 | 3 | 3 | 3 | 1 | – | yes |
| 95 Hot Coals | 4 | 3 | 3 | 3 | 1 | – | yes |
| 96 Granite Ledge | 4 → 5 | 3 → 1 | 2 | 2 | 1 | – | – |
| 97 Cinder Lake | 4 | 3 | 2 | 2 | 2 | – | yes |
| 98 Ember Stair | 5 → 4 | 3 | 3 | 3 | 1 | – | yes |
| 99 The Undertide | 4 | 6 → 4 | 3 | 3 | 2 | – | yes |
| 100 The Last Crossing | 4 | 4 | 3 | 3 | 2 | – | yes |
| 101 Open Circuit | 2 | 0 | 1 | 1 | 1 | – | – |
| 102 The Short Branch | 7 → 6 | 0 → 1 | 2 | 2 | 1 | – | – |
| 103 Passing Contact | 8 → 7 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 104 The Steel Return | 4 | 2 | 2 | 2 | 1 | – | yes |
| 105 Break Before Make | 8 → 7 | 0 → 1 | 2 | 2 | 1 | – | – |
| 106 Draw In | 5 | 3 | 3 | 3 | 1 | – | yes |
| 107 In Series | 2 | 2 | 2 | 2 | 1 | – | yes |
| 108 Right of Way | 7 | 1 | 2 | 2 | 1 | – | – |
| 109 Follow Through | 6 | 2 | 2 | 2 | 1 | – | yes |
| 110 The Relay | 9 → 8 | 0 → 1 | 2 | 2 | 1 | – | – |
| 111 First Contact | 4 | 0 | 1 | 1 | 1 | – | – |
| 112 Crosswind | 7 | 1 | 2 | 2 | 1 | – | – |
| 113 Afterthought | 3 → 4 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 114 Shelter | 2 → 3 | 0 → 1 | 2 | 2 | 1 | – | – |
| 115 False Twin | 4 | 2 | 3 | 2 | 1 | – | yes |
| 116 The Handoff | 4 | 1 | 1 | 1 | 1 | – | yes |
| 117 In the Lee | 6 | 1 | 2 | 2 | 1 | – | – |
| 118 Round Again | 5 | 5 | 3 | 3 | 1 | yes | yes |
| 119 The Quiet Beat | 7 | 1 | 2 | 2 | 1 | – | – |
| 120 Eye of the Storm | 7 | 1 | 2 | 2 | 1 | – | – |
| 121 Buried Copper | 4 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 122 Glass Hook | 2 → 6 | 2 | 2 | 2 | 1 | – | yes |
| 123 Soft Stop | 2 | 4 | 3 | 3 | 2 | – | yes |
| 124 Second Skin | 2 | 0 | 1 | 1 | 1 | – | – |
| 125 Empty Shell | 4 | 3 | 2 | 2 | 2 | – | yes |
| 126 Slow Lane | 8 | 1 | 2 | 2 | 1 | – | – |
| 127 Vanishing Film | 3 → 4 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 128 Hot Wire | 4 | 2 | 4 | 3 | 1 | – | – |
| 129 Return Span | 5 | 5 | 3 | 3 | 1 | yes | yes |
| 130 Silver Seam | 7 | 1 | 2 | 2 | 1 | – | – |
| 131 Sea Fan | 6 | 0 | 1 | 1 | 1 | – | – |
| 132 Twin Pools | 2 | 2 | 2 | 2 | 1 | – | yes |
| 133 Reef Crest | 4 | 1 | 3 | 2 | 1 | – | – |
| 134 Salt Lace | 4 | 2 | 2 | 2 | 1 | – | yes |
| 135 Ebb Line | 8 | 1 | 2 | 2 | 1 | – | – |
| 136 Slack Water | 6 → 5 | 0 → 1 | 2 | 2 | 1 | – | – |
| 137 Backwash | 7 | 3 | 3 | 3 | 1 | – | yes |
| 138 Rain Fork | 9 | 2 | 2 | 2 | 1 | – | yes |
| 139 The Rip Current | 4 | 3 | 2 | 2 | 2 | – | yes |
| 140 Two Tides | 8 | 1 | 2 | 2 | 1 | – | – |
| 141 Oil Slick | 5 | 1 | 2 | 2 | 1 | – | – |
| 142 High Bell | 2 → 3 | 0 → 1 | 2 | 2 | 1 | – | – |
| 143 Ballast Bell | 2 → 4 | 0 → 2 | 3 | 2 | 1 | – | yes |
| 144 Salt Pin | 4 | 2 | 2 | 2 | 1 | – | yes |
| 145 Twin Vaults | 4 | 0 | 1 | 1 | 1 | – | – |
| 146 Turnstile | 2 → 4 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 147 Ebb Return | 7 | 5 | 3 | 3 | 1 | yes | yes |
| 148 Cut Loose | 6 | 1 | 2 | 2 | 1 | – | – |
| 149 Last Spark | 8 | 5 | 4 | 4 | 2 | – | yes |
| 150 The Final Split | 7 | 1 | 5 | 2 | 1 | – | – |
| 151 First Breath | 2 | 0 | 1 | 1 | 1 | – | – |
| 152 Air Pocket | 4 | 2 | 2 | 2 | 1 | – | yes |
| 153 Cross Draft | 2 | 0 | 1 | 1 | 1 | – | – |
| 154 Wet Husk | 4 | 0 | 2 | 1 | 1 | – | – |
| 155 Short Gust | 2 → 4 | 0 → 1 | 2 | 2 | 1 | – | – |
| 156 Seed Exchange | 4 | 2 → 1 | 2 | 1 | 1 | – | yes |
| 157 Ballast Return | 6 | 0 → 2 | 3 | 2 | 1 | – | yes |
| 158 Catch the Gust | 6 | 2 → 1 | 2 | 1 | 1 | – | yes |
| 159 Twin Lift | 5 | 3 | 3 | 3 | 1 | – | yes |
| 160 Split Sky | 6 | 4 | 3 | 3 | 2 | – | yes |
| 161 Pipe Mouth | 2 → 6 | 2 | 2 | 2 | 1 | – | yes |
| 162 Borrowed Breath | 4 → 9 | 0 → 2 | 3 | 2 | 1 | – | yes |
| 163 High Register | 2 → 8 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 164 Echo Chamber | 4 → 6 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 165 Counterflow | 6 | 1 → 3 | 2 | 2 | 2 | – | yes |
| 166 Rain Organ | 8 | 2 | 2 | 2 | 1 | – | yes |
| 167 Upper Gallery | 8 → 6 | 2 | 3 | 2 | 1 | – | yes |
| 168 Third Stop | 8 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 169 Off Beat | 6 → 7 | 2 → 1 | 2 | 1 | 1 | – | yes |
| 170 Full Chorus | 7 | 3 | 2 | 2 | 2 | – | yes |
| 171 Sand Lift | 7 | 2 → 1 | 1 | 1 | 1 | – | yes |
| 172 Stone Skip | 6 | 2 | 2 | 2 | 1 | – | yes |
| 173 Dust Line | 4 → 6 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 174 Wind Stair | 7 → 9 | 2 | 2 | 2 | 1 | – | yes |
| 175 Stone Sieve | 10 → 8 | 2 | 2 | 2 | 1 | – | yes |
| 176 Dry Bank | 9 | 2 → 1 | 2 | 1 | 1 | – | yes |
| 177 Reverse Drift | 9 | 2 | 2 | 2 | 1 | – | yes |
| 178 Sandglass | 8 → 7 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 179 Brake Dust | 8 | 2 | 2 | 2 | 1 | – | yes |
| 180 Dune Divide | 9 | 4 | 3 | 3 | 2 | – | yes |
| 181 Cork Spire | 7 → 8 | 2 → 1 | 2 | 1 | 1 | – | yes |
| 182 Two Speeds | 6 → 9 | 2 → 1 | 2 | 1 | 1 | – | yes |
| 183 The Plummet | 8 → 11 | 2 | 2 | 2 | 1 | – | yes |
| 184 Tight Weave | 9 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 185 Cross Stitch | 9 | 2 | 2 | 2 | 1 | – | yes |
| 186 Under Pressure | 10 | 1 | 2 | 1 | 1 | – | yes |
| 187 High Shelf | 9 | 1 | 1 | 1 | 1 | – | yes |
| 188 Needle Eye | 7 → 10 | 2 | 2 | 2 | 1 | – | yes |
| 189 Crosswind Cut | 10 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 190 Forked Spire | 9 | 3 | 2 | 2 | 2 | – | yes |
| 191 Rain Screen | 6 | 2 | 2 | 2 | 1 | – | yes |
| 192 The Downpour | 6 → 10 | 2 → 1 | 1 | 1 | 1 | – | yes |
| 193 Windfall | 6 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 194 Stone Orchard | 6 | 3 | 4 | 3 | 1 | – | yes |
| 195 Over Under | 10 → 9 | 1 → 2 | 3 | 2 | 1 | – | yes |
| 196 Rainshadow | 10 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 197 The Last Ledge | 13 | 2 | 2 | 2 | 1 | – | yes |
| 198 Three Bends | 14 → 13 | 1 → 2 | 3 | 2 | 1 | – | yes |
| 199 Storm Ladder | 11 | 3 | 3 | 3 | 1 | – | yes |
| 200 The Last Gale | 10 | 4 | 3 | 3 | 2 | – | yes |
| 201 Through Stone | 2 | 2 → 3 | 2 | 2 | 2 | – | yes |
| 202 Two Teeth | 2 | 3 | 3 | 3 | 1 | – | yes |
| 203 Featherweight | 2 | 2 → 3 | 2 | 2 | 2 | – | yes |
| 204 Red Ends | 4 | 0 | 1 | 1 | 1 | – | – |
| 205 Iron Ballast | 2 → 4 | 2 | 2 | 2 | 2 | – | – |
| 206 Across the Seam | 2 | 2 | 2 | 2 | 2 | – | – |
| 207 The Wedge | 5 → 7 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 208 Overhead | 2 → 4 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 209 Runout | 4 | 4 | 2 | 2 | 1 | yes | yes |
| 210 Twin Galleries | 2 → 4 | 3 → 4 | 3 | 3 | 2 | – | yes |
| 211 Heartwood | 2 → 4 | 0 → 2 | 2 | 2 | 2 | – | – |
| 212 Rain Seed | 4 | 2 → 3 | 2 | 2 | 2 | – | yes |
| 213 Full Shell | 2 → 4 | 0 → 1 | 2 | 2 | 1 | – | – |
| 214 Borrowed Lift | 2 → 4 | 1 | 2 | 2 | 1 | – | – |
| 215 Waxwing | 4 | 4 | 3 | 3 | 2 | – | yes |
| 216 Two Mouths | 6 → 7 | 2 | 2 | 2 | 1 | – | yes |
| 217 Root Loop | 4 | 4 | 2 | 2 | 1 | yes | yes |
| 218 Split Bark | 7 | 2 | 2 | 2 | 1 | – | yes |
| 219 The Graft | 4 → 5 | 1 | 2 | 2 | 1 | – | – |
| 220 Crown Fork | 2 → 5 | 3 → 2 | 2 | 2 | 2 | – | – |
| 221 Falling Star | 2 → 4 | 2 | 2 | 2 | 2 | – | – |
| 222 Broken Ring | 4 | 3 → 2 | 2 | 2 | 2 | – | – |
| 223 Backstroke | 4 | 0 | 1 | 1 | 1 | – | – |
| 224 Far Bank | 7 → 6 | 2 → 0 | 1 | 1 | 1 | – | – |
| 225 Soft Landing | 5 | 0 | 1 | 1 | 1 | – | – |
| 226 Breakaway | 7 | 2 | 2 | 2 | 1 | – | yes |
| 227 Old Footing | 8 | 4 | 2 | 2 | 1 | yes | yes |
| 228 Narrow Window | 5 → 6 | 2 | 2 | 2 | 1 | – | yes |
| 229 Split Pulse | 7 → 8 | 2 | 2 | 2 | 1 | – | yes |
| 230 The Fault | 4 | 3 | 2 | 2 | 2 | – | yes |
| 231 Copper Twin | 6 | 3 | 3 | 3 | 1 | – | yes |
| 232 Blind Shaft | 5 → 7 | 1 → 2 | 3 | 2 | 1 | – | yes |
| 233 Long Slide | 6 → 4 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 234 Heavy Rain | 9 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 235 The Empty Husk | 8 | 2 | 2 | 2 | 1 | – | yes |
| 236 Switch Yard | 6 | 2 → 3 | 2 | 2 | 2 | – | yes |
| 237 Second Pass | 4 → 6 | 2 | 2 | 2 | 1 | – | yes |
| 238 False Floor | 6 → 8 | 2 → 1 | 1 | 1 | 1 | – | yes |
| 239 The Long Way Up | 9 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 240 Two Ways Home | 7 | 3 | 2 | 2 | 2 | – | yes |
| 241 Across the Pool | 4 → 6 | 3 | 3 | 3 | 1 | – | yes |
| 242 Clear Water | 4 | 0 → 1 | 2 | 2 | 1 | – | – |
| 243 Warm Span | 6 → 4 | 2 → 0 | 1 | 1 | 1 | – | – |
| 244 Flood Line | 8 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 245 Salt Tongue | 7 → 10 | 2 → 1 | 1 | 1 | 1 | – | yes |
| 246 The Last Pin | 9 | 0 → 2 | 2 | 2 | 1 | – | yes |
| 247 Ice Seat | 9 | 2 | 2 | 2 | 1 | – | yes |
| 248 The Underpass | 12 | 1 → 2 | 2 | 2 | 1 | – | yes |
| 249 The Bell Rope | 11 | 3 | 3 | 3 | 1 | – | yes |
| 250 The Last Anchor | 9 | 3 | 2 | 2 | 2 | – | yes |
