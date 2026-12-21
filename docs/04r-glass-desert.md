# 04R · The Glass Desert

[Campaign order](04o-campaign-order.md) · [Material tests](../test/glass_desert_test.dart) · [The Electric Reef](04q-electric-reef.md)

**Spark · designs 121–130.** The tables use play numbers. The [Spark key](solutions.md#spark) gives both numbers and spells out every reach. Each room has six slots, one Escape star and a fewest-glyphs record. Hold a square for its material and current state. Tap a reed to preview its gust.

## What changes

- **Glass and ceramic.** A blue pane shows an insulated copper line. The cream ceramic bridge carries charge until a horizontal collision at 1.5 cells/s or faster. The matching sleeve exposes its copper at the same impact speed. A broken bridge and an exposed sleeve both remain movable.
- **Mass and drag.** A hollow jumper weighs 0.75 against the insulated sled’s 1.65 in Empty Shell. Under the same impulse the shell starts 2.2 times faster. A water film applies one quarter of normal ground friction and pitch applies 2.5 times normal friction.
- **Evaporation.** Each beat removes one eighth from the marked petrol tray. The pad makes contact at 2/8, on beat six. The tray has no ignition rule.
- **Heat.** When a pulse enters a filament, adjacent strips begin expanding. Two beats later they conduct for the rest of the attempt. A pulse already travelling keeps its path. A pulse crossing a jumper over a solder pad softens the joint. Keep the jumper over that pad for two beats to fuse it in place. Sliding off before it cools prevents the bond.

The [Exchange guide](04s-drowned-exchange.md) gives the oil, sealed shell and salt stop readings.

## Playtest key

Each comma separates slots. Wait counts beats. Give uses Nearby unless an arrow is shown. These [assembled programs](../test/star_programs.dart) repeat until escape.

**Route shorthand.** Give selects Chargeable and Take selects Charged. Push and Pull use Loose unless the strip names a different target. Pick up always uses Loose. Choose each property explicitly as shown in the [full solutions](solutions.md).

| Room | Decision | Verified strip |
|---|---|---|
| 103 Buried Copper | Slide the hollow jumper onto the left pad and clear the approach to the shaft. | Pull Nearby, Wait 3, Push ← |
| 121 Glass Hook | Move charge from the raised capacitor to the floor. Slide the left conductor as brine mixes under oil. | Take ↗, Give ↓, Push ← |
| 105 Soft Stop | Leave time for the ceramic to slow down. | Push →, Wait 2 |
| 106 Second Skin | Build speed to break the sleeve. | Push → |
| 120 Empty Shell | Time the lighter contact to cross the rail before it reaches the wall. | Wait 1, Push → |
| 135 Slow Lane | Start the water side before moving the jumper on pitch. | Push →, Wait 3, Push ←, Wait 2, Give |
| 129 Vanishing Film | Move the charge to the reserve under the drying tray. The other route uses the bent reed. | Take ↘, Pull →, Give ↙ |
| 117 Hot Wire | Heat the strip on the way to the far coil. | Push →, Push →, Give |
| 126 Return Span | Use the expansion below the filament to feed the far shutter. | Push ←, Push →, Wait 1, Give |
| 139 Silver Seam | Fuse the right jumper and leave the other two loose. | Push →, Wait 3, Push ←, Give |

In **Return Span**, try Push Loose ←, Push Heavy Nearby, Give Chargeable Nearby, Push Heavy Nearby, Push Heavy Nearby. The expanded strip keeps the return line connected as Nib circles back.
