# 02B · Vocabulary review, rooms 01–120

This study predates the expanded material matches. See the [earlier glyph audit](04p-glyph-audit.md) for replay results and the [campaign order](04o-campaign-order.md) for play numbers.

**Baseline before the 120-room update.** See [previous scores and implemented changes](04n-room-scores.md) for the expanded route set, new combinations and retuned rooms. Earlier test counts below refer to the previous campaign.

[Glyph rules](02-glyphs.md) · [Room book](04-dungeons.md) · [Star goals](04c-stars.md) · [Repeat the comparisons](../tool/vocabulary_review.dart)

**Design review · 17 December 2026 · Thunder Reeds working tree.** Every room has at least one verified escape. The main vocabulary problem is that a player can reuse a small number of instructions across very different materials. Start with what those instructions actually select. All changes below are proposals.

**Later decision.** [The progression review](04m-progression.md) keeps Frost’s exchange reversal and defers the Frozen mark suggested below. Use [the property register](03d-register.md) for current priorities.

## Recommended changes

1. **Teach Take in First Light (03).** None of the 103 Flame campaign reference runs used Take. The separate [mastery goal in 50](04c-stars.md) already rewards it. At the current rate of 4 heat per second, use three Take Liquid Nearby slots followed by Give Flammable Ahead in 03. Show the two paths side by side in a replay lesson. Keep Kindling and Thin Glass at one slot each.
2. **Test a changing state in Frost.** In 39 of 50 rooms at least one two-slot strip escaped with Give Liquid followed by Take Meltable Ahead. The only variable was the first reach. Just **Give Liquid left, Take Meltable Ahead** worked in 22 rooms. The best place to test Frozen is 58, where a shelf and a fully frozen square have different consequences. First compare it with Meltable in 06 and 49, where glass also melts.
3. **Give Spark a real withdrawal decision.** The [circuit](../lib/spark.dart) now lets Nib take a stored charge before automatic launch. Each [Spark grid](../lib/room_catalog.dart) starts with one charged capacitor. The Quiet Beat and several Exchange rooms also have an empty reserve. Nib starts with space for one more charge. The initial supply is unchanged. [Tests](../test/spark_test.dart) check withdrawal and reach in 102. In [106](04j-spark-trials.md), Take defers the second launch until the route changes. Removing Take loses the pulse. A travelling or spent pulse cannot be withdrawn.
4. **Retune False Twin (115) before drawing an electrical mark.** The loose insulator can be ignored with the same program used in 111. Put both loose bodies in competition for one reach, then swap their order. Compare directional Push, Push Nearby and Heavy before offering an electrical filter. Keep the single-slot Heavy solution in 107 as a regression check.
5. **Revisit Round Again (118).** The shaft turns back above the first shutter. The reference strip can set both feeds early. To make the return matter, the second pass should encounter a changed contact and require a second decision.

## What the tests show

| Form | Rooms | Reference runs | First strip with all reaches set to Nearby | Still running at 180 seconds |
|---|---:|---:|---:|---:|
| Flame | 50 | 103 | 19 escapes | 1 |
| Frost | 50 | 105 | 1 escape | 5 |
| Spark | 20 | 20 | 16 escapes | 0 |

**Interpretation.** Frost often repeats the same verbs and properties while relying on precise aim. Spark often preserves an escape when the aim is broadened. Nearby still respects distance and obstacle rules, and can change who gets a share of a pulse. This comparison alone cannot establish that a room is easy. It also does not check that the new route earned the same stars.

