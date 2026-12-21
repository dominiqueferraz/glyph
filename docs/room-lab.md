# Room experiments

Player attempts end by 30 simulated seconds. Use `Attempt.diagnostic` in offline geometry searches to distinguish natural failures from the time limit. Flag any escape over 3,600 steps for redesign.

The first group of proposals runs only in [the room lab](../tool/room_lab.dart). The grids,
routes and test profiles live together there. The phase study below also checks the adopted campaign layouts. Run the experiment with

```sh
bin/test --no-pub -r expanded --dart-define=COMPARE=true tool/room_lab.dart
bin/test --no-pub -r expanded tool/room_scores.dart
```

## Why familiar strips keep working

Navigation prefers fewer obstructions, including treating a connected pool
as one obstruction. Glyphs repeat and can miss until a target comes into
reach. A bend can therefore change the path considerably while asking the
same question at every obstruction. An easy branch can also let Nib bypass
the interesting part of a strip.

The [replay before Hot Coals and Rain Seed changed](04n-room-scores.md#reusing-earlier-solutions-across-all-five-forms)
found 468 repeats in 11,668 trials, with 65 open.
The earlier 18-board audit recorded 511 escapes in 11,582 eligible
earlier-strip and room pairs, with 155 unresolved. Take Meltable Ahead appeared
in 142 of 168 Frost escapes. Give Refillable Down Right appeared in 85 of 118
Lodestone escapes. These are occurrences, not tests of necessity. In the five
original rooms below, 30 of the 51 earlier wins still won after at least one
single-slot deletion. One strip can count in several rooms.

## Replays

Each row compares a profile's original room with a new layout under ordinary
rules. The last two columns try adding a single experimental glyph to earlier
strips with space for it and no Wait. Entries give wins / attempts. Parentheses
count unresolved runs included in the denominator. A dash means untested.
Rows sharing a profile reuse the same baseline.

| Form and profile | Experiment | Original | Layout | With Sift | With Shunt |
| --- | --- | --- | --- | --- | --- |
| Flame, The Narrow Landing | Kiln elbow | 6/75 (1) | 2/75 | 0/55 | — |
| Frost, Mother Liquor | Brine switchback | 20/68 (4) | 0/68 (2) | 7/67 (1) | — |
| Spark, Sea Fan | Broken bus | 10/30 (1) | 0/30 | — | 10/16 |
| Gale, Full Chorus | Split bellows | 7/36 | 15/36 | — | 9/24 |
| Gale, Full Chorus | Opposed chimneys | 7/36 | 0/36 | 1/24 | 0/24 |
| Lodestone, Two Ways Home | Folded shaft | 8/66 | 0/66 (1) | 1/60 | — |
| Lodestone, Two Ways Home | Folded shaft with shortcut | 8/66 | 16/66 | 12/60 | — |
| Lodestone, Two Ways Home | Counterweight fork | 8/66 | 0/66 (2) | 1/60 (1) | — |

**Opposed chimneys** sends Nib down the left shaft or up the right one.
Both sides need a lift and a second interaction with a wet braid. Each exit
has an ordinary three-glyph solution that works in all six orders. The left
also allows either experimental glyph. Split bellows shows the risk of leaving
the second exit clear after one lift.

**Counterweight fork** restores a second exit to the folded shaft. The upper
path requires picking up and dropping material through two wet braids.
The long path uses the filter between oppositely directed lift approaches.
Each route's four ordinary glyphs work in all 24 orders. Removing any one
slot from either reference solution fails. Opening a direct side exit instead
lets the long strip win without ever reaching the filter.

**Kiln elbow** combines glass, a wet braid and two timber cells. Sift,
melting, pickup and ignition all matter in the tested strip. Three of the six
ordinary orders work. **Brine switchback** uses saturated brine beside
soluble mortar before ice. Filtering gives the water capacity to dissolve
the barrier. **Broken bus** needs a capacitor transfer and a jumper push.
Both latter rooms are weak candidates because many earlier solutions work
again after adding one glyph.

## Experimental rules and limits

- Sift uses a nearby filter wall (`&`). A filter can retain three quarters
  of a unit. Each beat it takes up to a quarter unit of dissolved salt from
  touching Frost liquid or water from a cold, salt-free porous body elsewhere.
  The lab checks the amount removed against the filter's gain.
- Shunt uses a nearby connected seam (`=`). It moves a charge from a charged
  capacitor to an empty reserve in Spark or transfers a bank's remaining
  contents to an empty vent in Gale. Contacts use shared faces. The first
  eligible pair in traversal order wins. Ordinary physics handles the next
  movement and circuit connection.
- Each experiment allows one optional leading sign costing one slot. It
  samples the eight surrounding cells before the tick that runs the normal
  glyph beat. Other glyphs use the existing simulator. Filters and seams
  have rock collision, with mica for the Spark seam. The editor, Wait
  scheduling and native stall detector have no knowledge of the new signs.
- The lab tests idle runs, single-slot deletions and all orders of the ordinary
  slots on the listed routes. Comparisons use the same eligibility checks and
  240-second horizon as the variety audit. They sample earlier authored
  solutions and measure escapes only. They do not establish uniqueness,
  star balance or how often the new signs would recur in a longer campaign.

## Separating glyphs by when they work

The [seven follow-up layouts](../tool/room_phases.dart) use only existing
campaign materials, glyphs and physics. Run them with

```sh
bin/test --no-pub -r expanded --dart-define=COMPARE=true tool/room_phases.dart
```

The strip repeats normally. Give an early glyph a target that runs out or
falls out of reach. Put the next target beyond a turn, across a gap or behind
a barrier. For the final action, choose a property or direction that could
not do useful work near the entrance. The player can then reason about the
trip in stages without arranging the strip in chronological order.

The table gives the first and last successful beat for selected slots in
each reference strip. A range can contain gaps. One beat is 0.2 seconds.
The test checks the named sequences in the source in **every** order and
requires each order to reach the same exit. Some actions recur throughout
the crossing. Sand Lift and High Shelf use overlapping windows.

| Profile and route | Reference strip | Successful uses in travel order | Orders |
| --- | --- | --- | ---: |
| Flame, The Narrow Landing, compact | `C M B D` | Heat glass 24–31, heat timber 56–58 | 24/24 |
| Flame, The Narrow Landing, directional | `Cr Mr Bu D Cl` | Heat glass 25–32, heat timber 47–59 | 120/120 |
| Frost, Brine Switchback | `Cl GLr AM` | Scoop left 1–2, cool liquid on the right intermittently from 20–97, thaw ice ahead 23–39 | 6/6 |
| Spark, Sea Fan | `Wz Qc Pr` | Take charge 1, fill the reserve 9, push the jumper 14–15 | 6/6 |
| Gale, Full Chorus, left | `Cl Gz Cd D` | Pick up left 1, then down 25–31 | 24/24 |
| Gale, Full Chorus, top | `Cr Gc Cu D` | Pick up right 1, then up 39–45 | 24/24 |
| Gale, Sand Lift | `Cr Gc D Cd` | Scoop right from beat 1, drain the braid below on beats 28–32 | 24/24 |
| Gale, High Shelf | `Cd Gz Pl Cu D` | Scoop below from beat 1, push left 20–44, work the vent 42–53 | 120/120 |
| Lodestone, Two Ways Home, top | `Cl Gz Cu D` | Pick up left 9, then up 33–39 | 24/24 |
| Lodestone, Two Ways Home, lower left | `Gc Cd D Cl Gz` | Pick up down 36–42, then left 91 | 120/120 |

Flame doubles back above the start. A sand pocket blocks the approach
from the left and another blocks the return from the right. Nib can scoop
dropped sand again. Both pickup directions and Drop can work across the
trip, while the glass and timber require separate heating stages.

Brine Switchback has sand on both sides and water below the approach.
Ice before the joint stops a leftward Give from bypassing the turn.
The scoop finishes before the thaw starts. Cooling continues through the turn. Spark separates the charged capacitor, empty reserve
and movable jumper. The charge must travel with Nib. Lodestone allows Drop
and the repellers to keep working while the two pickups have distinct jobs.

Full Chorus now uses two braids in each shaft. One scoop drains the seed.
The next two drain the braids, so Drop matters on both routes. The former
strips stall. All seven layouts are in the campaign. Brine Switchback replaces
Double Wash at 95, preserving the three exits in Mother Liquor at 80. In Sand Lift a mounted braid
below the turn makes the downward scoop necessary. In High Shelf a second
braid blocks the ascent after the push and jet. The five-glyph route uses
the standard six-slot editor.

Sea Fan keeps the grate and vented shell from the original reef. Mica
below the shell and beside the upper seat keeps the steel from bypassing
the changing contact. Draining either tank before the run breaks the
reference route. The earlier one-push solution stalls. All 164 eligible
single glyphs and 26,896 ordered pairs, including repeated glyphs, finish
without escaping. Three glyphs are enough in all six orders of `Wz Qc Pr`.

Twelve Push pairs previously stayed in motion for 30 simulated minutes.
After the first wind cycle, the detector checks whether fixed mica surrounds
each charged store on all four faces. It rules out escape only if no charge
exchange is programmed, no pulse is in flight and closed shutters still
block every exit even with all loose pieces removed. The forecast and
live run now agree on all twelve cases.

The original five profiles admitted 51 earlier wins in 275 comparisons.
The seven current study layouts admitted none in 418 comparisons. All finished
within 30 simulated minutes. No single glyph escaped in 1,868 trials.
All 833 shorter nonempty ordered selections from the ten reference strips
failed. Only Sea Fan has an exhaustive two-slot check in this study.

### Reuse later in the campaign

Replaying the new strips in eligible later rooms found no escapes from
Silt Fork (34 attempts), Granite Ledge (8), Sand Lift (26), High Shelf (10) or Two Ways Home
(14). Brine Switchback had one overlap in ten attempts. Its scoop route
escapes The Last Crossing. The Narrow Landing still has three overlaps in 27 attempts. The
compact strip escapes The Thaw Line and The Thirsty Banks. The directional
strip escapes The Hopper. These are different from testing earlier
solutions against the new rooms.

High Water moved from 83 to 69 to keep average page difficulty increasing
or level. All 62 later attempts finished without escaping. The two
[regressions](../test/forecast_test.dart) that previously ran for 7,200
simulated seconds now loop. In The Salt Wheel, `Cx AMr Pr` takes 699.8
seconds to confirm while the cork bobs and the salt redistributes.
In Banked Fire, `AMx PHr TLMx` takes 121.4 seconds. The seep replaces
droplets without changing their physical state. Live play and forecasts
agree on the beginning of each loop. Both strips still escape High Water.

## Frost experiments with earlier materials

[Granite ledge, Kiln stair, Kiln fork and Silt fork](../tool/frost_heat.dart) use
Borrowed Fire’s heat stores and slot count. The kilns start with 56 cold
and the ledge starts with 48. Each Lab preview has its own name. The
constructor builds the grids and the ordinary simulator plays them.
Silt Fork replaces Twin Bells at design 67 and plays at 83. Granite Ledge replaces The Kiln Mouth at 96 and uses 37 ice cells and 25
rock cells.

The kiln constructor keeps rock around the iron and under the sand. Kiln stair has 31 ice
cells and 14 rock cells. Kiln fork has 37 ice cells and 16 rock cells.

```sh
bin/test --no-pub -r expanded --dart-define=COMPARE=true tool/frost_heat.dart
```

### Granite Ledge

The left bank stands on two continuous columns of rock. The outlet turns
down beside the footing. The bank holds the charcoal above Nib and the
iron heater below. The granite rests loose on an ice shelf beside glass.
Transfer Hot to Flammable upward ignites the charcoal blocking the climb.
Give Hot downward cools the iron before the shelf fails. Take Meltable
Ahead opens the return passage.

In `THFu GHd AM`, Transfer fires on beat 1, Give on beats 1–3 and Take
on beats 64–65. Without Give, the granite falls from
row 3 to row 6 and Nib stalls. Leaving air beside the granite let three
campaign strips push it aside. Glass closes that gap. An empty cell at (6, 4) catches meltwater above the return channel.

### Kiln stair

The hot iron below Nib supplies the upward transfer that ignites timber.
A second mounted iron block heats the ice above it through contact. Pick Up Loose
Left and Drop handle the sand beyond the turn. In `THFu Cl D`, Transfer
works on beats 1–2 and the first scoop happens on beat 21.

Replacing the lower iron with rock strands Nib below the timber. Replacing the
upper iron with rock strands Nib above it. Even one Give Hot Up Left
slot in `THFu GHq Cl D` cools the upper heater enough to leave the ice
impassable.

### Kiln fork

The stair opens into a junction. On the left, the upper iron thaws the first ice
and Nib digs through sand with `THFu Cl D`. On the right, `THFu GHd AMr`
spends cold on the hot iron during beats 1–3. This leaves enough room
to take cold from the right-hand ice on beats 21–22. Omitting Give
overloads Nib. The two strips leave by opposite exits. None of the 494
eligible single glyphs escapes the fork, and all these attempts finish.

### Silt Fork

The [campaign grid](04h-tide-caves.md#67--silt-fork) has a dry start and
empty beds to catch meltwater. A continuous rock footing supports the
heaters and the sand. The left ice melts through contact with the upper
heater. Charcoal behind it replaces the second ice cell of the prototype.
Both exits have two sand cells so a single load cannot clear the passage.

On the left, `THFu AFl Cl D` ignites the timber on beats 1–2, takes cold
from the charcoal on beat 24 and scoops on beats 41–48. On the right,
`THFu GHd AMr Cr D` makes room for cold from the ice on beats 21–22 and
scoops on beats 34–41. All 24 left orders and 120 right orders escape
through their intended outlets. All 40 left and 205 right shorter selections
fail, as do all 514 eligible single glyphs.

### Checks and limits

The original four reference routes win in all six orders. Every shorter
ordered selection fails. Granite Ledge rejected all 109 eligible strips from other Frost rooms. The new left strip also clears Kiln stair. Both Silt Fork
strips clear Kiln fork. Those are the only overlaps with the prototypes.
Silt Fork rejected all 109 eligible reference strips from other Frost rooms.

The original lava layout is kept only as a detector regression fixture.
There, The Undertide’s `GLu AMd PAd` registers a loop at 187.2 seconds
despite ripples around the floating ice. The comparisons test neither
uniqueness nor stars.

A discarded stair variant with cork in place of sand, ice in place of
timber and lava in place of iron hit the water capacity assertion in
`lib/connected.dart` on step 1071 with `Cl D` and 40 starting cold.
The simulator issue remains open. Neither retained layout exhibited it.
