# 04H · The Tide Caves

[Room book](04-dungeons.md) · [Stars](04c-stars.md) · [Layouts](../lib/shaft.dart) · [Simulation replays](../test/tide_caves_test.dart)

**Playable rooms 61–70.** Frost Pip starts with eight slots and no heat. Rock frames the flooded passages. Gold pores fill with blue water as a sponge draws from its neighbours. Inspect it to compare mass and stored water. A sponge can block a path on one pass and clear it on the next.

## What changes when a sponge gets wet?

A loose sponge occupies one square. Its dry mass is ¼ and its pores hold one measure. Each wet edge can supply ⅛ per beat before Pip casts. The water comes out of the pool. Pip can scoop it back out of the sponge.

- **Heavy** depends on mass. Two full draws bring the sponge to ½. The third puts it over the limit, even if all three happen on the same beat.
- **Buoyancy** depends on displacement. A fully submerged sponge can displace one measure. At six full draws its mass equals that measure. At eight it weighs 1¼ and sinks.
- **Targeting** stays property-based. The same Heavy glyph can act on the loose sponge, a fixed wall or a newly frozen bed. Pick up still takes only a reach. All ten rooms use the same glyphs as The Frozen Coast.

In the layouts below, `U` is a sponge in a flooded shaft and `u` starts in air. `P` and `p` place Pip in air and water respectively. `~` is sea water, `W` a full well and `s` a third of a measure. `#` is rock, `.` air, `i` ice, `G` glass, `T` pitch and `A` a pleated rush. `→` seals a right exit with ice. `>` is open. Later layouts also use `C` for cork, `N` for granite, `H` for hot iron and `B` for timber.

Read each strip from left to right. **Take** draws from Liquid and **Give** heats Meltable. Times are simulated seconds from release.

## 61 · Buoyancy

```text
###G#####
##WPU####
###i~~~~#
###~~~~~→
#########
```

| Strip | What happens |
|---|---|
| Take ↘ / Take ← / Give Ahead | **8.41 s.** Freeze the feed and use the well to open the ice below Pip. Swim under the sponge. It holds ¼ and stays light. |
| Take ← / Give Ahead | **13.41 s.** Leave the feed open. The sponge settles on the bottom and Pip crosses above it. |
| Wait 2 / Take ↘ / Take ← / Give Ahead | The sponge becomes Heavy before the first Take. Pip freezes in the lower passage. |

**Decoy.** Change only Give Ahead in the first strip to Give Nearby. The first pulse gives two heat to the ice below and two to the glass overhead. The ice needs eight heat and the glass needs 32. Neither opens. Replace the glass with rock and the very same Nearby strip escapes in 10.57 s.

## 62 · Ballast

```text
#########
#~~~U~~~→
#~~p~####
#~~~#####
#########
```

| Strip | What happens |
|---|---|
| Take ↓ / Give Ahead / Push Heavy Nearby / Pull Heavy ↗ | **8.95 s.** Circle back as the sponge sinks, cross above it and melt the exit. |
| Take ↓ / Give Ahead / Pull Heavy ↗ | **7.08 s.** Pull directly and skip the circuit. |
| Take ↓ / Give Ahead | Pip freezes beside the sponge before the upper passage clears. |

**Changing targets.** Three wet edges make the sponge Heavy on beat one. Push Heavy Nearby finds it first. On beat two the same Push finds fixed ice below Pip. The sponge can move in response to an impulse. The ice stays put. Changing only Pull ↗ to Pull → traps Pip.

**Productive loop.** In the first escape, Pip visits (3,1), (3,2), (2,2), (2,1) and (3,1), then crosses into (4,1). Coordinates start at zero in the upper left. The sponge has descended by more than a fifth of a square between those visits. The circuit is optional. The shorter escape rewards finding a direct pull.

## 63 · A Competing Supply

```text
#########
##uPW####
##sA#####
###..T..>
#########
```