- **Flame (historical, before the Take rate change).** For each Hot-source Transfer with a spare slot, replace just that slot with Take Hot Nearby followed by Give to the original recipient with its original reach. Of 35 substitutions, 19 escaped, 11 extinguished Nib and 5 stalled. Successes occurred in 03–09, 11, 12, 14, 45 and 47. Source reach, storage limits, timing and repeated casts can all change. A two-slot exchange is not equivalent to direct Transfer.
- **Frost.** Ten choices for Give × 50 rooms yielded 116 escapes in 500 attempts. Fourteen runs were unresolved at 180 simulated seconds. No win in this family was observed in 55, 62, 66, 75, 77, 86, 91, 92, 94, 96 or 98. Two runs in 96 timed out. The separate reference traces also show that 39 rooms used just Give Liquid and Take Meltable for their successful thermal casts. These are different sets of rooms. For example, 62 uses that thermal pair alongside physical actions and resisted all ten two-slot variants. Push, Pull, cargo and waits were allowed in the references.
- **Spark.** Each room received every distinct [Spark reference strip](../test/star_programs.dart) that fit. There were 19 distinct strips, 14 of which fit the two four-slot rooms. That gives 370 runs and 61 escapes. The suite includes each room’s own strip. A single winner in this sample does not prove uniqueness. In particular, 120 also accepts Push right, Wait 1, Push left, Give Nearby.
- **111 versus 115.** Both accepted exactly the same eight of the 19 reference strips. A second comparison used Push or Pull left, right, Nearby or Heavy Nearby, plus Wait 1–3. That gives 11 single marks and 121 ordered pairs per room. At 15 simulated seconds, 111 had six escapes and 46 unfinished runs. Room 115 had ten escapes and 49 unfinished runs. All six early winners in 111 also escaped 115. Push Heavy Nearby alone escaped 115. The result is evidence of overlap, not a minimum solution length.

## Which concepts deserve marks?

A new mark earns a place if two legal targets share a reach, the player can see why only one qualifies, and the resulting choice matters again in a later room. Test a counterexample too. If a simpler reach or the action’s existing eligibility check always gives the same result, leave the distinction in the inspector.

| Concept | Physical reading and test | Recommendation |
|---|---|---|
| Hot and Cold | At the time of this study, Hot meant positive stored heat. The current test requires positive signed thermal energy. A Frost Take can warm timber enough to ignite it in 54 and 93. Calling every eligible recipient Cold would misdescribe those objects. | Keep Hot. Defer Cold until it has a measurable threshold and a distinct use. |
| Frozen and Meltable | Glass and ice both melt. A partial ice shelf still belongs to a liquid bed. [Frost’s exchange rules](../lib/frost.dart) distinguish stored heat from latent heat. | Trial Frozen on ice content, including partial beds. Preserve broad Meltable. Decide whether Take stops at the last ice before testing 58. |
| Wet and Porous | Water content changes. Pore capacity can persist after drying. A dry fibre may already be skipped by Pick up. | Compare 11, 39, 46, 63 and 85. Require a different legal target. Do not add both signs just because both facts are inspectable. |
| Heavy, Loose and buoyancy | A fixed wall resists motion through attachment. A heavy sponge can still float. [The Tide Caves](04h-tide-caves.md) put the carrying threshold at ½ and neutral buoyancy under full immersion at one unit for a sponge. | Preserve wall recoil. Trial explicit Loose in 17–18 and 62. Compare cork and granite in 68. Rising is a velocity, not a buoyancy test. |
| Salt and water | [Pore fullness and solution saturation](04i-saltworks.md) measure different capacities. A soaked body can still hold water capable of dissolving salt. | Label these “Pores full” and “Solution saturated”. Trial a concentration filter only with competing liquids. |
| Charge and conduction | A capacitor stores charge. Steel and a sliding contact can carry a pulse without storing one. | Give to a store with capacity. Take from a charged store. Keep these implicit if there is only one legal target. Never imply that every conductor stores charge. Use “Thermally conductive” and “Electrically conductive” in inspection. |
| Reed movement | A static hood blocks the scheduled gust. A shoe can touch both pads even if no path reaches a coil. | Show “Vent blocked” or the gust schedule, “Pads touching” or “Pads apart”, and “Both pads touching” for a bridge. Use “Shutter raised” for the gate. Avoid a generic Open mark. |

## Room-by-room findings

**Keep** preserves the existing distinction. **Clarify** changes feedback or teaching. **Trial** identifies a comparison to run before authorising new rules. **Review** flags an especially reusable solution or a missing decision. These are design judgments.

Each row shows the first [campaign reference strip](../test/campaign_test.dart) and the outcome of changing every aimed slot in it to Nearby, including Ahead. Standalone actions, order and timing stay fixed. The **Probe** column for Frost lists winning first reaches followed by Take Meltable Ahead. For Spark it counts winning reference strips. A question mark and number count unresolved probes. Flame has individual substitution results above.

