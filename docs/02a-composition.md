# 02A · Drawing and combining glyphs

[Design index](README.md) · [Next — Nib and the physical world](03-world.md)

## The design bet

Flame and Frost normally use three signs for Give and Take. Transfer adds a fourth sign for the source. Keep the same strokes visible when a spell is edited, previewed or running. A player who recognises a glyph should be able to reuse it, change one part and predict the difference.

In [The Copper Orchard](04j-spark-trials.md), draw the action, capacitor property and reach. Choose Chargeable for Give and Charged for Take. Charged looks like an N. Chargeable mirrors it. Adding a heat property makes the mark unreadable in Spark. A wave and reach without a property remain incomplete in Flame and Frost.

In [The Seed Vault](04t-seed-vault.md), add the store signs and a reach. Give needs Refillable, Take needs Pressurized and Transfer needs Pressurized on the left and Refillable on the right. Pressurized steps upward from left to right. Refillable steps downward. Aim the horizontal wave’s arrow from the pressurized tank toward the refillable one.

In [Lodestone](04x-lodestone.md) use the same store signs as in Gale. A battery stores a pulse. A winding spends it. Transfer from the battery across Nib in 206.

### Combining properties

- **Wet + Flammable** in Flame or Frost. Touch the drop to the three peaks in either order with Give or Take and a reach. Draw bridges a gap of up to 20 units on the 300-unit pad and marks the join. Only the two property strokes count. Keep visible space around action and reach signs in both editors and saved slots. Draw opens a gap at incidental contacts after lift, preserving the sampled strokes for recognition and erasing. Assemble shows the drop touching the middle peak as one Target. On a horizontal Transfer wave the same two signs are separate endpoints, so their left and right positions still matter. Switching to Transfer clears this combined target.
- **Loose + Wet** in Flame, Frost, Gale and Lodestone. Add a drop beside the Loose curve for Push or Pull. The same piece must be free and wet. In Assemble choose Loose + Wet under Target.
- **Loose + Electrically conductive** in Spark. Add the Loose curve, a lightning bolt and a reach to Push or Pull. Draw down-left, across to the right and down-left again. In Assemble choose Loose + Electrically conductive under Target. The jumper qualifies, the mica sled and fixed steel do not.

### Drawing in each room

Every new slot opens with blank paper and an empty assembly. Guided rooms explain the role of each missing part. A completed mark gets a plain-language reading of its actual action, materials and reach. Players can use another combination or draw the signs in a different order.

For Transfer, read the source on the left and the target on the right. Show the direction the player drew or assembled. A long press erases an individual stroke. In Assemble, change From and To independently.

**Draw** opens blank paper or the original ink. Lift after each part. The pen leaves the line where it was drawn. Each recognised stroke takes its colour on lift and keeps it while you edit, including when you reopen the drawing. Unknown strokes stay plain. This works even when the whole drawing is incomplete or contradictory. There is no tracing guide or snapping. Long press a stroke to erase it. **Undo** removes the last addition or restores erased ink in its original position. The check saves any drawing, including a single unfamiliar stroke.

The recogniser reads each finished stroke in either direction. It checks small rotations before stretching the ink to fit a template. A clear sign can lean about 30° either way. Squares and diamonds are only 45° apart, so each gets up to 20° of correction. The check evaluates the whole combination. A vertical wave means **Give**. It can be narrow, lean to either side or have an extra bend. A V means **Take**. A horizontal wave means **Transfer**. For Give, wrapping a drop around the vertical wave works in either stroke order. Three connected peaks (`^^^`) mean **Flammable**. The peaks can be uneven and the third can finish with a flat crest. A droplet means **Liquid**, a diamond means **Meltable** and an upright triangle means **Hot**. An arch means **Ahead**. Its ends can tilt by up to 30° if the levelled shape clearly matches an arch. A single arrow points along a fixed row, column or diagonal. For Transfer it points from source to target within the next three cells or across Nib between opposite neighbours. Ahead uses the same rule and turns with Nib. For Give and Take it points from Nib to the selected cell. Draw the shaft and both wings in one stroke, returning to the tip between wings. The tip determines direction even when drawn in reverse. Arrows can lean up to 21° from a compass direction, leaving a 3° gap between directions. One or two circles or an open-bottom square bracket mean **Nearby**. Draw in any order. For Transfer leave more than 20 units between the two signs, with the source on the left and target on the right. The horizontal wave can sit above the pair. Missing or overlapping signs with ambiguous positions leave a Transfer unreadable. An extra unidentified or conflicting stroke prevents the entire mark from running.

