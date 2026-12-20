# 03B · How materials produce behaviour

[Design index](README.md) · [Next — Dungeon book](04-dungeons.md)

## What the first rooms established

The [contact tests](../test/conduction_test.dart) cover heat exchange across shared edges, including between different materials. The [wet film tests](../test/wet_test.dart) show why a surface needs more than one property. A pane can lose Wet while remaining Meltable. The [timing tests](../test/phase_timing_test.dart) cover multiple panes falling, touching Nib and draining on separate schedules.

Keep the quantities proportional. Splitting material into several parcels must preserve its total mass and heat. Compare ash with glass at the point of contact and while they separate. A heavy coating changes Nib’s motion for as long as it stays attached. A visual effect ending must never decide when that mass leaves.

### Mass comparison across the playable rooms

The audit covered the 4,600 entries in `Attempt.art` across all 250 profiles in `Level.values`. That count includes empty water beds. The table uses [room definitions](../lib/shaft.dart), [moving mass](../lib/engine.dart) and [pickup quantities](../lib/mechanics.dart). Values are in units of an empty Nib. Compare whole pieces unless a volume is specified.

| Material | Mass | What changes it |
| --- | ---: | --- |
| Nib | 1 | Add cargo up to 0.5 and any clinging melt separately. Cargo also has a 0.5 volume limit. |
| Water, steam, returning drops | 1 per unit volume of original water | Use the water quantity, even when the bed is partly empty. Salt is tracked separately and adds no inertia to a scoop. |
| Ice | 1 or 0.92 | Ordinary ice uses the cell default. In Frost, loose ice uses 0.92 per unit depth for buoyancy. A full thaw yields one unit of water. |
| Loose pumice, sponge | 0.25 dry | Each can absorb 1, reaching 1.25 and sinking. |
| Cork | 0.38 | A full block floats and exceeds the carrying volume. |
| Seed, waxed seed | 0.5 dry | An unwaxed seed can hold another 0.25. |
| Sand | 1 per unit volume | Initial fills are 0.54, 0.60, 0.65, 0.96 and 0.98. Removing half the volume removes half the mass. |
| Hollow jumper, other jumpers | 0.75, then 1, 1.35 or 1.65 | The room sets the non-hollow jumper weight. |
| Fixed pumice, mortar, dripstone, shutter | 1 by default | Add bound water. Dripstone starts at 1.75. Attachment holds these pieces in place. |
| Flax, rush, braid, wick, charcoal | 1 dry | Bound water adds its own mass. Wet braid starts at 1.5. |
| Pitch, glass | 1.2, 3 | The remaining coating weighs the original mass times the undrained fraction. Runoff samples share the parent’s mass. |
| Granite, rope, resin | 2 | Granite sinks. Each fuel sheds mass as it burns. |
| Moss | 5 dry | Starts at 5.4 when damp and can reach 6. |
| Timber | 21 | Each of 24 batches releases 0.0875 ash and 0.7875 smoke. One timber yields 2.1 ash and 18.9 smoke. |

**What the player feels.** In First Light only the central timber showers Nib directly. Each grain exchanges momentum and slides away. In The Siphon one pane initially adds three units to Nib and continues pulling until it drains. The [route comparison](../test/slag_test.dart) measures the largest drop after first contact in each room. These are different approaches, so the ratio of falls cannot be read as a density ratio.

**Where the scale breaks down.** Timber weighs seven panes. Dry moss weighs 2.5 granite blocks. Even rope weighs a full granite block. Those fuel weights control the mass of the smoke and ash. Reducing them would also weaken recoil. Fixed pumice uses four times the dry weight of loose pumice. The ice buoyancy factor and the separate salt ledger also prevent a single consistent density scale across phases and mixtures.

**Loaded impacts.** [Ash collisions](../lib/engine.dart) use Nib’s empty mass even when carrying something. [Glass impacts](../lib/phases.dart) and [pickup](../lib/mechanics.dart) include the existing load. This discrepancy does not affect the unladen First Light comparison.

[Fixed walls and solid heat sources](../lib/properties.dart) resist Push and Pull through attachment. Rock, iron, lava wells and fixed devices have no separate finite recoil mass. Heat reserves, airflow, magnetic pulses and electrical charge are outside the body inventory.

The rest of this chapter is the proposed general model. Its worked fixtures are for testing materials. Use the [room book](04-dungeons.md) for measured values in the playable game.

## The rule for adding a material

A designer should be able to add a piece of dry bark, a damp fern or a heavier kind of glass by describing its composition, structure and physical coefficients. The new material should immediately participate in heating, motion, glyph matching, carrying, contact and inspection wherever those quantities apply.

A useful test is to hide all the material names and artwork. The simulation should still be able to decide what moves, catches, melts, sticks, cools or breaks. Human-readable names belong in the catalogue, the inspector and the art.

