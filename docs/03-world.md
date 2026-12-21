# 03 · Nib and the physical world

[Design index](README.md) · [Next — The water cycle](03a-water.md)

## What the player can count on

### Form reserves

The [room](../lib/shaft.dart) sets the initial amount and maximum. Nib uses heat as Flame, cold as Frost, charge as Spark, air as Gale and magnetic pulses as Lodestone. Each form has a single reserve. Reaching zero or exceeding the maximum ends the attempt immediately, even between slots. The maximum itself is safe.

Give spends the quantity delivered. Take adds the quantity received, including any excess. Spark moves two units per capacitor pulse. A full vent or winding holds one unit. Flame recovers 0.6 per second and the other forms recover 0.02 per cast beat. Passive recovery stops at the starting amount. Only a successful Bind spends one unit and occupies a carry slot. A broken joint frees its slot without refunding the cost. Transfer bypasses the reserve.

### Materials and motion

Nib wants to leave, even during a cast. Matter takes time and energy to change. Equal inputs in the same situation produce equal results. If an effect is interrupted halfway, only the part that actually happened counts.

The body, reserve and cast values below use game units. The later build studies describe proposed extensions. They preserve relationships such as mass scaling and latent heat. They do not claim to reproduce the real temperatures or properties of the depicted materials.

## Thermal energy in the inspector

Use one game unit per unit of heat. A newly thawed cell of water is the reference at 0. Subtract the heat still needed to melt ice. A full square starts at −8. Half a square of ice under water reads −4. After the last ice melts the reading reaches 0, then increases as the water warms. Energy is per cell, so partial shelves contribute in proportion to their volume.

For solid ice subtract the cell's current melting threshold from its stored heat. In a liquid bed subtract eight times the current ice depth. Use the present phase because the cumulative fusion ledger depends on the starting material. Other materials keep their existing stored heat and thresholds. Fuel energy includes chemical reserves. The bed, vapour and heat exchanges have separate readings.

**Hot means thermal energy strictly above 0.** Test the exact reading on a present material before rounding. One quantum (1/1800 heat) above 0 qualifies. Neither ice at −4 nor newly thawed water at 0 is Hot. Available heat answers a different question. A specific material sign can recover heat absorbed by warming ice or release energy by freezing liquid. Chemical fuel, Nib’s reserve, bed heat and electrical charge do not by themselves make a material Hot.

**Transfer follows the player’s arrow.** It can move heat even between equally warm cells or from a cooler donor. For a full, unobstructed water square and an ice square, use Transfer Liquid → Meltable in either thermal form.

| Pulse | Source | Recipient |
|---|---|---|
| Before | Water at 0 | Ice at −8 |
| One | Half frozen at −4 | Half thawed at −4 |
| Two | Ice at −8 | Water at 0 |

The pair still totals −8 and Nib pays nothing. The two intermediate readings agree even though the donor retains a liquid surface and the recipient is still solid. Recheck both properties on each cast. A smaller delivery freezes proportionally less. Salinity, moving water, obstacles and available depth constrain freezing. Adjacent materials still exchange heat passively under their own contact rules. The glyph does not make cold water spontaneously freeze beside ice.

## Nib's body