Allow small backtracks, off-centre Vs and small gaps or overlaps where an outline closes. The ends can cross slightly, including a short hook where the triangle closes. An arrow can have a bowed shaft and unequal wings. The return between wings can fall short of the tip or overshoot it slightly. Compare the stroke as drawn so an extra line joining the ends cannot distort the corners. Leave a stroke plain if it fits two signs, a wave has no clear axis or an arrow points midway between two directions. The room and the other strokes never break a tie.

**Assemble** offers a separate draft. Its choices follow the [campaign lessons](05-mobile.md) while Draw recognises strokes independently. Start with the action choices open. Each pick opens the first missing part in order, from Action through Source (Transfer only), Target and Reach. Tap any part on the left to edit it in any order. Skip completed parts and show the finished glyph when all parts are set. Confirm to save. Transfer adds Source and keeps the target and reach. Changing either endpoint leaves the other intact. Changing to Give or Take removes the source. Undo restores it. Nearby uses one circle. The eight arrows surround the action’s range in the reach menu. A complete or cleared assembly can be confirmed. Switching modes never fills in a row from your ink or places a guide on the drawing.

### Notation studies for later trials

This study starts with a vertical wave, a droplet around it and a circle enclosing both. Read from the centre outwards. The proposal below keeps that familiar Heat · Liquid · Nearby sign and extends it to explain where the heat comes from. These are notation studies. Both input methods are available. Additional qualifier marks and joining two glyphs are design studies.

## Build a single mark

~~~text
      Inner stroke         Middle outline         Outer boundary

            S                  droplet                 circle
        give heat          to a liquid             within reach

      Read together       Split heat among liquid cells in Nib’s 3×3 area.
~~~

| Layer | Existing idea | Proposed extension |
|---|---|---|
| Inner stroke | A vertical wave gives, a valley takes, a horizontal wave transfers | The wave sends Nib’s resource out. The valley brings it back. Flame uses heat, Frost uses cold and Spark uses charge. The direction of the hand drawing the stroke does not matter. |
| Middle outline | Drop for liquid, diamond for meltable, three lobes for gas | The outline chooses a family. A simple open oval can mean any physical body when a property alone is sufficient. |
| Outer boundary | Full ring for nearby, upper arch for ahead, lower bow for behind | Ahead follows Nib's intended route, including when it turns downward. Prototype contact with a pair of short inward-facing brackets. Leave behind out of the first rooms. |
| Small additions | None needed for the simplest mark | A short property sign qualifies the middle outline. A single ring shares the pulse. Keep additions separable in the editor. |

The vertical wave and valley are complementary. Nib pays for heating and receives the energy removed by cooling. A full Nib cannot cool an object by drawing more energy. An empty store cannot warm one. Show the recognised result before release.

### Changing one part

| Inner | Middle | Outer | Result |
|---|---|---|---|
| Wave | Drop | Ring | Share heat among nearby liquid cells. |
| Valley | Drop | Ring | Draw heat from liquid cells in the 3×3 square until Nib is full. |
| Wave | Diamond | Ring | Share heat among nearby meltable solids. |
| Wave | Diamond with a split | Arch | Heat a brittle solid blocking the route. |
| Wave | Three peaks | Arch | Heat the first flammable obstruction ahead. |
| Wave | Three peaks | Ring | Share heat among nearby flammable objects. |

Flammability and ignition are separate. Burning timber has already received all the heat it can accept. The same sign can target another material capable of burning without requiring a timber outline.

### Read the silhouette

These enlarged text sketches show how little has to change. Look for the wave or valley, the droplet and the enclosing line. You can draw them in any order. In the right-hand mark, the lower half of the outside ring is open. The point of the drop stays upright even while Nib travels down.

~~~text
     Heat nearby liquid       Cool nearby liquid       Heat liquid ahead
           _____                    _____                    _____
        .-'     '-.              .-'     '-.              .-'     '-.
       /     /\    \            /     /\    \            /     /\    \
      |     /  \    |          |     /  \    |          '     /  \    '
      |    ( S  )   |          |    ( ∨  )   |               ( S  )
       \    '--'   /            \    '--'   /                 '--'
        '-._____.-'              '-._____.-'
~~~

When reduced to the spell strip, prioritise the inner stroke and the open or closed outer boundary. Keep a minimum gap between strokes so a closed drop cannot merge with the ring. Pressing a mark enlarges it and separates the three layers for inspection.

### Property signs

These small additions are proposals. The current Hot sign is a triangle. Wet uses the droplet as a qualifier in the two combinations above.

Keep the middle silhouette recognisable. Attach small marks at a consistent position on its shoulder. Test a split for brittle, a bead for wet, a pair of openings for porous and a short rising wave for hot. These describe present properties. A finger can lift one off without disturbing the rest of the mark.

