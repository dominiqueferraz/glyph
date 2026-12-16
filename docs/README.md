# Pip of the Flame

**Game design and playtest plan · Playable rooms 01–60 · 16 December 2026**

Pip wants to get out. You decide what Pip should do whenever the right things come within reach. The dungeon decides what follows.

![Pip passes a vent, heats water, melts glass and avoids a falling drop in The Siphon](../concepts/pip/sequence.png)

*Early concept sequence for The Siphon. In the playable room, rock covers the vent. Try Transfer from Hot to Liquid, then Give to Meltable. Change the reach on either glyph to compare where the heat goes. Returning drops refill the pool as the molten pane drags Pip down and drains away.*

## Where to start

For a summary of what changed through play, start with [Lessons from the playable rooms](09-design-decisions.md). For the first trial, read [The first minute](01-game.md#the-first-minute), [the two tutorials](04-dungeons.md#01--kindling) and [Build 1](07-plan.md#build-1--first-light). For the whole arc, read down the table. Use the [trial cards](08-trials.md) during trials to avoid seeing intended solutions first.

| Document | Decision it supports |
|---|---|
| [01 · The game](01-game.md) | What players control, what Pip wants, how a run ends and why to retry |
| [02 · Glyph behaviour](02-glyphs.md) | What a rule means, when it runs, how it chooses and why it skips |
| [02A · Drawing and combining glyphs](02a-composition.md) | How drawing and assembly express the same rule, plus proposed joins and extensions |
| [03 · Pip and the physical world](03-world.md) | How navigation, collisions, energy, matter and different clocks interact |
| [03A · The water cycle](03a-water.md) | Where the vapour goes, how it comes back, and how much heat Pip can lose on the way |
| [03B · Material behaviour](03b-materials.md) | How ash, smoke, wet films and molten glass emerge from shared processes |
| [03C · Material and property library](03c-library.md) | Twelve implemented materials, six candidates in later studies and thirty ideas in reserve |
| [04 · Dungeon book](04-dungeons.md) | Fifty-eight playable rooms and eight proposals, with layouts, budgets, alternative approaches and failure cases |
| [04A · Rethinking The Thaw](04a-thaw-study.md) | Proposed rooms 05–14, momentum and cargo tutorials, traps and a measured Three Chimneys sketch |
| [04B · The Deepworks](04b-deepworks.md) | Playable rooms 15–50, timed Wait, Heavy walls, carrying, slot increases and two new materials per ten rooms from 29 onward |
| [04C · Stars for replaying rooms](04c-stars.md) | Stars and replay goals for the playable rooms, with verified escapes in a separate solution key |
| [04D · The Kilns](04d-kilns.md) | Playable rooms 39–50 with twelve layouts, two escape programs per room and a comparison that breaks each feedback loop |
| [04E · Fourth stars](04e-fourth-star-study.md) | Six variations that can earn a star on the first escape, with tested programs and comparisons |
| [04F · The Frozen Coast](04f-frozen-coast.md) | Playable rooms 51–60, partial freezing, two solutions per room and a comparison that fails |
| [04G · Five forms of Pip](04g-campaign.md) | Flame and Frost, plus proposals for Spark, Gale, Lodestone and mixed environments |
| [05 · Playing on a phone](05-mobile.md) | Inspecting, composing, observing, rewinding, and reading the effects through art and sound |
| [06 · Technical design](06-technical.md) | Mobile project, simulation boundaries, saved attempts, level authoring and verification |
| [07 · Implementation plan](07-plan.md) | Eight independently playable deliveries, work order, checks and decisions |
| [08 · Trial cards](08-trials.md) | Short spoiler-light sessions, feedback prompts and a reusable record |
| [09 · Lessons from the playable rooms](09-design-decisions.md) | What the prototypes taught us, how to see it in play and what remains open |

## What is settled

Use **Pip of the Flame** on the cover and in the accessible title. Use **Pip** below the icon. The internal project name remains `glyph`.

- Pip always tries to reach the exit. The player cannot steer, drag, stop or aim Pip. The whole simulation may be paused.
- Glyphs operate on properties. Transfer selects a source and a target. Any intact cell with available heat can be Hot. A finite sequence is evaluated repeatedly while Pip moves. Unmatched instructions skip.
- Combustion products carry heat away. Ash can strike and part around Pip. Partly molten glass can drag Pip down and flow around the core as it melts. Derive these effects from shared physical properties wherever possible.
- Pip has finite heat, momentum and carrying capacity. Push and Pull act on both Pip and the selected face. A fixed wall stays put.
- Physical motion and glyph evaluation run at different rates. An interaction has a measurable cost, duration and effect.
- Water remains in circulation. Vapour can cool, condense and refill a passage. Cool mist and falling drops can draw heat from Pip. The same rules apply before and after Pip passes.
- Each development stage must give the player something complete to try on a phone, with earlier trials still available.

## What works today

Kindling and Thin Glass introduce the strokes before First Light and The Siphon. Their [layouts and measured outcomes](04-dungeons.md) describe the current game. Read later builds, notation studies and physical models as proposals unless a section explicitly describes a playable room. Automated playthroughs check the heat budgets, ash contact and the effect of changing reach. [The Thaw](04-dungeons.md#the-thaw) adds ten playable rooms after The Siphon. Ice, iron, rope and moss share the existing property vocabulary. The original later build proposals are still separate experiments. The first design bet is that changing **one rule** and seeing a different physical outcome will be rewarding even in a single shaft.

Kindling and Thin Glass have one slot. Rooms 03–22 have four. Rooms 23–48 have six. Rooms 49–60 have eight. Slots and both editor drafts start empty. The first four rooms explain the next part and show what each glyph does during play. Rooms 29, 34, 39 and 44 introduce a material with a brief hint before the first glyph. Room 37 shows what happens when a wick loses its support. Draw freely or assemble a separate mark from parts. The same grammar works across rooms. Each recognised stroke stays coloured throughout editing. A pulse shows which objects were reached. In [The Deepworks](04b-deepworks.md), five numbered rooms teach physical actions with trace guides and highlighted choices. Dots below a Wait glyph show its duration. One filled dot clears each beat.

The [Flutter app](../README.md) targets iOS and Android. All four rooms in Build 1 use the same glyph editor and simulation. The artwork and layouts come from the existing [Pip sequence](../concepts/pip/sequence.png), [cavern study](../concepts/walls/README.md) and [material library](../concepts/sprites/README.md).

## Decisions to make through play

| After | Question | Consequence |
|---|---|---|
| 1 | Does Pip feel autonomous and understandable? | Adjust propulsion and intent cues before adding another rule. |
| 2 | Can a player predict which rule acts next? | Choose how much of the running program to show. |
| 3 | Can a player read a temporary opening and the cost of getting wet? | Tune the cooling surfaces, drainage and exposure, then compare direct transfer with storing heat. |
| 4 | Can a player explain the entire Siphon escape? | Set the baseline for room length, energy margin and replay tools. |
| 5 | Does a rebound look deliberate and repeatable? | Decide whether momentum puzzles can carry a chapter. |
| 6 | Does cargo create a worthwhile choice? | Choose the smallest useful set of matter interactions. |
| 7 | Which input method lets a player express and correct a rule most easily? | Choose the primary authoring method and retain an accessible equivalent. |
| 8 | Which rooms invite a second, physically different solution? | Decide what to expand into a campaign. |

Use the [world document](03-world.md) for shared quantities and the [glyph document](02-glyphs.md) for matching rules. When either changes, recheck the room budgets and the affected trial cards together.