**Reading the strips.** G gives, A takes and T transfers from the first property to the second. F means Flammable, M Meltable, L Liquid, H Hot and GC Spark Give to Chargeable. P pushes and L at the start pulls. In these historical strips use Loose in Spark and Loose or Heavy elsewhere, unless H selects Heavy. C picks up Loose, D drops and numbers wait that many beats. An arrow aims, · means Ahead and x means Nearby. Each space starts a new slot.


### Tutorials

| Room | First strip | Nearby | Probe | Assessment |
|---|---|---|---|---|
| 01 Kindling | `GF·` | escaped | — | **Keep** · One piece of timber teaches Give and the Flammable mark. Delay splits between types of fuel. |
| 02 Thin Glass | `GM·` | escaped | — | **Keep** · The same Give stroke now melts glass. Glass is the reason to keep Meltable distinct from Frozen. |
| 03 First Light | `THF·` | escaped | — | **Trial** · Teach Take with the existing lava. Three Take Liquid Nearby slots then Give Flammable Ahead escape at the current rate. Compare the reserve with the one-slot Transfer. |
| 04 The Siphon | `THL· GM·` | escaped | — | **Keep** · The two-step withdrawal and payment also worked here. Retain direct transfer so players can choose which store pays for boiling. |

### The Thaw

| Room | First strip | Nearby | Probe | Assessment |
|---|---|---|---|---|
| 05 The Frozen Sill | `THM· GL·` | extinguished | — | **Keep** · Ice becoming Liquid already changes which slot can fire next. Check that the inspector switches labels at thaw. |
| 06 The Other Diamond | `GM· GF·` | extinguished | — | **Trial** · First credible Frozen comparison. Both ice and glass melt. Check whether an ice-only filter gives away the spare-glass goal. |
| 07 The Foundry | `GF· THM·` | escaped | — | **Keep** · Iron can supply heat without burning. Track which object paid for the pane when testing any narrower Hot filter. |
| 08 Cold Shoulder | `THF· GM·` | escaped | — | **Keep** · Changing reach spares a different timber. Neither timber needs a dedicated mark. |
| 09 The Long Fuse | `GFx GFx GM·` | extinguished | — | **Keep** · Rope and timber share Flammable. Keep the player's choice between propagation and paying for glass. |
| 10 The Cistern | `GF· GM·` | stalled | — | **Keep** · Flooding depends on which divider burns. A Divider mark would encode the answer. |
| 11 The Thirsty Banks | `THL· GF·` | extinguished | — | **Trial** · Two moss banks differ in remaining capacity. Compare Wet with Porous before and after both banks contain water. |
| 12 The Firebreak | `THFx GF·` | extinguished | — | **Trial** · A wet firebreak and dry fuel give Wet a consequence. Check whether targeting damp fuel would bypass the drying sequence. |
| 13 The Heat Thief | `THM· GM·` | stalled | — | **Keep** · Splitting the first transfer stalled here. Use iron, water and the thaw to show why routing heat through Nib changes the outcome. |
| 14 Three Chimneys | `THMx TLM· GM· GF·` | escaped | — | **Keep** · Hot and Liquid can identify different donors. Retain both and check all three exits after any targeting change. |

### The Deepworks