A drop with a bead means wet liquid. A diamond with a bead means wet solid. The bead alone never means “water.” If a new liquid is wet, it will match. A drop with a rising wave on its shoulder selects hot liquids including molten glass. A pierced solid carrying a bead can select damp moss and damp wood alike.

Start with one added property per outline. Allow a second in the expanded editor when a room demonstrates a need. Keep the text reading available at small sizes. If the player has to count tiny cuts to tell two spells apart, simplify the signs or show them at larger scale.

## Proposed joins and separate steps

Give and Take use Nib as the other endpoint. The playable Transfer already links two property signs in one slot. A later experiment would let a player lift two complementary marks into one shared cell and join them with a continuous line. The join replaces the two implicit Nib endpoints with one direct channel through Nib.

~~~text
A   Separate cells, two opportunities to act

    [ ∨  hot  nearby ]       [ S  liquid  nearby ]
             1                          2
         hot → Nib                  Nib → liquid

B   Joined in one cell, one opportunity to act

    [ ∨  hot  nearby ─────── S  liquid  nearby ]
                         1
                    hot → liquid
~~~

These diagrams spell the outlines out in words for legibility. On the phone, each endpoint retains its own three nested strokes. Separate cells have a visible gap and their own slot numbers. A joined pair shares one base, one number and one continuous thread. Never use proximity of two icons to infer a link without a deliberate join action.

| Situation | Separate marks | Joined pair |
|---|---|---|
| Only a vent is near | Nib charges and can carry heat away. | The pair skips because no recipient matches. |
| Only a liquid is near | Flame Nib can spend its own heat, down to extinction. | The pair skips because no donor matches. |
| Both stay near for one second, Nib starts with 24 of 48 heat, Take first | Five Takes draw 5 × 0.8 = 4 heat. Five Gives send 5 × 4 = 20. Nib has 8 left before passive recovery. | Five pulses pass 20 directly. Nib's core is unchanged by the spell. |
| The vent moves out of range | Stored energy is still available for the next instruction. | The active channel breaks. Any undelivered heat stays at the source. |
| Nib's core is already full | Drawing skips. Giving may create room for the next draw. | The channel still works because it needs no storage. |