| Quantity | Starting proposal | Consequence |
|---|---:|---|
| Collision radius | 0.25 cell | The flame can trail outside the core without changing what fits. |
| Planning clearance | 0.03 cell on each side | Seek gaps at least 0.56 cell wide. Physical contact still uses the actual core. |
| Empty mass | 1 mass unit | Added cargo increases inertia. |
| Cargo limit | 0.5 mass unit and 0.5 volume | Each scoop takes at most 0.25 volume. Either limit can stop a pickup. |
| Flame capacity | 24 in Kindling, 48 in Thin Glass, 48 in First Light, 64 in The Siphon | Taking heat over capacity ends the run immediately. |
| Flame recovery | 3 heat units every 5 seconds of simulation | Each live step restores heat up to the starting amount, before any glyph resolves. |
| Frost capacity | [Room specific](04o-campaign-order.md#frost) | Give and contact spend cold. Take restores it. |
| Propulsion limit | 2.25 force units | Empty Nib can change velocity by up to 2.25 cells per second each second under thrust alone. |
| Cruise speed | 1 cell per second | An external force or rebound can exceed this speed. |
| Rock restitution | 0.65 | A straight impact at speed 2 leaves at speed 1.3 before thrust and drag resume. |
| Casting reach | Ahead follows the route. Give and Take reach the first neighbour. Transfer arrows connect a source to a target in the next three cells or cross Nib between opposite neighbours. | Empty cells and walls count. Nib senses through walls. Transfer Ahead uses the same pairs as an arrow pointed along the current leg of travel. Nearby keeps all endpoints in Nib’s 3×3. |
| Flame Take | 4 heat per second per slot | Up to 0.8 per pass, shared across matching cells. Passive recovery is separate. |
| Give, Transfer and Frost Take | 20 heat units per second per glyph | Each slot can move up to 4 heat on each of five passes per second. |

Flame intensity follows the fraction of the room’s starting heat that remains. The [chamber renderer](../lib/chamber.dart) tints the same flame sprite continuously. Nib tucks in to pass a low water gap. Heat alone does not change the collision radius or reach. Zero heat extinguishes Flame Nib.

Record passive recovery separately from glyphs and environmental transfers. Pause and terminal outcomes stop recovery. Run the limit check before recovery can mask depletion.

## Motion and cargo

The [mechanics solver](../lib/mechanics.dart) accepts physical properties and geometry. Push and Pull change momentum by 1 along the line of action. Divide the impulse by each moving mass. Choose Loose for free objects, Heavy for heavy objects and fixed faces, or Loose or Heavy for either. A force acts on the whole object and its contents. A fixed wall transfers its share to the terrain. A loose block can be Heavy. A light slab can be too bulky to carry. Picking up matter mixes velocities by mass. Drop releases the load at the current velocity. See the [material key and delivery replay](04b-deepworks.md#material-key).

## The Thaw

A cell keeps its identity when its contents change. The [material simulation](../lib/materials.dart) works from edge contacts and physical coefficients. Diagonal neighbours can share a Nearby pulse but do not conduct, wick or spread fire.

- **Ice** absorbs 8 heat to become one cell of cold water. [Frost](04f-frozen-coast.md) can reverse the change in whole or partial cells at that same rate. The energy of fusion stays in the ledger. The new liquid shares a surface with adjoining beds. When a timber divider burns through between two pools, its empty square adds space to the joined bed.
- **Sponge** in [The Tide Caves](04h-tide-caves.md) starts loose and dry at ¼ mass. It draws up to ⅛ water per wet edge per beat and holds one measure. Each draw raises its mass by the amount removed from the pool. It becomes Heavy above ½ mass and sinks in deep water above one. Pick up can remove water from its pores.
- **Iron** starts with 0 or 28 heat, with room-specific partial charges in The Heat Thief, The Copper Tree, the Kilns and Frost. Its capacity is 28. An iron edge exchanges one quarter of the temperature difference per beat, twice the ordinary rate. Price outgoing exchanges at cooler edges first so a nearly full recipient can accept heat as it loses some to its neighbours.
- **Rope** ignites at 4 heat and burns in eight batches. **Moss** ignites at 8 after drying and burns in twelve batches. Each sends up to 70% of its 24 chemical heat to intact fuel on shared edges, split between recipients. A neighbour ignited by a batch starts burning in the next batch, regardless of the order of the cells. Smoke and ash carry the balance. Ordinary timber keeps its original burn behaviour.
- A moss cell holds one measure of water. Each touching water cell can supply up to one sixteenth of a measure per beat. Drying costs 20 heat per measure. The Firebreak starts with 0.4 in its moss, so the first 8 heat dry it.

Nib’s sprite and inspection target share a centre. When crossing a pool the flame tucks into the visible gap. An opening beside Nib can require lining up with a different shaft before turning.

## Support and falling

**Gravity is the default for every material.** Each step lasts 1/120 second. In air a loose cell accelerates downward at 4 cells/s² up to 3 cells/s. A wall beside a loose item cannot hold it up. A visible socket or overhead rope connection can support an intact joint. A bed, another body or Nib can stop a fall by contact. Once that support moves away the fall resumes. The same calculation runs during Wait and the exit animation.

A submerged block displaces water in proportion to its immersed volume. Buoyancy opposes gravity, and drag damps the motion. Cork floats partly submerged and granite sinks. A solid ice square stays attached while it has a chain of shared faces to the glacier or a fixed support. Cutting the last link lets it rise through water or fall in air. A partial shelf stays in its [water bed](03a-water.md#swimming-under-the-ice). Water in pores adds weight. Water and lava fall when their bed disappears. Liquid drops, slag, ash and condensate share the downward acceleration, with different speed limits for drag. Hot vapour and smoke still rise.

Nib’s flame supports its own mass. Carried weight uses some of the available thrust. A falling portion brings downward momentum aboard, and releasing it lets Nib accelerate more freely. The released load keeps both velocity components. An upward impulse can lift it before gravity brings it down again.

### Physical properties

The engine [queries physical properties](../lib/properties.dart) from the current state. Heat glyphs match Flammable, Liquid, Meltable and Hot. Push, Pull and Pick up require an explicit target. Pick up always targets Loose. Wet and the physical properties below can coexist with them. A cell can lose one property and gain another during the same beat.

| Property | Where it applies | What the engine checks |
|---|---|---|
| Liquid | Water, brine, molten lava and mobile liquid drops | A glyph needs a cell to act on. Free drops and runoff can spill and exchange heat by contact. |
| Flammable | Timber, rope, moss, cork, braid, rush, wick, natural sponge, flax, resin, pitch and charcoal | A fully folded rush has no exposed fibre face. Bound water takes heat to dry. Pitch melts first. |
| Electrically conductive | Iron, copper, charcoal, brine, brine in pores and conducting circuit parts | Dissolved salt needs liquid water. Conducting charge through a circuit still needs Spark and a connected path. |
| Loose | Unattached solids, released loads and liquids | A free solid can also be Heavy. Stored liquid is a [separate part](03c-library.md#a-wet-object-and-its-contents) of its host. |
| Porous | Any solid with pore space, including flammable moss | Capacity is positive. A wet film alone adds no pores. |
| Wet | Moist air, surface films, free and retained water | The current moisture is positive. |
| Saturated | Porous solids | Retained water fills the pores. Removing water clears this state immediately. |
| Soluble | Solids with soluble binder | Some binder remains. Water can remove it on contact, at the material’s solubility rate. |
| Solution saturated | Water in pools, pores, cargo or drops | The dissolved material has used up all the liquid’s capacity. Even half-full pores can hold a saturated solution. |
| Absorbent | Porous material able to draw from pools | The material is in place and its absorption rate is positive. Full pores pause uptake. |
| Capillary | Porous solids with connected fibres | A positive capillary rate lets retained water pass to adjacent pores. |
| Thermally conductive | Thermal cells in place | An ordinary shared edge uses the larger conductivity. Ordinary cells use 1, iron 2 and copper 4. Water touching ice follows the phase rule below. |
| Needs attachment | Socketed solids, rope and fixed thermal stores | A chain of fitted joints leads to rock or the boundary. Iron and copper need a rock face or a mounting on a side or bottom boundary. The iron in The Last Degree sits on the left boundary. Resin fits into a socket. Moss, wick and flax rest on a surface. |
| Needs ceiling | Intact rope | A chain of adjoining rope cells reaches an overhead anchor. A side wall or diagonal contact cannot hold a strand. |
| Retains liquid | Solid timber, panes, ice and fixed iron | A closed side can form the end of a pool. Rope and low porous moss leave an opening. Stone and the outer boundary also close a side. |
| Spillable | Molten lava, water, liquid condensate and mobile molten glass | A reservoir needs a bed and both ends closed up to its surface. Mobile drops and runoff use their own motion checks. |
| Supports deposits | Intact ice and glass, iron and the top of a lava column | Ash and drained glass land on the first supporting face, including stone. A deposit occupies the open cell immediately above it. |

**Dissolving a solid.** In [The Saltworks](04i-saltworks.md), one measure of fresh water can dissolve one measure of binder. Each beat, multiply the solid’s solubility by the fraction of capacity still available. Each wet face and the water inside the pores can contribute. Drops on the same face share one uptake rate, weighted by their remaining capacity. Round down to a water quantum, with a minimum of one while capacity remains. Uptake stops when either the binder or the capacity runs out. Losing the last binder removes the support and releases its pore water.

**Material assumptions.** [Cooling lava](https://pubs.usgs.gov/pp/1801/downloads/pp1801_Chap9_Cashman.pdf#page=10) becomes more viscous and can develop a crystal framework that resists flow. Real flow depends on composition, cooling history and slope. Glyph represents that range with one material. At or below 15% of a parcel’s heat capacity it becomes solid rock. It can still be Hot, conduct heat and fall without support. Reheating above the cutoff restores Liquid and Spillable. The game represents [conductivity from dissolved ions](https://www.usgs.gov/water-science-school/science/conductivity-electrical-conductance-and-water) by testing for dissolved salt. Fresh water is the zero-salt idealisation. Porous means accessible storage on the timescale of a room. The closed cells of solid cork give it buoyancy. The gaps in cork braid take up water.

**Following the salt.** Touching pools mix in proportion to their water volumes each beat. Scooping, pouring, wicking and dripping carry the same share of dissolved material as water. Freezing and evaporation leave it behind. Any excess stays as residue until more water arrives. Only water beyond the amount required to hold the solute can freeze. Heat glyphs still see Liquid in both fresh and salty water.

**From a pool to a solid.** Each beat, each shared edge draws at most the solid’s absorption rate, the available water and the remaining pore space. Current porous materials default to 1/16 measure per edge. Zero disables that draw. The drawn water takes its share of the pool’s sensible heat into the solid, as a scoop would. Retained water shares its host’s temperature, so passing it along a wick, picking it up or letting it seep out moves no heat. Dropped water can still fill open pores directly. A glyph picking up retained water frees space for the next beat.

Water from a pool or a dropped scoop warms the host up to its dry heat limit. Heat beyond that limit dries the fibres. The plume carries away the heat spent drying them and any surplus. Dry fuel at its limit ignites and stops taking up water.

**Between solids.** Before the pool draw, a capillary solid passes stored water across each shared edge up to its own rate. Two capillary neighbours exchange up to half the difference in their stored water. Each donor spends only water present at the start of this step. A lamp wick passes up to 1/32 measure per edge. Moss stores water and draws from pools without passing it along.

When ice thaws it loses Needs attachment, Retains liquid and Supports deposits. The water becomes Spillable, Loose and Liquid while it remains. The old support releases its ash on that step. A dry bed retains no free water. A film can still make a rigid surface Wet.

**Spillable** describes molten lava, free water including thawed ice, liquid condensate and mobile molten glass. It is a physical property in the inspector. It adds no heat target. Dry beds, frozen ice, water held inside fibres and vapour have no free liquid to spill.

A flat pool needs a bed and two closed ends. The [submerged rooms](03a-water.md#swimming-under-the-ice) use the edges of the playable area as the boundary of the water volume. The [container layout](../lib/containment.dart) uses the cave boundary, solid banks and adjacent cells of the same reservoir. It builds stone only at exposed ends, rooted in the floor or in the wall below. A shallow trough has a lower rim sized for the water that can reach it after thawing. The simulation and artwork share those faces. A dry trough beside removable sand keeps a low rim for half a load, including in The Rain Room. The engine reports the row, column and open side of an uncontained liquid. The room rejects an unsafe starting layout. A burned bank can open the next supported square to the pool. An intact retaining wall keeps the two surfaces separate. Nib needs 0.56 square above the rim to plan a crossing. A Push or Pull can send Nib against the same stone face. When beds join, steam already released by each cell still counts against its remaining water.

**Warm water melts touching ice.** Each beat the water can supply one eighth of its usable heat per square across a fully wet edge. A partly submerged side receives the same fraction as its wet height. A gap beneath ice breaks contact with water below it. Water loses exactly what the ice absorbs, up to the remaining cost of fusion. While ice melts, its contact temperature stays at 0. Its thermal energy rises from a negative value to 0. The absorbed heat cannot warm another cell.

**Hot slag melts ice on contact.** The falling pane and its runoff share one heat reserve. Once a sheet or a drop rests on an ice face, the slag transfers one eighth of the heat difference per beat, capped at the remaining cost of fusion. Several drops on the same face count as one contact. Heat returned to Nib and heat given to ice both reduce the reserve. A cold drop or glass passing above the ice contributes nothing.

**Hot slag heats water.** A sheet or its drops can give up more heat once they enter the pool, including water that just thawed. The slag loses exactly what the water gains. A cold water cell needs 4 heat before it boils. Each additional unit can turn one sixteenth of a cell into steam. A cooler sheet may only warm the pool. The inspector shows how much heat went to Nib, ice and water.

**Ash rests on ice and glass.** Falling grains collect in the square above the intact surface. If the support moves, thaws or detaches, the same grains drop to the next support with their remaining mass and energy. Low moss has a stone rim on the water side. The fibres still wick water through the base.

**Lateral flow.** Each beat, supported free water, brine and molten lava can spread one square through open sides. Banks and corners block the path. A new water bed includes open space below the breach. The basin fills low rows first and carries heat and salt with the water. A dry water bed stays reserved for returning drops. The sea uses its existing connected volume.

A full, hot lava cell divides its capacity equally between itself and its open sides. Cooling reduces each outgoing share linearly to zero at the cutoff. Each new parcel takes its proportional heat, rounded down to whole quanta. Shares smaller than 1/16 of a full square stay with the parent. Lava occupies a whole collision cell even when shallow. This is a cell model with discrete advances, without pressure or a continuous current.

**Lava falls without a bed.** Check the square directly underneath each lava cell. A ceiling, side wall or diagonal contact cannot hold it up. In a stack, the lowest cell needs a bed. If the bed burns away or melts and leaves open space, the entire column descends, lowest cell first. A ledge can catch one column while its neighbour continues to fall.

**Connected materials.** Group faces that touch and split the group when contact breaks. A corner alone carries nothing. After heat exchange and after each cast, connected molten lava shares its remaining heat in proportion to each square’s full capacity. A glyph still needs an in-range target. A separated square carries its share as it falls.

An unbroken run of timber carries support back to an anchor. Lit wood stays connected until its last fuel burns away. Losing a link can drop a whole unsupported section. Heat and fire still spread one contact at a time. A distant beam can stay cool.

Each cell keeps its identity in motion. Update collisions, routes, sight lines and thermal contacts at its new position. A moving cell can only supply a glyph while it is within the glyph’s range. Iron remains fixed. Lava columns can fall independently. They share heat while their faces touch.

Rock must connect to the surrounding cave. A socket in the ceiling grips the top of each anchored rope. Bolted plates overlap the supporting faces of rigid fixtures. Fused ice forms a continuous sheet. It bonds directly to stone along its frozen edge. A loose shard or a partly melted shelf shows the gap where contact ends. The visible fixing follows live support and disappears when the piece breaks free. A rope needs an unbroken chain of edge-connected fibres to a fixing in the ceiling. A side wall cannot hold it up. Rigid materials can rest on a bed or span an opening from a wall. The [support check](../lib/suspension.dart) runs again when fuel burns through or a solid melts. If a piece loses its last support, gravity and buoyancy determine its motion. Nib can move out from underneath it. The piece keeps its mass and heat as it moves. At its new position it can block a path and exchange heat with new neighbours.

In Three Chimneys two ribs of rock descend from the roof. The left rib anchors the rope and both ribs hold the glass. Each shaft leads to its own opening at the top. Fire can travel from the rope to the timber without releasing the glass. Nib starts in the right chimney. The iron at the lower end of the right rib is within reach on the approach to the ice. Thawing the ice connects the three chimneys across a shallow bed. The left fuse only comes within reach after Nib crosses that bed.

## Finding the exit

The [navigator](../lib/navigation.dart) searches for a route to the exit using the geometry and current clearance. Each newly passable obstruction triggers a new search, including openings off the previous path. The navigation model has to solve the U-shaped Siphon. A straight attraction to the exit would pin Nib against the ceiling of the starting chamber.

1. Trace the reachable corridors using the authored collision shapes expanded by Nib's clearance. Rock, iron and the current positions of lava block passage. The original shafts use upper spans. Explicit edge openings can face up, down, left or right. The entire core must cross one opening.
2. Prefer a currently open route. Among open routes choose the shortest travel distance. If none exists, consider a second map where a removable obstruction can be approached as a potential passage. Rank those paths by fewest obstructions, then distance. A connected pool counts as one obstruction however many squares it floods. Never assume Nib understands the program or can pay the cost.
3. Aim for the next visible bend along that route. With a blocked route, seek the near face of the first obstruction. Re-evaluate when a passage opens, closes or Nib is displaced into another corridor. A fixed search order settles equal routes, so the same room state always gives the same route.
4. If no potential route exists, continue seeking the closest reachable approach to the exit. Treat this situation at room start as an authoring error.
5. Keep the intent distinct from the velocity. Nib's eyes face the next bend, its trail follows actual movement. Preview the next bend and the obstruction on inspection.

Flame Nib needs a continuous gap above a liquid sill. Frost Nib can swim through water. Measure the gap from the top of any submerged ice shelf and allow at least 0.56 cell for horizontal travel. Even a thin shelf blocks passage through its base. Never choose a path that squeezes Nib through diagonal corners. Check clearance across cell boundaries, including the actual corners of a bend.

### Steering and collision

If the first barrier is impossible to open, report the obstruction before motion starts. With a heating glyph, preserve the casting gap. Thrust seeks the desired cruise velocity with bounded force. Nib hovers against gravity when unburdened. Cargo adds mass and downward weight. Currents apply external forces. Movement continues during transfers. Do not snap position or velocity to the route after a collision.

Resolve the normal component of an incoming velocity against the surface, reverse and scale it by restitution, and preserve the tangential component apart from friction. A glancing collision slides. A forceful impact rebounds. At very low inward speeds suppress repeated tiny bounces and let thrust press against the surface. Contact stays eligible for glyphs.

As Nib approaches the timber or glass gate, limit upward speed by the remaining braking distance. Leave 0.82 cell between the centre and the lower face until the gate clears. This leaves the whole flame visible and allows falling ash to push Nib away. With an empty slot in First Light, Nib stays at the start. When a side block falls away, Nib crosses to the opening before ascending. In The Siphon, Nib waits at the pool until there is 0.56 cell of clearance under the pillar.

Touch alone does not displace an intact block. Push or Pull can move a free block. Loose grains and mobile fractions can part around the core. Nib's impact changes Nib's motion. A detached block can still fall under its own weight, a released support or a current strong enough to move it. Ordinary propulsion cannot break rock. A sufficiently fragile pane may fracture from impact in a later experiment, after the base rebound has proved readable.

## Matter and its descriptions

Store quantities on each instance. A material definition supplies the initial coefficients. Derive the words a glyph sees from the current state.

| Instance | Important quantities | A possible change of meaning |
|---|---|---|
| Timber | Fuel, bound moisture, temperature, strength | Damp fuel dries, ignites, chars, loses support and becomes ash. |
| Moss | Pore volume, retained water, fuel | Removing water makes the same porous surface dry and easier to ignite. |
| Flax | Pore volume, absorption rate, capillary rate, fuel | A scoop frees pore space. A pool in contact can refill it until the pool runs dry. |
| Resin | Ignition heat, fuel, remaining batches | The knot heats a neighbour over several beats. A transfer can cool that neighbour enough to keep it intact. |
| Dripstone | Pore capacity ¾, initial water ¾, seep 1/16 per beat | The stone can release up to twelve drops from its initial supply. Ice below can seal it. Scooping directly from the pores reduces the remaining supply. |
| Charcoal | Ignition 4, chemical heat 32, 48 batches, 2.5% residue | It ignites for half the heat of resin and burns for 2.4 seconds. Touching fuel can ignite before the charcoal loses its last support. |
| Pool | Liquid mass, energy, occupied volume | Warm water boils, loses liquid mass and leaves vapour. |
| Glass | Thermal energy, strength, viscosity | A brittle solid softens, loses support and falls as a viscous liquid. |
| Geothermal seam | Stored energy, accessible face, conductivity | A hot source cools as Nib draws from it. A vent exposes a face of the same reservoir. |
| Stone | Geometry, mass, heat capacity | It can be warm and solid at once. Permanent cavern walls remain fixed. |
| Air and vapour | Mass, temperature, velocity, available space | A rising plume can carry energy and momentum out of a passage. |
| Nib and cargo | Core energy, payload mass, payload energy, velocity | A chilled Nib can still carry a warm drop. Those are separate stores. |

Free water is Wet, Loose and Liquid. A wet host and its liquid have separate properties. A fixed host stays fixed when Pick up draws the loose portion from it. A hot liquid might be molten glass. A transparent pane blocks movement and radiant warmth. Glyphs can sense through it. A warmed pane can be Hot, Wet and Meltable together. Released slag remains Hot while it carries heat. Only material cells still in place can supply a glyph.

Use the [existing state artwork](../concepts/sprites/states.json) as a visual vocabulary. The presence of a rusted iron sprite, for example, does not introduce corrosion into the planned rooms.

## Heat accounting

For a material of mass *m*, heat capacity per unit mass *c* and temperature change *ΔT*, the heat required is *m × c × ΔT*. On reaching a change of phase, spend *m × L* for the transition, where *L* is the latent energy per unit mass. Permit partial conversion. A full pulse can finish warming and spend the remainder on a phase change. Preserve any excess in the correct recipient or leave it with the source when the transfer ends.

| Standard sample | Initial state and proposed cost | Consequence |
|---|---|---|
| Dry timber block | 12 heat to ignition | Three full pulses ignite an isolated block. Its own fuel sustains the burn. |
| One standard water cell | 4 heat to boiling, then 16 to evaporate its mass of 1 | A preheated cell already at boiling takes 16. Two cold cells take 40 for complete removal. |
| One thin glass pane | 24 to soften, then 8 to lose support | Eight full pulses release an isolated pane. A double-mass version costs 64. |
| A quarter measure of bound water | 1 to boiling, then 4 to evaporate | Drying it costs 5 before the dry host can ignite. |

These are reference fixtures. Fully mixed pools warm throughout before boiling. A three-cell cold pool costs 12 to bring to boiling, then 16 per unit evaporated. To leave one unit spread across the three cells costs **44**. The remaining unit is hot. The energy invested in warming it still exists.

### Where the energy goes

- Each transfer debits the donor and credits the receiver by the same amount. Limit by rate, elapsed time, available source energy and recipient capacity. Use fractional amounts internally. Split the available pulse before applying cell limits. Allocate any remaining quanta in stable cell order. Keeping a spare quantum on every split let Nib survive a cast that should have exhausted the core.
- [Conduction](../lib/conduction.dart) runs before each 200 ms glyph beat. Every shared edge between active material cells conducts heat, even between unlike materials. Ice reaches 0 thermal energy when it turns to water. It absorbs heat until it thaws and never passes it on. A corner, an empty space or fixed rock breaks contact. The current model gives each square the same heat capacity. The temperature above ambient is the sensible heat per occupied square. Steam carries away latent heat, so its energy is unavailable to neighbours.
- Each contact proposes an eighth of the temperature difference from the same snapshot. Bound the transfer by the receiving capacity and by the amount that would equalise both sides, accounting for other transfers already reserved. Small imbalances resolve one quantum at a time. When the remaining imbalance cannot move a quantum without reversing the gradient, the exchange stops. A quantum is 1/1800 heat.
- Ignition commits the timber’s heat to the burn. A detached pane leaves its fixed contacts. In First Light the timber takes 1.2 seconds from ignition to loss of support. Track [energy carried by smoke and ash](03b-materials.md).
- Smoke rises from exposed faces and drifts under ledges towards an opening. Enclosed fuel holds smoke until a face opens. Trapped smoke keeps its mass and heat in the chamber. Only smoke that leaves through an outlet counts towards the exported totals.
- Vapour carries sensible and latent energy. Condensation can return that energy once. Use a closed water inventory for the trial basins. A later open outlet must record any escaping mass and energy explicitly. A geothermal vent is a thermal connection to the seam.
- A spell can move heat against a temperature gradient. Its magic supplies the direction. It cannot multiply the transferred quantity. Nib's innate propulsion is also an external input to the motion model.

## Water, steam and glass

**The Siphon** has two connected 30-heat lava sources and three water cells in one pool. Each water cell needs 4 heat to warm up and another 16 to evaporate. At release only the two reservoirs are Hot. A warm cell of any material also qualifies while it has sensible heat and remains in place. The three water cells record heat separately. They share a surface, so evaporation at one cell lowers the water in all three. The [phase model](../lib/phases.dart) carries vapour up the open shafts. Vapour releases its latent heat on condensation. Falling beads raise the surface across the connected pool. Warm supports slow condensation. A dry bed holds residual sensible heat separately. Only the fraction covered by refilling the pool returns to the water.

Give to Meltable spends Nib’s own heat. At 32 heat a pane detaches with 40% of its mass molten. It falls under gravity. Contact transfers downward momentum according to the mass ratio. The coating returns up to 3 heat per second to Nib from the heat stored above the softening threshold. The remaining heat continues to melt the interior. On every step the core's thrust accelerates both Nib and the remaining coating. Gravity pulls the coating towards its falling speed. Drained mass stops weighing on Nib immediately. Nib slows, turns and rises again as runoff settles on the next support.

**Proposed Build 3** would deliver the [complete water cycle](03a-water.md) in a small room. Resolve connected water levels, local vapour transport, condensation, pooling on surfaces, falling droplets and heat exchange with Nib together. Flame Nib avoids bulk liquid and seeks a dry gap. A returning pool can wet Nib or close the way. Water and the heat it carries remain accounted for throughout.

**Proposed Build 4** would reuse that cycle in the U-bend. Water can refill behind Nib and cool runoff can consume the reserve needed at the exit. A sloping lip guides molten glass into a catch pocket beside the passage. Track the mass there.

**Proposed Build 5** would add mechanical coupling between the existing gas flow and Nib. Use the local velocity and density of the plume, including how it loses vapour to condensation. A transfer of momentum takes a finite impulse from moving matter and gives the same vector to Nib. Cap it before the donor reverses or the transfer creates kinetic energy. Keep ambient current forces separate from a deliberate borrowed impulse. Test flow in an open shaft before testing a bend.

Give and Take with Ahead stop when the obstruction clears. Conduction can still warm the neighbouring pane. A Nearby glyph can continue to affect matching neighbours during the crossing. The same 24 and 32 heat thresholds govern softening and release throughout.

Released glass carries its heat and falls under gravity. Show its softening and the direction of the hanging drop before release. A direct hit can drag Nib down as the material wraps and drains. A rigid mass compressing Nib against a hard surface can crush it. Enough sideways displacement before release clears the footprint. The simulation must permit the miss without a tap or hidden evasion behaviour.

**The Deepworks** introduces carried water and porous solids. Water keeps its mass and energy when taken, transported and deposited. Split a partial load proportionally. Momentum mixes on pickup and the released mass initially shares Nib's velocity. Water keeps its stored heat in transit. Drop always releases it. The surface it reaches determines whether it collects in a bed, enters pores or rests as a bead.

## Clocks and ordering

| Process | Playable cadence | Work |
|---|---:|---|
| Motion and contacts | 120 steps/s | Continuous bodies, collisions and forces |
| Burning | Every 6 motion steps, 20/s | Advance lit timber and release ash and smoke |
| Heat and glyph decision | Every 24 motion steps, 5/s | Wick and drain, conduct heat, mix lava, warm condensate, run the program if due, then resolve Frost contact |
| Presentation | Each display frame | Interpolate poses, trails, light and sound from confirmed events |

The [engine](../lib/engine.dart) starts at step zero. Move Nib, particles and fluids each step, then credit Flame Nib’s recovery up to capacity. Resolve any burn due and replan if the way opened. The first glyph decision is at step 24, 200 ms after release. Heat exchanged along shared edges and heat spent drying condensate are already reflected when that scan begins. After the glyphs, resolve Frost Nib’s contact with the water even during Wait. Check Flame extinction, then escape, then whether the room has stalled or repeated.

Flame Take moves up to 0.8 heat per pass. Other thermal glyphs move up to 4. A later continuous link that lasts 12 of 24 steps would transfer at most 2 heat. A transfer cannot overdraw while waiting for a material update. Reserve only the unmet amount to the next terminal state, such as ignition. Do not let a long rendered frame add an extra cast or swallow a collision.

## Checks before balancing levels

Compare equal amounts heated together and separately. Verify the mixed pool calculation. Repeat a straight bounce, a glancing bounce and a resting contact with every presentation speed. Check that cargo doubles neither water nor energy across pickup and deposit. Compare an entire replay across different display rates. If a resource budget balances only at a particular frame rate, fix the clock before changing the room.

## Charge and conducting paths

In [Spark](04j-spark-trials.md), a pulse advances one shared edge per beat. It keeps its original route. A broken next edge loses the pulse. The glyphs act before the next launch, so Take can recover a stored charge while a moving pulse is out of reach. The [Drowned Exchange](04s-drowned-exchange.md) includes rooms with a second store.

## Compressed air

In [The Seed Vault](04t-seed-vault.md), an open vent consumes a full tank in three seconds. The updraft acts on Nib and the first exposed solid. The same force lifts a dry seed and leaves a soaked seed grounded. A scoop moves water from the seed to Nib, changing both masses. A capped tank stores its air until a glyph moves it.

## Magnetic pulses

Gale and Lodestone fixtures have a physical support. A tank, vent, winding, bank, switch, dripstone or braid fastens to the surrounding rock or to an anchored device. A pickup fastens sideways so a magnet can pass through its cell. The [mount check](../test/fixture_test.dart) traces supports back to the boundary in every starting room. Loose pieces still fall under gravity.

In [Lodestone](04x-lodestone.md), a battery holds its pulse until used. A full winding runs for three seconds. A white arrow repels a striped magnet. A powered copper ceiling attracts iron and Nib. Removing water changes the magnet’s mass. A pickup fires once when a magnet passes in the indicated direction and reduces its vertical speed to 55% of the incoming speed.