| Room | First strip | Nearby | Probe | Assessment |
|---|---|---|---|---|
| 15 The Cork Lift | `P→` | escaped | — | **Keep** · One cork teaches Push. A Buoyant mark has no rival loose body to reject here. |
| 16 The Interval | `P← 2` | escaped | — | **Keep** · The repeated push needs an interval. Do not encode a favourable moment in a property. |
| 17 The Kickoff | `P→ 3` | loop | — | **Trial** · Compare a wall recoil with moving the cork. This is the earliest useful demonstration of explicit Loose versus a general push. |
| 18 The Drawbridge | `L↘` | loop | — | **Trial** · Use the no-wall star to test Loose. If the mark guarantees that star, keep the original reach challenge. |
| 19 The Elbow | `GM↓ 3 L↑` | extinguished | — | **Keep** · The ceiling provides braking recoil. Use Pull Heavy for a fixed surface, or Pull Loose or Heavy for either kind of contact. |
| 20 The Last Grain | `C←` | escaped | — | **Keep** · Teach the load limit with sand. Weight and the amount a scoop can carry are different questions. |
| 21 The Dry Span | `L→ 2 GMx` | loop | — | **Keep** · A rush and an ice barrier change on different clocks. Preserve the choice of when to pull. |
| 22 The Spillway | `C↙ 2 D` | loop | — | **Keep** · The destination needs water, but Drop releases cargo at Nib. A target on Drop would change the action. |
| 23 The Counterweight | `C→ P← 2 L← D GF↘` | escaped | — | **Keep** · The carried mass changes braking and landing. A Sand mark would skip the physical distinction. |
| 24 The Undercroft | `GMx 2 L↑` | escaped | — | **Keep** · Softening pitch lets granite move. Preserve the difference between acting on a support and moving its load. |
| 25 The Rain Room | `C↙ 2 D` | loop | — | **Trial** · Pumice, rush and pooled water make three useful moisture comparisons. Test whether Wet chooses a different legal scoop than Liquid. |
| 26 The Skating Hall | `Cx P← 2 D` | escaped | — | **Keep** · Sand changes the braking distance on polished stone. Surface friction belongs in inspection first. |
| 27 The Copper Tree | `GM↘` | escaped | — | **Trial** · Compare ice and pitch as Meltable targets. Separate thermal conduction in the copper from electrical conduction in Spark. |
| 28 The Cathedral | `GM↑` | extinguished | — | **Keep** · Four exits are the regression check for recoil and cargo. Reject a filter that collapses them into one repeating solution. |

### The Wickworks

| Room | First strip | Nearby | Probe | Assessment |
|---|---|---|---|---|
| 29 The Plug | `C↑ GF↑` | escaped | — | **Keep** · An intact braid holds water. First teach that Pick up can draw it from the material. |
| 30 The Leak | `C↙` | stalled | — | **Trial** · The comb and braid can both hold water. Check whether selecting Porous separates a stored supply from the pool. |
| 31 The Thaw Line | `GF↑` | escaped | — | **Keep** · Thawing the ice and burning the timber already choose different exits. Preserve both. |
| 32 The Drip | `C↓` | stalled | — | **Trial** · Picking up from a dripping source changes the next drop. Compare Wet with a dry but still porous source. |
| 33 The Shuttle | `C↙ P← 3 D P→ 3` | loop | — | **Keep** · The shuttle must move the same water twice. Preserve the timing of pickup, recoil and release. |
| 34 Over the Crest | `GM↓` | escaped | — | **Keep** · The wet front crosses the crest through a wick. Show the flow before offering a Capillary filter. |
| 35 The Wrong Bank | `C↑` | escaped | — | **Trial** · Test whether a wet-only scoop changes banks on a repeat. Reject it if the ordinary scoop skips the same dry cells. |
| 36 The Copper Fork | `GM↘` | extinguished | — | **Keep** · The two ice cells share phase. A Frozen mark cannot tell them apart. Retain the thermal fork. |
| 37 The Narrow Landing | `C↓ P← 1 D` | timeout | — | **Keep** · Support loss changes where the load lands. Attached describes the current support, not a different type of wick. |
| 38 The Conservatory | `C↑ GM↑` | escaped | — | **Trial** · Several carriers share a chamber. Compare a porous-only draw with ordinary pickup across all three exits. |

### The Kilns