| Strip | What happens |
|---|---|
| Take → / Pick up ← / Drop / Give Ahead | **8.56 s.** Reclaim the sponge’s water for the rush. Pay for the pitch and leave with four heat. |
| Take → / Pick up → / Drop / Give Ahead | **8.54 s.** Use the right well for both water and heat. The sponge keeps ¼ and Pip leaves with two heat. |
| Take → / Pick up Nearby / Drop / Give Ahead | Pip collects and drops the same water repeatedly. The rush stays closed. The engine detects a loop at 17.20 s. |

**Competing destinations.** With no pickup the sponge takes ¼ from the shallow well. Only 1/12 reaches the rush. Both the sponge and rush absorb water, but only the rush folds up. A Nearby Take also freezes part of the shallow supply. Changing the first strip’s Take to Nearby leaves the passage closed.

## 64–70 · Changing the route

- **64 · Cross Current.** Both cork and sponge are loose. Watch the cork rise while the sponge takes on water. For the right exit, let Pip return from the lower channel or add a diagonal Pull to cut the trip short.
- **65 · Hot Spring.** The glass and the ice can both receive heat. Try saving the full eight heat for the exit. Then let the iron pay for the thaw and escape without a Take.
- **66 · Slipstream.** The granite starts Heavy. The sponge becomes Heavy as it fills. Compare the momentum of a full scoop with a Pull against a Heavy neighbour.
- **67 · Twin Bells.** Two flooded chambers have matching sponges. The first freeze changes which one Pip approaches. Aim right for the high exit or follow the lower bend to the left.
- **68 · The Keel.** One path uses the hot iron to burn through the beam. The other leaves the timber intact. Remove one Transfer from the first program and the opening no longer forms in time.
- **69 · The Loom.** Both sponges draw water into their pores. Change only the last scoop. Down right drains the second sponge. Up left reclaims the quarter measure from the first rush after Pip has passed it. Either way the second rush folds.
- **70 · Undertow.** Start with Take Liquid Nearby and Give Meltable Ahead. Pip doubles back through the left pocket and exits right. Repeat the Give in a third slot and Pip breaks through above on the first pass. Aim the Take up and the Give down to leave through the bottom.

## Playtest key

Each word uses one slot. `K` takes from Liquid, `M` gives to Meltable and `B` gives to Flammable. `THM` and `THF` transfer from Hot to Meltable or Flammable. `PH` pushes Heavy and `LH` pulls Heavy. `C` picks up, `D` drops and `2` waits two beats. Reach is Ahead by default. Use `x` for Nearby, `u d l r` for ↑ ↓ ← → and `q e c` for ↖ ↗ ↘.

| Room | Ingenuity | Discovery | Stalls |
|---|---|---|---|
| 61 | `Kc Kl M` · 8.41 s | `Kl M` · 13.41 s | `2 Kc Kl M` |
| 62 | `Kd M PHx LHe` · 8.95 s | `Kd M LHe` · 7.08 s | `Kd M PHx LHr` |
| 63 | `Kr Cl D M` · 8.56 s | `Kr Cr D M` · 8.54 s | `Kx Cl D M` |
| 64 | `Ku M` · 6.01 s | `Kx Mr` · 16.05 s | `Kd M` |
| 65 | `Kr Ml` · 5.03 s | `THM Ml` · 12.09 s | `THM` |
| 66 | `Kl M Cx` · 11.28 s | `Kl M LHe` · 9.14 s | `Kl M` |
| 67 | `Kl Mr` · 8.57 s | `Kr M` · 7.38 s | `Kl M` |
| 68 | `Kd THF THF B Mu` · 8.21 s | `Ku Mr` · 5.42 s | `Kd THF B Mu` |
| 69 | `Kr Cl D M Cc D` · 13.32 s | `Kr Cl D M Cq D` · 13.31 s | `Kr Cl D M` |
| 70 | `Ku Md` · 8.78 s | `Kx Mr` · 18.81 s | `Kl Mr` |

**Mastery in 70.** Use `Kx M M` to exit above in 11.02 s. The upper exit can earn the fourth star on the first escape.

The [room tests](../test/tide_caves_test.dart) check heat, mass, containment, payload and pore capacity on each beat of the reference runs. The empty strip stalls in all ten rooms. None of the 294 single glyphs per room escaped within the 180-second forecast. The [campaign tests](../test/campaign_test.dart) also play all 21 escapes through Release and check every exit.
