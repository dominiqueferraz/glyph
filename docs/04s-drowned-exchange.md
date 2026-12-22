# 04S · The Drowned Exchange

[Campaign order](04o-campaign-order.md) · [Electric Reef](04q-electric-reef.md) · [Simulation checks](../test/drowned_exchange_test.dart)

**Spark · designs 141–150.** The tables use play numbers. The [Spark key](solutions.md#spark) gives both numbers and spells out every reach. Designs 141–148 have six slots and one Escape star. The last two rooms have eight slots and four stars each. All track fewest glyphs. Hold a contact for readings. Use Give and Take with a direction to select a particular store.

## Where the ideas first appear

The [campaign](04o-campaign-order.md#spark) mixes locations. Read across for a first encounter, a chance to practise and a later use. A material may be present without being required for every solution.

**Route shorthand.** Give selects Chargeable and Take selects Charged. Push and Pull use Loose unless the strip names a different target. Pick up always uses Loose. Choose each property explicitly as shown in the [full solutions](solutions.md).

| Mechanism | First encounter | Practice and later combinations |
|---|---|---|
| Insulation and hollow mass | 102 The Steel Return, 103 Buried Copper | 109 Shelter, 113 Twin Pools, 120 Empty Shell, 124 Reef Crest |
| One-way contacts | 104 In Series | 113 Twin Pools, 115 Turnstile, 119 Ballast Bell, 134 Oil Slick, 137 Backwash |
| Ceramic impact | 105 Soft Stop | 106 Second Skin, 116 High Bell, 133 The Rip Current |
| Reeds and friction | 107 First Contact | 108 Afterthought, 111 The Handoff, 127 Crosswind, 135 Slow Lane, 139 Silver Seam |
| Insulated sled | 110 False Twin | 113 Twin Pools, 116 High Bell |
| Multiple stores | 112 Twin Vaults | 115 Turnstile, 117 Hot Wire, 125 In the Lee, 141 The Quiet Beat, 148 Ebb Return, 150 The Final Split |
| Sealed and vented shells | 116 High Bell, 118 Sea Fan | 119 Ballast Bell, 120 Empty Shell |
| Thermal expansion | 117 Hot Wire | 126 Return Span, 149 Last Spark |
| Grates and oil | 118 Sea Fan, 121 Glass Hook | 128 Salt Pin, 134 Oil Slick |
| Salt threshold and draining a braid | 122 Salt Lace, 123 Draw In | 136 Cut Loose, 137 Backwash, 143 Ebb Line, 149 Last Spark |
| Wicks | 124 Reef Crest | 127 Crosswind, 144 Two Tides, 147 Rain Fork, 150 The Final Split |
| Fused joints | 125 In the Lee | 133 The Rip Current, 139 Silver Seam, 149 Last Spark |
| Salt stops and evaporation | 128 Salt Pin, 129 Vanishing Film | 131 The Short Branch, 141 The Quiet Beat, 150 The Final Split |
| Falling water separates stores | 148 Ebb Return | 150 The Final Split |

The [progression tests](../test/spark_progression_test.dart) replay Shelter and Reef Crest with a heavier jumper. Both strips fail. In Silver Seam, the four-slot route works on pitch and fails on bare copper.

## Following the pulse through a changing contact

The [Spark progression checks](../test/spark_progression_test.dart) follow the head of each pulse. For each water mechanism below they repeat the reference escape with just the indicated feed empty. The same strip then fails except in Follow Through and Two Tides, where the pulse takes a different branch. This checks the role of each contact in one solution. A player may find other routes.

| Play | What to watch |
|---|---|
| 126 Return Span | Brine falls through the grate into a fresh braid above the left reed. A wet braid still needs salt. |
| 127 Crosswind | Compare the blind pad filling from above on the left with the wick drawing brine from below. |
| 130 Follow Through | When the high blind pad fills, the pulse turns up to meet it. With the supply empty the steel carries it farther left before the turn. |
| 135 Slow Lane | Fresh water dissolves the stop between the left contact and its coil while the jumpers move on different films. |
| 137 Backwash | The flooding shell closes the high return wire while a scoop can open the near braid below. |
| 138 The Relay | Brine closes the long return. Both stores can feed it, leaving the central store to power the lower shutter. |
| 139 Silver Seam | The pulse on the right heats the solder. The left branch waits for a conducting mixture under the oil. |
| 141 The Quiet Beat | The jumper first connects the dissolving salt stop to the left store. Slide it across to complete the path from the evaporating tray to the reeds. |
| 142 Passing Contact | The first pulse passes through the starting jumper. The reference uses the drying tray. A longer slide reaches the far pad instead. |
| 143 Ebb Line | The right branch ends under oil. The near wet braid can still divert the second charge. |
| 144 Two Tides | The rising sealed float moves the crossing up one row. The lower seat carries the pulse when the feed stays empty. The right reserve feeds the second pulse through the wick. |
| 145 Slack Water | Both routes need the blind pad at the top. The long return also needs the reed. |
| 146 Eye of the Storm | The left reed feeds a mixed contact under the oil. Aim each charge at a separate floor store and time the pushes to choose which shutter opens first. |
| 147 Rain Fork | The falling shell closes the bend in the left branch. The final reed can carry the pulse toward the left coil. |
| 148 Ebb Return | Compare the fresh braid at the upper coil with the shallow drain between stores. One gains a contact as the other loses one. |
| 149 Last Spark | Trace the return from the heated strip through the hollow jumper and the moving reed to the oil cap. |
| 150 The Final Split | The near charge must cross after the wick fills and before the pad beside the lower coil drains. The other branch still offers a choice between the upper crossing and the washed joint. |

## Reading the board

- **Oil cap.** The amber layer occupies 2/8. Beneath it, 2/8 of fresh water mixes with incoming brine. Two drips at 50% bring the mixture to 25%. Oil stays separate and leaves room for at most 6/8 of water.
- **Guided contacts.** A sealed shell rises at 5/8 water. A vented shell sinks at 4/8 inside. The gold contact connects only the occupied seat. These thresholds apply to the fixed two-seat mechanisms.
- **Salt stop.** A saturated 1/8 bath starts with 3/8 solid salt. Only spare solvent capacity dissolves it. A fresh drip removes 1/8 and a half-saturated drip removes 1/16. The lower joint conducts when the last solid dissolves.
- **Stores and stripes.** The ordinary capacitor starts full and the reserve starts empty. Each holds one charge. Nearby chooses the closest matching store. Ties go clockwise from above Nib. Only one pulse travels at a time. Ready stores with a route launch in reading order, top to bottom and left to right. Striped contacts permit entry and exit only along their arrows. The inspector traces cells reachable in that direction.
- **Split.** A shallow drain starts at 4/8. After the third drip it falls below 2/8 and separates the branches. A full drain takes seven drips. Flow changes the next crossing before Nib casts.

## Verified strips

Read left to right and repeat. Wait counts beats. The [campaign replays](../test/campaign_test.dart) include the alternatives below.

| Room | Decision | Strip |
|---|---|---|
| 134 Oil Slick | Let the near drain empty before the second launch. | Wait 3, Wait 3, Give ↓ |
| 116 High Bell | Drive the heavy sleeve right twice so the collision exposes copper under the rising contact. | Push →, Push → |
| 119 Ballast Bell | Fire high. Refill as the float sinks and the two reeds settle. | Wait 3, Give ↗ |
| 128 Salt Pin | Nib starts over the hollow contact. Aim at the solid jumper below and to the right. | Wait 1, Push ↘ |
| 112 Twin Vaults | Move one charge between disconnected stores. | Take ↙, Give ↘ |
| 115 Turnstile | The charged store now sits beside Nib. Let it fire left, then feed the upper reserve across the copper before the reed bends. | Wait 2, Give → |
| 148 Ebb Return | Separate the stores before refilling the far one. | Take ↘, Push ←, Push →, Give ↘, Wait 2, Give ↙ |
| 136 Cut Loose | Drain the braid while the pulse continues along the left rail. | Wait 3, Pick up ←, Give ↓ |
| 149 Last Spark | Drain the right braid and send the return pulse through the left reed before it bends. | Push ←, Wait 3, Pick up →, Give ↓ |
| 150 The Final Split | Feed the far store before the split and the near one afterwards. | Take ↙, Give ↘, Wait 3, Wait 3, Give ↙, Wait 3 |

**Ebb Return.** The charged store starts on the right. Wait for the drain to separate it from the left store. Try Push ←, Push →, Wait 2, Give ↙ for a short escape. For a four-cell circuit, use Push ←, Wait 2, Give ↙, Push Heavy ←, Push Heavy ↗, Push Heavy Nearby. Both routes launch the second pulse from the left store.

## Changing the path of a live pulse

The [circuit tests](../test/spark_progression_test.dart) follow the pulse on both routes through each room. Both shutters in Turnstile and Ballast Bell open without losing a charge. High Bell has one shutter and two ways to reach its coil.

| Room | Alternate strip | What changes |
|---|---|---|
| 115 Turnstile | Take Nearby, Give ↘ | Take the charge on the left before launch. The lower reserve sends the first pulse right through the reed and the next one left through the striped contact. The Wait route fires left first. |
| 116 High Bell | Take ↓, Give ↙ | Shift the charge from the floor to the reserve as Nib rises. The stationary left jumper feeds the long copper loop under the floor. The sleeve on the right stays intact. |
| 119 Ballast Bell | Push Heavy ↑, Wait 3, Wait 3, Give ↙ | Recoil from the shutter to keep the low reserve in reach. Send the second pulse around the bottom loop to meet the reeds on their next return. The short route reaches them through the sinking contact. |

## Two-part finale

**149 · Last Spark.** Push the hollow jumper onto the solder pad. The first pulse heats the strip. Scoop the brine on the right to cut the spent branch, then recharge the floor store. One more beat of waiting misses the left reed. Put Drop before the first Push to release the brine on the next pass. For Mastery, keep the scoop and use recoil to reach the right light.

**150 · The Final Split.** For Mastery, redirect the refill across the lower joint without wasting a pulse. Each of the two shutters receives one pulse. The shallow drain sits one row below the stores, beyond the opening scoop. On the left, three brine tanks feed a draining pad beside the lower coil. The pad stops conducting on beat 31, before Nib can replace a wasted pulse. A short escape uses `Wz 3 Qz Qc`. The main strip crosses the upper contact. Try `Wz 3 3 Qz 3 Qc` to open the lower shutter first. Move the last Wait after Give ↘ instead and the upper shutter opens first via the lower joint.

| Mastery | Top row | Bottom row |
|---|---|---|
| Last Spark | Push ←, Wait 1, Wait 2, Push Heavy Nearby | Push Heavy Nearby, Pick up →, Give Nearby, Pull Heavy ↗ |
| The Final Split | Take ↙, Wait 3, Wait 3, Give ↙ | Wait 1, Take ↙, Give ↘, Wait 3 |

In The Final Split, Give ↙ refills the near store on beat 7. On beat 8, Take ↙ recovers that charge and Give ↘ sends it to the far store. Its pulse crosses the washed joint. Remove the second Take and Nib still escapes, but the lower shutter opens first and the redirection star stays dark.

The [star replays](../test/star_routes_test.dart) test each eight-glyph Mastery route with every single omission. Each omission loses Mastery. Shorter escapes are intentional. See [the full goal list](04c-stars.md) and [strip notation](04n-room-scores.md).