| Room | First strip | Nearby | Probe | Assessment |
|---|---|---|---|---|
| 39 First Draw | `C← D` | loop | — | **Trial** · The flax refills between scoops. Check whether Porous excludes a competing pool while still allowing the fibre to refill. |
| 40 The Tap | `THM· THM· THF·` | stalled | — | **Keep** · All five tested splits extinguished Nib. Preserve the copper supply and the way heat passing through glass changes the next donor. |
| 41 The Hopper | `C← C↙ D` | loop | — | **Keep** · Granite drops and exposes the next sand pocket. The same location should work again. |
| 42 Low Tide | `C↘ D` | loop | — | **Keep** · The cork sinks while water is in flight. Motion alone cannot define buoyancy. |
| 43 The Pump | `C↙ P→ P→ 3 3 D` | loop | — | **Keep** · The same push reaches a different face on return. Make Drop and Push on the same beat a regression case. |
| 44 Return Flame | `GF↗ GF↗ TFF→` | extinguished | — | **Keep** · One beam can receive heat and later supply it. Preserve Flammable as both source and recipient. |
| 45 The Chimney | `GF↓ GF↓ THM·` | extinguished | — | **Keep** · The nearer donor changes from iron to timber. Hot must follow available heat rather than the appearance of fire. |
| 46 The Wet Fuse | `THM· THM· C→ D GF→` | stalled | — | **Trial** · Wet flax is also fuel. Test a moisture filter against both a burning route and a route that follows the fibre down. |
| 47 The Fork | `GF→ GF→ TFF↗ THF·` | extinguished | — | **Keep** · Two beams qualify as fuel. Direction determines which one pays. Preserve the upper-beam goal. |
| 48 The Dry Well | `GF↑ GF↑ THM· C← D` | extinguished | — | **Trial** · Moss, flax and rush compete for water. Check whether a new mark makes the water-preservation goal automatic. |
| 49 The Pendulum | `C↙ GMx P→ P→ 3 3 D THM·` | loop | — | **Keep** · One Meltable mark can reach ice and glass on different passes. Keep that broad option even if Frozen is added. |
| 50 Rekindling | `GF↓ GF↓ THM· C→ C↘ D THF· GF·` | extinguished | — | **Clarify** · The Take mastery goal already exists. Teach the action earlier and preserve the separate routes that spare or ignite resin. |

### The Frozen Coast

| Room | First strip | Nearby | Probe | Assessment |
|---|---|---|---|---|
| 51 First Rime | `GL↑ AM·` | stalled | ↑ ↙ ← ↖ x | **Clarify** · Explain the reversal here. Give removes heat from water and Take warms solid ice. Show both changes in the reserve. |
| 52 A Cold Spark | `GL↓ AM↑` | stalled | → ↘ ↓ | **Keep** · Spend all cold or preserve the inner shelf. A Cold mark would need a different donor in the same reach to earn a place. |
| 53 The Two Wells | `GL↙ GL↘ AM↑ AM↑` | stalled | ↓ ↙ | **Keep** · Both wells contain the same liquid. Aim and pulse count determine the two halves. |
| 54 A Foothold | `GL↑ GL← AF→ AF→ AM→ PH←` | stalled | ↙ ← ↖ | **Clarify** · Taking cold from timber can ignite it. Show the timber gaining heat and Nib regaining cold on the same beat. |
| 55 The Last Degree | `THMx GLx AM→ P←` | stalled | none | **Keep** · Transfer still moves heat between cells. Preserve the route that uses the iron and the alternative without Push. |
| 56 Let It Sink | `GLx AM→` | stalled | ↙ | **Trial** · Compare sinking granite with floating material in a later room. Heavy alone cannot predict sinking. |
| 57 Trading Places | `GL→ AM·` | stalled | ↑ → ↘ ↓ x | **Keep** · Changing the first freeze changes the exit. Check that a broad selector preserves that choice. |
| 58 The Short Pool | `GL← GL← GLx AM→ AM→` | stalled | ← ↖ | **Trial** · Strongest Frozen test. Compare Liquid over a partial shelf with a fully frozen bed and check which part Take thaws. |
| 59 Borrowed Fire | `GL← AM·` | escaped | ← ↖ x | **Keep** · An escape without Give uses transferred heat. Keep the difference between direct exchange and a bypass. |
| 60 Breakwater | `GL← GLx AM→ AM↑` | stalled | ↑ ↗ → ↘ ↓ ↙ ← ↖ | **Review** · Eight opening reaches work in the two-slot test. Check how many lead to different exits before tightening the lower passage. |

### The Tide Caves

