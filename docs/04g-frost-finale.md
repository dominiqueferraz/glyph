# 04G.1 · The Hanging Glacier and The Thermal Divide

[Campaign](04g-campaign.md) · [Room grids](../lib/room_catalog.dart) · [Star goals](04c-stars.md) · [Replays](../test/glacier_test.dart)

**Designs 81–100 · 63 stars.** See [play order](04o-campaign-order.md#frost) for room numbers. Frost Nib starts with eight cold and repeats up to eight glyphs. The new materials use the existing rules for pores, falling water, combustion and conduction. All reaches still select by property. Pick up requires Loose and a reach. It collects free pieces or scoops liquid, including liquid held inside a fixed object.

## The Hanging Glacier

**81–85.** First Drops begins in a flooded chamber. Dripstone (`V`) holds ¾ measure. Its underside releases 1/16 per beat while open. Freeze the water under the stone to interrupt the flow. Compare a direct escape with one carrying a full load. Rain Shadow adds a folding rush. Transfer from water to charcoal beside the left exit. In High Water, scoop for the top exit or use Pull against a heavy face to reach the cork at the right. The Catch Basin joins the water through a salt joint. The lower passage ends at a cork that can receive heat. In Twin Falls the upper and lower stones share the Porous property. See how much the upper one holds after each escape. Take cold from the charcoal beside the left mouth.

**86–90.** Thin Neck links a brine pocket and a sponge. Granite narrows the feed above the sponge. Aim right to heat the fuel. In Ice Raft, the extra ice on the lower left extends the shelf. A cork floats beneath a pair of granite blocks. Swim under the hanging column or push right and melt its middle to release the bottom block. Both routes send heat from water into the left charcoal gate. The Calving places sinking granite below the overhang. Push off the ice on the right before cooling the lower passage to divert Nib to the side. Cold Storage lets Nib freeze the brine or drain the stone. In The Icefall, follow the lower passage straight out or turn back to reach one of the two side exits.

In The Icefall, `GLd AMu` repeatedly thaws drifting ice against a rush. The [regression test](../test/glacier_test.dart) checks mass and energy through the second melt at 74.4 seconds. This is a physics check. The run was still in progress at the forecast limit.

## The Thermal Divide

**91–95.** A submerged charcoal block (`a`) needs four heat to ignite. It burns for 48 batches over 2.4 seconds. Once it burns through, nearby water fills the opening. In The Long Burn the left route uses less heat. The right route through resin opens sooner, even though ignition costs eight. In Fire Tongue and Hot Coals, compare a burn with a route that leaves the charcoal intact. The Flue combines a dripstone, charcoal and an ice seal. Use the heavy faces to brake in the brine extension. Hot Coals has a cork at the far end of the right branch.

**96–98.** The Kiln Mouth combines dissolving mortar with a charcoal gate. In Cinder Lake, push up against a heavy surface to descend past granite or push right to cross the brine outlet. In Ember Stair, an extra diagonal Give keeps water in the stone.

## Two-part finale

**99 · The Undertide.** A sponge takes on water and sinks. Below the brine channel, fresh water dissolves a support and frees an ice block to rise. Give cold upward to open the lower seal. Give cold downward and the return route changes. Nib reaches the marked square above the seal, freezes the way down and swims back to the right exit. For Mastery, add Push, Pull and Pick up. Nib circles four cells through the washed upper joint and returns with room to take the last cold from the seal. Omitting the scoop leads straight to the right exit.

**100 · The Last Crossing.** Each route uses a different passage. The loose pumice below the charcoal absorbs water like a sponge. Its mineral surface leaves the charcoal as the only fuel on that part of the route.

- Cut down through the left ice and leave both fuels intact.
- Cross the upper channel, pass through the washed joint and transfer heat to the resin. Take cold from the resin to finish the job. With the same cargo, this route draws less heat from water than Take alone.
- Aim Take down and left to light the central charcoal. Nib doubles back through the opening beside the iron footing. Mastery requires crossing that square and escaping with no cold left and half a measure of cargo. The left ice passage can empty the cold reserve and fill the cargo hold while missing the charcoal.

## Playtest key

Read the glyphs from left to right. **GL** gives cold to Liquid, **AM** takes cold from Meltable, **AF** takes cold from Flammable and **THM** transfers from Hot to Meltable. **THF** transfers from Hot to Flammable. **TLF** transfers from Liquid to Flammable. **PH** pushes Heavy and **LH** pulls Heavy. **PA** and **LA** select Loose or Heavy. **C** picks up Loose and **D** drops. A number waits that many beats. Without a suffix the reach is Ahead. **l r u d** mean left, right, up and down. **q e z c** are the four diagonals in reading order. **x** means Nearby.

The first two escapes earn different [bonus stars](04c-stars.md). Most comparison strips freeze Nib. In 90 The Icefall the route stalls after 1.4 seconds. In 98 Ember Stair it loops after 7.6 seconds. [Campaign replays](../test/campaign_test.dart) cover every exit through the Release button.

| Room | Ingenuity | Discovery | Near miss | Mastery |
|---|---|---|---|---|
| 81 First Drops | `GLz AM` | `GLz AM Cl` | `GLz AM 3 Cl` | — |
| 82 Rain Shadow | `GLr AM TLFl` | `GLc AM TLFl` | `GLl AM` | — |
| 83 High Water | `GLz AMu Cx` | `GLx AMr LHe` | `GLu AM` | — |
| 84 The Catch Basin | `GLl AM Cu` | `Cr D GLl AM GLl AFx` | `GLr AM` | — |
| 85 Twin Falls | `GLr GLz AM AF` | `GLr Cq D AM AFl` | `GLl AMr` | — |
| 86 Thin Neck | `GLl AM GLz AFr` | `GLl AM GLu AFr` | `GLr AM` | — |
| 87 Ice Raft | `GLr AM TLFl` | `PAr GLx AMl TLFl` | `GLr AMu` | — |
| 88 The Calving | `GLu AM` | `PAr GLd AM` | `GLx AMd` | — |
| 89 Cold Storage | `GLr AM GLz` | `GLr Cl AM` | `GLl AM` | — |
| 90 The Icefall | `GLr AMl` | `GLd AM` | `GLx AMr` | `GLz GLc AMd` |
| 91 Banked Fire | `GLl AF AM` | `GLu AF AM LHe` | `GLl AM` | — |
| 92 The Long Burn | `GLc AFl AM` | `GLu AFr AM GLz AFr` | `GLz AFr AM` | — |
| 93 Fire Tongue | `GLl AFr AM AF` | `GLl AM LHe` | `GLr AF AM` | — |
| 94 The Flue | `GLr AF AM GLz PHx` | `GLz AF Cd AMr` | `GLx AF AM` | — |
| 95 Hot Coals | `GLl AFl GLx AM LHe` | `THMx GLx AM` | `THM` | — |
| 96 The Kiln Mouth | `GLq AF AM` | `GLl AF AM Cx` | `GLr AF AM` | — |
| 97 Cinder Lake | `GLu PHu AMd` | `GLl AM PAr` | `GLx AM` | — |
| 98 Ember Stair | `GLr AFc AM GLu` | `GLr AFc AM GLu GLq` | `GLr AFc AM` | — |
| 99 The Undertide | `GLu AM` | `GLd AM` | `GLx AM` | `GLd AM PHx LHe C` |
| 100 The Last Crossing | `GLu AM` | `GLl THF AF AM AM Cx` | `GLl THF AM AM Cx` | `GLu AFz AM Cd` |
