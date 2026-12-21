# 04M · Progression, materials and returns in 01–120

This study predates the expanded material matches. See [all five forms in play order](solutions.md) for current routes, the [earlier glyph audit](04p-glyph-audit.md) for replay results and the [campaign order](04o-campaign-order.md) for play numbers.

**Baseline before the 120-room update.** See [current scores and implemented changes](04n-room-scores.md) for the expanded route set, new combinations and retuned rooms. Earlier test counts below refer to the previous campaign.

[Teaching plan](04l-property-plan.md) · [Vocabulary comparisons](02b-vocabulary-review.md) · [Material trials](02c-physical-properties.md) · [Route probe](../tool/campaign_progression.dart)

All 228 reference strips escaped in the Thunder Reeds worktree. This is a simulation and source review. Recognition with the inspector closed still needs player observation. The last column recommends what to preserve or test. No new mechanics were used in these escapes.

## Findings

- **Flame** introduces a new action quickly at 03, then waits until 15 for a physical verb. The second route in 03 uses three Take Liquid slots before Give. The changes at 15–28 are dense. Keep separate examples of braking, payload and drops before combining them in 28. The [Kilns repeat controls](04d-kilns.md) report all 24 escapes lost when later successful pickups or transfers were muted. Preserve this form of repetition.
- **Frost** makes strong use of the old vocabulary but risks repeating a solution. In the [comparison runs](02b-vocabulary-review.md), changing only the first reach of a two-slot strip covered 39 of 50 rooms. Prioritise 60 and 70 for exit-by-exit comparison. Use the 54 to 93 fuel reversal as the model for teaching. This plan supersedes the earlier suggestion to add Frozen.
- **Spark** uses a much smaller action set. No campaign strip here uses cargo or Take. Broadening the first strip’s reaches to Nearby still escaped 16 of 20 rooms. The [alternate strip in 106](04j-spark-trials.md) demonstrates withdrawal. Prioritise a competing insulator at 115 and a return after a changed connection at 118. Preserve different solutions that have different physical explanations.
- **Spatial loops** appear in four reference strips, one each in 62, 75, 90 and 99. Each room also has a reference without that circuit. Retain the alternatives. The sample has no such circuit in Flame or Spark. Trial 25, 33 and 118 before spreading returns through later chapters. A bent path in 118 does not revisit a cell in its reference. Confirm the exact change on return in 90 before claiming that the turn itself is necessary.

## Reading the evidence

Run `bin/flutter test --no-pub tool/campaign_progression.dart -r expanded`. The starting inventory groups repeated appearances, omits ordinary rock and includes sources. Water names the bed family, including brine beds. Brine flags salt in the initial layout. Spark’s common kit below means capacitor, coil, jumper, mica, shutter and steel. Rail means fixed copper. Reed includes its two socket positions. The actions are the union programmed across reference strips, including conditional skips. They say nothing about minimum requirements.

One path symbol per strip in [campaign order](../test/campaign_test.dart). Sample the cell containing Nib’s centre after each simulation step. Collapse consecutive duplicates. **C4** closes a path through four distinct cells. The probe records the largest contiguous simple circuit of at least four cells. **R** revisits a cell without such a circuit, including brief reversals at a boundary. **–** has no repeated cell. This is a geometric screen. It cannot prove a necessary detour or exclude other routes. Replaying the strip, returning to a location, and repeating an unchanged world state are separate events. The last can end an attempt.


### First actions

| Room | Starting materials | Programmed actions | Paths | Review |
|---|---|---|---|---|
| 01 Kindling | timber | give | R | Keep the single timber and one stroke. Let charring explain fuel. |
| 02 Thin Glass | glass | give | R | Keep the same action and one pane. Show the molten edge. |
| 03 First Light | lava, timber | transfer, take, give | R | Compare three Take Liquid Nearby slots and Give with direct Transfer. |
| 04 The Siphon | glass, lava, water | transfer, give | R | Make the donor visibly cool. Preserve the option to bypass storage. |

### The Thaw