| Room | First strip | Nearby | Probe | Assessment |
|---|---|---|---|---|
| 61 Buoyancy | `GL← AM·` | timeout | ↑ ↙ ← ↖ | **Clarify** · A sponge becomes Heavy before it sinks. Show mass and displacement separately at the threshold. |
| 62 Ballast | `GL↓ AM· PHx LH↗` | stalled | none | **Trial** · Compare an attached anchor with a loose heavy sponge. Test explicit Loose while retaining the four-square circuit. |
| 63 A Competing Supply | `GL← AM·` | stalled | ← | **Trial** · A rush and a sponge compete for water. Test Wet only if the same aim switches targets as one dries. |
| 64 Cross Current | `GL↑ AM·` | stalled | ↑ ↗ x | **Keep** · The sponge and cork share the current. Check which bank freezes on each exit route. |
| 65 Hot Spring | `GL→ AM←` | stalled | → x | **Keep** · Hot iron can reopen a frozen route. Keep the refreeze goal dependent on heat flow. |
| 66 Slipstream | `GL← AM· Cx` | stalled | none | **Keep** · Cargo and a Heavy pull are separate ways around the sponge. Do not let one filter erase the tradeoff. |
| 67 Twin Bells | `GL← AM→` | stalled | → ↓ ← x ?1 | **Keep** · Both sides offer similar targets. Direction should continue to decide the exit. |
| 68 The Keel | `GL↓ AM↑` | stalled | ↑ ↘ ↓ | **Trial** · The clearest buoyancy comparison pairs granite with cork. Test an upward force tendency under immersion, independent of current velocity. |
| 69 The Loom | `GL← GL↙ AM·` | stalled | ← | **Trial** · Two sponges and two rushes can all be porous. Require a visible change in wetness to justify a state filter. |
| 70 Undertow | `GL↑ AM↓` | stalled | ↑ ↗ → ↓ ↙ ← ↖ x ?2 | **Review** · Eight opening reaches escaped and two timed out. Compare which ones reach each shaft before changing the mastery circuit. |

### The Saltworks

| Room | First strip | Nearby | Probe | Assessment |
|---|---|---|---|---|
| 71 The Salt Line | `GL← AM·` | stalled | ← ↖ | **Clarify** · Both fresh water and brine are Liquid. Show dilution before the first cast and how it affects the amount that can freeze. |
| 72 The Shallows | `GL→ AM· GL← Cx` | stalled | → ↘ x | **Keep** · Carrying water and thawing the shortcut change different goals. Preserve both. |
| 73 Split Pan | `GL→ AM· GL↓ Cx` | stalled | → ↙ ← ↖ x | **Keep** · The two pans lead in different directions. A Brine mark should not identify an exit for the player. |
| 74 First Wash | `C→ D GL→ AM·` | stalled | → | **Trial** · Compare dissolved content after keeping versus returning a scoop. Test remaining solvent capacity only where it changes a choice. |
| 75 The Salt Wheel | `GL↓ AM· PHx LH↗ Cx` | stalled | none | **Keep** · Crossing the washed joint twice is the point. Retain the no-push route and the circuit. |
| 76 White Mortar | `C← C→ D GL← AM·` | timeout | ← ?1 | **Trial** · Two joints let us distinguish binder remaining from water in pores. Compare actual uptake before defining an additional mark. |
| 77 Brine Lock | `GL← AM· GL↖` | stalled | none | **Clarify** · Saturated brine cannot dissolve more binder. Show the effect of dilution on the joint separately from pore fullness. |
| 78 Salt Marsh | `GL→ AM· GL↑` | timeout | → ?1 | **Trial** · A former solid joint becomes a freezable passage. Test whether a repeating strip can exploit the transition using Liquid alone. |
| 79 Double Wash | `GL↑ AM→` | timeout | ← ?1 | **Keep** · A horizontal Take chooses a shortcut. Preserve the slower route through the second joint. |
| 80 Mother Liquor | `GL→ AM←` | stalled | ↑ ↗ → ← ↖ ?1 | **Keep** · Keep three distinct passages. Use the lower exit to check that any new solution filter still rewards diagonal aiming. |

### The Hanging Glacier

