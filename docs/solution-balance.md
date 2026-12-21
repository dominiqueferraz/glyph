# Balancing the campaign solutions

This study changes one slot in each of 46 solutions across 39 rooms. Both sets use the [current Frost and Lodestone layouts](04n-room-scores.md#frost-and-lodestone-replays). The study counts only additional substitutions. Both trees contain 539 solutions and 1,883 occupied slots. Counting the full action, properties and reach, the vocabulary grows from 179 to 198 glyphs. Counting identical sequences once across forms gives 532 distinct strips, up from 526.

| Action | Original slots | Revised slots |
|---|---:|---:|
| Give | 496 | 490 |
| Pick up | 352 | 339 |
| Take | 315 | 314 |
| Push | 241 | 241 |
| Transfer | 159 | 166 |
| Wait | 150 | 144 |
| Drop | 118 | 113 |
| Pull | 34 | 45 |
| Bind | 18 | 31 |

## What changes in play

In The Leak, pulling a loose or heavy object upward replaces a one-beat wait. In Twin Falls, a nearby Transfer precedes the directed transfer. These routes use the same layouts, mechanics and slot limits. Players can still use the original solutions.

## Verification

All 891 eligible later-room replays of the revised strips ended in failure within 240 simulated seconds. Replaying the earlier strips that left the comparison pool identified 3 confirmed repeats and 5 unresolved trials at that horizon. The longer historical audit uses 1,800 seconds. Each revised room retained at least as many physical solution families as before.

Each substitution uses an available glyph and makes contact during the escape. Deleting its slot causes a resolved failure. The exit and stars earned from a blank record match the original. Remaining heat can differ. These checks do not establish that every other slot is necessary.

Run `bin/flutter test --no-pub tool/balanced_routes.dart tool/check_solutions.dart -r expanded` to verify these substitutions and the [all-star key](solutions.md). Add `--dart-define=BALANCED=true` when running [the variety audit](../tool/solution_variety.dart) to use this tree. The default uses the campaign fixtures.

## Revised strips

Reference is the position in the room’s [campaign programs](../test/campaign_test.dart). Both reference and slot start at one. The all-star key includes 32 substitutions across 29 rooms. Its escape order can differ.

| Room | Reference | Slot | Previous glyph | Replacement | Revised solution |
|---|---:|---:|---|---|---|
| 17 The Leak | 3 | 2 | Wait 1 | Pull Loose or Heavy ↑ | Give Flammable ↑, Pull Loose or Heavy ↑, Pick up Loose → |
| 20 The Rain Room | 2 | 2 | Pick up Loose → | Bind Loose or Heavy Ahead | Give Flammable →, Bind Loose or Heavy Ahead |
| 21 Over the Crest | 1 | 2 | Wait 2 | Bind Loose ↘ | Give Meltable ↓, Bind Loose ↘, Wait 3, Wait 2, Pick up Loose → |
| 26 The Cathedral | 3 | 1 | Pick up Loose → | Transfer Meltable to Hot Nearby | Transfer Meltable to Hot Nearby, Give Flammable → |
| 40 The Tap | 3 | 2 | Drop | Bind Loose Nearby | Pick up Loose ↘, Bind Loose Nearby, Transfer Hot to Flammable Nearby |
| 42 Three Chimneys | 1 | 3 | Give Meltable Ahead | Give Hot Ahead | Transfer Hot to Meltable Nearby, Transfer Liquid to Meltable Ahead, Give Hot Ahead, Give Flammable Ahead |
| 42 Three Chimneys | 2 | 4 | Give Flammable Nearby | Transfer Liquid to Flammable Nearby | Transfer Hot to Meltable Nearby, Transfer Hot to Meltable Ahead, Give Meltable Ahead, Transfer Liquid to Flammable Nearby |
| 42 Three Chimneys | 3 | 3 | Give Flammable Nearby | Transfer Wet to Flammable Nearby | Transfer Hot to Meltable Nearby, Give Meltable Ahead, Transfer Wet to Flammable Nearby |
| 44 Return Flame | 1 | 2 | Give Flammable ↗ | Transfer Hot to Hot Nearby | Give Flammable ↗, Transfer Hot to Hot Nearby, Transfer Flammable to Flammable → |
| 45 The Chimney | 3 | 1 | Give Flammable ↓ | Transfer Meltable to Flammable ↓ | Transfer Meltable to Flammable ↓, Transfer Hot to Meltable Nearby |
| 48 The Pump | 3 | 5 | Drop | Bind Loose ↓ | Give Meltable ↑, Give Meltable ↗, Pick up Loose →, Pick up Loose ↓, Bind Loose ↓ |
| 49 Rekindling | 1 | 4 | Pick up Loose → | Pull Wet ↖ | Give Flammable ↓, Give Flammable ↓, Transfer Hot to Meltable Nearby, Pull Wet ↖, Pick up Loose ↘, Drop, Take Hot ↗, Give Flammable Ahead |
| 49 Rekindling | 2 | 4 | Pick up Loose → | Pull Wet ↖ | Give Flammable ↓, Give Flammable ↓, Transfer Hot to Meltable Nearby, Pull Wet ↖, Pick up Loose ↘, Drop, Give Flammable ↗ |
| 54 Ballast | 2 | 2 | Pick up Loose ← | Pull Loose Ahead | Take Meltable Ahead, Pull Loose Ahead |
| 58 Hot Spring | 1 | 1 | Take Meltable ← | Transfer Wet to Hot ← | Transfer Wet to Hot ←, Transfer Liquid to Flammable ←, Transfer Hot to Meltable Ahead |
| 60 Breakwater | 2 | 2 | Take Meltable Ahead | Take Meltable ↓ | Bind Loose ↗, Take Meltable ↓ |
| 62 The Shallows | 2 | 1 | Give Liquid → | Bind Loose or Heavy ↙ | Bind Loose or Heavy ↙, Take Flammable Ahead |
| 63 Let It Sink | 1 | 1 | Take Meltable Ahead | Take Meltable → | Take Meltable →, Transfer Liquid to Flammable → |
| 70 Undertow | 1 | 1 | Take Meltable Ahead | Take Meltable ↘ | Take Meltable ↘, Transfer Liquid to Meltable ↓ |
| 82 The Catch Basin | 1 | 2 | Take Flammable Ahead | Take Flammable ↖ | Transfer Liquid to Meltable ←, Take Flammable ↖ |
| 85 Twin Falls | 2 | 1 | Wait 3 | Transfer Liquid to Meltable Nearby | Transfer Liquid to Meltable Nearby, Transfer Liquid to Meltable ↗, Bind Loose ↑, Take Meltable Ahead |
| 85 Twin Falls | 3 | 3 | Take Meltable Ahead | Take Meltable → | Transfer Liquid to Meltable ↗, Transfer Liquid to Meltable Nearby, Take Meltable → |
| 89 The Long Burn | 2 | 1 | Give Liquid ↙ | Bind Loose Ahead | Bind Loose Ahead, Take Flammable → |
| 94 The Flue | 3 | 3 | Pick up Loose Nearby | Pull Loose or Heavy ↖ | Transfer Liquid to Flammable Ahead, Transfer Liquid to Meltable Nearby, Pull Loose or Heavy ↖, Transfer Liquid to Meltable Nearby |
| 97 Cinder Lake | 2 | 2 | Bind Heavy ↘ | Bind Loose or Heavy ↘ | Take Meltable Ahead, Bind Loose or Heavy ↘ |
| 105 Soft Stop | 1 | 2 | Wait 2 | Pull Heavy ↗ | Push Loose →, Pull Heavy ↗ |
| 106 Second Skin | 1 | 1 | Push Loose → | Push Loose ↘ | Push Loose ↘ |
| 116 High Bell | 1 | 2 | Push Loose → | Push Heavy → | Push Loose →, Push Heavy → |
| 117 Hot Wire | 2 | 1 | Push Loose → | Push Loose + Electrically conductive → | Push Loose + Electrically conductive →, Give Chargeable Nearby |
| 122 Salt Lace | 2 | 1 | Wait 3 | Pull Loose Nearby | Pull Loose Nearby, Push Loose ↘ |
| 167 Upper Gallery | 3 | 2 | Pick up Loose → | Pick up Loose Ahead | Transfer Pressurized to Refillable ↙, Pick up Loose Ahead, Give Refillable ↘ |
| 172 Stone Skip | 1 | 2 | Wait 2 | Pull Heavy ↘ | Push Loose or Heavy →, Pull Heavy ↘, Pick up Loose → |
| 173 Dust Line | 1 | 1 | Pick up Loose ← | Pick up Loose Ahead | Pick up Loose Ahead, Transfer Pressurized to Refillable ↙, Drop |
| 193 Windfall | 2 | 2 | Pick up Loose → | Pick up Loose Ahead | Transfer Pressurized to Refillable ↘, Pick up Loose Ahead, Drop |
| 194 Stone Orchard | 1 | 3 | Pick up Loose → | Pull Loose or Heavy ↘ | Push Loose or Heavy →, Take Pressurized Nearby, Pull Loose or Heavy ↘, Give Refillable ↘ |
| 194 Stone Orchard | 2 | 2 | Pick up Loose → | Pull Heavy ↘ | Push Loose or Heavy →, Pull Heavy ↘, Take Pressurized Nearby, Give Refillable ↘ |
| 194 Stone Orchard | 3 | 3 | Pick up Loose → | Pull Loose or Heavy ↘ | Push Loose or Heavy →, Take Pressurized ↑, Pull Loose or Heavy ↘, Give Refillable ↘ |
| 199 Storm Ladder | 1 | 2 | Drop | Bind Loose ← | Pick up Loose →, Bind Loose ←, Take Pressurized Nearby, Pick up Loose Nearby, Push Loose ←, Give Refillable ↘ |
| 203 Featherweight | 1 | 1 | Pick up Loose ← | Bind Loose or Heavy Nearby | Bind Loose or Heavy Nearby, Give Refillable ↙ |
| 214 Borrowed Lift | 2 | 2 | Pick up Loose → | Bind Loose or Heavy → | Transfer Pressurized to Refillable Nearby, Bind Loose or Heavy → |
| 219 The Graft | 1 | 2 | Pick up Loose ← | Pick up Loose Ahead | Transfer Pressurized to Refillable ↙, Pick up Loose Ahead, Pick up Loose ↓ |
| 238 False Floor | 1 | 3 | Drop | Bind Loose ↗ | Pick up Loose ←, Give Refillable ↙, Bind Loose ↗, Push Loose or Heavy → |
| 243 Warm Span | 1 | 1 | Pick up Loose ↓ | Pick up Loose Ahead | Pick up Loose Ahead, Transfer Pressurized to Refillable Nearby |
| 248 The Underpass | 1 | 6 | Pick up Loose ← | Bind Heavy Ahead | Take Pressurized ←, Pick up Loose →, Drop, Give Refillable ↘, Take Pressurized ↑, Bind Heavy Ahead, Give Refillable ↙, Pick up Loose ↓ |
| 248 The Underpass | 2 | 5 | Pick up Loose ← | Bind Heavy ← | Transfer Pressurized to Refillable ↓, Pick up Loose →, Drop, Take Pressurized ↑, Bind Heavy ←, Give Refillable ↙, Pick up Loose ↓ |
| 249 The Bell Rope | 2 | 2 | Drop | Bind Heavy ↖ | Pick up Loose ←, Bind Heavy ↖, Take Pressurized Nearby, Pick up Loose Nearby, Push Loose →, Give Refillable ↙ |