| Room | Starting materials | Programmed actions | Paths | Review |
|---|---|---|---|---|
| 05 The Frozen Sill | ice, lava, water | transfer, give | – – | Show the ice becoming the next liquid target. |
| 06 The Other Diamond | glass, ice, lava, timber | give, transfer | R R | Transfer from lava. Ahead melts the pane. Nearby splits the heat and opens the ice route. |
| 07 The Foundry | glass, iron, timber | give, transfer | – – | Show iron cooling without a flame. Later compare its role with steel in 101. |
| 08 Cold Shoulder | glass, iron, timber | transfer, give | R R | Keep the two beams visually identical so reach decides which survives. |
| 09 The Long Fuse | glass, iron, rope, timber | give, transfer | – R | Trace the flame travelling along rope. Keep paying for glass as an alternative. |
| 10 The Cistern | glass, rope, timber, water | give | R R | Preview the waterline after either divider burns. |
| 11 The Thirsty Banks | lava, moss, timber, water | transfer, give | R R | Show remaining pore space on both banks before offering Wet. |
| 12 The Firebreak | glass, lava, moss, rope, timber | transfer, give | – R | Let damp fuel dry visibly. Test that a wet-only cast still leaves a decision. |
| 13 The Heat Thief | glass, ice, iron, water | transfer, give | – – | Make iron’s lost heat visible at the ice boundary. |
| 14 Three Chimneys | glass, ice, iron, rope, timber | transfer, give, take | R R R R R | Retain the five strips as a check on changing donors and aim. |

### The Deepworks

| Room | Starting materials | Programmed actions | Paths | Review |
|---|---|---|---|---|
| 15 The Cork Lift | cork, water | push | – R | Keep one cork for the first shove. Show its rise. |
| 16 The Interval | cork, water | push, wait | R R | Compare Push Ahead with repeated left pushes spaced two beats apart. |
| 17 The Kickoff | cork, timber, water | push, wait, give | – – | Two Give slots can heat cork faster than the water cools it. Push remains an alternative. |
| 18 The Drawbridge | cork | pull, wait | – – | Protect the no-wall route. A Loose filter might trivialise it. |
| 19 The Elbow | glass, timber | give, wait, pull | – – | Keep ceiling braking available with an ordinary Pull. |
| 20 The Last Grain | cork, sand, timber, water | pick up, give | – – | Show the amount of sand left behind at the carrying limit. |
| 21 The Dry Span | ice, rush, timber | pull, wait, give | – – | Keep the rush folding on its own clock as ice melts. |
| 22 The Spillway | rush, water | pick up, wait, drop, pull | – – | Trace the released scoop from Nib to the rush. |
| 23 The Counterweight | granite, sand, timber | pick up, push, wait, pull, drop, give | – – | Compare braking empty and loaded before adding another material. |
| 24 The Undercroft | granite, pitch, timber | give, wait, pull, push | – R | Show pitch yielding first and granite moving second. |
| 25 The Rain Room | cork, pumice, rush, timber, water | pick up, wait, drop, give | – – | Trial an optional return to a refilled comb alongside both exits. |
| 26 The Skating Hall | cork, sand, timber, water | pick up, push, wait, drop, pull, give | – – | Keep the change in stopping distance with sand on polished stone. |
| 27 The Copper Tree | copper, cork, granite, ice, iron, pitch, pumice, water | give, wait, push | – R | Show heat crossing copper before the player sees electrical copper. |
| 28 The Cathedral | copper, cork, glass, granite, pitch, pumice, rush, sand, timber, water | give, pick up, wait, pull, drop | R – – – | Retest all four exits after any change to cargo or recoil. |

### The Wickworks

| Room | Starting materials | Programmed actions | Paths | Review |
|---|---|---|---|---|
| 29 The Plug | braid, rush, timber | pick up, give, wait, drop | R – | Show the first scoop draining the braid. |
| 30 The Leak | braid, cork, pumice, timber, water | pick up, give | – R | Distinguish pooled water from stored water even when both are Wet. |
| 31 The Thaw Line | braid, ice, rush, timber | give | – – | Protect separate thaw and burn decisions. |
| 32 The Drip | braid, pumice, rush, water | pick up, push, wait, drop | – – | Let pickup visibly delay the next drip. |
| 33 The Shuttle | braid, rush, sand, timber | pick up, push, wait, drop, give | – R | Try a return through the delivery junction. Preserve moving the same water twice. |
| 34 Over the Crest | ice, rush, timber, wick | give | – – | Follow the wet edge uphill before teaching any capillary mark. |
| 35 The Wrong Bank | braid, ice, rush, wick | pick up, give | – – | Check whether an ordinary scoop already skips the dry bank. |
| 36 The Copper Fork | copper, ice, lava, rush, timber | give | – – | Keep both ice targets alike. Let the copper route distinguish them. |
| 37 The Narrow Landing | braid, glass, timber, sand | pick up, give, drop | – – | Scoop in opposite directions before and after the climb. |
| 38 The Conservatory | braid, glass, rush, sand, timber, wick | pick up, give, pull, push, wait, drop | R R R | Check all three exits with any new filter on stored water. |