| Room | First strip | Nearby | Probe | Assessment |
|---|---|---|---|---|
| 81 First Drops | `GL↙ AM·` | stalled | ↓ ↙ ← x | **Keep** · Freeze water beneath the dripstone to interrupt flow. The falling drop needs no dedicated glyph. |
| 82 Rain Shadow | `GL→ AM·` | stalled | → ↘ | **Trial** · The wet rush folds as a shortcut changes. Compare Wet and Porous on the rush and dripstone after drainage. |
| 83 High Water | `GL↙ AM↑` | stalled | → ↘ ↓ ↙ x | **Keep** · Check that changing reach still separates the upper and right routes as water falls. |
| 84 The Catch Basin | `GL← AM· C↑` | stalled | ← ?1 | **Trial** · A joint, dripstone and pool separate dissolution, absorption and liquid depth. Test which supply a filtered pickup would actually change. |
| 85 Twin Falls | `GL→ GL↙ AM·` | stalled | → | **Trial** · Both stones are porous. Compare their water levels while one drains. Wet cannot distinguish two partially full stones. |
| 86 Thin Neck | `GL← AM· GL↙` | stalled | none | **Keep** · The sponge moves as the brine pocket changes. Preserve the choice between leaving brine liquid and freezing the bend. |
| 87 Ice Raft | `GL→ AM·` | stalled | → ↘ ↓ x | **Trial** · Top and bottom ice are both frozen. Test attachment or Loose for motion, and retain the selective thaw that releases the lower block. |
| 88 The Calving | `GL↑ AM·` | stalled | ↑ ↓ ↙ ← ↖ | **Keep** · Let granite sink below released ice. Check that the player can see what is supported before the thaw. |
| 89 Cold Storage | `GL→ AM· GL↙` | stalled | → | **Clarify** · A brine pocket can change concentration as water moves. Show why complete freezing becomes possible on the winning route. |
| 90 The Icefall | `GL→ AM←` | stalled | ↑ ↗ → ← ↖ | **Keep** · Use all three exits to check that the turning route remains viable after any Frozen change. |

### The Thermal Divide

| Room | First strip | Nearby | Probe | Assessment |
|---|---|---|---|---|
| 91 Banked Fire | `GL← AF· AM·` | stalled | none | **Clarify** · Frost Take can ignite submerged charcoal. Show where the heat goes, using the same explanation as in 54. |
| 92 The Long Burn | `GL↘ AF← AM·` | stalled | none | **Keep** · Charcoal costs less to ignite while the resin passage opens sooner. Preserve cost versus time. |
| 93 Fire Tongue | `GL← AF→ AM·` | stalled | ← | **Keep** · Aim or skip the cast to burn or spare charcoal. A Burning filter would select it only after ignition. |
| 94 The Flue | `GL→ AF· AM· GL↙` | stalled | none | **Keep** · Dripstone, charcoal and ice combine water delivery with heat exchange. Keep the cargo route. |
| 95 Hot Coals | `GL← AF← GLx AM·` | stalled | x | **Keep** · Compare Take on fuel with Transfer to the ice. Preserve the charcoal-sparing alternative. |
| 96 The Kiln Mouth | `GL↖ AF· AM·` | timeout | none ?2 | **Clarify** · Dissolving mortar and igniting charcoal both remove obstructions. Show the distinct causes in the inspector. |
| 97 Cinder Lake | `GL↑ AM↓` | stalled | ↑ ↗ ← | **Keep** · Compare the lower and right routes before rewarding a change in the number of property marks. |
| 98 Ember Stair | `GL→ AF· AM· GL↑` | stalled | none | **Keep** · An extra diagonal Give protects water held in stone. The indirect effect is worth keeping. |
| 99 The Undertide | `GL↑ AM·` | stalled | ↑ ↓ ↙ ← ↖ ?4 | **Keep** · The sinking sponge and rising ice make Heavy versus buoyancy visible. Preserve the washed return and the mastery circuit. |
| 100 The Last Crossing | `GL↑ AM·` | stalled | ↑ | **Clarify** · Recheck all three routes. Taking cold from fuel must still warm it, even when Transfer supplied the first heat. |

### The Copper Orchard

| Room | First strip | Nearby | Probe | Assessment |
|---|---|---|---|---|
| 101 Open Circuit | `P→` | escaped | 10 | **Keep** · Push closes a single gap. Teach storage separately from movement of the pulse. |
| 102 The Short Branch | `3 P→ 3 GCx` | escaped | 1 | **Trial** · First charge-withdrawal test. Identify when Nib has capacity and can still reach a full store before automatic release. |
| 103 Passing Contact | `3 P→ P→ 3 GCx` | escaped | 1 | **Keep** · A moving contact has a short useful interval. Take must never retrieve a pulse already in flight. |
| 104 The Steel Return | `P← 3` | escaped | 4 | **Trial** · Compare steel, mica and the jumper. An electrical filter includes the fixed steel unless the action separately requires mobility. |
| 105 Break Before Make | `P→ 3 P← 3 GCx` | escaped | 1 | **Trial** · An open shutter leaves its coil active. Check whether holding charge changes which branch is fed twice. |
| 106 Draw In | `1 L→ GC↓` | escaped | 1 | **Keep** · Pull draws the jumper into the vacated square. Keep the downward refill dependent on position. |
| 107 In Series | `P← P→ 3` | stalled | 2 | **Keep** · A Heavy push can use fixed mica to spare a jumper. Preserve the one-slot escape that exploits this difference. |
| 108 Right of Way | `P← 3 P→ GCx` | stalled | 1 | **Clarify** · The predicted route can change while the pulse stays on the old one. Distinguish those paths before adding more marks. |
| 109 Follow Through | `P→ 3 GC↘` | escaped | 9 | **Review** · Nine borrowed or original strips escaped. The climb gates Give, but the timing may be generous. Inspect when the capacitor first enters reach. |
| 110 The Relay | `P← P→ 3 2 P→ GC↖` | stalled | 1 | **Keep** · Check that taking charge cannot bypass the second contact or retrieve a spent pulse. |

