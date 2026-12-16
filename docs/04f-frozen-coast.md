# 04F · The Frozen Coast

[Five forms of Pip](04g-campaign.md) · [Glyphs](02-glyphs.md) · [Water](03a-water.md) · [Stars](04c-stars.md)

**Playable rooms 51–60.** Each room is nine squares wide and eleven to thirteen squares tall. A continuous ice sheet forms the walls. Water fills the passages, including a breach when a timber burns away. The glacier fills the space between the controls. Ice beyond the playable grid frames the room. A water-filled tunnel leads from each meltable exit seal to the edge of the screen. Pip can melt and swim into ice on all four borders. Only a marked exit leads out. Heat opens cracks where it lands. New ice joins the surrounding sheet. Orange circles mark the exits. None of the ten rooms uses fixed rock.

- **Beneath the Ice · 51–53.** Follow a bend, cut through an overhang or split a freeze between two wells under falling granite.
- **The Frozen Wreck · 54–56.** Breach the hull or swim around it. Push off an iron fitting, then choose between the upper and lower holds.
- **The Volcanic Shelf · 57–60.** Lava shares heat along the seabed. A lower channel can open while Pip is still swimming. Use that warmth or cut a new passage.

## Frost Pip

- Pip swims through liquid. A shelf leaves room to swim across if the opening is at least 0.56 square high. Even a thin shelf blocks vertical passage through its base.
- Each room starts with eight empty glyph slots and **0 of 8 heat**. The two segments under the snowflake hold four each. At zero Pip can move, carry, Take or Transfer. At eight Pip can still Give. A pause mark on a cast indicates a storage limit.
- **Take · Liquid** removes warmth first, then grows ice from the bottom of the square. A pulse can freeze half a cold square. Two pulses can freeze a whole one. Nearby includes Pip’s own square. Ice stops at Pip, granite and dropped loads. The inspector shows ice and liquid separately.
- **Give · Liquid** melts the ice beneath a liquid surface before warming the water. **Give · Meltable** opens solid ice. The next glyph sees the changed property. A whole square costs eight heat to thaw. Fitted ice is Heavy. A newly frozen block must touch a support to stay fixed. Loose ice rises through water and falls in air.
- **Contact** starts cooling water after five consecutive beats in the same square. A beat lasts 0.2 seconds. Contact removes ¼ heat each beat, freezing 1/32 of a cold square. The core stores what fits and the surroundings receive any excess. Use the heat to thaw a route before Pip gets caught.
- The crystal ring warns of a long stay. Leaving resets the count. Ice already formed stays behind. From the second contact pulse, if the ice meets the bottom of Pip, the attempt ends with “Pip froze in place.” An early failure prediction must still let this happen on screen. Wait delays the strip while the world keeps moving. Pausing stops both.

## Playtest key

Read left to right. K takes heat from Liquid, M gives to Meltable, B gives to Flammable, THM transfers from Hot to Meltable, C picks up, P pushes and PH pushes Heavy. Aim up (u), down (d), left (l), right (r), down left (z), down right (c) or Nearby (x). No suffix means Ahead. A number waits that many beats. The strip repeats.

Each pair earns different bonuses. Times run from release. All ten empty strips froze Pip in 4.6–18.4 seconds. The comparison strips also froze Pip. The replay tests cover these examples and every exit. Other solutions may exist.

| Room | First escape | Second escape | Comparison |
|---|---|---|---|
| 51 · First Rime | `Ku M` · 14.09 s · Follow the bend around the ice tongue. | `Ku Mr Cx` · 6.87 s · Cut through to the right and carry water out. | `Kd Mr` opens the right edge two squares above the exit. |
| 52 · A Cold Spark | `Kd Mu` · 7.98 s · Cut straight up through the shelf. It refreezes behind Pip. | `Kr M` · 7.03 s · Turn left under the shelf and leave it intact. | `Ku Mu` freezes the approach. |
| 53 · The Two Wells | `Kz Kc Mu Mu` · 5.47 s · Draw from both wells beneath the granite. | `Kz Kc Mu Mu 3 3` · 5.87 s · Space out the pulses to leave exactly half of each well frozen. | `Kx Kx Mu Mu` freezes Pip between the wells. |
| 54 · A Foothold | `Ku Kl Br Br Mr PHl` · 6.58 s · Burn through the beam and push off the ice on the left. | `Kl M` · 9.58 s · Swim over the hull without burning it. | `Kd Kl Br Mr` leaves Pip circling the beam. |
| 55 · The Last Degree | `THMx Kx Mr Pl` · 8.60 s · Transfer from the iron and push off before the water freezes. | `THMx THMx 3 Kx Kx Mr Mr` · 12.44 s · Transfer twice and wait before drawing from the water. No push needed. | `THMx Kx Mr` melts the inner seal but traps Pip in the starting pocket. |
| 56 · Let It Sink | `Kx Mr` · 10.40 s · Cross the upper hold as the granite sinks. | `Kl Pr Mr Mr 2` · 9.38 s · Push the granite right and cross the lower hold. | `Kl Mu` misses the right seal. |
| 57 · Trading Places | `Kr M` · 5.20 s · Freeze to the right and swim up. | `Ku M` · 5.40 s · Freeze above and swim right. | `Kl Mr` leaves Pip under the upper seal. |
| 58 · The Short Pool | `Kl Kl Kx Mr Mr` · 6.73 s · Cut straight through the double wall. | `Kl Mr` · 7.58 s · Follow the warm channel below the wall. | `Kl Mu` leaves the outer seal shut. |
| 59 · Borrowed Fire | `Kl M` · 4.02 s · Draw from the left and keep eight heat. | `THM` · 3.98 s · Transfer heat from the hot seam without Take. | `THMx` spreads the heat too widely. |
| 60 · Breakwater | `Kl Kx Mr Mu` · 7.19 s · Draw from the left first. Cut under the rising ice and thaw the exit above. | `Ku M` · 5.00 s · Freeze above Pip and swim down to the lower exit. | `THMx` leaves Pip beneath the right exit. |

## What to watch

- **51 · First Rime.** Ahead takes Pip through the upper bend. Change only Ahead to Right to swim straight through the wall in 6.67 seconds. Both routes thaw the seal in the last column. Try Give Liquid ↓ followed by Take Liquid → to see vapour trapped under a new shelf after 5.2 seconds.
- **52 · A Cold Spark.** Try two Take Liquid ↑, two Give Liquid ↓ and four Wait 3. Bubbles rise to the new shelf and condense. A scoop at depth lowers the connected surface beneath the ceiling.
- **53 · The Two Wells.** The fast strip leaves roughly 92% ice in each well. Two waits hold both shelves at 50%. The granite displaces liquid, so the remaining liquid need not fill the rest of the square.
- **54 · A Foothold.** The timber opening floods from the surrounding water. The other route preserves the beam and goes over it.
- **55 · The Last Degree.** The iron starts with 20 heat. Skip the push on the first route and Pip freezes at 4.80 seconds. The second route delays its Take until after two transfers.
- **56 · Let It Sink.** The granite can displace the last liquid above a partial shelf. The ice underneath still supports it. Try changing Wait 2 to Wait 1 to cross in fewer turns.
- **59 · Borrowed Fire.** The direct transfer uses no heat from Pip. The two routes reach the same exit about 0.04 seconds apart.
- **60 · Breakwater.** Cut the ice tongue loose and watch it rise. Without the first Take, Pip reaches the right edge below the exit and freezes. An empty strip freezes after 18.40 seconds.
