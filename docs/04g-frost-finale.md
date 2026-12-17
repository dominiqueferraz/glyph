# 04G.1 · Frost’s last twenty rooms

[Campaign](04g-campaign.md) · [Room grids](../lib/shaft.dart) · [Star goals](04c-stars.md) · [Replays](../test/glacier_test.dart)

**Rooms 81–100 · 63 stars.** Frost Pip starts empty, stores eight heat and repeats up to eight glyphs. The new materials use the existing rules for pores, falling water, combustion and conduction. All reaches still select by property. Pick up needs only a reach.

## The Hanging Glacier

**81–85.** First Drops begins in a flooded chamber. Dripstone (`V`) holds ¾ measure. Its underside releases 1/16 per beat while open. Freeze the water under the stone to interrupt the flow. Compare a direct escape with one carrying a full load. Rain Shadow adds a folding rush. High Water splits the path between upper and right exits. The Catch Basin joins the water through a salt joint. In Twin Falls the upper and lower stones share the Porous property. See how much the upper one holds after each escape.

**86–90.** Thin Neck links a brine pocket and a sponge. In Ice Raft, swim under the hanging column or melt its middle to release the bottom block. The Calving places sinking granite below the overhang. Cold Storage lets Pip freeze the brine or drain the stone. In The Icefall, follow the lower passage straight out or turn back to reach one of the two side exits.

## The Thermal Divide

**91–95.** A submerged charcoal block (`a`) needs four heat to ignite. It burns for 48 batches over 2.4 seconds. Once it burns through, nearby water fills the opening. In The Long Burn the left route uses less heat. The right route through resin opens sooner, even though ignition costs eight. In Fire Tongue and Hot Coals, compare a burn with a route that leaves the charcoal intact. The Flue combines a dripstone, charcoal and an ice seal.

**96–98.** The Kiln Mouth combines dissolving mortar with a charcoal gate. Choose a lower or right exit in Cinder Lake. In Ember Stair, an extra diagonal Take keeps water in the stone.

## Two-part finale

**99 · The Undertide.** A sponge takes on water and sinks. Below the brine channel, fresh water dissolves a support and frees an ice block to rise. Take from above to open the lower seal. Take from below and the return route changes. Pip reaches the marked square above the seal, freezes the way down and swims back to the right exit. For Mastery, add Push and Pull. Pip circles four cells through the washed upper joint and returns to it with enough heat to finish. Adding a scoop changes the turn and breaks the circuit.

**100 · The Last Crossing.** Each route uses a different passage.

- Cut down through the left ice and leave both fuels intact.
- Cross the upper channel, pass through the washed joint and transfer heat to the resin. Give finishes the job. With the same cargo, this route draws less heat from water than Give alone.
- Aim Give down to light the central charcoal. Pip doubles back through the opening beside the iron footing. Mastery requires crossing that square and escaping with eight heat and half a measure of cargo. The left ice passage can fill both reserves while missing the charcoal.

## Playtest key

Read the glyphs from left to right. **K** takes from Liquid, **M** gives to Meltable, **B** gives to Flammable and **THM** transfers from Hot to Meltable. **THF** transfers from Hot to Flammable. **PH** pushes Heavy and **LH** pulls Heavy. **C** picks up and **D** drops. A number waits that many beats. Without a suffix the reach is Ahead. **l r u d** mean left, right, up and down. **q e z c** are the four diagonals in reading order. **x** means Nearby.

The first two escapes earn different [bonus stars](04c-stars.md). The comparison strip fails. [Campaign replays](../test/campaign_test.dart) cover every exit through the Release button.

| Room | Ingenuity | Discovery | Near miss | Mastery |
|---|---|---|---|---|
| 81 First Drops | `Kz M` | `Kz M Cl` | `Kz M 3 Cl` | — |
| 82 Rain Shadow | `Kr M` | `Kc M` | `Kl M` | — |
| 83 High Water | `Kz Mu` | `Kx Mr` | `Ku M` | — |
| 84 The Catch Basin | `Kl M Cu` | `Cr D Kl M` | `Kr M` | — |
| 85 Twin Falls | `Kr Kz M` | `Kr Cq D M` | `Kl M` | — |
| 86 Thin Neck | `Kl M Kz` | `Kl M Ku` | `Kr M` | — |
| 87 Ice Raft | `Kr M` | `Kx Ml` | `Kr Mu` | — |
| 88 The Calving | `Ku M` | `Kd M` | `Kx Md` | — |
| 89 Cold Storage | `Kr M Kz` | `Kr Cl M` | `Kl M` | — |
| 90 The Icefall | `Kr Ml` | `Ku Kl Mr` | `Kx Mr` | `Kq Ke Md` |
| 91 Banked Fire | `Kl B M` | `Ku B M` | `Kl M` | — |
| 92 The Long Burn | `Kc Bl M` | `Ku Br M Kz` | `Kz Br M` | — |
| 93 Fire Tongue | `Kl Br M` | `Kl M` | `Kr B M` | — |
| 94 The Flue | `Kr B M Kz` | `Kz B M Cl` | `Kx B M` | — |
| 95 Hot Coals | `Kl Bl Kx M` | `THM Kx M` | `THM` | — |
| 96 The Kiln Mouth | `Kq B M` | `Kl B M Cx` | `Kr B M` | — |
| 97 Cinder Lake | `Ku Md` | `Kl M` | `Kx M` | — |
| 98 Ember Stair | `Kr B M Ku` | `Kr B M Ku Kq` | `Kr B M` | — |
| 99 The Undertide | `Ku M` | `Kd M` | `Kx M` | `Kd M PHx LHe` |
| 100 The Last Crossing | `Ku M` | `Kl THF B M M Cx` | `Kl THF M M Cx` | `Ke Bd M M Cx` |