### The Kilns

| Room | Starting materials | Programmed actions | Paths | Review |
|---|---|---|---|---|
| 39 First Draw | flax, rush, water | pick up, drop, wait | – – | Keep the refill between scoops. Let flax darken again. |
| 40 The Tap | copper, flax, glass, iron | transfer | – – | Preserve direct Transfer. Compare one and two transfers to the glass before heating the flax. |
| 41 The Hopper | granite, sand | pick up, drop | – – | Keep the next pocket visible as granite drops. |
| 42 Low Tide | cork, sand, water, wick | pick up, drop, pull, wait | – R | Contrast the last scoop with leaving empty beneath the paired corks. |
| 43 The Pump | rush, water, wick | pick up, push, wait, drop | R R | Protect Drop and Push on the same beat and the changed face on return. |
| 44 Return Flame | resin, timber | give, transfer, wait | – – | Show the same timber receiving and later supplying heat. |
| 45 The Chimney | glass, iron, resin, timber | give, transfer | R – | Mark the donor switch from iron to timber with a moving glow. |
| 46 The Wet Fuse | flax, glass, iron, rush, water | transfer, pick up, drop, give | – – | Trial damp flax between dry fuel and damp stone. Preserve the falling route. |
| 47 The Fork | resin, timber | give, transfer | R – | Protect both beam choices. Try a separate tension variant after this test. |
| 48 The Dry Well | flax, glass, ice, iron, moss, resin, rush, timber | give, transfer, pick up, drop | – – | Keep water preservation meaningful across moss, flax and rush. |
| 49 The Pendulum | glass, ice, iron, rush, wick | pick up, give, push, wait, drop, transfer | R R | Preserve a repeated Meltable cast that changes from ice to glass. |
| 50 Rekindling | glass, granite, iron, resin, sand, timber | give, transfer, pick up, drop | R R | Retain the Take mastery route and the choice to spare resin. |

### The Frozen Coast

| Room | Starting materials | Programmed actions | Paths | Review |
|---|---|---|---|---|
| 51 First Rime | ice, water | give, take, pick up | – – | Show water freezing and ice thawing with the familiar strokes. |
| 52 A Cold Spark | ice, water | give, take | – – | Contrast emptying the reserve with preserving the shelf. |
| 53 The Two Wells | granite, ice, water | give, take, wait | – – | Keep the wells alike. Timing and direction should divide the freeze. |
| 54 A Foothold | ice, timber, water | give, take, push | – – | Show timber warming when Frost takes cold. Echo the Flame lesson from 03. |
| 55 The Last Degree | ice, iron, timber, water | transfer, give, take, push, wait | – – | Keep Transfer’s heat direction explicit when the form changes. |
| 56 Let It Sink | granite, ice, timber, water | give, take, push, wait | – R | Let the granite fall. Recall it beside cork in 68. |
| 57 Trading Places | ice, iron, lava, water | give, take | – – | Preserve the change of exit with the first freeze. |
| 58 The Short Pool | granite, ice, iron, lava, water | give, take | – – | Make partial shelf depth legible. Defer a Frozen mark. |
| 59 Borrowed Fire | ice, iron, lava, water | give, take, transfer | – – | Protect the no-Give route through direct heat exchange. |
| 60 Breakwater | ice, iron, lava, water | give, take | – – | Audit eight successful opening reaches by exit before retuning the finale. |

### The Tide Caves