## Separate ingredients, structure and current state

| Layer | Example data | What it determines |
|---|---|---|
| Constituents | Moisture, volatile fuel, char-forming fuel, inert mineral residue, glass-forming solid | What can change phase, burn, escape or remain |
| Bulk structure | Dimensions, pore volume, connected fibres, bond strength, exposed area, contact geometry | What holds together, stores water, blocks a passage or has support |
| Thermal response | Heat capacity, conductivity, phase energy, softening curve, ignition range, available chemical energy | Rate of warming, onset of reaction, degree of softening and energy available |
| Mechanical response | Density, grain size, friction, restitution, viscosity as a function of temperature, adhesion and surface tension | Falling, spreading, clumping, drag, sticking and release |
| Current state | Position, velocity, component masses, enthalpy, phase fractions, moisture, surface film, remaining bonds | What is true at this instant and what a glyph sees |

Two pieces with the same composition can act differently. A thin chip has more exposed area per unit mass than a block. A damp chip has more water to warm. Crushing the same dry mass into grains changes how it falls and how quickly it heats.

## A small set of shared processes

1. **Exchange.** Touching regions exchange heat according to area, temperature difference, conductance and time. Fluids transport their energy as they move. Glyphs add explicit transfers to the same accounting.
2. **Partition.** From composition and stored thermal energy, find the current temperature and phase fractions. Spend phase energy before crediting a temperature increase that would count it twice. Use a softening range for mixtures such as glass.
3. **React.** Exposed combustible material consumes available fuel at a temperature- and exposure-dependent rate. Moisture absorbs heat. A shared combustion model partitions reacted mass into retained char, loose mineral residue and gas containing suspended soot. The constituent yields and available chemical energy are data.
4. **Lose support.** Re-evaluate remaining solid bonds under load. Burnt fibres and soft glass both lose strength. A connected rigid fragment can drop as a body. Weakly bound grains disperse. A mobile fraction begins to flow. All products inherit the appropriate mass, energy and momentum.
5. **Move.** Gravity, buoyancy, pressure, collisions and resistance act on the products. Fine particles are easily entrained by air. A dense mass resists acceleration. Hot gases rise when less dense than their surroundings.
6. **Make contact.** Resolve normal impulse, friction, displacement of mobile material, thermal exchange and any adhering film. Nib is a moving body with a hot surface, finite force and a small collision core. The contacts need no special knowledge of a wisp.
7. **Separate or remain attached.** Compare adhesion and cohesion with gravity, relative motion and shear. Material may slide around a body, remain attached, run down it or detach. Recompute carried inertia and the heat path while contact lasts.

Only the relevant processes act on a given region. A substance without fuel never enters combustion. A cold rigid body with no mobile surface has no viscous drag layer. Supply coefficients through reusable ingredient families and override only measured differences.

Some facts need authoring. The amount of mineral residue in wood, the heat released per unit of fuel and the temperature dependence of viscosity cannot be inferred from the word “flammable.” Define them once per constituent family. A genuinely new process, such as corrosion, deserves its own general model only when a room needs it.

## Worked case 1 · Timber becomes a shower

**Before ignition.** The block stores sensible heat. Moisture present in a second sample absorbs part of the incoming heat. That sample may never reach ignition with the same pulse count.

**During burning.** Fuel's chemical energy becomes heat. Part warms the remaining material and its neighbours. Part leaves in hot gas, soot and hot mineral particles. As the escaping products carry enthalpy away, the energy remaining in the original block falls relative to a sealed sample. A burning block can still grow hotter while releasing energy.

**As the opening forms.** Strength falls with the fraction of load-bearing fibres left. Loose residue detaches. Coarse ash falls. Finer ash can initially rise with the smoke and settle as the gas cools. The atmosphere and the falling grains keep their own temperatures.

**When Nib meets the shower.** Each grain contacts the curved moving core. Its inward motion is blocked and its tangential motion can continue. Grains slide or rebound to either side and exchange small impulses with Nib. Several impacts add up. Fine, dry, weakly adhesive ash usually parts around Nib. Damp, clumped ash can stick and weigh more. Either can give or take heat depending on temperature.

**Afterwards.** At first contact with a floor or ledge, a grain joins the ash element in the cell above it. Create the element with the first grain. Transfer the mass and energy once and remove the airborne grain. The pile grows as more grains settle. Use accumulated mass and depth where it can affect later play. If a vent exports smoke, credit the boundary with its mass and heat. Never erase a burning cell and separately spawn a cosmetic shower that duplicates the matter.

### A bookkeeping fixture

Start with one dry unit of a fictional fuel mixture. For a reduced first model, assume ambient oxygen is plentiful and track fuel-derived material separately. Illustrative end yields are 0.10 loose residue, 0.05 suspended soot and 0.85 gas derived from fuel. Intermediate char is part of the remaining fuel until it reacts. If there is also 0.25 water, track that 0.25 independently through every phase.

