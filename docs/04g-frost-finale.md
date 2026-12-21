# 04G.1 · The Hanging Glacier and The Thermal Divide

[Campaign](04g-campaign.md) · [Room grids](../lib/room_catalog.dart) · [Star goals](04c-stars.md) · [Replays](../test/glacier_test.dart)

**Designs 81–100 · 63 stars.** See [play order](04o-campaign-order.md#frost) for room numbers. Frost Nib has a room-specific cold reserve and repeats up to eight glyphs. The new materials use the existing rules for pores, falling water, combustion and conduction. All reaches still select by property. Pick up requires Loose and a reach. It collects free pieces or scoops liquid, including liquid held inside a fixed object.

TLL transfers heat between liquid cells. The final letter selects the receiving direction.

## The Hanging Glacier

**81–85.** First Drops introduces dripstone. A second ice barrier immediately right of Nib separates the start from the exit pool. Rain Shadow starts with ice under the dripstone. Thaw it to open the water supply. A cork rises from the bottom of the pool. Bind nearby before thawing to clear the shortcut. A transfer down-left starts a third route. In High Water, push the pumice above the sump and let it sink. In The Catch Basin, transfer heat around the corner or spend cold in the side pool. Twin Falls asks for headroom above the cork.

**86–90.** A porous salt joint caps the water above the granite in Thin Neck. The room has a choice between a low brine passage and a right crossing above a thawed support. Ice Raft and The Calving revisit detached ice. In Cold Storage, recoil returns Nib for another approach to the granite. A full scoop changes the motion. Two spaced pushes work without cargo.

In The Icefall, two corks flank the lower pool. Take heat from the left or lower ice after giving heat upward. To open the right passage, first scoop nearby liquid.

On the original Icefall board, `GLd AMu` repeatedly thaws drifting ice against a rush. The [regression test](../test/glacier_test.dart) checks mass and energy through the second melt at 74.4 seconds. This is a physics check. The run was still in progress at the forecast limit.

## The Thermal Divide

**91–95.** Banked Fire suspends granite while the charcoal burns. Both escapes need a pause after Bind. The Long Burn compares charcoal and resin. The loose granite above Nib blocks the recoil shortcut from The Salt Wheel. Fire Tongue and Hot Coals offer a choice of burning or sparing charcoal. In Hot Coals, bind the heavy face above the left sponge to spare the fuel. Bind Heavy Nearby and take from the charcoal on the right to burn it. In The Flue, use four transfers or wait before moving heat between liquid cells.

**96–98.** In Granite Ledge transfer heat from the iron to the charcoal above Nib or take from the charcoal directly. Cool the iron to preserve the ice shelf under the granite. In Cinder Lake a water pocket below the brine changes which ice is nearest. Push upward to descend, or bind the heavy piece down-right for the right crossing. In Ember Stair, recoil opens the upper path around the granite. The lower route burns charcoal.

## Two-part finale

**99 · The Undertide.** Push down toward the lower exit or freeze the lower left pool and take cold to the right. For the longer right-hand escape, descend the left channel and use Bind to return through the upper joint.

**100 · The Last Crossing.** The left route can spare both fuels. Transfer heat into resin for the lower route. For Mastery, burn charcoal and carry a full load out.

- Cut down through the left ice and leave both fuels intact.
- Cross the upper channel, pass through the washed joint and transfer heat to the resin. Take cold from the resin to finish the job. With the same cargo, this route draws less heat from water than Take alone.
- Aim Take down and left to light the central charcoal. Nib doubles back through the opening beside the iron footing. Mastery requires crossing that square and escaping with no cold left and half a measure of cargo. The left ice passage can empty the cold reserve and fill the cargo hold while missing the charcoal.

## Playtest key

Read the glyphs from left to right. **GL** gives cold to Liquid, **AM** takes cold from Meltable, **AF** takes cold from Flammable and **THM** transfers from Hot to Meltable. **THF** transfers from Hot to Flammable. **TLM** transfers from Liquid to Meltable. **TLF** transfers from Liquid to Flammable. **J** binds Loose, **P** pushes Loose, **PH** pushes Heavy and **LH** pulls Heavy. **PA** and **LA** select Loose or Heavy. **C** picks up Loose and **D** drops. A number waits that many beats. Without a suffix the reach is Ahead. **l r u d** mean left, right, up and down. **q e z c** are the four diagonals in reading order. **x** means Nearby.

The first two escapes earn different [bonus stars](04c-stars.md). Each comparison strip fails to escape. [Campaign replays](../test/campaign_test.dart) cover every exit through the Release button.

| Room | Ingenuity | Discovery | Near miss | Mastery |
|---|---|---|---|---|
| 81 First Drops | `GLz AM` | `GLz AM Cl` | `GLz AM 3 Cl` | — |
| 82 Rain Shadow | `GLe AMl GLr` | `Jx AM TLFl` | `GLr TLFl` | — |
| 83 High Water | `Cx AMr Pr` | `AMx PHr TLMx` | `Cx AMr` | — |
| 84 The Catch Basin | `TLMl AF` | `GLr AM AF` | `AF` | — |
| 85 Twin Falls | `TLMx TLMx` | `3 TLMe Ju AM` | `TLMx` | — |
| 86 Thin Neck | `AMx AFd TLLl` | `AMc TLFr TLLu` | `AMc` | `GLd AMx AF` |
| 87 Ice Raft | `TLFq Pq` | `AF AMl` | `GLr AMu` | — |
| 88 The Calving | `GLz AM` | `PAr GLz AM` | `GLu AM` | — |
| 89 Cold Storage | `PHr Cr TLM` | `PHr 3 PHr AMr` | `PHr AMr` | — |
| 90 The Icefall | `GLu AMl` | `Cx GLc AM` | `GLx AMr` | `GLu AMd` |
| 91 Banked Fire | `Je 3 TLF TLM` | `Jx 3 TLFr AM` | `AF AM` | — |
| 92 The Long Burn | `JHx AFl` | `GLz AFr` | `GLz AF` | — |
| 93 Fire Tongue | `GLl AFr AM AF` | `GLl AM LHe` | `GLr AF AM` | — |
| 94 The Flue | `TLF TLMx TLMx TLMx` | `2 GLd TLL AF` | `TLM AL` | — |
| 95 Hot Coals | `JHx AFr AM` | `JHq AM` | `THM` | — |
| 96 Granite Ledge | `THFu GHd AM` | `AFx GHd AM` | `THFu AM` | — |
| 97 Cinder Lake | `GLu PHu AMd` | `AM JHc` | `GLx AM` | — |
| 98 Ember Stair | `GLd AMr PHd` | `TLMr AF` | `AMr` | — |
| 99 The Undertide | `GLu AMd PAd` | `GLz AMr` | `GLx AM` | `GLc AM J` |
| 100 The Last Crossing | `AMz GLu AM` | `THF AF AM Cx` | `GLl THF AM AM Cx` | `GLu AFz AM Cd` |
