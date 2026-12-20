# 03A · The water cycle

[Design index](README.md) · [Next — Material behaviour](03b-materials.md)

**The player buys a window of passage.** Nib must create enough space, get through while it lasts and arrive with enough heat for the next obstacle. Water can be back at its original level by the time Nib reaches the exit.

## Wet in the playable rooms

**Wet** describes moisture, including brine. A [wet host and its contents](03c-library.md#a-wet-object-and-its-contents) have separate properties. Pick up targets Loose to collect liquid from a pool, pores or a pad. Push and Pull act on a whole object with its contents and leave pools alone. It can coexist with a material property such as **Meltable** or **Flammable**. The same check reads water in a surface film, water held inside a material, or vapour in an air cell. In The Thaw, moss holds water inside its fibres. Drying sends it out in a buoyant plume. This first version tracks that plume separately from the returning pool droplets. The stored liquid disappears when the pores empty. Wet clears once no moisture remains. Wet is visible in inspection and has its own double-loop sign in the editor. Flame and Frost can select it for a heat exchange. Push and Pull can use it on wet pieces in forms that offer Wet. Water can lose Hot while remaining Wet and Liquid. Each square holds its own warmth. Flow mixes warmth across a seam as water levels out.

In The Siphon, a thin film collects under cool glass and rock. At each tick the engine first exchanges heat between touching materials, then evaluates all exposed beads and falling drops against the same starting heat in Nib’s core. Within 1.5 cells the evaporated share increases with the fraction of heat remaining and decreases with squared distance. Rock blocks this radiant warmth. Glyphs can still act through walls. A partially evaporated drop keeps the remaining mass and continues falling.

The surface holds latent heat from condensation. For evaporation by Nib, the surface returns seven eighths and Nib supplies the rest, rounded up once for the shared exposure. Divide the released latent heat by cumulative proportional shares, carrying remainders across parcels. If the core has too little heat, each parcel gets a proportional share of the available budget. Heat arriving at a wet pane also frees stored condensation heat, up to eight times the incoming transfer. Resolve that release before detaching the pane. The same water can condense again on cold rock after Nib leaves.

Released water mixes over half a second with the open cells beside and below it. Each available neighbour receives one sixth of the vapour mass at full spread. Blocked shares stay local. The vapour lingers under solid glass and gathers into the rising stream when the pane falls. A cell dries when its last moisture leaves. Selecting that air cell in debug mode tracks the change.

In The Siphon each water cell receives glyph heat separately and exchanges warmth with its neighbours. Only the heat used to change phase removes water from the pool. The remaining volume spreads evenly along the connected, flat bed before the next glyph. An open side admits water or brine into the next empty square and any shaft directly below it. Lower spaces fill first. [Adhesion and surface tension](https://www.usgs.gov/water-science-school/science/adhesion-and-cohesion-water) let small beads cling before falling. They join the basin on return. Water that leaves a cell takes the same share of that cell’s sensible heat. The cells that gain water receive it in proportion to their inflow, up to their remaining sensible capacity. Sea water and stacked pools follow the same rule. The heated cell can boil the incoming water. Steam stays charged to the square where it formed. A drop landing at one end raises all three cells by a third of its volume. Rock separates pools. Vapour under a low roof can condense there or rise through an open shaft beside it. At contact, the fraction of the support’s release heat delays condensation by up to a second. At 1/16 or more, heating balances cooling. For recently evaporated water, include the local radiant contribution from Nib. A dry bed retains sensible heat separately from vapour. Returning water reclaims a share of the bed heat in proportion to its volume. Beads cling for about 4.5 to 5 seconds before falling back unless they evaporate or lose their support.

### Water above ice

In both Flame and [Frost](04f-frozen-coast.md), a bed can hold liquid and bottom ice simultaneously. The common waterline counts both. Only the liquid above the ice contributes to Wet, supplies pores, enters a scoop or floats a block. A shelf reaching the surface separates the two sides before the next interaction. Newly exposed ice keeps its depth, becomes Meltable and can support a load. Liquid deposited on a low shelf restores its water surface. A thaw rejoins neighbouring pools.

**Accounting.** A full cold square releases 8 heat on freezing. Transfer · Liquid can deliver this heat in either form. When meltwater returns to a full pool, reopen adjoining shelf space before levelling the surface so no water disappears. Its ice depth is the stored fusion deficit divided by 8. A half-full bed releases 4 heat and becomes a half-height sheet. Reheating a mixed square pays that deficit before adding warmth. This includes heat carried by incoming water. A later Give · Hot by Frost can draw only the warmth left after thawing. The same energy can neither flow into another cell as ordinary warmth nor count twice on successive thaws.

### Swimming under the ice

The sea uses one finite measure per water square. In the layout, `~` is submerged water, `p` is the same water with Nib in it and `i` is fitted ice. An arrow is a fitted ice seal over an outlet. Every ice wall inside the grid is meltable. Water occupies each new opening, including a burned timber’s empty bed. The water and ice inside the room share a visible shoreline. Each square keeps its own material state and remains a separate target for glyphs and inspection. The ice and exit tunnels beyond the room supply no water or heat. Scoring an escape ends the run. The board has a finite water supply.

**Support and buoyancy.** At the start, every solid ice wall and beam needs a chain of touching faces to the boundary or a fixed support. Corners and water do not hold a joint. A partial shelf belongs to its liquid bed. Once solid, it follows the same attachment checks as the original ice. Cutting the last connection frees individual squares. Each loose piece keeps its heat, leaves space for water behind it and can still be melted. The meltwater returns to the water beds the piece overlaps. If a corner projects into a cell without a water bed, its share drains into the bed with the largest overlap. If the entire block is clear of water beds, its original bed receives the melt.

Ice uses a relative density of 0.92 for motion. The volume and heat of a freeze–thaw cycle stay the same. Measure submersion against the connected surface even when a block displaces the entire local square. A loose block rises or sinks until it reaches equilibrium or meets an obstacle. In air it falls.

**One waterline.** Follow open faces left, right, up and down. Solid ice, banks and corners stop the connection. Any ice at the bottom of a square closes its downward face. Liquid can still pass over the shelf or around it by another path. Thawing the last ice opens that face again.

Fill the lowest available row first. Divide the remaining volume across the open surface, accounting for ice and displacement. Scooping at depth lowers the shared surface. Water rises around sinking granite and refills the space it leaves. Moving liquid carries sensible heat. Ice keeps its own fusion cost. The solver balances volumes directly without simulating currents or pressure.

**Boiling underwater.** Vapour displaces water as it rises. A cold ice ceiling can condense a bubble back into the local pool. The returning water raises the surface and can cover an exposed shelf. Bubbles share the space available in their connected pool. If a new shelf cuts off that space, the excess stays in the bubble with its latent heat until room opens. Only the condensed share warms the ceiling. Check both liquid and vapour before concluding that the sea has lost water. Flat pools in Flame rooms retain their surface, steam and droplet rules.

For Frost Nib the collision face starts at the top of the ice, beneath any liquid. A horizontal gap needs 0.56 square of clearance. Even a thin shelf blocks a dive through its floor. Flame Nib still needs clearance above the waterline. The same liquid quantities determine buoyancy, scooping and heat exchange for both forms.

Nib can spend five consecutive beats in a water square before contact starts extracting ¼ heat per beat. Changing cells starts the count again. A cold square gains 1/32 ice per contact pulse. A warm square cools first. Contact follows glyphs, respects Nib’s body and spends any available cold. The surroundings receive any excess. From the second contact pulse on, ice reaching the underside of Nib ends the attempt. A pause stops the simulation. Wait leaves Nib moving and the water changing.

### When glass enters the pool

The first splash sends a ripple across the pool. The glass adds no water. On each beat, check the sheet and drops against the current waterline. For each water cell in contact with the pane, transfer one eighth of the positive temperature difference, up to equilibrium or the remaining heat the cell can absorb. Several drops from one pane in one cell still draw one share. Dry beds and airborne drops exchange no heat.

For example, a sheet carrying 32 heat lands in a full, cold cell. On the first beat it gives up 4 heat. The pool reaches boiling and its surface stays level. On the next beat the difference is 24, so the sheet gives up 3 more. Three sixteenths of the water rise as steam, leaving 25 heat in the glass and 4 in the pool. That steam follows the usual rules for cooling, condensing, returning and escaping.

## Follow one drop

The rest of this chapter describes the wider water model for later trials. Use the section above for the playable rooms.

1. A glyph supplies energy to a pool. Its temperature rises. Evaporation consumes energy and moves mass into the air. At boiling, further energy can convert a substantial part of the liquid into vapour.
2. Warm, humid air rises and moves around the ceiling. The space above the pool opens. Vapour travels with the air. The visible white plume is suspended liquid mist in cooler parts of that flow.
3. A cold overhang removes heat. As local air cools below its dew point, water condenses on the rock or forms suspended drops. The latent heat released warms the rock or surrounding fluid.
4. Water clings to the ceiling, collects along a slope and eventually detaches. Drops fall, merge, splash, soak into porous matter or run back into the pool. The mass of returning liquid raises its surface.
5. Nib might be clear already. Nib might be caught in rain. Nib might still be underneath the low stone as the water rises. All three outcomes use the same rules.

Neither the exit progress nor an elapsed refill timer belongs in these calculations. In a room with a warm ceiling the passage can stay clear longer. In a cold room with a short return path it can close before Nib has crossed. A sloping ceiling might return the water to another basin entirely.

## Three ways Nib interacts with the plume

| Encounter | What changes | What the player sees |
|---|---|---|
| Cooler humid air passes a hotter core | Heat flows out of Nib by convection, increasing with temperature difference, exposed area, relative flow and duration. Hotter gas can warm a cooler core. | The flame bends in the flow. A small inward or outward heat mark identifies the direction. |
| Cold mist or a falling drop touches Nib | The water heats up at Nib's expense. Some may evaporate, taking additional latent heat. The remainder can cling briefly, run off or fall onward. | A bead, a hiss if evaporation occurs and a dimming glow proportional to the actual energy lost. |
| Vapour condenses directly onto a sufficiently cool Nib | Condensation releases latent heat to the receiving surface. A wet film remains. If Nib later heats or re-evaporates that film, it pays for that later exchange. | A bead forms with a brief gain of warmth. A later loss appears as its own event. |

Give contact water its own mass and energy. It is involuntary exposure, separate from intentional cargo. Include adherent water in moving mass while attached. A full cargo hold does not prevent a droplet from wetting Nib. A drop can cool Nib without making Nib eligible to release a carried load.

No flat damage per particle. No automatic penalty for standing inside an illustrated plume. Cooler water may extinguish Flame Nib by drawing the last heat out of the core. A warm plume can also be useful.

## A small physical model

Use a two-dimensional cross-section with an agreed depth. Liquid mass determines volume using liquid density. In each connected basin, derive the surface from total liquid volume and local floor heights. Limit flow through narrow connections. Keep disconnected pools distinct until they physically communicate.

For the first balanced fixtures, use a well-mixed shallow basin, local air volumes, wet surface films and moving drops. Track the water mass and thermal energy of each. Keep a finite heat capacity and temperature per active wall section. A remote rock layer may conduct heat away at a documented rate. An insulated room has no such sink.

| Process | Proposed rule | Important limit |
|---|---|---|
| Transfer through contact | Heat exchanged scales with conductance × contact area × temperature difference × elapsed time. | Cap at equilibrium, splitting an interval at a phase boundary. |
| Evaporation | Below boiling use surface area, temperature and the local humidity deficit. At boiling use available heat and latent cost. | Subtract the full energy carried off by departing mass. No evaporation from an empty cell. |
| Transport | Carry humidity, enthalpy and suspended droplets with local airflow. Buoyancy responds to density. | Transfer only available quantities. Subdivide fast flow to prevent jumping through walls. |
| Condensation | Compare vapour mass with saturation at local gas or surface temperature. Solve moisture removal and reheating together. | The surface warms as latent heat arrives. It cannot absorb unlimited vapour at its initial temperature. |
| Runoff | Move films downslope, retain a small amount by surface adhesion, detach excess into drops. | Water reaching a lip falls from that lip under gravity. Coalesce small drops without changing totals. |
| Contact | Intersect swept drop and Nib paths, resolve exposure for the actual time in contact and separate or attach remaining water. | One drop cannot both rejoin the pool intact and evaporate on Nib. |
| Return | Mix arriving liquid mass and energy into the receiving pool and recompute clearance. | Do not restore the original temperature automatically. The next boil may cost less. |

Choose one consistent set of scaled densities, heat capacities, saturation values and phase energies before tuning rooms. Air volume has finite vapour capacity. Check that the headspace and temporary films can actually hold the removed mass. If they cannot, enlarge the chamber, allow condensate to collect on a shelf or reduce the water load. A tiny sealed pocket should resist continued evaporation.

A shallow common level is an approximation for a well-connected pool. It should break into separately flowing volumes if a bottleneck controls the timing. Treat the fantasy heat transfer as the magical part. Test all ordinary transfers against conservation and equilibrium.

## Budget the passage and the rain together

For the [standard pool](03-world.md#heat-accounting), three units of cold water occupy three equal floor cells beneath a one-cell-high throat. Nib wants 0.56 clearance. At most 0.44 liquid depth can remain. The required removal is at least 3 × 0.56 = 1.68 mass units across the basin.

| Idealised condition | Heat paid into pool | Liquid remaining | Air gap |
|---|---:|---:|---:|
| Entire pool just at boiling | 12 | 3 | 0 |
| First geometric clearance | 38.88 | 1.32 | 0.56 |
| Ten complete pulses | 40 | 1.25 | 0.583… |
| Eleven complete pulses | 44 | 1 | 0.667… |
| Completely evaporated | 60 | 0 | 1 |

These values isolate the initial heating. They assume no return, environmental exchange or below-boiling loss during measurement. At 40 heat, only 0.07 mass can return before the planning margin disappears. At 44, that allowance is 0.32. Extra casting spends heat **and** takes time while earlier vapour is already cooling.

A second example isolates rain. A quarter measure of cold water that stays on a sufficiently hot Nib until completely evaporated takes 1 heat to warm and 4 to change phase. If it falls away after warming halfway to boiling, it takes only 0.5. A drop already at boiling needs no initial warming. Resolve actual temperature and duration before deducting energy. Do not charge the maximum merely because a drop touched the flame.

A sample escape with 88 available, 44 delivered to the pool, 5 lost to a drop and 32 to the pane leaves **7**. Another 7 lost to wet stone or further drips extinguishes Nib. A boil that consumes 60 leaves too little even for the pane alone. A shorter cast might keep more heat and still fail because the opening closes. These are bounds to test with trajectories.

## Measurements for every water trial

- Show the first moment the full path fits, the last moment it fits, when Nib's trailing edge clears the low section and how much heat remains. Track repeated openings separately.
- Split Nib's history into deliberate transfer, passive gas exchange, wet contact, re-evaporation, received heat and remaining core. Show the largest cause first.
- Sum liquid, vapour, mist, surface films, falling drops, attached water, pore water and cargo. Include ice and exported water only where present. Count each mass once.
- Balance thermal energy including phase energy, walls, transported water, the external source and any boundary exchange. Check before and after every phase change. Keep the stored phase energy separate from the heat released at condensation to avoid double counting.
- Test the same heating history with Nib clear of the basin. The water must still come back where the geometry and temperatures permit. Move only the cold lip and verify the drip lands somewhere else.
- Compare a cold and a pre-warmed ceiling, equal water split into differently sized drops, an insulated saturated pocket, a cold Nib receiving condensate, and a hot Nib evaporating it. Surface area may change the rate, never the total available mass.
- Replay the moment of impact in slow motion and across rendering rates. A drop intersecting the core between frames must still exchange heat exactly once.

The first water build is ready to trial when a player can watch a successful crossing, see the pool fill again behind Nib, and explain a second run in which exactly the same water cost Nib too much heat.
