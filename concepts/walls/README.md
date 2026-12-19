# Nib and the Living Script · Seeded caverns

Open [preview.html](preview.html) locally. Choose a layout, enter an unsigned 32-bit integer and select Apply. Shuffle picks another seed. Save SVG exports the current board with individual material groups. The preview illustrates wall generation only.

Keep the authored layout, generator version and seed together to reproduce a board. Use the layout for movement and collisions. The cutout, contour lines, grass and surface are decoration. The seed does not change connectivity or generate puzzle solutions.

The prototype handles the two supplied grids. It assumes one connected cavern without enclosed islands or diagonal-only joins, a single opening on the top row and 144-unit cells. Each map uses `#` for solid rock, `.` for open space and `L` for buried lava. Other letters mark Nib, the vent, wood, water and glass. Edges touching materials are locked. The remaining faces move within bounded distances before corner beveling and smoothing.

Run `node concepts/walls/build.mjs` from the project root to regenerate the offline preview and the SVG examples for seeds 17 and 83. The PNGs are review snapshots. Run `node concepts/walls/check.mjs` to verify repeatability, material placement and sampled cell coverage for seeds 0 through 999 on both grids. The tests sample centers of solid cells and nine positions in each playable and lava cell, with quadratic joins approximated by short segments. Extend validation before accepting arbitrary maps.
