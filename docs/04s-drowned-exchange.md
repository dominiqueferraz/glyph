# 04S · The Drowned Exchange

[Campaign order](04o-campaign-order.md) · [Electric Reef](04q-electric-reef.md) · [Simulation checks](../test/drowned_exchange_test.dart)

**Spark · designs 141–150.** The tables use play numbers. The [Spark key](solutions.md#spark) gives both numbers and spells out every reach. Designs 141–148 have six slots and one Escape star. The last two rooms have eight slots and four stars each. All track fewest glyphs. Hold a contact for readings. Use Give and Take with a direction to select a particular store.

## Where the ideas first appear

The [campaign](04o-campaign-order.md#spark) mixes locations. Read across for a first encounter, a chance to practise and a later use. A material may be present without being required for every solution.

**Route shorthand.** Give selects Chargeable and Take selects Charged. Push and Pull use Loose unless the strip names a different target. Pick up always uses Loose. Choose each property explicitly as shown in the [full solutions](solutions.md).

| Mechanism | First encounter | Practice and later combinations |
|---|---|---|
| Insulation and hollow mass | 102 The Steel Return, 103 Buried Copper | 109 Shelter, 113 Twin Pools, 120 Empty Shell, 124 Reef Crest |
| One-way contacts | 104 In Series | 113 Twin Pools, 115 Turnstile, 119 Ballast Bell, 134 Oil Slick, 137 Backwash, 138 The Relay |
| Ceramic impact | 105 Soft Stop | 106 Second Skin, 116 High Bell, 133 The Rip Current |
| Reeds and friction | 107 First Contact | 108 Afterthought, 111 The Handoff, 127 Crosswind, 135 Slow Lane, 139 Silver Seam |
| Insulated sled | 110 False Twin | 113 Twin Pools, 116 High Bell |
| Two stores | 112 Twin Vaults | 115 Turnstile, 117 Hot Wire, 125 In the Lee, 141 The Quiet Beat, 148 Ebb Return, 150 The Final Split |
| Sealed and vented shells | 116 High Bell, 118 Sea Fan | 119 Ballast Bell, 120 Empty Shell |
| Thermal expansion | 117 Hot Wire | 126 Return Span, 149 Last Spark |
| Grates and oil | 118 Sea Fan, 121 Glass Hook | 128 Salt Pin, 134 Oil Slick |
| Salt threshold and draining a braid | 122 Salt Lace, 123 Draw In | 136 Cut Loose, 137 Backwash, 143 Ebb Line, 149 Last Spark |
| Wicks | 124 Reef Crest | 127 Crosswind, 144 Two Tides, 147 Rain Fork, 150 The Final Split |
| Fused joints | 125 In the Lee | 133 The Rip Current, 139 Silver Seam, 149 Last Spark |
| Salt stops and evaporation | 128 Salt Pin, 129 Vanishing Film | 131 The Short Branch, 141 The Quiet Beat, 150 The Final Split |
| Falling water separates stores | 148 Ebb Return | 150 The Final Split |

The [progression tests](../test/spark_progression_test.dart) replay Shelter and Reef Crest with a heavier jumper. Both strips fail. In Silver Seam, adding Wait 1 after Wait 3 works on pitch and fails on bare copper.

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
| 116 High Bell | Slide the left sleeve into the rising contact’s branch. | Push ← |
| 119 Ballast Bell | Fire high, then aim at the store as the float sinks. | Wait 3, Give ↗ |
| 128 Salt Pin | Aim diagonally to avoid overshooting the rail. | Push ↙, Wait 2 |
| 112 Twin Vaults | Move one charge between disconnected stores. | Take ↙, Give ↘ |
| 115 Turnstile | Choose the store that can reach the right rail. | Give ↘ |
| 148 Ebb Return | Separate the stores before refilling the far one. | Take ↙, Push ←, Push →, Give ↙, Wait 3, Give ↘ |
| 136 Cut Loose | Drain the braid while the pulse continues along the left rail. | Wait 3, Pick up ←, Give ↓ |
| 149 Last Spark | Heat the strip, isolate the spent coil and fuse the right jumper. | Push →, Wait 3, Pick up ←, Give Nearby |
| 150 The Final Split | Feed the far store before the split and the near one afterwards. | Take ↙, Give ↘, Wait 3, Wait 3, Give ↙, Wait 3 |

**Ebb Return.** Try Push ←, Push →, Wait 3, Give ↘ for a short escape. In the six-slot route above, replace Wait 3 with Push Heavy Nearby to close a four-cell loop. The loop fills the far store before separation. The direct strip waits to fill it. Both launch from that store after separation.

## Two-part finale

**149 · Last Spark.** The four-glyph escape above takes the left light. Put Drop before the first Push to release the brine on the next pass. A longer route, `PHx Lr Pr 3 Cl Qx D Lr`, also drops the load. For Mastery, keep the scoop and use recoil to reach the right light.

**150 · The Final Split.** The shallow drain sits one row below the stores, beyond the opening scoop. A short escape uses `Wz 3 Qz Qc`. The main strip crosses the upper contact. Try `Wz 3 3 Qz 3 Qc` to open the lower shutter first. Move the last Wait after Give ↘ instead and the upper shutter opens first via the lower joint.

| Mastery | Top row | Bottom row |
|---|---|---|
| Last Spark | Push →, Wait 1, Wait 2, Push Heavy Nearby | Push Heavy Nearby, Pick up ←, Give Nearby, Pull Heavy ↖ |
| The Final Split | Take ↙, Wait 3, Wait 3, Give ↙ | Wait 1, Take ↙, Give ↘, Wait 3 |

In The Final Split, Give ↙ refills the near store on beat 7. On beat 8, Take ↙ recovers that charge and Give ↘ sends it to the far store. Its pulse crosses the washed joint. Remove the second Take and Nib still escapes, but the lower shutter opens first and the redirection star stays dark.

The [star replays](../test/star_routes_test.dart) test each eight-glyph Mastery route with every single omission. Each omission loses Mastery. Shorter escapes are intentional. See [the full goal list](04c-stars.md) and [strip notation](04n-room-scores.md).