For a test with 12 supplied heat and 24 chemical energy released, one possible final account is 4 in residue, 20 in the escaping plume, 8 conducted into the surroundings and 4 radiated to the room boundary. The sum is 36. Use this as an accounting example, never as a fixed per-burn heat split. Temperatures, contact and flow determine the actual split. A later oxygen-limited room would need to include the mass of consumed oxygen and its products explicitly.

## Worked case 2 · A pane softens around Nib

Hot glass creeps over a lip into an open drop. A standard pane stops flowing below its 24-heat softening point. Any coating still on Nib breaks away as a solid fragment. Existing drops can fall but stop spreading. The sheet and all its drops retain one shared heat budget. The threshold approximates the [viscosity change around glass softening](https://www.us.schott.com/shop/medias/schott-optical-glass-pocket-catalog-jan-2018-us.pdf?context=bWFzdGVyfHJvb3R8MjA0MzU5OXxhcHBsaWNhdGlvbi9wZGZ8aGVlL2hkNy84ODE3NDEwMzEwMTc0LnBkZnw5Mzg2NGIyZWI4Y2ZlNDNkZmJmMzcxYzI2ZGFkZWI1NTEwYTQyMzRkY2ZhNjg4MTZkN2NlZmVlMTk0ZTM5MDk0#page=42).

Heat first softens a layer while the interior still supports a load. The mobile fraction grows, bonds weaken and the hanging material stretches under gravity. When support fails, a dense, partly molten lump can still contain cooler solid fragments.

| What Nib encounters | Predicted motion under the same propulsion |
|---|---|
| A spray of dry ash | Light impacts separate around the core. Nib loses little upward speed. |
| A coherent glass fragment | A hard contact can knock Nib away. Only a genuinely trapped and compressed core suffers a crush. |
| A partially molten mass | The heavy moving material transfers downward momentum. Viscous shear and adhesion keep some moving with Nib. Nib can be dragged well below the impact point. |
| A hot, fully mobile layer | The layer flows around the curved surface. As viscosity falls and shear overcomes adhesion, material drains or separates. Nib gradually regains speed. |
| A cooling coating | A layer that loses heat can stiffen again, prolonging the load. The same contact might warm a chilled Nib. |

Continue solving heat exchange while the lump moves. If the interior receives enough energy from its own hot outer layer, a nearby source, Nib or an active transfer, the last solid fraction can melt while surrounding Nib. If energy runs out, it may stay thick or solidify. Complete melting does not guarantee immediate release. The remaining film has to drain. This gives the player a choice between avoiding a fall and supplying enough heat to change how the material flows.

For the reference pane, begin softening at 24 and calibrate support loss near 32 under its own weight. Keep a further mobile-fraction curve beyond detachment. A glyph selecting a brittle obstruction can stop before the last fraction melts. A rule addressing hot viscous matter may continue the process when that distinction becomes useful.

## How to keep the model practical on a phone

- Store a stationary block or quiet pool in bulk. Split off a moving portion only when it can have a distinct trajectory, contact or temperature. Preserve the quantities at the split.
- Use representative parcels for airborne grains, drops and moving slag. Each represents a known mass, heat, velocity and effective surface area. Use local fill fractions for continuous pools and films. Merge similar neighbouring parcels conservatively after they settle.
- Let one physical parcel drive several visible specks. Visual specks cannot apply a second impulse or change temperature. Keep the distribution of real contacts visible when the core parts a shower.
- Spend finer resolution near a moving contact, a narrow gap or a steep temperature gradient. Compare with a finer reference run. A device can draw fewer sparks, but reducing the simulation to meet a slow frame must never change a solution.

## Tests that expose hidden special cases

| Change just this | Expected consequence |
|---|---|
| Rename timber and replace its art | Identical ignition, debris, heat history and path. |
| Set mineral residue to zero while reallocating the mass to gas | No ash falls. The smoke and gas account changes by the same mass. |
| Bind water into the original timber | The burn is delayed and moisture contributes to the water cycle. |
| Replace Nib with a moving test body of identical geometry, temperature, surface and mass following the same thrust | The shower parts and transfers heat identically. |
| Increase the mass of otherwise identical falling parcels at fixed incoming speed | The available downward impulse increases. |
| Reduce slag viscosity or adhesion at the same mass and initial velocity | Initial impact remains comparable. Contact duration or retained load decreases in the controlled slide test. |
| Remove the heat supply from a partly molten coating | It cannot finish melting without sufficient energy already present. |
| Give a new unnamed porous fuel the same constituents as moss in different proportions | Existing extraction, drying, burning, debris, glyphs and inspection work without a new interaction rule. |

A new material earns its place when it produces a useful consequence through these existing processes. If it seems to need a special collision with Nib, first try to reproduce the effect on a second body and identify the missing physical property.
