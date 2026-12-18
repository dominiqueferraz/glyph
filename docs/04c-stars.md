# 04C · Stars for replaying rooms

[Design index](README.md) · [Why replay a solved room?](01-game.md#why-replay-a-solved-room) · [Route checks](../test/star_routes_test.dart)

Use the [campaign index](04o-campaign-order.md) to match the design numbers below to the level book.

**Rooms 01–250 have 488 stars.** Every room has an Escape star. In rooms 03–100 there are two optional stars per room, plus a [fourth star for a variation](04e-fourth-star-study.md) in nine rooms and a fourth star for Mastery in 49, 50, 70, 80, 90, 99 and 100. Kindling and Thin Glass each teach one action in one slot, so their first escape completes the room.

## What the player sees

Reveal the goals on the first escape. Use one line per star on the result and goals sheet. Label the Escape star **Nib escaped**. Use visible board states, successful actions and counts players can read from the glyph strip. Keep record comparisons in the personal bests panel. Here is one possible first result for The Siphon.

> ★ Nib escaped
>
> ★ Leave a pane standing
>
> ☆ Melt both panes

On a second run, melting both panes with 10 heat left completes the set. Fill every earned star with the same gold, regardless of when the player earned it. **Retry** keeps the program. **Levels** returns to the group page. Show the same stars on the group page and in the upper-right corner of the chamber. Use the same gold for hollow and filled stars throughout the game. Tapping the stars pauses the run and opens the goals and personal bests. Give each an accessible name with its goal and earned state. Draw only one star in rooms 01 and 02.

A star never gates another room. A later failure, edit or less efficient solution never removes one. Credit existing completions with Escape when upgrading. An old completion contains no program, exit or final state from which to reconstruct bonuses. Reset levels clears stars, exit history and records with the rest of progress. Keep fewest glyphs as a separate personal best. Flame rewards most heat left and Frost rewards least cold left. Convert previous Frost records by subtracting the saved heat from eight. The same routes earn the same stars.

On the completion screen, show **New personal best** above the stars when Nib escapes with fewer occupied slots, more Flame heat or less Frost cold than the previous best. Compare whole units of the current resource. Show each improvement from previous best to new best, such as **Glyphs 2 → 1** or **Heat 16 → 30**. If both improve, show **New personal bests**. A first recorded value or a tie earns no announcement. The goals sheet always shows the current records.

## The goals

**Additional variations.** In 33 circle four squares by the braid. In 46 heat the wet flax with Wet + Flammable before it falls. In 60 circle four squares. The two original goals in each room still count. See the [tested programs](04n-room-scores.md).

Every entry below requires an escape. Each bonus stands on its own. A player can earn Discovery before Ingenuity. A first escape can earn the fourth star. The two Frost finales each have a Mastery route that leaves the other two bonuses open. Goals that mention several exits accumulate across successful runs.

| Room | ★ Ingenuity | ★ Discovery |
|---|---|---|
| 01 Kindling | — | — |
| 02 Thin Glass | — | — |
| 03 First Light | Leave two timbers standing | Burn all three timbers |
| 04 The Siphon | Leave a pane standing | Melt both panes |
| 05 The Frozen Sill | Escape with a full flame | Transfer lava heat to ice |
| 06 The Other Diamond | Keep the ice solid | Leave the glass intact |
| 07 The Foundry | Use only Transfer | Give to glass and use Transfer |
| 08 Cold Shoulder | Spare the lower timber | Spare the upper timber |
| 09 The Long Fuse | Use at most 2 glyphs | Leave the lower pane intact |
| 10 The Cistern | Use at most 2 glyphs | Burn the divider and join the pools |
| 11 The Thirsty Banks | Drain all heat from the lava | Leave the lava untouched |
| 12 The Firebreak | Leave the moss wet | Leave the glass intact |
| 13 The Heat Thief | Keep the ice solid | Flood the crossing |
| 14 Three Chimneys | Use at most 3 glyphs | Escape through all three chimneys |

| Room | ★ Ingenuity | ★ Discovery |
|---|---|---|
| 15 The Cork Lift | Never Push or Pull a wall | Lower the cork by one cell |
| 16 The Interval | Use 1 glyph | Leave the cork at the far right of the pool |
| 17 The Kickoff | Use at most 2 glyphs | Spare the timber |
| 18 The Drawbridge | Never Push or Pull a wall | Move the cork and return it to its starting cell |
| 19 The Elbow | Use 1 glyph | Burn the timber without casting heat on it |
| 20 The Last Grain | Carry out a full load of sand | Leave all the sand in the pile |
| 21 The Dry Span | Use at most 2 glyphs | Spare both timbers |
| 22 The Spillway | Use at most 2 glyphs | Soak the rush, leave water |
| 23 The Counterweight | Exit at the top with at most 2 glyphs | Leave sand in the pit and exit right |
| 24 The Undercroft | Circle four squares | Take the bottom exit with the timber intact |
| 25 The Rain Room | Take the bottom exit with at most 2 glyphs | Exit right with the rush dry |
| 26 The Skating Hall | Use at most 2 glyphs | Carry a full load of sand through each exit |
| 27 The Copper Tree | Exit right with the ice solid | Melt the ice, exit below |
| 28 The Cathedral | Reach two different exits with at most 2 glyphs each | Escape through all four exits |

| Room | ★ Ingenuity | ★ Discovery |
|---|---|---|
| 29 The Plug | Exit at the top with at most 2 glyphs | Wet the rush, exit below |
| 30 The Leak | Use at most 2 glyphs | Exit right with at most 3 glyphs |
| 31 The Thaw Line | Keep the ice solid | Spare the timber and exit below |
| 32 The Drip | Use at most 2 glyphs | Dry the pumice, exit left |
| 33 The Shuttle | Exit left with at most 2 glyphs | Open both rushes and exit below |
| 34 Over the Crest | Spare the timber | Keep the ice solid |
| 35 The Wrong Bank | Spare the timber | Exit left with at most 2 glyphs |
| 36 The Copper Fork | Spare the timber | Keep both ice cells solid |
| 37 The Narrow Landing | Exit at the top with at most 2 glyphs | Spare the glass, exit below |
| 38 The Conservatory | Use at most 2 glyphs | Escape through all three exits |
| 39 First Draw | Use at most 2 glyphs | Wait with water aboard |
| 40 The Tap | Use at most 3 glyphs | Wait after a Transfer |
| 41 The Hopper | Use at most 3 glyphs | Leave sand above the granite |
| 42 Low Tide | Use at most 2 glyphs | Carry water out |
| 43 The Pump | Keep Push and Drop on separate beats | Drop and push on the same beat |
| 44 Return Flame | Use at most 3 glyphs | Wait after a Transfer |
| 45 The Chimney | Spare the timber | Empty the iron |
| 46 The Wet Fuse | Empty the pool | Escape without scooping |
| 47 The Fork | Take the upper exit | Take the lower exit and spare the upper beam |
| 48 The Dry Well | Use at most 3 glyphs | Leave water in the moss |
| 49 The Pendulum | Use at most 6 glyphs | Leave the iron hot |
| 50 Rekindling | Leave the upper resin intact | Burn both resin knots |
| 51 First Rime | Use at most 2 glyphs | Carry water out |
| 52 A Cold Spark | Use up all cold | Leave the inner shelf intact |
| 53 The Two Wells | Use at most 4 glyphs | Keep cold in reserve |
| 54 A Foothold | Burn through the beam | Keep the beam intact |
| 55 The Last Degree | Use at most 4 glyphs | Escape without pushing |
| 56 Let It Sink | Use at most 2 glyphs | Move the granite past the middle |
| 57 Trading Places | Take the upper exit | Take the right exit |
| 58 The Short Pool | Freeze the starting square solid | Leave liquid in the starting square |
| 59 Borrowed Fire | Use up all cold | Escape without Give |
| 60 Breakwater | Take the right exit | Take the lower exit |
| 61 Buoyancy | Use up all cold | Leave ice above the start |
| 62 Ballast | Circle four squares | Escape without pushing |
| 63 A Competing Supply | Keep the rush attached | Free the rush |
| 64 Cross Current | Take the lower exit | Take the right exit |
| 65 Hot Spring | Freeze the water on the right | Refreeze the exit |
| 66 Slipstream | Carry a full load out | Escape without a scoop |
| 67 Twin Bells | Take the right exit | Take the left exit |
| 68 The Keel | Take the upper exit | Take the right exit |
| 69 The Loom | Freeze the water below the first sponge | Carry a full load out |
| 70 Undertow | Take the lower exit | Take the right exit |
| 71 The Salt Line | Leave ice at the start | Leave ice above the start |
| 72 The Shallows | Carry a full load out | Melt the marked shortcut |
| 73 Split Pan | Take the left exit | Take the right exit |
| 74 First Wash | Drop water before escaping | Carry a full load out |
| 75 The Salt Wheel | Circle four squares | Escape without pushing |
| 76 White Mortar | Drop water before escaping | Carry a full load out |
| 77 Brine Lock | Freeze the upper left square | Freeze the upper right square |
| 78 Salt Marsh | Refreeze the salt passage | Carry a full load out |
| 79 Double Wash | Leave ice in the right brine | Use up all cold |
| 80 Mother Liquor | Take the left exit | Take the right exit |
| 81 First Drops | Use at most 2 glyphs | Carry a full load out |
| 82 Rain Shadow | Use up all cold | Clear all ice from the shortcut |
| 83 High Water | Take the upper exit | Take the right exit |
| 84 The Catch Basin | Use up all cold | Leave the lower right water ice-free |
| 85 Twin Falls | Keep the upper stone full | Drain water from the upper stone |
| 86 Thin Neck | Leave the brine liquid | Leave ice in the upper brine |
| 87 Ice Raft | Keep the hanging ice intact | Free the bottom block |
| 88 The Calving | Take the lower exit | Take the right exit |
| 89 Cold Storage | Freeze the brine solid | Drain the stone |
| 90 The Icefall | Take the left exit | Take the right exit |
| 91 Banked Fire | Use up all cold | Freeze the square above Nib |
| 92 The Long Burn | Take the left exit | Take the right exit |
| 93 Fire Tongue | Burn the charcoal | Spare the charcoal |
| 94 The Flue | Use up all cold | Carry a full load out |
| 95 Hot Coals | Burn the charcoal | Spare the charcoal |
| 96 The Kiln Mouth | Use at most 3 glyphs | Carry a full load out |
| 97 Cinder Lake | Take the lower exit | Take the right exit |
| 98 Ember Stair | Keep water under the stone ice-free | Keep the stone full |
| 99 The Undertide | Take the lower exit | Visit the mark, exit right |
| 100 The Last Crossing | Spare both fuels | Transfer heat to resin |

**101–110 · The Copper Orchard.** The [ten Spark rooms](04g-campaign.md#the-copper-orchard-trial) each award an Escape star. In 106, finish with at most three glyphs or hold a withdrawn charge between beats. Keep the fewest occupied slots. Omit the heat record because Spark carries charge.

**111–120 · The Thunder Reeds.** Each [reed circuit](04k-thunder-reeds.md) awards one Escape star and tracks fewest glyphs. In 115 use at most two glyphs or use Nearby with a loose conductor. In 118 use at most three glyphs or circle back through the shutter. In 120 the two firing orders earn separate stars. Both count as escapes.

**121–130 · The Glass Desert.** Each [desert room](04r-glass-desert.md) has one Escape star. The loop in Return Span is optional.

**131–140 · The Electric Reef.** Each [Reef room](04q-electric-reef.md) awards one Escape star. Either opening order counts in Two Tides.

**141–150 · The Drowned Exchange.** Each room awards Escape and records the fewest glyphs. The [two-part finale](04s-drowned-exchange.md#two-part-finale) adds three bonus goals per room.

| Room | Ingenuity | Discovery | Mastery |
|---|---|---|---|
| 149 Last Spark | Use at most four glyphs | Drop the brine | Carry brine through the right exit |
| 150 The Final Split | Cross the upper contact | Open the lower shutter first | After separation, take back a near refill and give to the far store on the same beat, then cross the lower joint |

**Fourth star · Mastery.** In 49, escape without Wait. Any Wait in the program rules this out. In 50, Take heat from the upper iron. Only a successful Take from that cell counts. In 70, leave by the upper exit. In 80 and 90, leave by the lower exit. In 99, circle four cells at the upper joint. In 100, swim through the original charcoal square, then escape with no cold left and a full load. Like the other stars, Mastery can be earned on any successful run.

| Room | ★ Variation |
|---|---|
| 07 The Foundry | Escape without Transfer |
| 14 Three Chimneys | Use heat from water to melt the middle pane |
| 19 The Elbow | Melt the glass and spare the timber |
| 28 The Cathedral | Exit left with the sand pile restored |
| 33 The Shuttle | Circle four squares by the braid |
| 38 The Conservatory | Move all the sand above the rush and exit left |
| 46 The Wet Fuse | Use Wet + Flammable before the fall |
| 47 The Fork | Burn the timber at both exits |
| 60 Breakwater | Circle four squares |

**Pacing.** The guided examples still earn Escape. The second routes in 15 and 16 reward coming back after Pick up in 20 and Pull in 18. Both actions are already available from 15. Keep the goals visible and optional. Rooms 33–38 revisit carrying, timing and heat while asking for a particular exit. In 28, a longer program can still discover an exit even when it misses the glyph target.

**151–160 · The Seed Vault.** Each room awards one Escape star. Either exit in Split Sky earns it. Track fewest glyphs only. See the [reference strips](04t-seed-vault.md).

**161–170 · The Organ Cliffs.** Each room awards one Escape star and tracks fewest glyphs. Either exit counts in [Full Chorus](04u-organ-cliffs.md).

**171–180 · The Black Dunes.** Each room awards one Escape star and tracks fewest glyphs. Either lower exit counts in [Dune Divide](04v-black-dunes.md).

**181–198 · The High Vents and The Storm Canopy.** Award one Escape star and track fewest glyphs. Either side counts in Forked Spire.

**199–200 · Gale finale.** Both rooms have eight slots. Stars accumulate across escapes. In 200, seven glyphs on the left earn Ingenuity and Discovery together. See the [tested strips](04w-gale-finale.md#four-star-escapes).

| Room | Ingenuity | Discovery | Mastery |
|---|---|---|---|
| 199 Storm Ladder | At most seven glyphs | Escape empty-handed | Launch the first jet by Transfer and leave carrying water |
| 200 The Last Gale | At most seven glyphs | Take the left descent | Exit on the right with a full tank and an empty scoop |

**[Lodestone](04x-lodestone.md) · 201–250 · 56 stars.** Escape and fewest glyphs in 201–248. Both finales have eight slots and independent goals.

| Room | Ingenuity | Discovery | Mastery |
|---|---|---|---|
| 249 The Bell Rope | At most seven glyphs | Escape empty-handed | Launch with Transfer, trigger induction and leave with water |
| 250 The Last Anchor | At most seven glyphs | Take the left exit | Trigger magnetic braking and escape on the right empty-handed |

## How to judge a run

- **When.** Read the board on the first step that reports escape, before the exit animation advances the room. Commit the earned stars and any partial exit sets together. A stalled, looping or extinguished attempt contributes nothing.
- **Glyphs.** Count occupied slots at release, including duplicates, Wait, skipped instructions and unreadable ink. Ignore empty slots. One glyph that fires ten times still occupies one slot. In 07 require every occupied slot to compile to Transfer for Ingenuity. For Variation the program must contain no Transfer.
- **Actions.** Count successful interactions once on the beat they fire. Wait after a Transfer requires heat to move on the beat the Wait starts. Wait with water aboard checks the load at the pause. A missed Push or empty pickup adds zero. Show pushes in 15 and 43, scoops in 22, 39, 41, 46 and 49, and transfers in 40 and 44 on replay. Count each Transfer slot that moves heat once per beat. In 43 the drop and push must both succeed on one beat. In 18 only a successful Push or Pull on a fixed wall breaks the goal. Bumping a wall is fine. In 19 a positive glyph transfer directly to the timber breaks the goal. Heat conducted through a neighbour is allowed. In 100, Discovery requires a Transfer that sends positive heat to the resin. Take alone can light it without earning the star.
- **Heat.** Compare the displayed flame with its starting capacity and an empty iron against zero. In The Thirsty Banks, draining means zero heat left. Untouched means no glyph moved heat into or out of the lava, even if a later cast replenished it. Use the snowflake meter for an empty cold reserve.
- **Circuit.** In Ballast, The Salt Wheel and The Undertide, enter four distinct squares in succession across shared edges and re-enter the first. In The Undertide the circuit must include the upper mortar square. Its separate Discovery goal requires entering the marked cell above the lower exit before escaping to the right. Crossing a boundary between casts counts. Reversing along a corridor cannot earn this goal.
- **Materials.** Spare timber or resin by leaving it unlit and unburned. A burned timber or knot has finished burning. Intact glass or ice is still solid. In 10 and 13 the divider has gone and the water bed spans six cells. Wet moss holds water. A soaked rush holds a quarter measure. Read cork positions by cell. Mark the target cell on replay. In 18 the cork must have left its original cell at least once.
- **Cargo.** A full load is 0.5 mass of sand or water. Room 23 checks for released sand in the bottom pit cell immediately left of the fallen granite. Mark that destination on replay. In 20 the original pile must retain its full 0.6 mass for Discovery.
- **Variations.** In 14 water must transfer positive heat to the middle pane and that pane must melt. In 19 the glass must melt and the timber must be spared. In 28 the pile must lose sand and regain its full 0.6 in its starting cell. In 38 all 0.6 must be in the marked cell directly above the rush. Both sand goals require the left exit. In 47 check the two outer timbers beside the exits. Both must finish burning in the same escape.
- **Exits.** Record the mouth Nib actually crossed. In 14 track left, middle and right separately even though all face up. In 26 track the left and top exits only on full-sand escapes. In 28 track all exits and the subset reached with at most two glyphs. In 38 track the top, left and bottom exits with any number of glyphs. In 47 both openings face right. Score them by height. Repeating an exit never advances a set.

## Verification and solutions

The [route checks](../test/star_routes_test.dart) cover all 250 rooms, including comparisons that miss individual goals. Run `bin/flutter test test/star_routes_test.dart` from the repository root. The checks use ordinary assembled marks and the room’s slot limit. The 40-second bound applies only to the tests.

The examples verify attainable goals. A shorter solution can exist. Exit sets accumulate across successful runs. For the [original six variation goals](04e-fourth-star-study.md) and the later additions in 33, 46 and 60, the checks replay the variation first and verify that the star stays lit on another escape.

The [Frozen Coast playtest key](04f-frozen-coast.md#playtest-key) lists the twenty additional solutions for 51–60. In each row the first program earns Ingenuity and the second earns Discovery. The [Tide Caves key](04h-tide-caves.md#playtest-key) follows the same order and adds the upper exit in 70. The [Saltworks key](04i-saltworks.md#playtest-key) adds 21 solutions for 71–80, including the lower exit in 80. The [Frost finale key](04g-frost-finale.md#playtest-key) adds 43 solutions for 81–100.

<details>
<summary>Show the main Flame solutions and the physical results behind the goals</summary>

Each space separates slots. Use **Ahead** unless a suffix changes the reach. For Transfer, Ahead points along the current leg of travel. See the [test codes](../test/star_programs.dart).

| Code | Glyph |
|---|---|
| `B`, `M`, `W` | Give to Flammable, Meltable, Liquid respectively |
| `F`, `T`, `H` | Transfer from Hot to Flammable, Meltable, Liquid respectively |
| `THM`, `THF`, `TFF` | Transfer from Hot to Meltable, Hot to Flammable, Flammable to Flammable respectively |
| `P`, `L`, `C`, `D` | Push, Pull, Pick up, Drop |
| `1`, `2`, `3` | Wait 1, Wait 2, Wait 3 |
| `THL`, `TWM` | Transfer from Hot to Liquid, Liquid to Meltable respectively |
| `AH`, `AF` | Take from Hot, Flammable respectively |
| `GW` | Give to Wet + Flammable |
| `K` | Take from Liquid |
| `KH` | Take from Hot |
| `TLL` | Transfer from Liquid to Liquid |
| `x` | Nearby |
| `u`, `d`, `l`, `r` | Up, down, left, right |
| `e`, `c`, `z`, `q` | Up-right, down-right, down-left, up-left |

| Room | Ingenuity route | Discovery route or additional escapes |
|---|---|---|
| 01 | `B` opens the timber | — |
| 02 | `M` opens the glass | — |
| 03 | `THFe` lights the right timber | `Fx` spreads heat across the row |
| 04 | `THLc M` leaves 23 heat and one pane | `THLc Mx` melts both and leaves 10 heat |
| 05 | `M THLc AHx` fills Nib to 39 | `Tx W` transfers lava heat to ice and leaves 52 in the wells |
| 06 | `M B` goes through glass | `Tx B` thaws the ice below it |
| 07 | `Fx T` leaves the iron 12 | `Fx M` leaves the iron 44 |
| 08 | `AHr B M` opens the upper timber | `THFl M` opens the lower timber |
| 09 | `Tx M` opens both panes | `Bx Bx M` takes the burning rope route |
| 10 | `B M` leaves the divider | `Bx W M` burns it and crosses the joined pools |
| 11 | `THLc B` leaves Nib 21 and the well empty | `W B` leaves Nib 7 and the well 30 |
| 12 | `Tx B` leaves the moss wet | `Fx B` bypasses the glass |
| 13 | `M AHd` keeps the ice solid | `M W` crosses the flood with 21 heat |
| 14 | `Tx Mx B` takes the middle shaft | Add `Tx M Bx` for left and `M AHl B` for right |
| 15 | `P` pushes the cork without hitting a wall | `Pr 2 Cd` lowers the cork |
| 16 | `P` leaves the cork on the left | `P PHd Lz` sends it back to the right |
| 17 | `B Cr` burns the timber | `Pr 3 Cr` moves the cork instead |
| 18 | `L 3` pulls only the cork | `Pe Lc` lifts it a cell before it falls back |
| 19 | `Bx` heats the timber | `3 M` heats the adjoining glass and the timber catches |
| 20 | `Cl` takes two scoops | `Bq` opens the higher path |
| 21 | `Br Cd` burns timber | `Lr Mx 3 Cd` spares both timbers |
| 22 | `D Cz` empties the pool | `Cz 3 D` wets the rush and leaves water in the pool |
| 23 | `Cr Be` climbs with sand | `Cr Pl 2 Ll D Bc` brakes, drops sand in the pit and opens the right exit |
| 24 | `Mx Px` circles four squares | `Pl 3 Mx` exits below with the timber intact |
| 25 | `Cd Bd` exits below | `Br Cr` reaches the right exit with the rush dry |
| 26 | `Cz D` uses two slots | `Cd 1 Pl B` and `Cd Bu M` carry sand out through both exits |
| 27 | `Mc Cr` exits right with solid ice | `Ml Cd` melts the ice before exiting below |
| 28 | `Mu` exits above and `Bl Cl` exits left | Add `Mx 2 Lu` for right and `Cz 2 D` for the bottom |
| 29 | `Cu D` opens the top | `Cq D Cr` wets the rush and exits below |
| 30 | `GWx Cd` heats the wet braid | `Bu 1 Cr` opens the right path |
| 31 | `Cu D` keeps the ice solid | `Mz Cr` spares the timber |
| 32 | `D Cd` uses two slots | `Cd Pr 1 D Cl` leaves the pumice dry and exits left |
| 33 | `Bq Cl` opens the left path | `Cz Pl 3 D Pr 3` waters both rushes on different passes |
| 34 | `Md 2 3 2 Cl` spares the timber | `Br Cr` keeps the ice solid |
| 35 | `Cu D` spares the timber | `Bl Cl` exits left |
| 36 | `Mc 2 D Cd` spares the timber | `Br Cr` keeps both ice cells solid |
| 37 | `GWx Mu` melts the upper pane | `Cd Pl 1 D Cd` leaves the pane standing and exits below |
| 38 | `Cu Mu` exits at the top | Add `Bl Ll Cl` for the left and `Cu Pl 2 D` for the bottom |
| 39 | `Cl D` drops immediately | `Cl 2 D` waits with water aboard |
| 40 | `THM THM THF` transfers heat 16 times | `THM THM THF 2` transfers heat 13 times |
| 41 | `Cl Cz D` clears the sand | `Cl Cz 2 D` leaves sand above the granite |
| 42 | `Cc D` drops the last load | `Cd Pr 2 D` leaves with water |
| 43 | `Cz Pr Pr 3 3 D` separates pushes from drops | `Cz 3 3 D Pr Pr` drops and pushes together |
| 44 | `Be Be TFFr` uses three slots | `Be Be TFFr 2` waits after a transfer |
| 45 | `Bd Bd THMx` leaves 11 heat in the iron | `Bd Bd THMx THMx Bl` empties the iron and lights the timber |
| 46 | `THM THM Cr D 1 THFr` keeps heat by drawing water | `THM THM Bd` leaves without scooping |
| 47 | `Br Br AFx THF` takes the upper exit | `Br Br TFFc TFFx` spares the upper beam and exits below |
| 48 | `THM Cl D` uses three slots | `THMx THMx Cl D` leaves water in the moss |
| 49 | `Mx Cz 1 D Pr THMx` uses six slots and takes 17 scoops | `Cz Mx Pr Pr 3 3 D THMx` leaves the iron hot after nine scoops |
| 50 | `Bd Bd THMx Cr Cc D AHe B` spares the upper knot | `Bd Bd THMx Cr Cc D Be` burns both knots |

**Additional variation routes**

- **33** · `Cz Pl D Pr` circles the braid.
- **46** · `THM THM THM GWx B` heats the wet flax before it falls.
- **60** · `Pr GLl AM PHd` completes the circuit.

**Mastery routes**

- **49** · `Cz Mx Pr D Pl THMx` uses opposing pushes and takes 11 scoops without a Wait.
- **50** · `Bd Bd THMx Cr Cc D KHc Be` takes heat from the upper iron.

</details>