### The Thunder Reeds

| Room | First strip | Nearby | Probe | Assessment |
|---|---|---|---|---|
| 111 First Contact | `P→ 3` | escaped | 8 | **Clarify** · Use the wind preview to teach the shoe. Report whether the pads touch, separately from whether a complete route exists. |
| 112 Crosswind | `P← 1 P→ GCx` | stalled | 3 | **Trial** · Two gusts leave different launch opportunities. Compare storing charge in Nib with leaving it in the capacitor. |
| 113 Afterthought | `P→ P→` | escaped | 1 | **Keep** · The pulse can arrive one beat too late. Mark the lost edge rather than add a Ready property. |
| 114 Shelter | `P← P←` | escaped | 2 | **Clarify** · A hood blocks a vent. Show the obstruction and the upright shoe as separate observations. |
| 115 False Twin | `P→ 3` | escaped | 8 | **Review** · All six short winners from 111 worked here too. Push Heavy Nearby alone escaped. Test a layout where the insulating sled can intercept the useful shove. |
| 116 The Handoff | `1 L→` | escaped | 2 | **Keep** · The first shoe can move after the pulse clears it. A permanent Connected requirement would reject a valid crossing. |
| 117 In the Lee | `P→ 3 GCx` | escaped | 2 | **Trial** · Each socket feeds a different branch. Test whether withholding a stored pulse can choose the other branch before Nib leaves reach. |
| 118 Round Again | `P← P→ GCx` | escaped | 2 | **Review** · The shaft doubles back above the gate. Both feeds can be set early. The planned return to manipulate the same jumper is missing. |
| 119 The Quiet Beat | `1 P→ 2 P← GCx` | escaped | 1 | **Keep** · Only one of the nineteen Spark strips escaped here. Turning both pushes into Nearby still worked. Keep the lull and check whether direction matters. |
| 120 Eye of the Storm | `P← P← 3 2 P→ GCx` | escaped | 1 | **Keep** · Retain both firing orders and the one-beat near miss. Compare shortest program with fastest escape after any charge change. |

## Reproduction and limits

These commands describe the historical 120-room checkout. For today’s 250 rooms use the [campaign replay](06-technical.md#verification-ladder).

```sh
bin/flutter test test/campaign_test.dart test/star_routes_test.dart test/thunder_reeds_test.dart -r expanded
bin/flutter test tool/vocabulary_review.dart -r expanded
```

The first command checks release, completion, exits, star routes and reed behaviour. The second runs the [comparison tool](../tool/vocabulary_review.dart) in the real simulation. Its extra probe strings use [test notation](../test/deepworks_test.dart) with u, e, r, c, d, z, l, q clockwise from up, x for Nearby and no suffix for Ahead. SPLIT reports room, zero-based route and slot, outcome and amount taken in engine units. TWIN reports room, wins, unfinished runs and winning strips. The default [forecast horizon](../lib/forecast.dart) is 180 seconds except for the 15-second twin comparison.

The 228 reference runs include alternate routes within the campaign collection. The star tests cover additional programs separately. A changed strip counts if it reaches any exit. An unused slot can be present in a winning strip. These tests do not establish that every glyph fired or that every tested win survived a particular star constraint. No proposed filter or Spark withdrawal was implemented or simulated. This review does not measure human difficulty or drawing recognition.
