# All-star solutions in play order

Use the number on the room badge. **Design** is the number in the original location guides. [Campaign order](04o-campaign-order.md) lists the same rooms without solutions.

Each line is one escape within [30 seconds of release at normal speed](04g-campaign.md#solution-duration). Enter one glyph per comma, leave spare slots empty and read the second row after the first when the strip wraps. An arrow fixes the direction. A directed Transfer can use two cells in the next three or opposite neighbours across Nib. **Ahead** turns with Nib. **Nearby** searches the surrounding 3×3. In a Transfer, the first property supplies the second. Choose every property shown. Loose or Heavy uses the open curve and square. Every Pick up uses the open curve for Loose, including scoops of liquid.

**Assemble** offers every sign needed for these routes by the time you reach each room. Stars accumulate across escapes.

**Stars** shows the total after each escape in the listed order, starting from a blank record. An unchanged count can still add an exit to a collection. For example, in 42 Three Chimneys the first route melts the middle pane with water. Collect all three exits across the remaining runs. [Goal details](04c-stars.md) explain what each star checks.

The [glyph balance study](solution-balance.md) lists the revised routes and their earlier versions. The [star tests](../test/star_routes_test.dart) and [campaign replays](../test/campaign_test.dart) supply these routes. Run `bin/test tool/check_solutions.dart` to [replay the printed glyphs](../tool/check_solutions.dart) across 458 escapes and check all 488 stars. The separate [campaign comparison](04n-room-scores.md) uses 539 strips to measure route variety. The sets overlap. Neither is a shortest-solution search.

[Flame](#flame) · [Frost](#frost) · [Spark](#spark) · [Gale](#gale) · [Lodestone](#lodestone)

See also [four verified Bind escapes](04b-deepworks.md#verified-bind-routes) that fail when Bind is removed.

## Flame

### 01–10

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 01 Kindling | 01 | 1 | Give Flammable Ahead | 1 |
| 02 Thin Glass | 02 | 1 | Give Meltable Ahead | 1 |
| 03 First Light | 03 | 4 | Take Liquid Nearby, Take Liquid Nearby, Take Liquid Nearby, Give Flammable Ahead<br>Transfer Hot to Flammable Nearby | 2<br>3 |
| 04 The Cork Lift | 15 | 4 | Push Loose Ahead<br>Push Heavy ←, Push Loose or Heavy → | 2<br>3 |
| 05 The Other Diamond | 06 | 4 | Transfer Hot to Meltable Ahead, Give Flammable Ahead<br>Transfer Hot to Meltable Nearby, Give Flammable Ahead | 2<br>3 |
| 06 The Interval | 16 | 4 | Push Loose ←<br>Push Loose or Heavy ←, Wait 2 | 2<br>3 |
| 07 The Cistern | 10 | 4 | Give Flammable Ahead, Give Meltable Ahead<br>Give Flammable Nearby, Give Liquid Ahead, Give Meltable Ahead | 2<br>3 |
| 08 The Drawbridge | 18 | 4 | Pull Loose Ahead, Wait 3<br>Push Loose or Heavy ↗, Pull Loose or Heavy ↘ | 2<br>3 |
| 09 The Siphon | 04 | 4 | Transfer Hot to Liquid ↘, Give Meltable Ahead<br>Transfer Hot to Liquid ↘, Give Meltable Nearby | 2<br>3 |
| 10 The Last Grain | 20 | 4 | Pick up Loose ←<br>Give Flammable ↖ | 2<br>3 |

### 11–20

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 11 The Kickoff | 17 | 4 | Give Flammable Ahead, Pick up Loose →<br>Give Flammable →, Give Flammable →, Pick up Loose → | 2<br>3 |
| 12 The Spillway | 22 | 4 | Drop, Pick up Loose ↙<br>Pick up Loose ↙, Wait 3, Drop | 2<br>3 |
| 13 The Heat Thief | 13 | 4 | Give Meltable Ahead, Take Hot ↓<br>Give Meltable Ahead, Give Liquid Ahead | 2<br>3 |
| 14 The Undercroft | 24 | 6 | Give Meltable Nearby, Push Heavy Nearby<br>Push Heavy ←, Wait 3, Give Meltable Nearby | 2<br>3 |
| 15 The Counterweight | 23 | 6 | Pick up Loose →, Give Flammable ↗<br>Pick up Loose →, Push Loose or Heavy ←, Wait 2, Pull Loose or Heavy ←, Drop, Give Flammable ↘ | 2<br>3 |
| 16 The Plug | 29 | 6 | Pick up Loose ↑, Drop<br>Pick up Loose ↖, Drop, Pick up Loose → | 2<br>3 |
| 17 The Leak | 30 | 6 | Give Wet + Flammable Nearby, Pick up Loose ↓<br>Give Flammable ↑, Pull Loose or Heavy ↑, Pick up Loose → | 2<br>3 |
| 18 The Elbow | 19 | 4 | Give Meltable ↓, Transfer Flammable to Meltable Nearby<br>Give Flammable ↙<br>Wait 3, Give Meltable Ahead | 2<br>3<br>4 |
| 19 The Shuttle | 33 | 6 | Pick up Loose →, Push Heavy ←, Drop, Push Heavy →<br>Give Flammable ↖, Pick up Loose ←<br>Pick up Loose →, Push Heavy ←, Wait 3, Drop, Push Heavy →, Wait 3 | 3<br>4<br>4 |
| 20 The Rain Room | 25 | 6 | Pick up Loose ↓, Give Flammable ↓<br>Give Flammable →, Bind Loose or Heavy Ahead | 2<br>3 |

### 21–30

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 21 Over the Crest | 34 | 6 | Give Meltable ↓, Bind Loose ↘, Wait 3, Wait 2, Pick up Loose →<br>Give Flammable ←, Pick up Loose Nearby | 2<br>3 |
| 22 The Conservatory | 38 | 6 | Give Flammable ←, Pull Loose or Heavy ←, Pick up Loose ←, Drop<br>Pick up Loose ↑, Give Meltable ↑<br>Give Flammable ←, Pull Loose or Heavy ←, Pick up Loose ←<br>Pick up Loose ↑, Push Loose or Heavy ←, Wait 2, Drop, Give Meltable ↓ | 2<br>3<br>3<br>4 |
| 23 First Draw | 39 | 6 | Pick up Loose ←, Drop<br>Pick up Loose ←, Wait 2, Drop | 2<br>3 |
| 24 The Skating Hall | 26 | 6 | Pick up Loose ↙, Drop<br>Pick up Loose ↓, Wait 1, Push Loose ←, Give Flammable Ahead<br>Pick up Loose ↓, Give Flammable ↑, Give Meltable Ahead | 2<br>2<br>3 |
| 25 The Wet Fuse | 46 | 6 | Transfer Hot to Meltable Ahead, Transfer Hot to Meltable Ahead, Give Wet + Flammable Nearby, Give Flammable Ahead<br>Transfer Hot to Meltable Ahead, Transfer Hot to Meltable Ahead, Pick up Loose →, Drop, Wait 1, Transfer Hot to Flammable →<br>Transfer Hot to Meltable Ahead, Transfer Hot to Meltable Ahead, Give Flammable ↓ | 3<br>4<br>4 |
| 26 The Cathedral | 28 | 6 | Pick up Loose ←, Give Flammable ←, Drop, Pick up Loose ↓<br>Transfer Hot to Meltable Nearby, Take Hot ↗, Give Meltable ↑<br>Pick up Loose ←, Give Flammable ←<br>Transfer Meltable to Hot Nearby, Give Flammable →<br>Pick up Loose ↙, Drop, Pick up Loose ↓ | 2<br>2<br>2<br>3<br>4 |
| 27 The Foundry | 07 | 4 | Take Hot Nearby, Take Hot Nearby, Give Meltable Ahead, Give Flammable Ahead<br>Transfer Hot to Flammable Nearby, Transfer Hot to Meltable Ahead<br>Take Hot Nearby, Transfer Hot to Flammable Nearby, Give Meltable Ahead | 2<br>3<br>4 |
| 28 The Drip | 32 | 6 | Drop, Pick up Loose ↓<br>Pick up Loose ↓, Push Loose or Heavy →, Wait 1, Drop, Pick up Loose ← | 2<br>3 |
| 29 Cold Shoulder | 08 | 4 | Take Hot →, Give Flammable Ahead, Give Meltable Ahead<br>Transfer Hot to Flammable ←, Give Meltable Ahead | 2<br>3 |
| 30 The Copper Tree | 27 | 6 | Give Meltable ↘, Pick up Loose →<br>Give Meltable ←, Pick up Loose ↓ | 2<br>3 |

### 31–40

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 31 The Dry Span | 21 | 4 | Pick up Loose ↓, Give Flammable Ahead<br>Pull Heavy →, Give Meltable Nearby, Wait 3, Pick up Loose ↓ | 2<br>3 |
| 32 The Wrong Bank | 35 | 6 | Pick up Loose ↑, Drop, Give Flammable ↑<br>Give Flammable ←, Give Flammable ← | 2<br>3 |
| 33 The Copper Fork | 36 | 6 | Give Meltable ↘, Wait 2, Drop, Pick up Loose ↓, Pick up Loose ↓, Give Flammable ↓<br>Give Flammable →, Pick up Loose →, Transfer Hot to Meltable → | 2<br>3 |
| 34 The Narrow Landing | 37 | 6 | Pick up Loose Ahead, Give Meltable Ahead, Give Flammable Ahead, Drop<br>Pick up Loose →, Give Meltable →, Give Flammable ↑, Drop, Pick up Loose ← | 2<br>3 |
| 35 The Long Fuse | 09 | 4 | Transfer Hot to Meltable Nearby, Give Meltable Ahead<br>Give Flammable Nearby, Give Flammable Nearby, Give Meltable Ahead | 2<br>3 |
| 36 The Thaw Line | 31 | 6 | Pick up Loose ↑, Drop, Give Meltable ↑<br>Give Meltable ↙, Pick up Loose → | 2<br>3 |
| 37 The Thirsty Banks | 11 | 4 | Transfer Hot to Liquid ↘, Give Flammable Ahead<br>Give Liquid Ahead, Give Flammable Ahead, Give Flammable Ahead | 2<br>3 |
| 38 The Firebreak | 12 | 4 | Transfer Hot to Meltable Nearby, Give Flammable Ahead<br>Transfer Hot to Flammable Nearby, Give Flammable Ahead | 2<br>3 |
| 39 The Frozen Sill | 05 | 4 | Give Meltable Ahead, Transfer Hot to Liquid ↘, Take Hot Nearby<br>Transfer Hot to Meltable Nearby, Give Liquid Ahead | 2<br>3 |
| 40 The Tap | 40 | 6 | Transfer Hot to Meltable Ahead, Transfer Hot to Meltable Ahead, Transfer Hot to Flammable Ahead<br>Transfer Hot to Meltable Ahead, Transfer Hot to Meltable Ahead, Transfer Hot to Flammable Ahead, Wait 2 | 2<br>3 |

### 41–50

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 41 Low Tide | 42 | 6 | Drop, Pick up Loose ↘<br>Pick up Loose ↓, Pull Loose or Heavy →, Wait 3, Drop | 2<br>3 |
| 42 Three Chimneys | 14 | 4 | Transfer Hot to Meltable Nearby, Transfer Liquid to Meltable Ahead, Give Hot Ahead, Give Flammable Ahead<br>Give Meltable Ahead, Take Hot Nearby, Give Flammable Ahead<br>Transfer Hot to Meltable Nearby, Give Meltable Nearby, Give Flammable Ahead<br>Transfer Hot to Meltable Nearby, Give Meltable Ahead, Transfer Wet to Flammable Nearby | 2<br>3<br>3<br>4 |
| 43 The Hopper | 41 | 6 | Pick up Loose ←, Pick up Loose ↙, Drop<br>Pick up Loose ←, Pick up Loose ↙, Wait 2, Drop | 2<br>3 |
| 44 Return Flame | 44 | 6 | Give Flammable ↗, Transfer Hot to Hot Nearby, Transfer Flammable to Flammable →<br>Give Flammable ↗, Give Flammable ↗, Transfer Flammable to Flammable →, Wait 2 | 2<br>3 |
| 45 The Chimney | 45 | 6 | Give Flammable ↓, Give Flammable ↓, Transfer Hot to Meltable Nearby<br>Give Flammable ↓, Give Flammable ↓, Transfer Hot to Meltable Nearby, Transfer Hot to Meltable Nearby, Give Flammable ← | 2<br>3 |
| 46 The Fork | 47 | 6 | Give Flammable →, Give Flammable →, Transfer Flammable to Flammable ↗, Transfer Flammable to Flammable ↘, Give Flammable ↑, Transfer Hot to Flammable Ahead<br>Give Flammable →, Give Flammable →, Take Flammable Nearby, Transfer Hot to Flammable Ahead<br>Give Flammable →, Give Flammable →, Transfer Flammable to Flammable ↘, Transfer Flammable to Flammable Nearby | 3<br>3<br>4 |
| 47 The Dry Well | 48 | 6 | Transfer Hot to Meltable Ahead, Pick up Loose ←, Drop<br>Transfer Hot to Meltable Nearby, Transfer Hot to Meltable Nearby, Pick up Loose ←, Drop | 2<br>3 |
| 48 The Pump | 43 | 6 | Pick up Loose ↙, Push Heavy →, Push Heavy →, Wait 3, Wait 3, Drop<br>Pick up Loose ↙, Wait 3, Wait 3, Drop, Push Heavy →, Push Heavy → | 2<br>3 |
| 49 Rekindling | 50 | 8 | Give Flammable ↓, Give Flammable ↓, Transfer Hot to Meltable Nearby, Pull Wet ↖, Pick up Loose ↘, Drop, Take Hot ↗, Give Flammable Ahead<br>Give Flammable ↓, Give Flammable ↓, Transfer Hot to Meltable Nearby, Pull Wet ↖, Pick up Loose ↘, Drop, Give Flammable ↗<br>Give Flammable ↓, Give Flammable ↓, Transfer Hot to Meltable Nearby, Pick up Loose →, Pick up Loose ↘, Drop, Take Hot ↘, Give Flammable ↗ | 2<br>3<br>4 |
| 50 The Pendulum | 49 | 8 | Pick up Loose Nearby, Give Meltable Nearby, Push Loose or Heavy →, Drop, Wait 2, Transfer Hot to Meltable Nearby<br>Pick up Loose Nearby, Give Meltable Nearby, Push Loose or Heavy →, Drop, Wait 2, Transfer Hot to Meltable Nearby, Take Hot Nearby<br>Pick up Loose ↙, Give Meltable Nearby, Push Heavy →, Push Heavy →, Wait 3, Wait 3, Drop, Transfer Hot to Meltable Nearby<br>Drop, Pick up Loose ↙, Push Loose or Heavy →, Transfer Hot to Meltable Nearby, Transfer Hot to Meltable Nearby, Pull Loose or Heavy →, Give Meltable Nearby | 3<br>3<br>3<br>4 |

## Frost

Bind spends one cold and occupies one carry slot until the joint breaks. See the [starting reserves](04o-campaign-order.md#frost).

### 51–60

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 51 Borrowed Fire | 59 | 8 | Give Liquid ←, Take Meltable Ahead<br>Transfer Liquid to Meltable Ahead | 2<br>3 |
| 52 First Rime | 51 | 8 | Transfer Liquid to Meltable →, Transfer Liquid to Meltable →<br>Give Liquid ↑, Take Meltable →, Pick up Loose Nearby | 2<br>3 |
| 53 Buoyancy | 61 | 8 | Give Liquid ↖, Take Meltable ↘<br>Give Liquid ↑, Take Meltable ↘ | 2<br>3 |
| 54 Ballast | 62 | 8 | Take Meltable Ahead, Push Heavy Nearby, Push Heavy Nearby, Pull Heavy ↗<br>Take Meltable Ahead, Pull Loose Ahead | 2<br>3 |
| 55 A Cold Spark | 52 | 8 | Take Meltable Ahead, Transfer Liquid to Meltable ↑<br>Give Liquid ↘, Take Meltable Ahead | 2<br>3 |
| 56 The Two Wells | 53 | 8 | Give Liquid ↙, Give Liquid ↘, Take Meltable ↑, Take Meltable ↑<br>Pick up Loose ←, Pick up Loose →, Drop | 2<br>3 |
| 57 A Foothold | 54 | 8 | Give Liquid ↑, Bind Heavy Ahead, Take Flammable →, Take Flammable →<br>Give Liquid ↑, Give Liquid ←, Take Flammable Ahead, Take Flammable → | 2<br>3 |
| 58 Hot Spring | 65 | 8 | Transfer Wet to Hot ←, Transfer Liquid to Flammable ←, Transfer Hot to Meltable Ahead<br>Transfer Liquid to Flammable ←, Take Meltable ←, Give Flammable Nearby | 2<br>3 |
| 59 The Last Degree | 55 | 8 | Bind Loose Nearby, Take Meltable →, Push Loose or Heavy ←<br>Transfer Hot to Meltable Nearby, Wait 3, Transfer Hot to Meltable Nearby, Take Flammable Ahead, Take Meltable → | 2<br>3 |
| 60 Breakwater | 60 | 8 | Give Liquid ←, Bind Loose Nearby, Take Meltable →<br>Bind Loose ↗, Take Meltable ↓<br>Give Liquid ←, Take Meltable →, Bind Loose ↘ | 2<br>3<br>4 |

### 61–70

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 61 The Salt Line | 71 | 8 | Give Liquid →, Take Meltable ←<br>Give Liquid ↗, Take Meltable ← | 2<br>3 |
| 62 The Shallows | 72 | 8 | Give Liquid →, Pick up Loose Nearby, Take Flammable Ahead<br>Bind Loose or Heavy ↙, Take Flammable Ahead | 2<br>3 |
| 63 Let It Sink | 56 | 8 | Take Meltable →, Transfer Liquid to Flammable →<br>Give Liquid ←, Push Heavy →, Take Meltable Ahead | 2<br>3 |
| 64 First Wash | 74 | 8 | Pick up Loose →, Drop, Give Liquid →, Take Meltable Ahead<br>Give Liquid →, Pick up Loose Nearby, Take Meltable Ahead | 2<br>3 |
| 65 Cross Current | 64 | 8 | Take Meltable Ahead, Push Loose + Wet Nearby<br>Push Heavy ↙, Give Liquid ↙, Take Meltable Ahead | 2<br>3 |
| 66 Trading Places | 57 | 8 | Give Liquid ↙, Transfer Liquid to Flammable ↑<br>Give Liquid ↑, Take Meltable → | 2<br>3 |
| 67 A Competing Supply | 63 | 8 | Pull Heavy Ahead, Give Liquid ←, Take Meltable Ahead, Take Meltable ←, Take Flammable Ahead<br>Give Liquid ←, Take Meltable Ahead, Pick up Loose Nearby, Take Flammable Ahead | 2<br>3 |
| 68 Slipstream | 66 | 8 | Pick up Loose Nearby, Push Loose or Heavy →, Transfer Liquid to Meltable →<br>Give Liquid ←, Take Meltable Ahead, Pull Heavy ↗ | 2<br>3 |
| 69 High Water | 83 | 8 | Pick up Loose Nearby, Take Meltable →, Push Loose →<br>Take Meltable Nearby, Push Heavy →, Transfer Liquid to Meltable Nearby | 2<br>3 |
| 70 Undertow | 70 | 8 | Take Meltable ↘, Transfer Liquid to Meltable ↓<br>Push Loose ←, Give Liquid ←, Take Meltable →<br>Transfer Liquid to Flammable Nearby, Take Meltable Ahead | 2<br>3<br>4 |

### 71–80

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 71 First Drops | 81 | 8 | Give Liquid ↙, Take Meltable Ahead<br>Give Liquid ↙, Take Meltable Ahead, Pick up Loose ← | 2<br>3 |
| 72 Rain Shadow | 82 | 8 | Give Liquid ↗, Take Meltable ←, Give Liquid →<br>Bind Loose Nearby, Take Meltable Ahead, Transfer Liquid to Flammable ← | 2<br>3 |
| 73 The Short Pool | 58 | 8 | Give Liquid ←, Take Flammable →<br>Take Flammable Ahead, Transfer Liquid to Flammable → | 2<br>3 |
| 74 Split Pan | 73 | 8 | Give Liquid →, Take Meltable Ahead, Give Liquid ↓, Pick up Loose Nearby, Take Flammable Ahead<br>Give Liquid ↘, Give Liquid ←, Take Meltable → | 2<br>3 |
| 75 The Salt Wheel | 75 | 8 | Take Meltable Ahead, Push Heavy Nearby, Bind Loose ↙, Push Heavy →<br>Give Liquid ↓, Take Meltable Ahead, Push Heavy Nearby, Push Heavy ↖ | 2<br>3 |
| 76 White Mortar | 76 | 8 | Pick up Loose ←, Pick up Loose →, Drop, Give Liquid ←, Take Meltable Ahead<br>Give Liquid ←, Pick up Loose ←, Take Meltable Ahead | 2<br>3 |
| 77 Brine Lock | 77 | 8 | Give Liquid ←, Take Meltable Ahead, Give Liquid ↖<br>Give Liquid ←, Take Meltable Ahead, Give Liquid ↑ | 2<br>3 |
| 78 The Keel | 68 | 8 | Give Liquid ↓, Take Meltable ↑<br>Give Liquid ↑, Take Meltable Ahead, Take Flammable Ahead | 2<br>3 |
| 79 Salt Marsh | 78 | 8 | Give Liquid →, Take Meltable Ahead, Give Liquid ↑, Take Flammable Ahead<br>Give Liquid →, Take Meltable Ahead, Pick up Loose Nearby, Take Flammable Ahead | 2<br>3 |
| 80 Mother Liquor | 80 | 8 | Give Liquid ↘, Take Meltable ←<br>Give Liquid ←, Take Meltable →, Bind Loose Nearby<br>Give Liquid ↙, Give Liquid ↘, Take Meltable ↓ | 2<br>3<br>4 |

### 81–90

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 81 Ice Raft | 87 | 8 | Transfer Liquid to Flammable ↖, Push Loose ↖<br>Take Flammable Ahead, Take Meltable ← | 2<br>3 |
| 82 The Catch Basin | 84 | 8 | Transfer Liquid to Meltable ←, Take Flammable ↖<br>Give Liquid →, Take Meltable Ahead, Take Flammable Ahead | 2<br>3 |
| 83 Silt Fork | 67 | 8 | Transfer Hot to Flammable ↑, Give Hot ↓, Take Meltable →, Pick up Loose →, Drop<br>Transfer Hot to Flammable ↑, Take Flammable ←, Pick up Loose ←, Drop | 2<br>3 |
| 84 Banked Fire | 91 | 8 | Bind Loose ↗, Wait 3, Transfer Liquid to Flammable Ahead, Transfer Liquid to Meltable Ahead<br>Bind Loose Nearby, Wait 3, Transfer Liquid to Flammable →, Take Meltable Ahead | 2<br>3 |
| 85 Twin Falls | 85 | 8 | Transfer Liquid to Meltable Nearby, Transfer Liquid to Meltable Nearby<br>Transfer Liquid to Meltable Nearby, Transfer Liquid to Meltable ↗, Bind Loose ↑, Take Meltable Ahead | 2<br>3 |
| 86 Cold Storage | 89 | 8 | Push Heavy →, Pick up Loose →, Transfer Liquid to Meltable Ahead<br>Push Heavy →, Wait 3, Push Heavy →, Take Meltable → | 2<br>3 |
| 87 Thin Neck | 86 | 8 | Take Meltable Nearby, Take Flammable ↓, Transfer Liquid to Liquid ←<br>Take Meltable ↘, Transfer Liquid to Flammable →, Transfer Liquid to Liquid ↑ | 2<br>3 |
| 88 The Calving | 88 | 8 | Give Liquid ↙, Take Meltable Ahead<br>Push Loose or Heavy →, Give Liquid ↙, Take Meltable Ahead | 2<br>3 |
| 89 The Long Burn | 92 | 8 | Bind Heavy Nearby, Take Flammable ←<br>Bind Loose Ahead, Take Flammable → | 2<br>3 |
| 90 The Icefall | 90 | 8 | Give Liquid ↑, Take Meltable ←<br>Pick up Loose Nearby, Give Liquid ↘, Take Meltable Ahead<br>Give Liquid ↑, Take Meltable ↓ | 2<br>3<br>4 |

### 91–100

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 91 Fire Tongue | 93 | 8 | Give Liquid ←, Take Flammable →, Take Meltable Ahead, Take Flammable Ahead<br>Give Liquid ←, Take Meltable Ahead, Pull Heavy ↗ | 2<br>3 |
| 92 Hot Coals | 95 | 8 | Bind Heavy Nearby, Take Flammable →, Take Meltable Ahead<br>Bind Heavy ↖, Take Meltable Ahead | 2<br>3 |
| 93 The Loom | 69 | 8 | Give Liquid ←, Give Liquid ↙, Take Meltable Ahead, Take Flammable →<br>Give Liquid ←, Take Meltable Ahead, Pick up Loose ↑, Take Flammable → | 2<br>3 |
| 94 The Flue | 94 | 8 | Transfer Liquid to Flammable Ahead, Transfer Liquid to Meltable Nearby, Transfer Liquid to Meltable Nearby, Transfer Liquid to Meltable Nearby<br>Wait 2, Give Liquid ↓, Transfer Liquid to Liquid Ahead, Take Flammable Ahead | 2<br>3 |
| 95 Brine Switchback | 79 | 8 | Pick up Loose ←, Give Liquid →, Take Meltable Ahead<br>Push Heavy Ahead, Give Liquid →, Take Meltable Ahead, Pull Loose ↙ | 2<br>3 |
| 96 Granite Ledge | 96 | 8 | Transfer Hot to Flammable ↑, Give Hot ↓, Take Meltable Ahead<br>Take Flammable Nearby, Give Hot ↓, Take Meltable Ahead | 2<br>3 |
| 97 Cinder Lake | 97 | 8 | Give Liquid ↑, Push Heavy ↑, Take Meltable ↓<br>Take Meltable Ahead, Bind Loose or Heavy ↘ | 2<br>3 |
| 98 Ember Stair | 98 | 8 | Give Liquid ↓, Take Meltable →, Push Heavy ↓<br>Transfer Liquid to Meltable →, Take Flammable Ahead | 2<br>3 |
| 99 The Undertide | 99 | 8 | Give Liquid ↑, Take Meltable ↓, Push Loose or Heavy ↓<br>Give Liquid ↙, Take Meltable →<br>Give Liquid ↘, Take Meltable Ahead, Bind Loose Ahead | 2<br>3<br>4 |
| 100 The Last Crossing | 100 | 8 | Take Meltable ↙, Give Liquid ↑, Take Meltable Ahead<br>Transfer Hot to Flammable Ahead, Take Flammable Ahead, Take Meltable Ahead, Pick up Loose Nearby<br>Give Liquid ↑, Take Flammable ↙, Take Meltable Ahead, Pick up Loose ↓ | 2<br>3<br>4 |

## Spark

### 101–110

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 101 Open Circuit | 101 | 4 | Push Loose → | 1 |
| 102 The Steel Return | 104 | 6 | Push Loose ←, Wait 3 | 1 |
| 103 Buried Copper | 121 | 6 | Pull Loose Nearby, Wait 3, Push Loose ← | 1 |
| 104 In Series | 107 | 6 | Push Loose ←, Push Loose →, Wait 3 | 1 |
| 105 Soft Stop | 123 | 6 | Push Loose →, Pull Heavy ↗ | 1 |
| 106 Second Skin | 124 | 6 | Push Loose ↘ | 1 |
| 107 First Contact | 111 | 6 | Wait 3, Push Loose ↙ | 1 |
| 108 Afterthought | 113 | 6 | Pull Loose →, Wait 1, Push Loose ← | 1 |
| 109 Shelter | 114 | 6 | Wait 2, Push Loose →, Push Loose Nearby | 1 |
| 110 False Twin | 115 | 6 | Wait 3, Push Electrically conductive Nearby<br>Push Loose + Electrically conductive Nearby, Push Loose →, Wait 3 | 2<br>3 |

### 111–120

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 111 The Handoff | 116 | 6 | Wait 1, Pull Loose → | 1 |
| 112 Twin Vaults | 145 | 6 | Take Charged ↙, Give Chargeable ↘ | 1 |
| 113 Twin Pools | 132 | 6 | Push Loose ↙ | 1 |
| 114 Round Again | 118 | 6 | Push Heavy →, Push Heavy Nearby, Give Chargeable Nearby<br>Push Loose ←, Push Heavy ←, Give Chargeable Nearby, Push Heavy Nearby, Push Loose ←, Push Heavy ↙ | 2<br>3 |
| 115 Turnstile | 146 | 6 | Wait 2, Give Chargeable → | 1 |
| 116 High Bell | 142 | 6 | Push Loose →, Push Heavy → | 1 |
| 117 Hot Wire | 128 | 6 | Push Loose →, Push Loose →, Give Chargeable Nearby | 1 |
| 118 Sea Fan | 131 | 6 | Take Charged ↙, Give Chargeable ↘, Push Loose → | 1 |
| 119 Ballast Bell | 143 | 6 | Wait 3, Give Chargeable ↗ | 1 |
| 120 Empty Shell | 125 | 6 | Wait 1, Push Loose → | 1 |

### 121–130

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 121 Glass Hook | 122 | 6 | Take Charged ↗, Give Chargeable ↓, Push Loose ← | 1 |
| 122 Salt Lace | 134 | 6 | Wait 3, Push Loose + Electrically conductive Nearby | 1 |
| 123 Draw In | 106 | 6 | Wait 1, Pull Loose →, Give Chargeable ↓<br>Take Charged Nearby, Wait 2, Pull Loose →, Give Chargeable Nearby | 2<br>3 |
| 124 Reef Crest | 133 | 6 | Wait 3, Wait 1, Push Loose + Electrically conductive Nearby | 1 |
| 125 In the Lee | 117 | 6 | Push Loose →, Wait 3, Give Chargeable Nearby | 1 |
| 126 Return Span | 129 | 6 | Push Loose ←, Push Loose →, Wait 1, Give Chargeable Nearby | 1 |
| 127 Crosswind | 112 | 6 | Push Loose ←, Wait 1, Push Loose →, Give Chargeable Nearby | 1 |
| 128 Salt Pin | 144 | 6 | Wait 1, Push Loose ↘ | 1 |
| 129 Vanishing Film | 127 | 6 | Take Charged ↘, Pull Loose →, Give Chargeable ↙ | 1 |
| 130 Follow Through | 109 | 6 | Push Loose Ahead, Wait 3, Give Chargeable Nearby | 1 |

### 131–140

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 131 The Short Branch | 102 | 4 | Pull Loose →, Wait 2, Push Loose →, Give Chargeable Nearby | 1 |
| 132 Right of Way | 108 | 6 | Push Loose ←, Wait 3, Push Loose →, Give Chargeable Nearby | 1 |
| 133 The Rip Current | 139 | 6 | Push Loose →, Give Chargeable Nearby | 1 |
| 134 Oil Slick | 141 | 6 | Wait 3, Wait 3, Give Chargeable ↓ | 1 |
| 135 Slow Lane | 126 | 6 | Push Loose →, Wait 3, Push Loose ←, Wait 2, Give Chargeable Nearby | 1 |
| 136 Cut Loose | 148 | 6 | Wait 3, Pick up Loose ←, Give Chargeable ↓ | 1 |
| 137 Backwash | 137 | 6 | Push Loose ←, Wait 3, Push Loose →, Wait 3, Pick up Loose ↙, Give Chargeable Nearby | 1 |
| 138 The Relay | 110 | 6 | Pull Loose ←, Wait 1, Push Loose Nearby, Wait 3, Give Chargeable ↓ | 1 |
| 139 Silver Seam | 130 | 6 | Push Loose →, Wait 3, Push Loose ←, Give Chargeable Nearby | 1 |
| 140 Break Before Make | 105 | 6 | Take Charged ↑, Push Loose →, Wait 3, Push Loose ←, Give Chargeable ↘, Give Chargeable ↙ | 1 |

### 141–150

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 141 The Quiet Beat | 119 | 6 | Pull Loose →, Wait 3, Push Heavy Nearby, Push Loose →, Give Chargeable ↘ | 1 |
| 142 Passing Contact | 103 | 6 | Push Heavy →, Push Loose →, Wait 3, Give Chargeable Nearby | 1 |
| 143 Ebb Line | 135 | 6 | Push Loose →, Wait 3, Pick up Loose ←, Give Chargeable Nearby | 1 |
| 144 Two Tides | 140 | 6 | Wait 1, Push Loose ←, Wait 1, Push Loose →, Give Chargeable ↘ | 1 |
| 145 Slack Water | 136 | 6 | Take Charged ↗, Push Loose ←, Push Loose ←, Push Loose →, Wait 2, Give Chargeable ↘ | 1 |
| 146 Eye of the Storm | 120 | 6 | Take Charged ↗, Wait 3, Push Loose →, Give Chargeable ↘, Push Loose ←, Give Chargeable ↙<br>Take Charged ↗, Push Loose →, Give Chargeable ↘, Wait 1, Push Loose ←, Give Chargeable ↙ | 2<br>3 |
| 147 Rain Fork | 138 | 6 | Push Loose ←, Wait 3, Wait 1, Pick up Loose →, Give Chargeable Nearby | 1 |
| 148 Ebb Return | 147 | 6 | Take Charged ↘, Push Loose ←, Push Loose →, Give Chargeable ↘, Wait 2, Give Chargeable ↙ | 1 |
| 149 Last Spark | 149 | 8 | Push Loose ←, Wait 3, Pick up Loose →, Give Chargeable ↓<br>Drop, Push Loose ←, Wait 3, Pick up Loose →, Give Chargeable ↓<br>Push Loose ←, Wait 1, Wait 2, Push Heavy Nearby, Push Heavy Nearby, Pick up Loose →, Give Chargeable Nearby, Pull Heavy ↗ | 2<br>3<br>4 |
| 150 The Final Split | 150 | 8 | Take Charged ↙, Give Chargeable ↘, Wait 3, Wait 3, Give Chargeable ↙, Wait 3<br>Take Charged ↙, Wait 3, Wait 3, Give Chargeable ↙, Wait 3, Give Chargeable ↘<br>Take Charged ↙, Wait 3, Wait 3, Give Chargeable ↙, Wait 1, Take Charged ↙, Give Chargeable ↘, Wait 3 | 2<br>3<br>4 |

## Gale

### 151–160

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 151 First Breath | 151 | 1 | Give Refillable ↘ | 1 |
| 152 Air Pocket | 152 | 2 | Take Pressurized ↗, Give Refillable ← | 1 |
| 153 Cross Draft | 153 | 1 | Transfer Pressurized to Refillable → | 1 |
| 154 Wet Husk | 154 | 2 | Pick up Loose →, Give Refillable ↘<br>Pick up Loose Nearby, Give Refillable ↘ | 1<br>1 |
| 155 Short Gust | 155 | 2 | Transfer Pressurized to Refillable ↙, Pick up Loose ← | 1 |
| 156 Seed Exchange | 156 | 2 | Take Pressurized ↓, Give Refillable ↙<br>Take Pressurized Nearby, Give Refillable ↙ | 1<br>1 |
| 157 Ballast Return | 157 | 3 | Pick up Loose →, Take Pressurized ↖, Give Refillable ↙<br>Pick up Loose Nearby, Take Pressurized ↖, Give Refillable ↙ | 1<br>1 |
| 158 Catch the Gust | 158 | 3 | Take Pressurized ↓, Pick up Loose →, Give Refillable ↘<br>Take Pressurized ↙, Pick up Loose →, Give Refillable ↘ | 1<br>1 |
| 159 Twin Lift | 159 | 4 | Transfer Pressurized to Refillable ↘, Take Pressurized ↓, Give Refillable ↙<br>Take Pressurized Nearby, Give Refillable ↙, Give Refillable ↘<br>Transfer Pressurized to Refillable ↘, Pick up Loose Nearby, Take Pressurized ↓, Give Refillable ↙ | 1<br>1<br>1 |
| 160 Split Sky | 160 | 4 | Take Pressurized Nearby, Give Refillable ↙, Pick up Loose ←<br>Take Pressurized ↑, Give Refillable ↘, Pick up Loose →, Take Pressurized ↓<br>Take Pressurized Nearby, Give Refillable ↘, Pick up Loose →, Drop | 1<br>1<br>1 |

### 161–170

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 161 Pipe Mouth | 161 | 4 | Transfer Pressurized to Refillable ←, Pick up Loose ←, Take Pressurized ↓, Give Refillable ← | 1 |
| 162 Borrowed Breath | 162 | 6 | Transfer Pressurized to Refillable →, Pick up Loose →, Drop, Take Pressurized ↓, Give Refillable → | 1 |
| 163 High Register | 163 | 4 | Transfer Pressurized to Refillable ←, Take Pressurized ↑, Give Refillable ↙, Pick up Loose ←<br>Transfer Pressurized to Refillable ←, Take Pressurized Nearby, Pick up Loose ←, Give Refillable ↙ | 1<br>1 |
| 164 Echo Chamber | 164 | 3 | Give Refillable ←, Take Pressurized ↓, Pick up Loose ← | 1 |
| 165 Counterflow | 165 | 3 | Take Pressurized Nearby, Pick up Loose ←, Give Refillable ↙ | 1 |
| 166 Rain Organ | 166 | 4 | Take Pressurized Nearby, Pick up Loose ←, Give Refillable ↙, Drop | 1 |
| 167 Upper Gallery | 167 | 4 | Transfer Pressurized to Refillable ↙, Take Pressurized ↗, Pick up Loose →, Give Refillable ↘<br>Transfer Pressurized to Refillable ↙, Take Pressurized →, Pick up Loose →, Give Refillable ↘ | 1<br>1 |
| 168 Third Stop | 168 | 6 | Take Pressurized Nearby, Pick up Loose →, Give Refillable ↘, Drop<br>Take Pressurized ↓, Pick up Loose →, Give Refillable ↘, Take Pressurized ↑, Drop | 1<br>1 |
| 169 Off Beat | 169 | 4 | Pick up Loose ↓, Take Pressurized ↑, Give Refillable ↘, Give Refillable ↙<br>Pick up Loose ↓, Take Pressurized ↗, Give Refillable ↘, Give Refillable ↙ | 1<br>1 |
| 170 Full Chorus | 170 | 4 | Pick up Loose ←, Give Refillable ↙, Pick up Loose ↓, Drop<br>Pick up Loose →, Give Refillable ↘, Pick up Loose ↑, Drop | 1<br>1 |

### 171–180

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 171 Sand Lift | 171 | 4 | Pick up Loose →, Give Refillable ↘, Drop, Pick up Loose ↓ | 1 |
| 172 Stone Skip | 172 | 3 | Push Loose →, Wait 2, Pick up Loose →<br>Push Loose →, Pick up Loose →, Drop | 1<br>1 |
| 173 Dust Line | 173 | 4 | Pick up Loose Ahead, Transfer Pressurized to Refillable ↙, Drop<br>Pick up Loose ←, Drop, Take Pressurized Nearby, Give Refillable ↙ | 1<br>1 |
| 174 Wind Stair | 174 | 6 | Pick up Loose →, Drop, Take Pressurized Nearby, Give Refillable ↙, Pick up Loose ←<br>Pick up Loose →, Drop, Give Refillable ↘, Take Pressurized ↑, Give Refillable ↙, Pick up Loose ← | 1<br>1 |
| 175 Stone Sieve | 175 | 6 | Push Loose or Heavy ←, Pick up Loose ←, Drop, Take Pressurized Nearby, Give Refillable ↙<br>Pick up Loose ←, Give Refillable ↙, Push Heavy ←, Drop | 1<br>1 |
| 176 Dry Bank | 176 | 6 | Pick up Loose ↓, Drop, Take Pressurized Nearby, Pick up Loose →, Give Refillable ↘<br>Pick up Loose ↓, Drop, Take Pressurized ↑, Pick up Loose →, Give Refillable ↘, Take Pressurized ↓ | 1<br>1 |
| 177 Reverse Drift | 177 | 6 | Pick up Loose ←, Drop, Take Pressurized Nearby, Give Refillable ↘, Pick up Loose →<br>Pick up Loose ←, Transfer Pressurized to Refillable ↙, Drop, Take Pressurized ↑, Pick up Loose →, Give Refillable ↘ | 1<br>1 |
| 178 Sandglass | 178 | 6 | Pick up Loose ←, Drop, Transfer Pressurized to Refillable Nearby, Pick up Loose → | 1 |
| 179 Brake Dust | 179 | 6 | Push Loose →, Pick up Loose →, Give Refillable ↘, Drop<br>Push Heavy →, Pick up Loose →, Give Refillable ↘, Take Pressurized ↓, Drop | 1<br>1 |
| 180 Dune Divide | 180 | 6 | Pick up Loose ←, Drop, Take Pressurized ↑, Pick up Loose ↓, Give Refillable ↘, Pick up Loose →<br>Pick up Loose →, Give Refillable ↘, Drop, Pick up Loose ↓, Take Pressurized ↑, Give Refillable ↙<br>Pick up Loose →, Drop, Take Pressurized Nearby, Give Refillable ↙, Pick up Loose ↓ | 1<br>1<br>1 |

### 181–190

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 181 Cork Spire | 181 | 4 | Transfer Pressurized to Refillable ↙, Pick up Loose →, Take Pressurized ↓, Give Refillable ↘<br>Transfer Pressurized to Refillable ↙, Take Pressurized ↓, Give Refillable ↘, Pick up Loose → | 1<br>1 |
| 182 Two Speeds | 182 | 6 | Pick up Loose ↓, Drop, Take Pressurized ↑, Give Refillable ↙, Take Pressurized ↓, Pick up Loose ←<br>Pick up Loose ↓, Drop, Take Pressurized Nearby, Give Refillable ↙, Pick up Loose ← | 1<br>1 |
| 183 The Plummet | 183 | 6 | Transfer Pressurized to Refillable ←, Pick up Loose ↓, Drop, Take Pressurized ↑, Give Refillable ↘, Pick up Loose →<br>Transfer Pressurized to Refillable ←, Pick up Loose ↓, Drop, Take Pressurized Nearby, Give Refillable ↘, Pick up Loose → | 1<br>1 |
| 184 Tight Weave | 184 | 6 | Give Refillable ↘, Pick up Loose ↓, Drop, Pick up Loose ←, Transfer Pressurized to Refillable ↙ | 1 |
| 185 Cross Stitch | 185 | 6 | Pick up Loose ↓, Give Refillable ↘, Take Pressurized ↓<br>Pick up Loose ↓, Take Pressurized ↓, Give Refillable ↘ | 1<br>1 |
| 186 Under Pressure | 186 | 6 | Pick up Loose ↓, Drop, Take Pressurized Nearby, Pick up Loose →, Give Refillable ↙, Give Refillable ↘<br>Pick up Loose ↓, Drop, Take Pressurized Nearby, Give Refillable ↙, Pick up Loose →, Give Refillable ↘ | 1<br>1 |
| 187 High Shelf | 187 | 6 | Pick up Loose ↓, Give Refillable ↙, Push Loose ←, Pick up Loose ↑, Drop | 1 |
| 188 Needle Eye | 188 | 6 | Transfer Pressurized to Refillable →, Pick up Loose ↓, Drop, Take Pressurized ↑, Give Refillable ↙, Pick up Loose ←<br>Take Pressurized Nearby, Pick up Loose ↓, Drop, Give Refillable ↘, Give Refillable ↙, Pick up Loose ← | 1<br>1 |
| 189 Crosswind Cut | 189 | 6 | Transfer Pressurized to Refillable ↘, Take Pressurized ↑, Give Refillable ↙, Pick up Loose ←, Drop | 1 |
| 190 Forked Spire | 190 | 6 | Pick up Loose ↑, Drop, Take Pressurized ↑, Give Refillable ↙, Pick up Loose ←<br>Pick up Loose ↑, Drop, Take Pressurized ↓, Give Refillable ↘, Pick up Loose → | 1<br>1 |

### 191–200

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 191 Rain Screen | 191 | 3 | Transfer Pressurized to Refillable →, Take Pressurized ↑, Give Refillable ↘<br>Transfer Pressurized to Refillable →, Take Pressurized Nearby, Give Refillable ↘ | 1<br>1 |
| 192 The Downpour | 192 | 6 | Pick up Loose ←, Give Refillable ↙, Pick up Loose ↓, Drop, Push Heavy →, Give Refillable ↘ | 1 |
| 193 Windfall | 193 | 3 | Pick up Loose →, Give Refillable ↘, Drop | 1 |
| 194 Stone Orchard | 194 | 4 | Push Loose →, Take Pressurized Nearby, Pick up Loose →, Give Refillable ↘<br>Push Loose →, Pick up Loose →, Take Pressurized Nearby, Give Refillable ↘<br>Push Loose →, Take Pressurized ↑, Pick up Loose →, Give Refillable ↘<br>Push Loose →, Transfer Pressurized to Refillable Nearby, Pick up Loose → | 1<br>1<br>1<br>1 |
| 195 Over Under | 195 | 6 | Give Refillable ↘, Pick up Loose ↓, Take Pressurized ↑, Give Refillable ↙, Pick up Loose ←, Drop<br>Give Refillable ↘, Pick up Loose ↓, Drop, Pick up Loose ←, Give Refillable ↙, Take Pressurized ↑ | 1<br>1 |
| 196 Rainshadow | 196 | 6 | Take Pressurized Nearby, Pick up Loose ↓, Give Refillable ↙, Pick up Loose →, Give Refillable ↘, Drop<br>Transfer Pressurized to Refillable ↙, Take Pressurized ↓, Pick up Loose ↓, Drop, Give Refillable ↘, Pick up Loose → | 1<br>1 |
| 197 The Last Ledge | 197 | 8 | Push Loose or Heavy →, Wait 1, Take Pressurized Nearby, Pick up Loose →, Give Refillable ↘, Pick up Loose ←, Drop<br>Push Loose or Heavy →, Take Pressurized Nearby, Pick up Loose →, Give Refillable ↘, Pick up Loose ←, Drop, Wait 3 | 1<br>1 |
| 198 Three Bends | 198 | 8 | Push Heavy →, Wait 2, Give Refillable ↘, Pick up Loose ↓, Transfer Pressurized to Refillable Nearby, Pick up Loose →, Drop<br>Push Heavy →, Wait 2, Give Refillable ↘, Pick up Loose ↓, Transfer Pressurized to Refillable Nearby, Drop, Pick up Loose → | 1<br>1 |
| 199 Storm Ladder | 199 | 8 | Pick up Loose →, Bind Loose ←, Take Pressurized Nearby, Pick up Loose Nearby, Push Loose ←, Give Refillable ↘<br>Pick up Loose →, Transfer Pressurized to Refillable ↘, Drop, Take Pressurized ↑, Pick up Loose ↓, Push Loose or Heavy ←, Give Refillable ↘, Wait 2<br>Pick up Loose →, Transfer Pressurized to Refillable ↘, Drop, Take Pressurized ↑, Pick up Loose Nearby, Push Loose or Heavy ←, Give Refillable ↘, Wait 2 | 2<br>3<br>4 |
| 200 The Last Gale | 200 | 8 | Push Loose or Heavy ←, Wait 1, Pick up Loose ←, Take Pressurized ↑, Give Refillable ↘, Pick up Loose →, Drop<br>Push Loose →, Pick up Loose →, Give Refillable ↘, Take Pressurized ↑, Give Refillable ↙, Pick up Loose ↓<br>Push Loose or Heavy →, Pick up Loose →, Give Refillable ↘, Take Pressurized ↑, Give Refillable ↙, Pick up Loose ↓, Wait 3, Drop | 2<br>3<br>4 |

## Lodestone

### 201–210

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 201 Through Stone | 201 | 1 | Give Refillable ↘<br>Give Refillable ↙ | 1<br>1 |
| 202 Two Teeth | 202 | 2 | Take Pressurized ←, Give Refillable ↓<br>Take Pressurized ↖, Give Refillable ↓ | 1<br>1 |
| 203 Featherweight | 203 | 2 | Bind Loose or Heavy Nearby, Give Refillable ↙<br>Give Refillable ↘, Pick up Loose ↓ | 1<br>1 |
| 204 Red Ends | 204 | 3 | Transfer Pressurized to Refillable ↓ | 1 |
| 205 Iron Ballast | 205 | 2 | Pick up Loose ←, Transfer Pressurized to Refillable ↖<br>Pick up Loose →, Transfer Pressurized to Refillable ↖ | 1<br>1 |
| 206 Across the Seam | 206 | 2 | Pick up Loose ←, Transfer Pressurized to Refillable ↙<br>Transfer Pressurized to Refillable ↘ | 1<br>1 |
| 207 The Wedge | 207 | 4 | Take Pressurized ↑, Pick up Loose →, Give Refillable ↘, Take Pressurized ↓<br>Transfer Pressurized to Refillable ↓, Take Pressurized ↓, Pick up Loose →, Give Refillable ↘ | 1<br>1 |
| 208 Overhead | 208 | 3 | Take Pressurized ↑, Give Refillable ↓, Pick up Loose →<br>Transfer Pressurized to Refillable ↘, Pick up Loose → | 1<br>1 |
| 209 Runout | 209 | 4 | Pick up Loose →, Give Refillable ↘, Push Heavy ↑<br>Pick up Loose →, Give Refillable ↘, Push Heavy Nearby | 1<br>1 |
| 210 Twin Galleries | 210 | 4 | Pick up Loose ←, Take Pressurized Nearby, Give Refillable ↙<br>Take Pressurized Nearby, Give Refillable ↘, Pick up Loose → | 1<br>1 |

### 211–220

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 211 Heartwood | 211 | 2 | Pick up Loose →, Give Refillable ↑ | 1 |
| 212 Rain Seed | 212 | 2 | Pick up Loose ←, Transfer Pressurized to Refillable ↓<br>Pick up Loose →, Transfer Pressurized to Refillable ↓ | 1<br>1 |
| 213 Full Shell | 213 | 2 | Pick up Loose Ahead, Transfer Pressurized to Refillable ↙ | 1 |
| 214 Borrowed Lift | 214 | 3 | Take Pressurized ←, Give Refillable ↑, Pick up Loose →<br>Transfer Pressurized to Refillable Nearby, Bind Loose or Heavy → | 1<br>1 |
| 215 Waxwing | 215 | 3 | Take Pressurized ↑, Pick up Loose ←, Give Refillable ↙<br>Transfer Pressurized to Refillable ↘, Push Loose or Heavy ↖ | 1<br>1 |
| 216 Two Mouths | 216 | 4 | Pick up Loose →, Give Refillable ↘, Pick up Loose ↓, Push Loose ←<br>Pick up Loose →, Give Refillable ↘, Pick up Loose ↓, Push Heavy ← | 1<br>1 |
| 217 Root Loop | 217 | 4 | Take Pressurized ↓, Give Refillable ↙<br>Take Pressurized Nearby, Give Refillable ↙, Push Loose or Heavy Nearby, Pull Loose or Heavy ← | 1<br>1 |
| 218 Split Bark | 218 | 6 | Take Pressurized ←, Give Refillable ↘, Take Pressurized ↓, Pick up Loose →<br>Take Pressurized ←, Give Refillable ↘, Take Pressurized ↗, Pick up Loose → | 1<br>1 |
| 219 The Graft | 219 | 4 | Transfer Pressurized to Refillable ↙, Pick up Loose Ahead, Pick up Loose ↓ | 1 |
| 220 Crown Fork | 220 | 4 | Pick up Loose ←, Give Refillable ↙, Pick up Loose ↓<br>Pick up Loose →, Give Refillable ↘, Pick up Loose ↑ | 1<br>1 |

### 221–230

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 221 Falling Star | 221 | 3 | Pick up Loose ←, Transfer Pressurized to Refillable ↑<br>Pick up Loose →, Transfer Pressurized to Refillable ↑ | 1<br>1 |
| 222 Broken Ring | 222 | 3 | Give Refillable ↙, Pick up Loose ↑<br>Give Refillable ↘, Push Loose → | 1<br>1 |
| 223 Backstroke | 223 | 2 | Pick up Loose →, Transfer Pressurized to Refillable ← | 1 |
| 224 Far Bank | 224 | 4 | Pick up Loose →, Give Refillable ↘, Transfer Pressurized to Refillable Nearby | 1 |
| 225 Soft Landing | 225 | 6 | Give Refillable ↙, Take Pressurized ↑, Give Refillable ↖ | 1 |
| 226 Breakaway | 226 | 6 | Take Pressurized Nearby, Pick up Loose ←, Give Refillable ↙, Take Pressurized ↖, Drop<br>Take Pressurized Nearby, Pick up Loose ←, Give Refillable ↙, Take Pressurized ↖ | 1<br>1 |
| 227 Old Footing | 227 | 6 | Take Pressurized ↓, Give Refillable ↘, Take Pressurized ↖, Pick up Loose ←, Give Refillable ↙<br>Take Pressurized Nearby, Give Refillable ↘, Give Refillable ↙, Pick up Loose ←, Push Loose or Heavy →, Push Heavy Nearby | 1<br>1 |
| 228 Narrow Window | 228 | 4 | Give Refillable ↙, Pick up Loose →, Push Loose or Heavy →<br>Give Refillable ↙, Pick up Loose →, Push Heavy → | 1<br>1 |
| 229 Split Pulse | 229 | 6 | Pick up Loose →, Give Refillable ↘, Pick up Loose ↓, Take Pressurized ↑, Give Refillable ↙<br>Pick up Loose →, Give Refillable ↘, Pick up Loose ↓, Take Pressurized ↓, Give Refillable ↙ | 1<br>1 |
| 230 The Fault | 230 | 6 | Give Refillable ↙, Pick up Loose ↓<br>Pick up Loose →, Give Refillable ↘, Wait 1, Push Heavy → | 1<br>1 |

### 231–240

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 231 Copper Twin | 231 | 4 | Push Loose →, Take Pressurized Nearby, Pick up Loose →, Give Refillable ↘<br>Push Loose →, Take Pressurized ↑, Pick up Loose →, Give Refillable ↘<br>Push Loose →, Transfer Pressurized to Refillable Nearby, Pick up Loose → | 1<br>1<br>1 |
| 232 Blind Shaft | 232 | 6 | Take Pressurized →, Pick up Loose ←, Give Refillable ↙, Take Pressurized ↑, Give Refillable ↘<br>Take Pressurized →, Pick up Loose ←, Give Refillable ↙, Give Refillable ↘ | 1<br>1 |
| 233 Long Slide | 233 | 4 | Take Pressurized ←, Give Refillable ↘, Take Pressurized ↖, Give Refillable ↙ | 1 |
| 234 Heavy Rain | 234 | 6 | Take Pressurized ←, Pick up Loose →, Give Refillable ↘, Take Pressurized ↖, Give Refillable ↙, Pick up Loose ↓ | 1 |
| 235 The Empty Husk | 235 | 6 | Pick up Loose →, Give Refillable ↘, Take Pressurized ↖, Pick up Loose ←, Give Refillable ↙<br>Pick up Loose →, Give Refillable ↘, Drop, Take Pressurized ↖, Pick up Loose ←, Give Refillable ↙ | 1<br>1 |
| 236 Switch Yard | 236 | 6 | Give Refillable ↙, Pick up Loose ←, Drop<br>Give Refillable ↘, Pick up Loose →, Drop | 1<br>1 |
| 237 Second Pass | 237 | 3 | Pick up Loose →, Give Refillable ↘, Push Loose or Heavy →<br>Pick up Loose →, Give Refillable ↘, Push Heavy → | 1<br>1 |
| 238 False Floor | 238 | 4 | Pick up Loose ←, Give Refillable ↙, Bind Loose ↗, Push Loose or Heavy → | 1 |
| 239 The Long Way Up | 239 | 6 | Take Pressurized ←, Pick up Loose →, Give Refillable ↘, Take Pressurized ↑, Pick up Loose ←, Give Refillable ↙<br>Give Refillable ↓, Take Pressurized Nearby, Pick up Loose →, Take Pressurized ↑, Pick up Loose ←, Give Refillable ↙ | 1<br>1 |
| 240 Two Ways Home | 240 | 6 | Pick up Loose ←, Give Refillable ↙, Pick up Loose ↑, Drop<br>Give Refillable ↘, Pick up Loose ↓, Drop, Pick up Loose ←, Give Refillable ↙ | 1<br>1 |

### 241–250

| Play | Design | Slots | Escapes in order | Stars |
|---|---:|---:|---|---:|
| 241 Across the Pool | 241 | 4 | Push Loose or Heavy ←, Take Pressurized Nearby, Pick up Loose ←, Give Refillable ↙<br>Push Loose or Heavy ←, Take Pressurized ↑, Pick up Loose ←, Give Refillable ↙<br>Push Loose or Heavy ←, Transfer Pressurized to Refillable Nearby, Pick up Loose ← | 1<br>1<br>1 |
| 242 Clear Water | 242 | 3 | Take Pressurized →, Pick up Loose ←, Give Refillable ↙ | 1 |
| 243 Warm Span | 243 | 3 | Pick up Loose Ahead, Transfer Pressurized to Refillable Nearby | 1 |
| 244 Flood Line | 244 | 4 | Give Refillable ↙, Push Loose or Heavy ←, Pull Loose or Heavy ↙, Take Pressurized ↓<br>Give Refillable ↙, Wait 3, Push Loose or Heavy ←, Pick up Loose ← | 1<br>1 |
| 245 Salt Tongue | 245 | 6 | Pick up Loose ↓, Pick up Loose →, Give Refillable ↘, Take Pressurized ↖, Drop, Give Refillable ↙ | 1 |
| 246 The Last Pin | 246 | 6 | Take Pressurized ←, Pick up Loose →, Give Refillable ↘, Take Pressurized ↖, Pick up Loose ←, Give Refillable ↙ | 1 |
| 247 Ice Seat | 247 | 8 | Take Pressurized →, Pick up Loose ←, Drop, Give Refillable ↙, Take Pressurized ↑, Pick up Loose →, Give Refillable ↘<br>Take Pressurized →, Pick up Loose ←, Give Refillable ↙, Take Pressurized ↑, Pick up Loose →, Give Refillable ↘ | 1<br>1 |
| 248 The Underpass | 248 | 8 | Take Pressurized ←, Pick up Loose →, Drop, Give Refillable ↘, Take Pressurized ↑, Bind Heavy Ahead, Give Refillable ↙, Pick up Loose ↓<br>Transfer Pressurized to Refillable ↓, Pick up Loose →, Drop, Take Pressurized ↑, Bind Heavy ←, Give Refillable ↙, Pick up Loose ↓ | 1<br>1 |
| 249 The Bell Rope | 249 | 8 | Pick up Loose ←, Transfer Pressurized to Refillable ↙, Drop, Take Pressurized ↘, Pick up Loose Nearby, Push Loose or Heavy →, Give Refillable ↙, Wait 2<br>Pick up Loose ←, Bind Heavy ↖, Take Pressurized Nearby, Pick up Loose Nearby, Push Loose →, Give Refillable ↙<br>Pick up Loose ←, Transfer Pressurized to Refillable ↙, Drop, Take Pressurized ↘, Pick up Loose ↓, Push Loose or Heavy →, Give Refillable ↙, Wait 2 | 2<br>3<br>4 |
| 250 The Last Anchor | 250 | 8 | Give Refillable ↙, Push Loose ←, Pick up Loose →, Take Pressurized ↑, Give Refillable ↘<br>Push Loose or Heavy →, Pick up Loose ←, Give Refillable ↘, Bind Heavy ↙, Give Refillable ↙, Pick up Loose ↓, Wait 3, Drop | 3<br>4 |