| Room | Starting materials | Programmed actions | Paths | Review |
|---|---|---|---|---|
| 61 Buoyancy | ice, sponge, water | give, take | – – | Show the carrying threshold before neutral buoyancy. |
| 62 Ballast | ice, sponge, water | give, take, push, pull | C4 – | Protect the four-cell sponge return and the faster direct escape. |
| 63 A Competing Supply | ice, rush, sponge, water | give, take, pick up | – – | Show the rush and sponge drawing from the same finite supply. |
| 64 Cross Current | cork, ice, sponge, water | give, take | – – | Contrast wet sponge and cork. Keep exit choice tied to the bank frozen. |
| 65 Hot Spring | ice, iron, sponge, water | give, take | – – | Retain the warm iron reopening the route and the refreeze goal. |
| 66 Slipstream | granite, ice, sponge, water | give, take, pick up, pull | – – | Keep cargo and Heavy Pull as different solutions. |
| 67 Silt Fork | ice, iron, timber, charcoal, sand | transfer, give, take, pick up, drop | – – | Ignite the timber, then choose where to spend cold. |
| 68 The Keel | charcoal, cork, ice, iron, mortar, sponge, timber, water | give, take | – – | Open the upper joint or thaw the right passage to reach the charcoal. |
| 69 The Loom | ice, rush, sponge, water | give, take, pick up | – – | Show relative fill on both rushes and sponges. Wet alone may match all. |
| 70 Undertow | granite, ice, sponge, water | give, take | – – – | Map the eight successful opening reaches to three exits. Retry two cutoffs. |

### The Saltworks

| Room | Starting materials | Programmed actions | Paths | Review |
|---|---|---|---|---|
| 71 The Salt Line | brine, ice, water | give, take | – – | Show dilution with moving grains before asking for a salt decision. |
| 72 The Shallows | brine, ice, water | give, take, pick up | – – | Keep carrying a sample distinct from opening the shortcut. |
| 73 Split Pan | brine, ice, water | give, take, pick up | – – | Use the two pans to teach direction without a Brine mark. |
| 74 First Wash | brine, ice, mortar, water | pick up, drop, give, take | – – | Show the first joint losing binder after a fresh delivery. |
| 75 The Salt Wheel | brine, ice, mortar, sponge, water | give, take, push, pull, pick up | C4 – | Protect the washed-joint circuit and the no-push option. |
| 76 White Mortar | brine, ice, mortar, water | pick up, drop, give, take | – – | Show binder remaining separately from wet pore fill. |
| 77 Brine Lock | brine, ice, iron, mortar, water | give, take | – – | Show a stopped wash restarting when fresh water arrives. |
| 78 Salt Marsh | brine, ice, mortar, rush, sponge, water | give, take, pick up | – – | Check that the former joint becomes a viable freezing target. |
| 79 Brine Switchback | brine, ice, mortar, sand, water | scoop, push, give, take, pull | – – | Clear the first turn and cool the brine behind Nib. |
| 80 Mother Liquor | brine, ice, mortar, water | give, take | R R – | Keep the lower passage viable alongside the other two exits. |

### The Hanging Glacier

| Room | Starting materials | Programmed actions | Paths | Review |
|---|---|---|---|---|
| 81 First Drops | dripstone, ice, water | give, take, pick up | – – | Show where freezing interrupts a falling supply. |
| 82 Rain Shadow | dripstone, ice, rush, water | give, take | – – | Test which of rush and dripstone is wet when the shortcut changes. |
| 83 High Water | ice, pumice, water | pick up, take, push, transfer | – – | Shove wet pumice above the sump. Compare a loaded crossing with a transfer. |
| 84 The Catch Basin | charcoal, dripstone, ice, water | transfer, take, give | – – | Move heat across the corner or freeze a side pool to make reserve space. |
| 85 Twin Falls | cork, ice, water | transfer, wait, bind, take | – – | Thaw the pocket above the cork so it rises clear of the passage. |
| 86 Thin Neck | brine, granite, ice, charcoal, water | transfer, take | – – | Open a sump beneath the granite or double back through the brine to the bottom outlet. |
| 87 Ice Raft | ice, water | give, take | – – | Show what holds each ice piece before one is released. |
| 88 The Calving | granite, ice, water | give, take | – R | Trace the granite below the falling ice. Check the supported order. |
| 89 Cold Storage | granite, ice, dripstone, water | push, pick up, transfer, wait, take | – – | Use recoil to approach the block again, carrying water or spacing out pushes. |
| 90 The Icefall | charcoal, cork, dripstone, granite, ice, mortar, rush, sponge, water | give, pick up, take | – – – | Use the scoop for the right passage. Leave the two directed thaws distinct. |

### The Thermal Divide

