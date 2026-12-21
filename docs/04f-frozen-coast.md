# 04F · The Frozen Coast

[Five forms of Nib](04g-campaign.md) · [Glyphs](02-glyphs.md) · [Water](03a-water.md) · [Stars](04c-stars.md)

**Designs 51–60.** See [campaign order](04o-campaign-order.md) for play numbers. Granite borders the upper turns in A Cold Spark and The Two Wells. An extra water pocket beside Breakwater’s central channel changes which donor is nearest. These layouts keep the choice of where to freeze even when water can power Transfer. Each room is nine squares wide and eleven to fifteen squares tall. A continuous ice sheet forms the walls. Water fills the passages, including a breach when a timber burns away. The glacier fills the space between the controls. Ice and exposed rock continue beyond the playable grid to frame the room. A marked tunnel may be open or sealed in ice. Check the route to the mouth as well as the last square. Nib can melt and swim into ice on all four borders. Only a marked exit leads out. Heat opens cracks where it lands. New ice joins the surrounding sheet. Orange circles mark the exits. Fixed rock supports fittings and lines the volcanic pockets. Ice outnumbers rock in all ten rooms.

- **Beneath the Ice · 51–53.** Follow a bend, cut through an overhang or split a freeze between two wells under falling granite.
- **The Frozen Wreck · 54–56.** Breach the hull or swim around it. Push off an iron fitting, then choose between the upper and lower holds.
- **The Volcanic Shelf · 57–60.** Iron plates conduct heat from enclosed lava along the seabed. A lower channel can open while Nib is still swimming. Use that warmth or cut a new passage.

## Frost Nib

- Nib swims through liquid. A shelf leaves room to swim across if the opening is at least 0.56 square high. Even a thin shelf blocks vertical passage through its base.
- Each room has eight slots. Read the current cold and maximum above the bar. A full thermal pulse moves four units. Zero and overflow end the run immediately.
- **Thermal energy** starts at −8 for a full ice cell. Each full warming pulse adds four. The cell becomes water at 0. Cooling it reverses the scale.
- **Transfer · Liquid → Meltable** can freeze the source and thaw the target in the same pulse. Two full pulses exchange water at 0 and ice at −8. Hot matches neither. This also works in Flame.
- **Give · Liquid** removes warmth first, then grows ice from the bottom of the square. A pulse can freeze half a cold square. Two pulses can freeze a whole one. Nearby includes Nib’s own square. Ice stops at Nib, granite and dropped loads. The inspector shows ice and liquid separately.
- **Take · Liquid** melts the ice beneath a liquid surface before warming the water. **Take · Meltable** opens solid ice. The next glyph sees the changed property. A whole square costs eight heat to thaw. Fitted ice is Heavy. A newly frozen block must touch a support to stay fixed. Loose ice rises through water and falls in air.
- **Contact** starts cooling water after five consecutive beats in the same square. A beat lasts 0.2 seconds. Contact removes ¼ heat each beat, freezing 1/32 of a cold square. Contact spends available cold. Take cold back from the ice to thaw a route before Nib gets caught.
- The crystal ring warns of a long stay. Leaving resets the count. Ice already formed stays behind. From the second contact pulse, if the ice meets the bottom of Nib, the attempt ends with “Nib froze in place.” An early forecast can stop playback before contact with “Nib would freeze in place.” Wait delays the strip while the world keeps moving. Pausing stops both.

## Checking the change of form

In First Rime, give cold upward and inspect the water before the next beat. A single pulse spends four cold and makes half a square of ice. The surface still matches Liquid. Take cold from that same Liquid to undo the change, or give a second pulse to freeze the square and use Take on Meltable. In Borrowed Fire, try the transfer below. Its heat moves directly from a Liquid cell to a Meltable one, leaving Nib’s reserve alone during the cast.

The [campaign replays](../test/campaign_test.dart) cover every Frost room. The [all-star key](solutions.md#frost) lists all bonus and Mastery routes.

## Playtest key

Read left to right. J binds Loose and JH binds Heavy. GL gives cold to Liquid, AM takes cold from Meltable, AF takes cold from Flammable, TLF transfers heat from Liquid to Flammable and TLM transfers heat from Liquid to Meltable. THM transfers from Hot to Meltable, C picks up Loose, D drops the load, PA pushes Loose or Heavy and PH pushes Heavy. Aim up (u), down (d), left (l), right (r), up left (q), up right (e), down left (z), down right (c) or Nearby (x). No suffix means Ahead. A number waits that many beats. The strip repeats.

Each pair earns different bonuses. The comparison strips and empty programs fail to escape.

| Room | First escape | Second escape | Comparison | Mastery | Mastery |
|---|---|---|---|---|---|
| 51 · First Rime | `TLMr TLMr` | `GLu AMr Cx` | `GLd AMr` | — |
| 52 · A Cold Spark | `AM TLMu` | `GLc AM` | `GLr AM` | — |
| 53 · The Two Wells | `GLz GLc AMu AMu` | `Cl Cr D` | `GLx GLx AMu AMu` | — |
| 54 · A Foothold | `GLu JH AFr AFr` | `GLu GLl AF AFr` | `GLu GLl AFr AMr` | — |
| 55 · The Last Degree | `Jx AMr PAl` | `THMx 3 THMx AF AMr` | `THMx GLx AMr` | — |
| 56 · Let It Sink | `AM TLFr` | `GLl PHr AM` | `GLx AMr` | — |
| 57 · Trading Places | `GLz TLFu` | `GLu AMr` | `GLl AMr` | — |
| 58 · The Short Pool | `GLl AFr` | `AF TLFr` | `GLl AMu` | — |
| 59 · Borrowed Fire | `GLl AM` | `TLM` | `THMx` | — |
| 60 · Breakwater | `GLl Jx AMr` | `Je AM` | `THMx` | `GLl AMr Jc` |

## What to watch

- **51 · First Rime.** The granite interrupts the upper bend. Compare the ice in the two gaps along the direct route.
- **52 · A Cold Spark.** Take and Transfer lets Nib swim left first. Give diagonally to keep the shelf intact.
- **53 · The Two Wells.** Water now replaces the upper granite beside the seal. Compare the cost of freezing both wells with scooping and dropping water. Nib starts with the full 29 cold.
- **54 · A Foothold.** The timber opening floods from the surrounding water. The other route preserves the beam and goes over it.
- **55 · The Last Degree.** Compare a short Bind and Push route with a delayed transfer.
- **56 · Let It Sink.** The granite can displace the last liquid above a partial shelf. The ice underneath still supports it. Compare a rightward push with transferring heat from the water to the timber.
- **57 · Trading Places.** Two iron plates separate the lower pool from the lava. Compare the exits through charcoal and ice. Nib starts at full cold, so spend some before taking more.
- **58 · The Short Pool.** A single lava cell lies under the iron cap beside the granite. Wet flax and charcoal both match Flammable. Watch which one the second cast reaches as the first burns away.
- **59 · Borrowed Fire.** A rock-lined pocket holds the lava below two iron plates bolted into the banks. Water touches the iron. With no casts, the first three beats stay clear of steam. Heat conducted through the plates can still boil water later. Transfer moves heat directly. Give spends cold from the reserve.
- **60 · Breakwater.** Three iron faces contain a single lava cell against the floor. Bind the cork before or after warming the right passage. Compare the cold remaining at the right exit.
