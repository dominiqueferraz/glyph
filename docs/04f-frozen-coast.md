# 04F · The Frozen Coast

[Five forms of Nib](04g-campaign.md) · [Glyphs](02-glyphs.md) · [Water](03a-water.md) · [Stars](04c-stars.md)

**Designs 51–60.** See [campaign order](04o-campaign-order.md) for play numbers. Granite borders the upper turns in A Cold Spark and The Two Wells. An extra water pocket beside Breakwater’s central channel changes which donor is nearest. These layouts keep the choice of where to freeze even when water can power Transfer. Each room is nine squares wide and eleven to thirteen squares tall. A continuous ice sheet forms the walls. Water fills the passages, including a breach when a timber burns away. The glacier fills the space between the controls. Ice beyond the playable grid frames the room. A water-filled tunnel leads from each meltable exit seal to the edge of the screen. Nib can melt and swim into ice on all four borders. Only a marked exit leads out. Heat opens cracks where it lands. New ice joins the surrounding sheet. Orange circles mark the exits. None of the ten rooms uses fixed rock.

- **Beneath the Ice · 51–53.** Follow a bend, cut through an overhang or split a freeze between two wells under falling granite.
- **The Frozen Wreck · 54–56.** Breach the hull or swim around it. Push off an iron fitting, then choose between the upper and lower holds.
- **The Volcanic Shelf · 57–60.** Lava shares heat along the seabed. A lower channel can open while Nib is still swimming. Use that warmth or cut a new passage.

## Frost Nib

- Nib swims through liquid. A shelf leaves room to swim across if the opening is at least 0.56 square high. Even a thin shelf blocks vertical passage through its base.
- Each room starts with eight empty glyph slots and **8 of 8 cold**. The snowflake count shows how much cold remains. A full pulse moves four. At zero Nib can move, carry, Take or Transfer. At eight Nib can still Give. A pause mark on a cast indicates a storage limit.
- **Thermal energy** starts at −8 for a full ice cell. Each full warming pulse adds four. The cell becomes water at 0. Cooling it reverses the scale.
- **Transfer · Liquid → Meltable** can freeze the source and thaw the target in the same pulse. Two full pulses exchange water at 0 and ice at −8. Hot matches neither. This also works in Flame.
- **Give · Liquid** removes warmth first, then grows ice from the bottom of the square. A pulse can freeze half a cold square. Two pulses can freeze a whole one. Nearby includes Nib’s own square. Ice stops at Nib, granite and dropped loads. The inspector shows ice and liquid separately.
- **Take · Liquid** melts the ice beneath a liquid surface before warming the water. **Take · Meltable** opens solid ice. The next glyph sees the changed property. A whole square costs eight heat to thaw. Fitted ice is Heavy. A newly frozen block must touch a support to stay fixed. Loose ice rises through water and falls in air.
- **Contact** starts cooling water after five consecutive beats in the same square. A beat lasts 0.2 seconds. Contact removes ¼ heat each beat, freezing 1/32 of a cold square. Contact uses available cold, then releases excess heat to the surroundings. Take cold back from the ice to thaw a route before Nib gets caught.
- The crystal ring warns of a long stay. Leaving resets the count. Ice already formed stays behind. From the second contact pulse, if the ice meets the bottom of Nib, the attempt ends with “Nib froze in place.” An early failure prediction must still let this happen on screen. Wait delays the strip while the world keeps moving. Pausing stops both.

## Checking the change of form

In First Rime, give cold upward and inspect the water before the next beat. A single pulse spends four cold and makes half a square of ice. The surface still matches Liquid. Take cold from that same Liquid to undo the change, or give a second pulse to freeze the square and use Take on Meltable. In Borrowed Fire, try the transfer below. Its heat moves directly from a Liquid cell to a Meltable one, leaving Nib’s reserve alone during the cast.

