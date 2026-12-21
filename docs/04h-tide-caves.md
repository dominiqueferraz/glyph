# 04H · The Tide Caves

[Room book](04-dungeons.md) · [Stars](04c-stars.md) · [Layouts](../lib/room_catalog.dart) · [Simulation replays](../test/tide_caves_test.dart)

**Designs 61–70.** See [play order](04o-campaign-order.md#frost) for room numbers. Frost Nib starts with eight slots and eight cold. Jade water fills passages in a continuous ice sheet. Gold pores fill with blue water as a sponge draws from its neighbours. Inspect it to compare mass and stored water. A sponge can block a path on one pass and clear it on the next.

## What changes when a sponge gets wet?

A loose sponge occupies one square. Its dry mass is ¼ and its pores hold one measure. Each wet edge can supply ⅛ per beat before Nib casts. The water comes out of the pool. Nib can scoop it back out of the sponge.

- **Heavy** depends on mass. Two full draws bring the sponge to ½. The third puts it over the limit, even if all three happen on the same beat.
- **Buoyancy** depends on displacement. A fully submerged sponge can displace one measure. At six full draws its mass equals that measure. At eight it weighs 1¼ and sinks.
- **Targeting** stays property-based. The same Heavy glyph can act on the loose sponge, a fixed wall or a newly frozen bed. Pick up requires Loose and a reach. It collects free pieces or scoops liquid, including liquid held inside a fixed object. All ten rooms use the same glyphs as The Frozen Coast.

In these layouts, `p` places Nib in water, `~` is water, `i` is meltable ice and arrows are sealed exits. The loose pieces are sponge (`U`), cork (`C`) and granite (`N`). Other cells include a rush (`A`), iron (`H`), timber (`B`) and occasional fixed rock (`#`).

## 61 · Buoyancy

Two wet edges supply a quarter measure on the first beat. Inspect the sponge as its mass crosses ½ on the second beat. Give cold to the left to empty the reserve or give cold upward to build a shelf over the start.

## 62 · Ballast

```text
iiiiiiiii
i~~~U~~~→
iN~p~i~~i
i~~~iiiii
iiiiiiiii
```

The granite at the left sinks immediately. Give cold downward. The first Heavy push acts on the sponge. On the next beat it finds anchored ice. With both pushes and the pull, Nib circles columns 3 and 4 in rows 1 and 2. The sponge has sunk farther when Nib returns to (4, 1) and leaves to the right. Remove both pushes for the shorter crossing.

## 63 · A Competing Supply

Pick up water while the ice thaws. A change in the water level can release the folded rush with its supports. Compare the attached and detached pieces at the exit. A cork and a granite block share the pocket below the start. The long right passage ends at charcoal, so keep a Take for fuel in the strip.

## 64–70 · Changing the route

- In **Cross Current** and **Twin Bells**, change which side freezes to choose an exit. In **Twin Bells**, scoop between the two thermal casts to reach the left mouth. In **Hot Spring**, a rock plug anchors hot iron. Transfer from the water to the charcoal at the left mouth.
- In **Slipstream**, push right with cargo or pull against Heavy without scooping. A second sponge sits beside the outlet. **The Keel** pairs sinking granite with rising cork. Scoop for the upper shaft or heat the fuel in the long right passage.
- In **The Loom**, two sponges and two rushes share the passage. Freeze the first feed or leave with water. Aim right to burn the charcoal beyond the rushes. **Undertow** has three exits. Pumice shares the upper channel with granite. A brine pocket sits at the right mouth. Granite beside the upper bend limits where the passage can thaw. Look at the two opposing Give directions that lead to the upper and lower shafts.

## Playtest key

Read the glyphs from left to right. **GL** gives cold to Liquid, **AM** takes cold from Meltable, **AF** takes cold from Flammable and **THM** transfers from Hot to Meltable. **TLF** transfers from Liquid to Flammable. **PH** pushes Heavy and **LH** pulls Heavy. **PA** and **LA** select Loose or Heavy. **C** picks up Loose and **D** drops. A number waits that many beats. Without a suffix the reach is Ahead. **l r u d** mean left, right, up and down. **q e z c** are the four diagonals in reading order. **x** means Nearby.

The first two escapes earn different [bonus stars](04c-stars.md). The comparison strips freeze Nib except in 69 The Loom, where the route stalls after 13.6 seconds. [Campaign replays](../test/campaign_test.dart) cover every exit through the Release button.

| Room | Ingenuity | Discovery | Near miss | Mastery |
|---|---|---|---|---|
| 61 Buoyancy | `GLl AM` | `GLu AM AMr` | `GLr AM` | — |
| 62 Ballast | `GLd AM PHx PHx LHe` | `GLd AM LHe` | `GLd AM PHx LHr` | — |
| 63 A Competing Supply | `GLl AM AMl AF` | `GLl AM Cx AF` | `GLr AM` | — |
| 64 Cross Current | `GLu AM` | `GLx AM` | `GLd AMd` | — |
| 65 Hot Spring | `GLr AMl TLFl` | `GLx AMl TLFl` | `THM` | — |
| 66 Slipstream | `GLl AM Cx PAr` | `GLl AM LHe` | `GLl AM` | — |
| 67 Twin Bells | `GLl AMr` | `GLr Cx AM` | `GLu AM` | — |
| 68 The Keel | `Cx GLr AMu` | `GLu AMr AF` | `GLx AMu` | — |
| 69 The Loom | `GLl GLz AM AFr` | `GLl AM Cu AFr` | `GLd AM` | — |
| 70 Undertow | `GLu AMd` | `GLx AMr` | `GLx AMd` | `GLd AMu` |
