# 04H · The Tide Caves

[Room book](04-dungeons.md) · [Stars](04c-stars.md) · [Layouts](../lib/room_catalog.dart) · [Simulation replays](../test/tide_caves_test.dart)

**Designs 61–70.** See [play order](04o-campaign-order.md#frost) for room numbers. Frost Nib has eight slots and a room-specific cold reserve. Jade water fills passages in a continuous ice sheet. Gold pores fill with blue water as a sponge draws from its neighbours. Inspect it to compare mass and stored water. A sponge can block a path on one pass and clear it on the next.

## What changes when a sponge gets wet?

A loose sponge occupies one square. Its dry mass is ¼ and its pores hold one measure. Each wet edge can supply ⅛ per beat before Nib casts. The water comes out of the pool. Nib can scoop it back out of the sponge.

- **Heavy** depends on mass. Two full draws bring the sponge to ½. The third puts it over the limit, even if all three happen on the same beat.
- **Buoyancy** depends on displacement. A fully submerged sponge can displace one measure. At six full draws its mass equals that measure. At eight it weighs 1¼ and sinks.
- **Targeting** stays property-based. The same Heavy glyph can act on the loose sponge, a fixed wall or a newly frozen bed. Pick up requires Loose and a reach. It collects free pieces or scoops liquid, including liquid held inside a fixed object. All ten rooms use the same glyphs as The Frozen Coast.

In these layouts, `p` places Nib in water, `~` is water, `i` is meltable ice and arrows (`↑↓←→`) are sealed exits. The symbols `^v<>` mark open exits. The loose pieces are sponge (`U`), cork (`C`) and granite (`N`). Other cells include a rush (`A`), iron (`H`), timber (`B`) and occasional fixed rock (`#`).

## 61 · Buoyancy

Two wet edges supply a quarter measure on the first beat. Inspect the sponge as its mass crosses ½ on the second beat. Give cold up-left to spend at least 12 cold or upward to build a shelf over the start. Two loose granite pieces change the thawed passage. Aim down-right to take cold as Nib moves.

## 62 · Ballast

```text
iiiiiiiii
i~~~U~~~→
i~~p~i~~i
ii~~Niiii
ii~ii~~ii
ii~~#N~ii
iiii#iiii
```

In Ballast, the left pocket holds water. Repeated Heavy pushes followed by a pull let Nib circle back as the sponge sinks. Without the pull Nib runs out of time. The direct route uses a scoop.

## 63 · A Competing Supply

Pick up water while the ice thaws. A change in the water level can release the folded rush with its supports. Compare the attached and detached pieces at the exit. A cork and a granite block share the pocket below the start. The long right passage ends at charcoal, so keep a Take for fuel in the strip.

## 64–70 · Changing the route

- In **Cross Current**, use the two sponges to steer. Push a wet loose body to descend, or push off a Heavy target before freezing the lower left pool to turn right through the last ice plug. In **Hot Spring**, a rock plug anchors hot iron. Transfer from the water to the charcoal at the left mouth.
- **Silt Fork** starts dry. The lower heater supplies heat to the timber. Iron beside the timber thaws the left side. Take cold from the charcoal to the left or cool the lower iron to make room for cold from the ice to the right. The two sand piles on either side need repeated scoops and releases.
- In **Slipstream**, push right with cargo or pull against Heavy without scooping. A second sponge sits beside the outlet. **The Keel** has a salt joint above Nib and a charcoal barrier in the right tunnel. Freeze the pool below and thaw upward for the shaft. For the right tunnel, freeze overhead and take cold from the ice and charcoal ahead.
- In **The Loom**, two sponges and two rushes share the passage. Freeze the first feed or leave with water. Aim right to burn the charcoal at the outlet beyond the brine. **Undertow** has three exits. Pumice shares the upper channel with granite. A brine pocket sits at the right mouth. Granite beside the upper bend limits where the passage can thaw. For the lower exit, take cold Ahead and transfer heat down. Freezing the right side first leads up through the left bend.

### 67 · Silt Fork

```
iiiiiiiiiii
<SSai_i_SS>
i###HB####i
iii##P#iiii
iii##H#iiii
iii####iiii
```

Here `P` marks the dry start and `_` an empty water bed. The bed continues under the start and the sand. As timber burns away and ice melts, the water can settle into the shaft. The rock footing reaches the lower frame. The ice meets the outer ends of both shelves directly.

## Playtest key

Read the glyphs from left to right. **GL** gives cold to Liquid, **AM** takes cold from Meltable, **AF** takes cold from Flammable and **PA** pushes Loose or Heavy. **TLM** transfers from Liquid to Meltable. **THM** transfers from Hot to Meltable. **THF** transfers from Hot to Flammable. **GH** gives cold to Hot. **TLF** transfers from Liquid to Flammable. **PH** pushes Heavy and **LH** pulls Heavy. **PA** and **LA** select Loose or Heavy. **C** picks up Loose and **D** drops. A number waits that many beats. Without a suffix the reach is Ahead. **l r u d** mean left, right, up and down. **q e z c** are the four diagonals in reading order. **x** means Nearby.

The first two escapes earn different [bonus stars](04c-stars.md). The comparison strips fail to escape. [Campaign replays](../test/campaign_test.dart) cover every exit through the Release button.

| Room | Ingenuity | Discovery | Near miss | Mastery |
|---|---|---|---|---|
| 61 Buoyancy | `GLq AMc` | `GLu AMc` | `GLr AM` | — |
| 62 Ballast | `AM PHx PHx LHe` | `AM Cl` | `GLd AM` | — |
| 63 A Competing Supply | `LH GLl AM AMl AF` | `GLl AM Cx AF` | `GLr AM` | — |
| 64 Cross Current | `AM PWx` | `PHz GLz AM` | `GLd AMd` | `GLz AM PHz` |
| 65 Hot Spring | `AMl TLFl THM` | `TLFl AMl GFx` | `THM` | — |
| 66 Slipstream | `Cx PAr TLMr` | `GLl AM LHe` | `GLl AM` | — |
| 67 Silt Fork | `THFu GHd AMr Cr D` | `THFu AFl Cl D` | `THFu Cl D` | — |
| 68 The Keel | `GLd AMu` | `GLu AM AF` | `GLx AMu` | The salt joint opens into the upper shaft. |
| 69 The Loom | `GLl GLz AM AFr` | `GLl AM Cu AFr` | `GLu AM` | — |
| 70 Undertow | `AM TLMd` | `Pl GLl AMr` | `GLx AMd` | `TLFx AM` |
