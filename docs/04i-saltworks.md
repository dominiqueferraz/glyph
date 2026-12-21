# 04I · The Saltworks

[Campaign](04g-campaign.md) · [Room grids](../lib/room_catalog.dart) · [Simulation tests](../test/saltworks_test.dart) · [Solubility and saturation](03-world.md#physical-properties)

**Designs 71–80 · 31 stars.** See [play order](04o-campaign-order.md#frost) for room numbers. Frost Nib has a room-specific cold reserve and repeats up to eight glyphs. Fresh water and brine both match Liquid. Reach decides which supply Nib uses. Pick up requires Loose and a reach. It collects free pieces or scoops liquid, including liquid held inside a fixed object.

## Reading a room

The grid uses `~` for fresh water, `b` for brine and `p` for Nib in water. Salt mixes across open wet faces. Ice can separate two supplies. Thawing it can change the concentration on both sides. The number of crystals on the waterline rises with saturation. Five means no further uptake. Press and hold a pool to see the current percentage. Details show how much can freeze or dissolve.

Salt mortar has a soluble binder. The porous joint `m` has three visible pores. The dense joint `E` has a line across its face. Both lose binder on contact with water. The middle narrows as the joint dissolves. Water inside the pores falls free when the joint opens. It can still carry dissolved salt to another joint.

The [shared rules](../lib/solution.dart) use one solute. One measure of fresh water can dissolve one measure of binder. Salt tracks capacity and reduces the amount of water available to freeze. It adds no extra cargo weight. Pore fullness and solution saturation are independent. [Material tests](../test/solution_test.dart) cover a thaw, pooled water, wick flow, a dripping sponge and a soluble pane.

## What to watch

**71–73.** Inspect the brine to the left of Nib in The Salt Line. It starts at 75% saturation. Connected water dilutes it before the first cast. Freeze to the right or up-right and thaw left toward the two corks. The outlet is on the left. In The Shallows, turn through the marked ice or swim underneath with cargo. Both routes heat charcoal beside the left mouth. In Split Pan, only the left approach has a charcoal block. Freeze down-right and then left to line up the thaw at the sealed right exit.

**74–77.** In First Wash the water can attack a joint directly. Compare the shelf left by scooping and dropping with the shelf left by keeping the water. In The Salt Wheel a cork beside Nib interrupts the climb. The lower sponge now starts beside Nib, leaving space beneath it. Bind down-left and use a second push to the right. Recoil closes a four-cell circuit before Nib passes the dissolved joint. The old three-slot strip loops. White Mortar has two joints and a change of direction. Ice beside the upper joint closes a pocket where water used to circulate after a missed thaw. Carrying water out leaves less in the upper brine. In Brine Lock, saturated water cannot wash out the dense joint until the adjacent ice opens.

**78–80.** In Salt Marsh a cork sits beside the joint. Its former bed can freeze after the joint dissolves. Scoop nearby for a full load or freeze upward to leave ice behind. Save a Take for the charcoal at the left edge. In Brine Switchback scoop the sand on the left or push off a heavy surface. Cool the brine behind Nib and thaw the bend below. Mother Liquor has a brackish pocket to the left, a cork inside the right passage and a lower shaft. Freeze the water to the lower right and thaw the left passage to reach the brine. To exit right, freeze to the left, thaw to the right and bind a nearby loose object.

## Playtest key

Read the glyphs from left to right. **GL** gives cold to Liquid, **AM** takes cold from Meltable, **AF** takes cold from Flammable. **TLM** transfers from Liquid to Meltable and **THM** transfers from Hot to Meltable. **PH** pushes Heavy and **LH** pulls Heavy. **PA** and **LA** select Loose or Heavy. **C** picks up Loose, **J** binds Loose and **D** drops. A number waits that many beats. Without a suffix the reach is Ahead. **l r u d** mean left, right, up and down. **q e z c** are the four diagonals in reading order. **x** means Nearby.

The first two escapes earn different [bonus stars](04c-stars.md). All ten comparison strips fail to escape. [Campaign replays](../test/campaign_test.dart) cover every exit through the Release button.

| Room | Ingenuity | Discovery | Near miss | Mastery |
|---|---|---|---|---|
| 71 The Salt Line | `GLr AMl` | `GLe AMl` | `GLr AM` | — |
| 72 The Shallows | `GLr Cx AF` | `GLr AF` | `GLr AM GLl Cx` | — |
| 73 Split Pan | `GLr AM GLd Cx AF` | `GLc GLl AMr` | `GLx AMd` | — |
| 74 First Wash | `Cr D GLr AM` | `GLr Cx AM` | `GLl AM` | — |
| 75 The Salt Wheel | `AM PHx Jz PHr` | `GLd AM PHx PHq` | `GLu AM` | — |
| 76 White Mortar | `Cl Cr D GLl AM` | `GLl Cl AM` | `Cr AM` | — |
| 77 Brine Lock | `GLl AM GLq` | `GLl AM GLu` | `GLr AM` | — |
| 78 Salt Marsh | `GLr AM GLu AF` | `GLr AM Cx AF` | `GLl AM` | — |
| 79 Brine Switchback | `Cl GLr AM` | `PH GLr AM Lz` | `Cl AM` | — |
| 80 Mother Liquor | `GLc AMl` | `GLl AMr Jx` | `GLx AM` | `GLz GLc AMd` |