The [campaign replays](../test/campaign_test.dart) cover 128 Frost escapes. The [all-star key](solutions.md#frost) includes two bonus routes per room, the Breakwater variation and five Mastery routes. The four playtest keys also include one comparison strip per room. The glyphs that used to draw heat now give cold, and those that used to supply heat now take cold. The same reaches, physical actions and waits still work.

## Playtest key

Read left to right. GL gives cold to Liquid, AM takes cold from Meltable, AF takes cold from Flammable, TLM transfers heat from Liquid to Meltable. THM transfers from Hot to Meltable, C picks up Loose, PA pushes Loose or Heavy and PH pushes Heavy. Aim up (u), down (d), left (l), right (r), up left (q), down left (z), down right (c) or Nearby (x). No suffix means Ahead. A number waits that many beats. The strip repeats.

Each pair earns different bonuses. Times run from release. All ten empty strips froze Nib in 4.6–18.4 seconds. The comparison strips also froze Nib. The replay tests cover these examples and every exit. Other solutions may exist.

| Room | First escape | Second escape | Comparison |
|---|---|---|---|
| 51 · First Rime | `GLu AM` · 13.38 s · Follow the bend around the ice tongue. | `GLu AMr Cx` · 6.44 s · Cut through to the right and carry water out. | `GLd AMr` opens the right edge three squares above the exit. |
| 52 · A Cold Spark | `GLd AMu AMq` · 6.82 s · Cut straight up through the shelf, then thaw the exit up and to the left. It refreezes behind Nib. | `GLl AM` · 6.78 s · Turn left under the shelf and leave it intact. | `GLu AMu` freezes the approach. |
| 53 · The Two Wells | `GLz GLc AMu AMu` · 5.47 s · Give cold to both wells beneath the granite. | `GLz GLc AMu AMu 3 3` · 5.87 s · Space out the pulses to leave exactly half of each well frozen. | `GLx GLx AMu AMu` freezes Nib between the wells. |
| 54 · A Foothold | `GLu GLl AFr AFr AMr PHl` · 7.05 s · Burn through the beam and push off the ice on the left. | `GLl AM` · 9.44 s · Swim over the hull without burning it. | `GLu GLl AFr AMr` freezes Nib in the starting pocket. |
| 55 · The Last Degree | `THMx GLx AMr PAl` · 7.98 s · Transfer from the iron and push off before the water freezes. | `THMx 3 THMx GLx AMr` · 10.09 s · Transfer, wait, then transfer again before cooling the water. No push needed. | `THMx GLx AMr` melts the inner seal but traps Nib in the starting pocket. |
| 56 · Let It Sink | `GLx AMr` · 10.18 s · Cross the upper hold as the granite sinks. | `GLl PAr AMr AMr 2` · 9.38 s · Push the granite right and cross the lower hold. | `GLl AMu` misses the right seal. |
| 57 · Trading Places | `GLr AM` · 5.00 s · Freeze to the right and swim up. | `GLu AM` · 5.20 s · Freeze above and swim right. | `GLl AMr` leaves Nib under the upper seal. |
| 58 · The Short Pool | `GLl GLl GLx AMr AMr` · 6.73 s · Cut straight through the double wall. | `GLl AMr` · 8.03 s · Follow the warm channel below the wall. | `GLl AMu` leaves the outer seal shut. |
| 59 · Borrowed Fire | `GLl AM` · 4.00 s · Give cold to the left and use up all cold. | `TLM` · 3.98 s · Transfer from Liquid to Meltable along the route. | `THMx` spreads the heat too widely. |
| 60 · Breakwater | `GLl GLx AMr AMu` · 6.81 s · Give cold to the left first. Cut under the rising ice and thaw the exit above. | `GLu AM` · 5.00 s · Freeze above Nib and swim down to the lower exit. | `THMx` leaves Nib beneath the right exit. |

## What to watch

- **51 · First Rime.** Ahead takes Nib through the upper bend. Aim right and scoop to cut through the wall. Both routes thaw the seal in the last column. Try Take Liquid ↓ followed by Give Liquid → to see vapour trapped under a new shelf after 5.2 seconds.
- **52 · A Cold Spark.** Try two Give Liquid ↑, two Take Liquid ↓ and four Wait 3. Bubbles rise to the new shelf and condense. A scoop at depth lowers the connected surface beneath the ceiling.
- **53 · The Two Wells.** The fast strip leaves roughly 92% ice in each well. Two waits hold both shelves at 50%. The granite displaces liquid, so the remaining liquid need not fill the rest of the square.
- **54 · A Foothold.** The timber opening floods from the surrounding water. The other route preserves the beam and goes over it.
- **55 · The Last Degree.** The iron starts with 20 heat. Skip the push on the first route and Nib freezes at 4.20 seconds. The second route waits between its transfers and delays its Give until after both.
- **56 · Let It Sink.** The granite can displace the last liquid above a partial shelf. The ice underneath still supports it. Try changing Wait 2 to Wait 1 to cross in fewer turns.
- **59 · Borrowed Fire.** The direct transfer uses no heat from Nib. The two routes reach the same exit about 0.04 seconds apart.
- **60 · Breakwater.** Cut the ice tongue loose and watch it rise. Without the first Give, Nib reaches the right edge below the exit and freezes. An empty strip freezes after 18.40 seconds.
