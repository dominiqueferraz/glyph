# 03D · Physical property register

[Design index](README.md) · [Material library](03c-library.md) · [Room sequence](04l-property-plan.md) · [Playable room audit](04m-progression.md)

Working design for five forms. All room numbers below are design references to teaching opportunities, including possible revisions to playable rooms. Only [current rules](02-glyphs.md) describe the editor. No new glyph, physics or room change is approved by inclusion here.

For the playable set, see the [material guide](../lib/material_guide.dart), [joined properties](02a-composition.md#combining-properties) and [Lodestone pickup and braking rules](04x-lodestone.md).

## Reading a room

**A surprise is fair when the player can reconstruct its cause.** A property follows the material and its current state across all rooms. Check the [live material table](03-world.md) before planning a decoy. Try the same sign on the decoy, then change one variable and check that the result follows the same rule. Use [the campaign audit](04p-glyph-audit.md) to find examples.

Give the player three clues in order. Shape and texture identify the material. A changing detail shows its current state. A nearby example demonstrates the consequence before the first costly choice. Make the inspection box useful for exact numbers. Test the first decision with the box closed, sound off and colour removed. A player should be able to point to the likely target and predict the direction of change. Save uncertainty about timing, competing effects and thresholds for later rooms.

Keep the same drawing and physical response on every visit. A wet object keeps its silhouette. Use rising fill, drips, frost edges, bowing, cracks or a stored spark for state. Weight needs a load cue, such as a sagging sling beside the same sling holding cork. Keep the bolt on electrical paths distinct from thermal ripples. Give equivalent accessible descriptions of material, state and change.

### The petrol test

Heavy currently includes fixed solid anchors and loose solids above Nib’s half-unit carrying limit. For a carried load it tests mass. Free liquid in a pool does not qualify. A **full petrol can** can be Heavy and carry Flammable contents while a small scoop of the same liquid is light. Show the can by its handle, embossed flame, fill stripe and bowed support. Let it slosh. Keep the shell and fuel distinct when deciding what can burn. An empty can still looks like the same can. A can that leaks or can be filled needs a containment trial first.

For **Light + Explosive**, try a paper party popper with a twisted tail, starburst stamp and fluttering ribbon. Demonstrate a single short impulse on loose cork in an empty alcove. A paper streamer also flutters and burns without a burst. A heavy festival drum with the same burst stamp gives the opposite decoy. Explosive means a sudden release in this proposal. Ordinary burning already has a slower visible front. Keep both outcomes predictable in the forecast. Trial these props separately before combining them.

## Register

Read each entry as a test a player could make. The suggested windows place the first focused comparison and a reuse. Some properties occur earlier incidentally. A slash groups related readings of one quantity. The windows are proposals even where the material already exists.

**Implemented pairs.** Give or Take on Wet + Flammable, Push or Pull on Loose + Wet, and Spark Push or Pull on Loose + Electrically conductive are available in both editors. See [room scores](04n-room-scores.md) for the tested choices.

**Current baseline.** The [engine](../lib/engine.dart) lists Flammable, Liquid, Meltable and Hot as thermal targets. Heavy, Loose, Chargeable and Charged also guide actions. [Material checks](../lib/properties.dart) already distinguish Wet, Porous, Saturated, Soluble, solution saturation, Absorbent, Capillary, thermal and electrical conduction, spillability, retention, deposit support and attachment requirements. Several are internal. Keep Open, Seated, Exposed and Sheltered as descriptions of geometry and contact. Use the smallest stable set of player marks.

| Property or scale | Test and visible contrast | First focus → reuse |
|---|---|---|
| Heavy / Light | Compare free loads against the carrying limit. Show anchors separately. A bulky light piece may still exceed the volume limit. | 15–22 → 151, 205 |
| Loose / fixed | A shove moves an unattached piece. A riveted one sends Nib the other way. | 15–22 → 104, 202 |
| Hollow | A cutaway shows room inside a shell. Filling adds mass without enlarging it. | 125 |
| Elastic | A squeezed spring pad regains its shape. Track rebound separately. | 181 |
| Plastic | A clay pad retains the dent after unloading. Use “keeps its shape after pressing” in a demonstration. | 182 |
| Brittle | A sharp hit cracks a ceramic tile before it bends. A slow push can move it intact. | 123 |
| Flexible | A reed bends under a gust. A thick rod holds its line. | 111 → 192 |
| Compressible | An air bladder loses volume under load. A liquid-filled bladder chiefly changes shape. | 163 |
| Adhesive | Resin carries a chip away when lifted. Rough stone leaves it behind. | 185 |
| Slippery / Rough | Compare sideways travel after the same glancing impact on polished stone and tufa. | 183 |
| Taut | Only the straightened rope bears the weight. Moving the load changes the taut side. | 47 → 167 |
| Magnetic | Iron responds across a gap. Copper carries current yet stays put. Stripes identify permanent magnets. White arrows repel them and copper ceilings attract iron. | 201 → 241 |
| Explosive | A stamped popper produces one brief impulse and leaves a torn wrapper. | 187 → 197 |
| Liquid | A scoop changes the free surface. An ice shelf may share the square. | 04 → 51 |
| Porous / Absorbent | Pores indicate capacity. A rising internal fill demonstrates uptake. | 11 → 61, 212 |
| Permeable | Water exits the far face. Blind pores retain water. A grate passes it with little storage. Specify the medium. | 131 → 164 |
| Capillary | A wick raises a wet edge above the source. A coarse drain cannot. | 29–38 → 133 |
| Soluble | A salt joint shrinks and enriches the adjacent solution. Show grains leaving the joint. | 71 → 127, 144, 150 |
| Buoyant | A free immersed piece rises in this fluid. Compare its mass with displaced fluid at full immersion. | 61 → 142 |
| Viscous | Equal slopes and volumes give a long trailing neck of pitch and a faster water front. | 111 → 126, 172 |
| Hydrophobic | Water beads and rolls off a waxed seed while its twin darkens. | 159 |
| Miscible | Fresh water blends with brine beneath a separate 2/8 oil layer. | 122 → 141 |
| Volatile | A shallow petrol film retreats until its pad closes. | 113 → 127, 168 |
| Hygroscopic | A dry suspended pad gains moisture from damp air without touching the pool. | 165 |
| Flammable | A char front travels along timber or rope. Wet fuel may need drying. | 01 → 46, 93 |
| Meltable | A pane runs and ice becomes water. Their products behave differently. | 02 → 06, 49 |
| Thermally conductive / Insulating | Compare travel of heat along iron and across a ceramic break. | 07 → 128 |
| Expansive | Spark strips expand two beats after filament contact and stay connected for the attempt. | 95 → 129 |
| Fusible | Two softened ends cool into one load-bearing seam. Simple melting need not make a bond. | 117 → 130, 149 |
| Electrically conductive / Insulating | A pulse crosses connected steel or copper and stops at striped mica. A Reef pad needs at least 2/8 water and 25% salt saturation. | 101 → 115, 134 |
| Charged / Chargeable | A store holds charge after disconnection. Chargeable describes available space. | 106 → 119, 145–150 |
| Pressurized / Refillable | A tank can supply air or accept more. A partly filled tank can do both. | 151 → 153, 158, 160 |
| Resistive | A marked filament visibly warms when current passes. Account for energy spent. | 128 |
| Piezoelectric | A quartz plate flashes under a changing load. A stationary weight cannot supply endless charge. | 169 |
| Photoconductive | A lit tile completes a path. Shade breaks it. | 194 |
| Polarised | A stripe shows which way a contact passes a pulse. Keep directional conduction distinct from magnetic poles. | 107 → 146, 198 |
| Transparent | A beam continues through a clear pane. | 121 → 193 |
| Reflective | A polished face sends a beam off at the matching angle. | 193 |
| Refractive | A visible bend at a shaped clear boundary moves a spot. | Hollow Cube study |
| Luminous | A powered lamp provides a visible light source. | 191 |
| Photosensitive | A shutter responds to illumination. Photoconduction is one possible response. | 194 |
| Absorptive | A dark plate warms in the beam while a mirror redirects it. Specify light absorption. | 196 |

### Changing state

| State | Evidence and dependency | First focus → reuse |
|---|---|---|
| Hot / Cold / Frozen | Stored heat, cooling and phase belong to one thermal story. Match Hot only above 0 thermal energy. Show ice fraction directly. Frost reverses Give and Take. Defer Cold and Frozen marks. | 03 → 51, 93 |
| Wet | A bead, a pool or bound water counts today. Test whether a tiny bead is legible. | 11 → 46, 64 |
| Saturated | Filled pores stop accepting water. Separately, a saturated solution cannot dissolve more solute. Label the two gauges distinctly. | 25 → 75, 144 |
| Charged | A store shows three lit bars until launch or withdrawal. A wire carrying a pulse need not store it. | 106 → 119, 145–150 |
| Burning | A moving flame front consumes fuel. Warm unlit wood is a counterexample. | 09 → 93 |
| Moving / Falling | Use velocity trails. Falling adds a downward trajectory under gravity. Avoid two marks unless separating them matters. | 15 → 174 |
| Spinning | A striped rotor shows angular motion even at a stationary centre. | 166 |
| Compressed | A shortened spring can be compressed even when motion stops. | 163 |
| Taut | Tension follows the load. Re-evaluate after a release. | 47 |
| Submerged / Floating | Show the waterline. A submerged sponge can still be rising. Floating describes support at the surface. | 61 → 125, 131, 142–143 |
| Cracked | A persistent fracture warns of the next impact. Brittle describes susceptibility before damage. | 123 |

### Combining properties

Try the same-object intersection in [02C](02c-physical-properties.md). Each additional mark should remove a plausible wrong target. Keep ordered Transfer endpoints distinct. Test the physical material even if its combination never becomes drawable.

| Familiar example | Readable combination | Counterexample to put beside it |
|---|---|---|
| Loaded raft | Heavy + Buoyant | A sinking granite slab |
| Copper jumper | Loose + electrically conductive | Fixed rail and mica sled |
| Loaded fuse cord | Flammable + Taut | Slack fuse and taut wire |
| Sponge | Porous + Elastic | Rigid pumice and rubber bulb |
| Filled vessel | Hollow + Wet | Damp solid and dry shell. Show fill separately since a wet exterior is sufficient for Wet. |
| Charged crystal | Brittle + Charged | An uncharged crystal and a sturdy store. Storage needs its own cue. |
| Iron counterweight | Magnetic + Heavy | Iron filings and granite |
| Lamp wick | Flammable + Capillary | Timber and ceramic wick |
| Salt support | Soluble + Heavy | Loose salt grains and fixed granite |
| Loaded spring | Elastic + Compressed | Relaxed spring and dented clay |
| Brine-soaked braid | Electrically conductive + Wet | Fresh wet braid and dry copper |
| Ice lens | Transparent + Meltable | Clear heat-resistant window and opaque meltable wax |
| Petrol film | Volatile + Flammable | Water and slow-burning timber |
| Flying cork | Loose + Moving | Resting cork and attached moving reed |

Retain mass, density, volume, temperature, velocity, friction, restitution, pore capacity, concentration, conductivity and response rates as simulation quantities. Prefer showing a consequence over adding a sign for each threshold. A new form earns a place only if its player-controlled action cannot be expressed with the five existing design questions.