| Room | Starting materials | Programmed actions | Paths | Review |
|---|---|---|---|---|
| 91 Banked Fire | granite, charcoal, dripstone, ice, water | bind, wait, transfer, take | – – | Hold granite above the route while the charcoal burns. Compare one bond with two. |
| 92 The Long Burn | charcoal, ice, resin, water | give, take | – – | Distinguish ignition cost from how soon the resin route opens. |
| 93 Fire Tongue | charcoal, ice, resin, water | give, take | – – | Keep the option to skip ignition. Burning is too late to select fresh fuel. |
| 94 The Flue | resin, ice, water | transfer, give, take, wait | – – | Compare a transfer-only ignition with a timed liquid transfer that makes vapour. |
| 95 Hot Coals | charcoal, ice, iron, water | give, take, transfer | – – | Retain the charcoal-sparing Transfer. Isolate rod expansion in a study. |
| 96 Granite Ledge | charcoal, glass, granite, hot iron, ice | transfer, give, take | – – | Cool the iron before the granite loses its footing. |
| 97 Cinder Lake | ice, resin, water | give, take | – R | Keep the lower and right exits as independent goals. |
| 98 Ember Stair | charcoal, granite, ice, dripstone, water | give, take, push, transfer | – – | Climb the upper stair on recoil or burn through the lower channel. |
| 99 The Undertide | brine, ice, mortar, sponge, water | give, take, push, pull | – R C4 | Protect the third strip’s return through the washed joint and the shorter dive. |
| 100 The Last Crossing | charcoal, dripstone, ice, iron, mortar, resin, sponge, water | give, take, transfer, pick up | R – R | Keep all three routes including full cargo with empty cold reserve. |

### The Copper Orchard

| Room | Starting materials | Programmed actions | Paths | Review |
|---|---|---|---|---|
| 101 Open Circuit | kit, rail | push | R | Show the capacitor launching automatically after the first closure. |
| 102 The Short Branch | kit, rail | wait, push, give | – | Test withdrawal before launch. Give Nib space and protect the timing puzzle. |
| 103 Passing Contact | kit, rail | wait, push, give | R | Retain the short crossing window. A departing pulse is already spent. |
| 104 The Steel Return | kit | push, wait | – | Contrast moving both jumpers with using fixed steel. |
| 105 Break Before Make | kit | take, push, wait, give | – | Recover the isolated charge and stagger the jumpers to keep both pulses intact. |
| 106 Draw In | kit, rail | wait, pull, give | – | Keep the pull into Nib’s vacated cell and the subsequent refill. |
| 107 In Series | kit, rail | push, wait | – | Preserve the one-slot wall solution as well as both jumper pushes. |
| 108 Right of Way | kit | push, wait, give | – | Distinguish a pulse already travelling from the predicted next path. |
| 109 Follow Through | kit, rail | push, wait, give | R | Review nine successful reference strips. Check which actually depend on climbing. |
| 110 The Relay | kit, rail | push, wait, give | – | Check both contacts remain necessary after any withdrawal trial. |

### The Thunder Reeds

| Room | Starting materials | Programmed actions | Paths | Review |
|---|---|---|---|---|
| 111 First Contact | kit, rail, reed | push, wait | – | Show the shoe moving through the gap before any branch choice. |
| 112 Crosswind | kit, rail, reed | push, wait, give | – | Compare both gust windows with and without holding a charge. |
| 113 Afterthought | kit, rail, reed | push | R | Show the exact lost edge on a late arrival. |
| 114 Shelter | kit, rail, reed | push | R | Make the hood visibly block the gust. Keep the same reed. |
| 115 False Twin | kit, rail, reed, mica sled | push, wait | – | Move the mica sled into a competing path. Retest the Heavy shortcut. |
| 116 The Handoff | kit, rail, reed | wait, pull | – | Keep disconnection safe behind a pulse. Protect the Pull solution. |
| 117 In the Lee | kit, rail, reed | push, wait, give | – | Check whether holding charge changes the socket that wins. |
| 118 Round Again | kit, rail, reed | push, give | – | Trial a real return to the same contact after the first shutter opens. |
| 119 The Quiet Beat | kit, rail, reed | pull, wait, push, give | – | Keep one jumper in contact until the first pulse crosses, then slide it under the reeds. |
| 120 Eye of the Storm | kit, rail, reed | take, wait, push, give | – | Feed both floor stores. Move the pause to switch which reed carries the first pulse. |