The one-second comparison uses [Flame’s cast limits](03-world.md#nibs-body) with one eligible donor, one recipient, uninterrupted full pulses and no passive exchanges. The proposed join uses the Transfer rate. A nearby drip could still cool Nib during either program.

### Rules for joining

- A pair takes one quantity from one endpoint and gives **that same quantity** to another. A valley and a wave for heat can join. Two waves cannot. A heat mark cannot directly join a water-mass mark.
- Each end has its own target description. A nearby hot donor and an obstructing liquid recipient can share one instruction. Each must match independently and be distinct. The [matching rules](02-glyphs.md#match-a-heat-rule) choose a compatible pair together.
- Join only two endpoints initially. One donor may share its fixed budget across a qualified group. Two donors never multiply a pulse's rate.
- Unjoining creates two ordinary cells, donor first. If there is no free cell, let the player choose which half to keep or cancel. Preserve both parts while editing.
- Pause before changing a join. Preview what would be given, who would pay and which objects would qualify. Empty previews are valid for later rooms along the route.

## Build a spell out of cells

Each pass runs left to right. Each successful mark lights up in the [compact phone controls](05-mobile.md#control-study--first-light-and-the-siphon). In the proposed join, a pair would light at both ends together. Do not draw a wiring puzzle on top of the reading order.

### Choosing reach in The Siphon

Draw a horizontal wave above a triangle on the left and a drop on the right for **Transfer · Hot → Liquid**. Draw a vertical wave inside a diamond for **Give · Meltable**. Nib pays for the glass.

Draw a circle for Transfer Nearby to reach the lava at the pool, or aim ↘ on approach. Transfer Ahead follows a straight line in the direction of travel and misses the side wells. It accepts the same ordered pairs as a fixed arrow. At the glass use Give Ahead for the adjacent barrier or Give Nearby to heat both panes.

### Later study · The Siphon as three marks

| Cell | Reading | When it becomes useful | When it falls quiet |
|---|---|---|---|
| 1 | Valley · Hot body · Nearby | Nib enters reach of the exposed vent. | No qualifying donor can give more or the core is full. |
| 2 | Wave · Liquid · Ahead | The pool obstructs the intended passage. | A continuous gap has opened or the pool is out of reach. |
| 3 | Wave · Brittle solid · Ahead | The glass is the next obstruction. | The pane loses the qualifying structure or a clear route opens. |

At the vent only **1** acts while Nib has room. Where the vent and pool overlap, **1** can draw and **2** can give in the same pass. Around the corner only 2 acts. On the climb the whole sequence can go quiet. Near the pane 3 acts repeatedly.

If cell 1 also matches hot mist, the same rule may harvest heat the player just spent. That changes the plume's energy and can encourage earlier condensation. Narrowing the donor to a hot solid face avoids that interaction if the vent surface qualifies. A third option is to join 1 and 2, leaving a slot free but losing the ability to store heat at the vent. The geometry determines which trade is worthwhile.

### How glyphs combine without a join

| First action | Physical consequence | Second action made possible or less useful |
|---|---|---|
| Heat wet fuel | Moisture leaves as vapour and the remaining fibres dry. | Heat dry fuel to ignite it, or take momentum from rising gas. |
| Extract pore water | The mat dries and Nib gains mass. | A heat glyph targeting flammable material can ignite the mat. A weak updraft now provides less acceleration. |
| Draw heat from vapour | Vapour can condense against a cooler surface. | A wet-surface rule may acquire a new target. Runoff may close the route. |
| Soften a pane | A brittle obstruction becomes a moving viscous mass. | A brittle rule stops. A broad liquid rule may keep heating the coating until it drains. |
| Share heat across several bodies | Several surfaces approach their thresholds together. | A different rule can finish one. Nib may also run out of heat before any changes phase. |

These interactions arise even if the spell never explicitly refers to the earlier cell. The dungeon itself holds the intermediate state.

## Extend to matter and motion

Draw two hooks joined by a rising diagonal for **Bind**. Add Loose, Heavy or both, then a reach. Assemble offers Bind from 14 The Undercroft. Only solid faces qualify, including the solid host of a wet object. See [Bind](04b-deepworks.md#bind).

Keep the wave and valley for heat. Test a cup-shaped stroke with a bead for taking water into cargo and an overturned cup for giving it back. The medium being moved is water mass, while the enclosing outline describes its host. A wet, porous solid can therefore supply water without being a liquid.

For momentum, test a curling stroke gathering into the centre for borrowing motion. Preserve the source's actual vector. The player cannot rotate the stroke to invent a favourable direction. The earlier Stir sketch is a possible visual root. Defer any outward counterpart until a room establishes a legitimate recipient and a useful effect within Nib's limited strength.

A single quantity should have the same visual root on both sides of a join. If water and heat are confused in a recognition trial, keep the words visible and revise the inner sign before introducing another family.

## Authoring on glass

1. Tap a slot to pause and edit it. Keep the chamber at its playing scale.
2. Draw on the sheet or switch to separate assembly controls. Preserve both drafts during editing.
3. Confirm the active draft or cancel. Preserve the original strokes on the strip and on reopening.
4. Enable **Glyph lines** to watch the glyph and the recipients light together during a transfer. An invalid combination can show individual stroke matches without moving heat. Use the debug stepper to check a single beat.

Compare three experiences using the same meanings. Prepared examples establish whether the puzzle makes sense. Piece assembly tests whether the language is understandable. Drawing tests whether the language is memorable and satisfying in the hand. Keep an accessible selection path for every meaning. Do not make recognition errors part of the puzzle.

## What to test early

- In First Light, begin with an empty slot. Try an incomplete drawing, confirm it and verify it stays visible without acting. Add the missing stroke and try again. After a win ask which layer would change if Nib should heat a different kind of thing.
- In Build 2, ask which cell acts first and which is checked next after a success. Show one complete skipped scan in slow motion.
- In Build 3, permit joining and separating the prepared heat marks. Predict what happens while only the source is present. Let a player actually see the stored charge difference.
- In Build 7, give someone an unseen target description, such as “cool the nearest wet solid.” Ask them to compose it, reverse its direction, then change only the scope. Compare recognition, correction effort and prediction of the resulting transfer.

Keep the cell language if people can infer a new combination from familiar parts. If they memorise whole icons, reduce the active vocabulary and make the reusable strokes more conspicuous before testing a larger spell grid.

## Deepworks strokes

In [the introductory levels](04b-deepworks.md#rooms-1528), the opening bubble explains the mechanic. The pad stays blank until the player draws. Assemble uses its usual action order and highlights only the player’s selection.

Use a right-facing chevron for Push and a left-facing one for Pull. Push and Pull require a target in every form. The open curve selects Loose, including free heavy blocks. The square selects Heavy, including fixed walls. Draw both signs for Loose or Heavy to act on the first match in reach. Draw an open-topped square cup for Pick up. Pick up requires Loose and a reach. It collects free pieces or scoops liquid, including liquid held inside a fixed object. A drop beside the curve means Loose + Wet for Push or Pull. Pick up uses the curve alone as its target. Add a reach to all three actions. Draw a Z alone for Drop. For Wait, begin with a downward stroke followed by a rightward stroke. For each additional beat add another vertical leg in the opposite direction and continue to the right. All legs form one continuous sign. Assemble shows the same shapes. The two editors use the same [grammar](02-glyphs.md).
