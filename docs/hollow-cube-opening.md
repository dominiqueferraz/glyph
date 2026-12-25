# The Hollow Cube · The first ten rooms

[Atlas and gates](04j-hollow-cube.md) · [Example walk](04j-hollow-cube.md#one-complete-route) · [The nursery wakes](04m-the-nursery-wakes.md)

## Playable opening

Enable the campaign with `bin/archive --hollow-cube` or `bin/flutter run --dart-define=HOLLOW_CUBE=true`. Choose **Campaign** and turn the five pages. The two rooms below share a two-way passage. Keep the opening inside the Cube. Amber light marks open passages and the outer door stays sealed. Save the first view outside for the end of the campaign. Each is a side view looking south along the Flame shaft. South is ahead at the light, north is the near threshold below Nib. West and east are left and right. The round valve marks the way up a floor. The keyhole marks the way down. The leaf marks each seed shutter. In the Vestibule this hatch is the lower of the two left passages, leaving a solid bank for the shoot on the right. Tap an open mouth to send Nib through it. Tap a locked one to inspect it. Release follows the south passage by default. Only 3C1 and 3C2 are playable.

| Face | North Door | Vestibule |
| --- | --- | --- |
| North | Outside, three seals | Return to North Door |
| South | Vestibule | Crossing, seed shutter |
| West | Short Orbit, frozen collar | Spiral Stair, frozen collar |
| East | Door School, open | Map Stair, seed shutter |
| Up | Roof Junction, valve | Sliding Index, valve |
| Down | Wave Light, iron key | Sieve, iron key |

Arrows mark simulated outlet cells. The drawing, collision checks and travel destination share these coordinates. The south and east routes in Vestibule both rise to the top of the side view.

```
3C1 North Door    3C2 Vestibule
^.^##             ^.^.^
....#             .....
.....             <.C.#
<...>             ##I##
#.P..             #...#
#....             <P..#
##v.v             ..w_#
                  v####
```

1. **North Door** teaches release. Watch the forked wick sink below the slit of the cold lamp. Leave the slot empty and release Nib (`P`) into the open shaft. Choose **Vestibule** at the light. Alternatively, tap the east stair to cross into the Door School threshold.
2. **Vestibule** teaches targeting. The cork (`C`) rests on ice (`I`) fitted between two rock faces. A blank run toward the shutter stalls. The return passage works immediately. Assemble **Give → Meltable → Ahead**, confirm and release. The ice melts and the cork falls into the basin below. The two-cell cup (`w_`) fills as the ice melts. The cork displaces water over the right lip, washing the husk into an open soil nook just beyond the sill. The first root catches in the bed shared with the Crossing. A shoot grows through the right wall to the end of the lifting rod. The tip coils around the rod before lifting it, turning the two pinions and opening both shutters together. Nib clears the narrow passage. Choose **Home** to finish or **Back to Vestibule** to return to the fork. The right opening leads to Map Stair. Tap the lower return passage to return to North Door, then the south light to come back. Both rooms keep their attempts during this visit. Replaying or changing a glyph resets the local puzzle. A fresh crossing gets its own 30-second limit. Turning during a run keeps the current deadline.

[Simulation tests](../test/hollow_cube_test.dart) check all twelve mouths, the return trip, and the idle supports. Traversal to Door School, the Crossing and Map Stair ends at the boundary. These rooms share the Flame controls and reserves. They award no Free levels stars. Crossing each of these three thresholds reveals a short illustrated scene. The live water level and displacement determine when the soil fills. The shoot varies with each attempt and stays within the soil nook and masonry. Its animation follows the simulation clock. Meltwater joins from above. The left retaining wall rises to 94% of a cell, above the 75% sill on the soil side. The game checks containment throughout play. A separate drain for meltwater, independent seed physics, the full lamp sequence, playable neighbouring rooms and progress across launches remain proposals.

## Connected opening proposal

 Count the first ten distinct rooms of the example walk. The numbers below are for discussion only. The player sees a place with several exits, including a shortcut from room 3 straight to room 6. Keep the existing connections, forms and repairs. Layouts, cues and target selections below are prototype briefs. Only the two linked rooms above are playable.

## What the player should remember

*I left a lamp. A seed opened the way for me. Downstairs I made the first breath of wind.*

Give the player three things to recognise on the way home. The lamp has Nib’s uneven fork. The green leaf over the first passage has a root on the other side. A curled leaf that barely trembles upstairs will fly up the duct from below. By the tenth room the player should be able to point back towards home and choose between pursuing water and trying wind.

Keep the reason for the winter closure, the child’s name for the flame and the order of the three seals for later. The keeper made precise brass marks. A smaller hand left pencil, felt, thread and wet prints. Let the player notice that someone lived among these machines.

## The walk at a glance

| Visit | Room | Main question | Way onward on this walk |
|---|---|---|---|
| 1 | 3C1 · North Door | Where can I go while the wick is down? | South |
| 2 | 3C2 · Vestibule | What will put the seed over the lip? | South under the leaf |
| 3 | 3C3 · Crossing | Which ice must survive? | Choose Frost, then south |
| 4 | 3C4 · The Elbow | How far will I move with a load? | West |
| 5 | 3B4 · Four Winds | What can I push against to turn north? | North |
| 6 | 3B3 · Sluice Teeth | Can I make the crab move by warming its perch? | North |
| 7 | 3B2 · Spiral Stair | Where does the curled leaf lead? | Down one floor |
| 8 | 2B2 · Divided Pool | What did the spout upstairs change? | East |
| 9 | 2C2 · Sieve | Which wet branch is wasting the current? | Stay Frost, go east |
| 10 | 2D2 · Shell Junction | Follow the water or go try the wind? | North to Intake Lip, or west to the Sieve |

**Pacing.** Make the first green shoot the first success. Give the player time to enjoy it before asking for precision. Put the most demanding movement experiment on the optional southern loop. Let the stair and pool play almost continuously after the teeth. Give the Bellows the loudest sound so far. Leave room 10 quiet enough to hear where the water goes.

## 1 · North Door — leave the lamp

**First view.** Start close enough to see the last strand of light slip off the wick. As Nib comes to rest, the wick drops just below a brass slit. The two uneven tips briefly fit together in reflection. Widen to include the grey roots and the open south passage. Keep the three cold sockets above the player’s line of travel.

**First input.** Let the player release Nib along a clear line south. Use the existing release gesture cue once, disappearing on input. Keep the short run free of hazards and mandatory editing. End the strip at the seam. If the player investigates the lamp first, show the ray passing through the empty slit above the wick. There is nothing eligible to burn there. Never imply that spending more heat will work.

**An invitation.** Two sizes of footprints go to the Door. The smaller pair come back to the glass once. East, the little sun in Door School moves as the full-size lock stays still. Let curious players try the miniature seals and come straight back. The western collar is still tight.

**Return test.** Can someone recognise the lamp by its chipped foot and tell that the wick is too low? Preserve the same framing when oil arrives and again when the wick rises. Save the successful ignition for the finale.

## 2 · Vestibule — a seed lends a hand

**Stage the prediction.** Keep the North Door behind Nib, with a bent return arrow at the mouth. Ahead, one round cork hangs on an ice pin over a cup. Put the floating husk between two brass scratches, just shy of the spill lip. Show both grooves, one running south, one coming back empty beneath the stone. Let the player see both blocked paths under that one shutter.

**Teach the first glyph.** Align the pin with Ahead. In Assemble, draw attention in turn to Give, Meltable and Ahead. In Draw, use the corresponding stroke cues. Let the player run the completed glyph. A nearby hot bank also supports Transfer from Hot to Meltable with both endpoints in reach, even with an empty core. A missed ray should end visibly beside the pin. Leave the attempt available to edit.

**Pay it off in one view.** Melt drains into a separate catch. The cork falls, the water rises past the second scratch and the seed spills south. Wait just long enough for the eye to follow the husk through the seam. A root catches in 3C3. A tip comes **back** up the second groove and uncurls under the shutter. The cork’s crescent nick now sits above the water. Hold the leaf in view as the south and east paths separate.

**Return test.** Try the bent arrow before the thaw and after rooting. Match it to “Return to North Door” in the retry controls. After rooting, preserve the cork, stem, raised shutter and spent seed together, including after reload. In the prototype, remove the cork and confirm melt alone cannot spill the seed.

## 3 · Crossing — choose what stays frozen

**Reveal in order.** Enter beside the white root. Follow it back to the leaf overhead before framing the machinery. A drop hits the dry trough under a chain of tilted shell cups. Repeat the little five-petalled flower from the lamp hopper on the middle tray. Leave the lift still.

**One deliberate change to the last solution.** Put two Meltable plugs on separate rays. Above the high one sits a bead of water. Below the low one a stain leads to the floor. Reuse Give and Meltable. Change only the aim. With the inlet open and drain intact, the jacket fills, the float rises and the Condenser catches. If the drain opens too, show water running past the stationary float. Retry refills the small header independently of the bath spout. Tune the flow so opening both together cannot win by a frame.

**First transformation.** A pulse with the wick’s short tine runs up the shaft. Show a collar contracting, then Frost in the reflection beside Flame. Let the player step into Frost or stay as Flame. Keep the fork recognisable in silhouette. At the optional model gate, let Frost Give to Liquid to catch the gate on ice. A player who switches back can burn its support. Leave the model available on later visits.

**Where next.** The next quiet face shows a curled leaf straining against a grille. Echo it towards the west route and along the south bend. Keep the bath spout running by default. If turned, show the distant cork falling as the garden rush folds. Neither the model nor the spout needs to be used to leave. Keep the plinth accessible with the lift stopped.

## 4 · The Elbow — carry motion round a corner

**Stage two runs.** Frame a fixed wall, a moving portion small enough to carry, a cable and a broad landing. The crooked handle on the scoop makes its motion easy to track. A bare Push against the wall sends Nib past the useful release point to a safe stop. Leave the dry bend usable without a successful delivery.

**Experiment.** Catch the passing load with Pick up, Push against the same wall, then Drop while travelling towards the cable. The added mass shortens the response to the same impulse. The released portion keeps moving. Frame both Nib and the landing so the player can follow the split. When the gap opens, show which face the next Ahead ray now meets.

**Failure worth seeing.** Drop immediately after pickup and the load falls short. Hold it too long and Nib takes it round the bend. Keep the wall and release point visible during edits. Compare loaded and empty runs from matched incoming velocities so pickup momentum cannot disguise the mass effect. The player should be able to describe why moving Drop one slot changed the result.

## 5 · Four Winds — take the corner

**First read.** Enter from the east. Put a granite post south of the line into the north mouth. Two iron seeds hang in hollow trunks beside the junction. Short red tails make it easy to compare their swings. Give each trunk, seed and fixed face a distinct square and seam.

**Quick route.** Aim Push with Heavy towards the post. The post stays put and Nib recoils north. A loose seed moving instead is useful evidence that the wrong thing took the impulse. Separate the rays enough that changing aim gives a clean correction. Allow braking against a fixed face beyond the turn.

**Second route.** Let the player wet one porous husk with a small delivery. Under the same field the heavier side lags. Use the gap between the swings to cross. Wetting both should visibly restore the symmetry. Test that the opening lasts long enough to use at normal speed. Leave the red tails visible from the north on return, when a player can choose the other route.

## 6 · Sluice Teeth — borrow heat

**One enemy in the opening ten.** A single cinder crab guards the low passage. Put it here because the southern loop and the direct route west from the Crossing meet at these teeth. The player has just seen how weight moves things. Now something can move of its own accord. The shortcut through the Vestibule can still bypass the encounter.

**First sight.** From the sheltered landing, hear two soft knocks as the felt-lined teeth meet, then a third, sharper tap. A little crooked claw reaches out from behind the jaw. The crab sidles onto the cold rail and blocks the gap. Keep its whole silhouette visible against the pale metal. The crooked left claw echoes the two discarded shells in Moult, one room west. Something grew here while the nursery slept.

**Show the danger.** Let the player watch a complete patrol from safety. The crab tests the warm end of the rail with one foot, pulls it back and shuffles towards the cold hinge. Before each move, it leans and reaches a claw over the square it will occupy. Give the claw and the next foothold separate, readable silhouettes. The tapping claw warns where a collision can happen. Keep the high dry ledge clear throughout. No chase, attack glyph or health display.

**First contact.** If Nib meets the crab, the claw snaps and [knocks Nib back](04j-hollow-cube.md#crab-knockback) onto a broad dry landing. Keep the snap, recoil and landing in one view. The claw curls shut as Nib moves away. Let the next glyph fire on schedule with any cargo still aboard. Leave room to watch the result from safety and try again. A player who avoids the crab can pass without taking a hit.

**Teaching move.** Give the far hinge an ice restraint. Place the hot pin and that restraint together in one directed reach from the working position. Transfer from Hot to Meltable frees the far tooth while the near one remains available to Push against. Trace the heat from pin to ice and keep Nib’s reserve visible. This works as Flame or Frost. With Frost, Give cools and Take warms. Transfer still sends heat from the selected source.

**The player’s discovery.** Run the far hinge’s iron rail along the edge of the restraint. As heat reaches the rail, the crab repeats the little foot recoil, then backs into a cool side recess. The jaw opens onto the space it vacated. Keep the recess visible so the player sees the crab settle unharmed. A missed Transfer leaves it tapping at the gap. Taking the long ledge lets the player pass with the crab still on duty.

**Prototype checks.** Compare an unheated patrol, a warmed near hinge and a warmed far hinge. With the right transfer, the crab must visibly move before the opening is usable and stay clear for the full crossing. Check that its body never enters a jaw’s travel, a landing or the retreat lane. Repeat the same approach empty and fully loaded. Both rebounds must land safely, with a smaller velocity change under load. Compare a stationary snap with a crab stepping towards Nib. Hold contact through recovery and check for a single hit, then separate and return for a second. Check that a scheduled Drop releases cargo at the new velocity and that Retry preserves the repaired Condenser. If players think the jaw pushed the crab away, separate the recoil and the lift in time.

**Alternate entrance.** Arrive directly from the Crossing as well as from Four Winds. Establish near and far from each approach. If the near restraint melts, show the lost brace and leave the ledge accessible. Prototype both sightlines before settling the geometry. A route that depends on remembering a particular compass arrow fails this room.

## 7 · Spiral Stair — recognise a way home

**Slow down.** Let the player arrive on a level landing with the sound of water below. A trail of wet thumbprints runs *up* the spiral and ends beside the rail. The same curled leaf seen at the plinth points down. Use the profile of a stair descending through the floor so this reads differently from moving south. Show the upper valve still seated.

**Make a choice with no new glyph.** East, the open collar frames the bent leaf of the Vestibule if the Condenser is repaired. North, the arc of a chain invites a detour through Short Orbit. Down, shell inlays continue on the landing below. Let the player recognise the shortcut to the first cup without taking it.

**Return test.** Descend to 2B2 and immediately climb back. Keep the column and row aligned and the wet prints in the same place. Approach from 3C2 after the repair and check that the downward clue still reads. A player coming from the east may have skipped every physics experiment since the Crossing.

## 8 · Divided Pool — see the other end of a decision

**Stage the comparison.** From the middle stair show the fork, floating cork and high dry rim together. A little mitten hangs drying above the fork. Put the same fitting on the south cork that appeared in the Crossing’s spout view. A curled leaf beside the shell inlays points east. The leaf is the guide to the repair. The moving cork is a separate invitation.

**With the baths fed**, the cork floats above the south passage into Cork Loft. Let the player go and look. **With the garden fed**, it sits in the opening. Show the low water mark and the west bend leading around via White Bend and Underfall. Keep the east route open in either state. No trip upstairs is needed to reach the Sieve.

**Prepare for the dive.** Give Frost a shallow stretch with the bottom and both banks in view. Let the player dip below the surface, see the way out and rejoin the rim. Keep Flame dry all the way to the east. On a return after diverting the spout, show the current waterline immediately. Can the player name the machine that moved the cork?

## 9 · Sieve — give the nursery its first breath

**Read it from safety.** A spring holds a folded bellows shut behind glass. A fixed cell feeds two wet paths. One trace takes a short turn to a drain. The longer one reaches the catch, which twitches without lifting. Repeat the curled leaf against the grille. A crescent of cork caught in the mesh echoes the nick upstairs.

**Play as Frost.** Swim beneath the lip until a directed Pick up reaches the short sponge. Make the scoop visible in Nib and a gap visible in the wet trace. Removing a quarter measure interrupts the drain while the far sponge still conducts. The catch lifts. Let the player release the water over the grate with Drop. The catch must already hold if they keep the water. Pick up moves water here. Frost’s Take would warm a target.

**Make the wrong answer informative.** Scoop the far sponge and the twitch stops altogether while the drain still runs. If carrying too much, show the full load and the empty grate together. Keep the two sponges individually targetable. Check that the intended scoop reaches the sponge instead of loose water, and that refill cannot reconnect the drain before the catch latches. Test the wrong branch and both branches dry.

**The payoff.** Let the bellows take one long breath. The curled leaf breaks free and shoots up the duct towards the Crossing. A reed screen rises where the player can see it to the north. Gale is available at every plinth. Nib remains Frost. Leave the lift still and the trays upstairs dry. The nursery has air in one duct and plenty left to mend.

**If Flame arrives first**, keep the underwater lip and the catch visible from the dry route. The west path leads back to the Crossing via 2B2, 3B2 and 3B3. If Frost is already restored, the Lift Bath just south offers it too. Never require a dive to discover this.

## 10 · Shell Junction — pick the next expedition

**First view.** Let the dry ledge curve around a silent diving bell. Three worn spots in the floor line up with the rim. A spiral leads north beneath the overhang at Intake Lip. A small wave of reflected light travels along that pipe. The copper contacts beside the bell sit off the walking line. Keep the newly opened south screen visible if the Bellows is running.

**First decision.** Go north as Frost to follow the water through Intake Lip to Wave Light. Or double back west into the Sieve and turn south into Lift Bath to try Gale. Make both options legible from the west landing. The direct south exit here goes to Potter’s Elbow, a longer route to the same plinth once the screen rises. A player who has already visited Wave Light can follow the shells back to the Bellows.

**A promise for later.** A salt film joins the contacts while wet. As it recedes, the far connection breaks first. Leave the bell silent for Frost. On a later Spark visit, a pulse while the film bridges the gap reaches the far contact. After evaporation the near one can sound alone. Keep the worn spots in the frame when the bell finally moves.

**End the opening on a choice.** No completion panel. The player may have seen two working chambers return, yet the lamp is still out. Listen for whether they describe their next destination in their own words. “I want to see where that water goes” is enough.

## Teaching when the walk changes

| If the player… | What must still work |
|---|---|
| Goes east from the lamp | Door School has its own hot pins and ice seals. Show a single source and receiver lighting together. Two simultaneous melts darken the model. The rubbed-out sixth sun ray stays visible. Let the player leave without solving it. |
| Goes east beneath the first leaf | Map Stair teaches Push against a loose copper fruit at the broken fork. The paired reeds point upstairs. Keep the south route to the Crossing available on return through the Vestibule. |
| Goes west from the Crossing or loops through the Vestibule | Show the local hot pin and hinge at the teeth. At the Sieve, show the pickup gesture and a droplet entering the load indicator even if the player has never carried anything. |
| Reaches Shell Junction before repairing the Bellows | Keep the south screen down. The north path remains open. Show the curled leaf towards the Sieve to the west. |
| Returns as a different form | Preserve the leaf, caught repairs and spout setting. Reset loose attempts. Offer the dry route, a safe landing and an immediate return at each mouth. Never replay the first awakening. |

Use the [shared recovery rules](04j-hollow-cube.md#four-rules-for-every-entrance) throughout. Give controls and mouths accessible names such as “Down to Divided Pool” and “Return to Spiral Stair”. Pair every sound with visible motion and every colour distinction with a shape or position. Keep the questions in this document out of the player interface.

## Prototype review

1. **Build the first three together.** Watch a first-time player leave the lamp, edit a glyph and follow the seed. Ask them to point to the root from each side. If they attribute the spill to meltwater, separate the catch further before adding words.
2. **Try the shortest teaching route.** From the repaired Crossing go north to the Vestibule, west to Spiral Stair and down to Divided Pool. Reach the Sieve and repair it without visiting rooms 4–6. Then run the southern loop and compare what the player predicts before picking up water.
3. **Test persistence at the seams.** Retry and reload just before and after rooting, both repairs and a spout change. Test each mouth empty, fully loaded and out of reserve. Verify that Previous room restores the current world at the departure mouth.
4. **Check what carries into the next puzzle.** Follow the north route from Shell Junction. At Wave Light, see whether the player can combine freezing a leak, scooping water and releasing it at the curtain without a fresh demonstration. If freezing is the missing step, revisit the optional gate model and the shallow pool.

The [atlas checker](../tool/check_hollow_cube.py) covers campaign reachability. The observations above require playable rooms. Record actual strips, timing margins and alternate solutions when those layouts exist. Leave star targets open until then.
