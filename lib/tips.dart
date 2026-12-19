import 'shaft.dart';

// In star order, alongside the goals returned by Attempt.starGoals.
extension RoomTips on Level {
  List<String> get tips => switch (this) {
    Level.kindling => const [
      'Hold the timber over the opening. Which property makes it vulnerable to heat?',
    ],
    Level.thinGlass => const [
      'Glass and timber respond differently to heat. Inspect the pane.',
    ],
    Level.firstLight => const [
      'Compare the heat in Nib’s flame with the heat in the lava.',
      'Which reach keeps the side beams out of range?',
      'Watch where a wider reach sends heat once the first beam catches.',
    ],
    Level.siphon => const [
      'Follow the heat from the lava to the water. What changes as the pool warms?',
      'Compare the width of Nib’s path with the width of the roof.',
      'Look for a reach that can touch a pane off the path.',
    ],
    Level.frozenSill => const [
      'The pool and the ice can both absorb heat. Which one blocks Nib first?',
      'Look for a chance to refill before Nib leaves.',
      'Which property separates the ice from the water beside it?',
    ],
    Level.otherDiamond => const [
      'Inspect the glass and the ice. What do they have in common?',
      'Watch which surface Nib faces when the glyph first fires.',
      'Which surface is closest to the lava?',
    ],
    Level.foundry => const [
      'Inspect the hot metal before spending Nib’s flame.',
      'Look for donors within reach of each obstacle.',
      'Which obstacle still needs heat when Nib leaves the metal behind?',
      'Think of Nib’s flame as a way to carry heat between cells.',
    ],
    Level.coldShoulder => const [
      'Compare the two timbers’ positions relative to the hot iron.',
      'Watch which beam lies directly on Nib’s path.',
      'Look for a reach that can touch the lower beam from the start.',
    ],
    Level.longFuse => const [
      'A burning object can supply heat long after the first spark.',
      'Can one glyph keep working as Nib turns?',
      'Check which pane is near Nib before the climb begins.',
    ],
    Level.cistern => const [
      'Follow the rope down to the waterline.',
      'Look for properties shared by successive obstacles.',
      'What keeps the water on opposite sides apart?',
    ],
    Level.thirstyBanks => const [
      'Watch how the plants draw water from the channel.',
      'Which nearby material can keep absorbing heat?',
      'What can Nib warm using the flame alone?',
    ],
    Level.firebreak => const [
      'Two routes can draw heat from the same lava.',
      'Watch whether the moss loses water before Nib passes.',
      'Which flammable obstacle offers another way through?',
    ],
    Level.heatThief => const [
      'Look at what touches the ice from either side.',
      'Compare the iron’s heat before and after the first beat.',
      'What would let the pool spread farther sideways?',
    ],
    Level.threeChimneys => const [
      'Trace each chimney down to the shared passage.',
      'Can the same reach work in more than one shaft?',
      'Each successful climb remembers its chimney. Change which obstruction clears first.',
      'Water can give up heat even as it starts to freeze.',
    ],
    Level.corkLift => const [
      'Watch the cork bob at the surface. How far does it need to move?',
      'Look for something lighter than stone to push against.',
      'Watch the centre of the cork as it moves across the pool.',
    ],
    Level.interval => const [
      'Watch where the cork goes between beats.',
      'Look for a reach that follows Nib around the bend.',
      'Where does casting resume after the pause?',
    ],
    Level.kickoff => const [
      'Inspect the cork and the timber. What property do they share?',
      'What else blocks the exit after the wood clears?',
      'Look past the timber. Which loose material can Nib carry?',
    ],
    Level.drawbridge => const [
      'Moving the cork can also move Nib. Watch both paths.',
      'Check what each reach touches after the cork shifts.',
      'Look for a second angle on the cork once Nib moves.',
    ],
    Level.elbow => const [
      'Inspect both obstacles at the bend. Either may open a path.',
      'Which obstruction can Nib clear with repeated casts?',
      'Watch heat spread between neighbours.',
      'Which property singles out the pane?',
    ],
    Level.lastGrain => const [
      'Look above the sand for another way around it.',
      'Check how much sand fits in Nib’s hands.',
      'What blocks the space above the pile?',
    ],
    Level.drySpan => const [
      'Compare the path through the wood with the path along the ice.',
      'Which obstacles can Nib reach while moving?',
      'Watch what becomes loose when ice melts.',
    ],
    Level.spillway => const [
      'The rush and the pool share a water supply.',
      'Can Nib clear space in its hands every beat?',
      'Watch how far Nib travels while holding water.',
    ],
    Level.counterweight => const [
      'Notice how carrying sand changes Nib’s response to a push.',
      'Trace the upper route back to the first obstruction.',
      'Watch where a falling grain lands after Nib lets go.',
    ],
    Level.undercroft => const [
      'Look for a junction where a small change sends Nib down a different passage.',
      'Find a square of four open cells. What would bring Nib back to the first?',
      'Which surface can open a downward path without burning?',
    ],
    Level.rainRoom => const [
      'Watch where water collects beneath the rush.',
      'Which two obstacles lie along the same direction?',
      'Check whether the rush is still drawing water as Nib passes.',
    ],
    Level.skatingHall => const [
      'Compare the loose materials within reach at the start.',
      'Does the shortest route need sand at all?',
      'Each exit counts on a separate trip. Check the load before the turn.',
    ],
    Level.copperTree => const [
      'Trace the two routes away from the ice.',
      'Which other meltable surface is in reach?',
      'Watch where the meltwater collects.',
    ],
    Level.cathedral => const [
      'Work back from one opening at a time.',
      'Look for exits behind a single kind of obstacle.',
      'Try changing which branch opens first on each visit.',
      'Where can Nib release sand so gravity returns it to the pile?',
    ],
    Level.plug => const [
      'Watch the water level when Nib takes a scoop.',
      'Can Nib make space for the next scoop on every beat?',
      'Look for a source of water other than the rush.',
    ],
    Level.leak => const [
      'Inspect what is both wet and able to burn.',
      'Can one property combination narrow the search?',
      'Watch when Nib first lines up with the right passage.',
    ],
    Level.thawLine => const [
      'Melting changes both the water level and what floats on it.',
      'Which water is already loose at the start?',
      'Watch the rush rise before Nib reaches the beam.',
    ],
    Level.drip => const [
      'Check what the pumice holds in its pores.',
      'What can Nib do with a scoop before taking another?',
      'Watch where released water falls relative to the pumice.',
    ],
    Level.shuttle => const [
      'Trace the route from the water to each rush.',
      'Which obstacle lies closest to the left opening?',
      'Watch how clearing one rush changes access to the next.',
      'Look for a turn that brings Nib back around the braid.',
    ],
    Level.overTheCrest => const [
      'Watch the timing of the first scoop at the crest.',
      'What can thaw before Nib reaches the timber?',
      'Look for a route that opens above the ice.',
    ],
    Level.wrongBank => const [
      'Follow the water before choosing a bank.',
      'Can moving water clear the path by itself?',
      'Check which targets line up toward the opening.',
    ],
    Level.copperFork => const [
      'Which branch can open before the other one thaws?',
      'Watch where the first meltwater runs.',
      'Which property excludes both frozen surfaces?',
    ],
    Level.narrowLanding => const [
      'Compare the braid with the other flammable material.',
      'What can Nib reach from directly below?',
      'Look at how carrying water affects the turn.',
    ],
    Level.conservatory => const [
      'Inspect the braid before choosing a target.',
      'Which two obstacles line up with one opening?',
      'Keep track of the branch Nib takes after the first turn.',
      'Look for a place to release sand above the rush.',
    ],
    Level.firstDraw => const [
      'Notice how quickly Nib’s hands fill.',
      'Can Nib reuse the same scoop on later beats?',
      'Check what Nib is holding when casting pauses.',
    ],
    Level.tap => const [
      'Compare the heat delivered in one beat with the heat lost before the next.',
      'Can two pulses reach the same place before it cools?',
      'The next slot sees the result of the previous cast.',
    ],
    Level.hopper => const [
      'Check the loose material at two different heights.',
      'Can one release serve more than one scoop?',
      'Where is Nib when the sand starts falling?',
    ],
    Level.lowTide => const [
      'Watch what the waterline does after a scoop.',
      'Which actions can repeat without a pause?',
      'Check the last beat before Nib leaves the pool.',
    ],
    Level.pump => const [
      'Watch how far Nib travels with a load between beats.',
      'Where can a pause separate release from recoil?',
      'Which slots still fire together when a pause ends?',
    ],
    Level.returnFlame => const [
      'A burning object can become the next heat source.',
      'Compare a pair of quick pulses with slow warming.',
      'Watch which cast succeeds just before the pause.',
    ],
    Level.chimney => const [
      'Look for more than one source of heat.',
      'Which warm object can help clear the pane?',
      'Look for a surface that can absorb more than one pulse.',
    ],
    Level.wetFuse => const [
      'Watch the flax before it loses support.',
      'Where else can the pool’s water go?',
      'Watch what sustained heat does to liquid.',
      'Which other targets would a single property include?',
    ],
    Level.fork => const [
      'Trace the paths from both beams back to their common branch.',
      'Which beam can receive heat while Nib is still below the fork?',
      'Check where the first spark lands.',
      'Once one beam catches, what can it warm?',
    ],
    Level.dryWell => const [
      'Watch the moss draw water as the passage opens.',
      'Can Nib repeat the same delivery on every pass?',
      'Check where the last scoop lands.',
    ],
    Level.pendulum => const [
      'Watch when Nib comes within reach of the rush.',
      'Which glyphs can work on both passes?',
      'What other heat source could do some of the work?',
      'Can a change of position make a glyph skip a beat?',
    ],
    Level.rekindling => const [
      'Check which resin knot can supply heat to the next obstacle.',
      'Which reaches miss the upper knot on the return trip?',
      'Watch for a new donor after the first ignition.',
      'When does Nib pass close enough to the higher store?',
    ],
    Level.firstRime => const [
      'Watch what happens to the cold meter as ice melts.',
      'Can the same reach keep finding ice as Nib turns?',
      'Which water stays liquid long enough for a scoop?',
    ],
    Level.coldSpark => const [
      'Which pool gives Nib room to store more cold?',
      'Watch the last refill before the exit.',
      'Compare the two shelves from Nib’s starting position.',
    ],
    Level.twoWells => const [
      'Compare the wells on either side of Nib.',
      'Check which casts reach the same surface twice.',
      'Watch for liquid that keeps spending cold after the way opens.',
    ],
    Level.foothold => const [
      'Spending cold makes room to absorb more.',
      'Which surface can receive heat once Nib has room for cold?',
      'What other material can take the heat?',
    ],
    Level.fourthBeat => const [
      'Watch how long Nib stays in the water.',
      'Can one cast work again after the ice shifts?',
      'What can change the path without recoil?',
    ],
    Level.letItSink => const [
      'Watch what supports the granite when the ice thaws.',
      'Which liquid can Nib cool from more than one position?',
      'Look for a moment when the granite can slide sideways.',
    ],
    Level.tradingPlaces => const [
      'Freezing one branch can steer Nib into another.',
      'Which side passage could close before the turn?',
      'Watch the water above the junction.',
    ],
    Level.shortPool => const [
      'Watch the ice grow from the bottom of the pool.',
      'Can the same cell stay in reach for another beat?',
      'Check whether Nib can move on before the next pulse.',
    ],
    Level.borrowedFire => const [
      'A freezing pool releases heat. Where could it go?',
      'Look for water still in reach near the exit.',
      'Can the water warm something without Nib storing the heat?',
    ],
    Level.breakwater => const [
      'Check which direction is still open after the first freeze.',
      'What stops Nib from turning sideways?',
      'Which surface forms the floor of the junction?',
      'Find four connected cells where recoil could change the return path.',
    ],
    Level.buoyancy => const [
      'Ice can change which way Nib floats.',
      'Which liquid stays in reach the longest?',
      'Look at the cell Nib faces before moving.',
    ],
    Level.ballast => const [
      'Watch how a fixed wall affects Nib’s momentum.',
      'Where could a second impulse turn Nib back toward the start?',
      'Can growing ice steer Nib instead?',
    ],
    Level.competingSupply => const [
      'The rush and the ice compete for the same water.',
      'Watch the water level around the base.',
      'What changes the support under the rush?',
    ],
    Level.crossCurrent => const [
      'Follow the current before choosing which pool to cool.',
      'Look for a way to close the side passage.',
      'Which surface could keep Nib from descending?',
    ],
    Level.hotSpring => const [
      'Check how much cooling the spring needs before ice forms.',
      'Watch for a second pulse on the same cell.',
      'A little ice can remain even when Nib can pass.',
    ],
    Level.slipstream => const [
      'Watch the water Nib passes after the first thaw.',
      'Check the depth of the last available scoop.',
      'Which liquid can change state instead of moving?',
    ],
    Level.twinBells => const [
      'Compare the two branches before the first pulse.',
      'What would block the left passage first?',
      'Which pool could steer Nib away from the right?',
    ],
    Level.theKeel => const [
      'Trace the two openings back to their shared turn.',
      'Which cell could form a floor below Nib?',
      'Check what keeps the side passage frozen.',
    ],
    Level.theLoom => const [
      'Watch the sponge draw from the water below.',
      'Which liquid needs cold before the sponge can drain it?',
      'Look for water beyond the first sponge.',
    ],
    Level.undertow => const [
      'Look at how the junction changes as the first cell freezes.',
      'Which barrier lies directly beneath Nib?',
      'Can ice keep Nib level at the turn?',
      'What could close the downward passage early?',
    ],
    Level.saltLine => const [
      'Watch where the salt travels with the water.',
      'Check the first liquid Nib can reach.',
      'Which reach includes the cell above Nib before the turn?',
    ],
    Level.shallows => const [
      'Look for the shallowest barrier between Nib and the exit.',
      'Check how much liquid is left after freezing.',
      'When does the marked ice come within reach?',
    ],
    Level.splitPan => const [
      'Compare how much salt each side holds.',
      'Which pool could block the right branch?',
      'Check when the left passage starts to freeze.',
    ],
    Level.firstWash => const [
      'Fresh water gives brine room to dissolve more salt.',
      'Where will a released scoop mix with the pool?',
      'Look for a deep scoop that can travel past the last turn.',
    ],
    Level.saltWheel => const [
      'Observe the turn where the salt passage meets the pool.',
      'Find a two-by-two space with a wall close enough to affect Nib.',
      'Can a change in water level redirect Nib?',
    ],
    Level.whiteMortar => const [
      'Check which side still has room for dissolved salt.',
      'Can a scoop from one side reach the other?',
      'Watch what remains in Nib’s hands after the last wash.',
    ],
    Level.brineLock => const [
      'Compare the two upper cells before the brine moves.',
      'Which angle reaches the left cell from below?',
      'Watch when Nib passes beneath the right cell.',
    ],
    Level.saltMarsh => const [
      'Inspect the liquid in the salt passage.',
      'Watch where fresh meltwater joins the brine.',
      'Which pool is still deep enough after the passage opens?',
    ],
    Level.doubleWash => const [
      'Compare the two pools after the first thaw.',
      'When does the right pool come within reach?',
      'Check where a late refill goes.',
    ],
    Level.motherLiquor => const [
      'Watch which passage closes first as the brine cools.',
      'Trace the left route back to the nearest bend.',
      'Which cell could support Nib at the right turn?',
      'Look for ice that blocks the descent.',
    ],
    Level.firstDrops => const [
      'Watch what happens beneath the dripping stone when ice forms.',
      'Can the same cast work before and after the drop lands?',
      'Which water can Nib reach before it freezes?',
    ],
    Level.rainShadow => const [
      'Watch where the falling water collects.',
      'Check whether any liquid is still in reach after the thaw.',
      'Trace the shortcut all the way through the ice.',
    ],
    Level.highWater => const [
      'Look for a change in water level at the junction.',
      'Which barrier keeps Nib below the opening?',
      'Can ice hold Nib level with the side passage?',
    ],
    Level.catchBasin => const [
      'Follow the water from the stone into the basin.',
      'Where can the last pulse of cold go?',
      'Which reach misses the far corner?',
    ],
    Level.twinFalls => const [
      'Compare the water stored in the upper and lower stones.',
      'What could stop water from dripping out below the upper stone?',
      'Watch how long the space under the stone stays open.',
    ],
    Level.thinNeck => const [
      'Check which pool feeds the narrow passage.',
      'What else is in reach when Nib passes the upper pool?',
      'Watch for a second chance to cool the brine.',
    ],
    Level.iceRaft => const [
      'Inspect what holds the ice together.',
      'Which thaw leaves the support alone?',
      'What keeps the lowest piece attached?',
    ],
    Level.calving => const [
      'Watch the lower edge as the ice separates.',
      'Which surface closes the downward path?',
      'Look for a ledge that could steer Nib sideways.',
    ],
    Level.coldStorage => const [
      'Compare water stored in stone with water in the pool.',
      'Can the brine stay in reach for another pulse?',
      'When does the stone stop receiving water?',
    ],
    Level.icefall => const [
      'Trace the side passages back to the turn above the lower exit.',
      'What keeps the left passage closed?',
      'Which surface could stop Nib from dropping past the turn?',
      'Check what supports the lowest block.',
    ],
    Level.bankedFire => const [
      'Check how much cold Nib needs to spend before taking more.',
      'Look for liquid after the last warm surface.',
      'Watch the water above Nib before the flame catches.',
    ],
    Level.longBurn => const [
      'Notice which fuel is still within reach when the ice opens.',
      'What can thaw on the left before Nib moves?',
      'Which surface could close the other branch?',
    ],
    Level.fireTongue => const [
      'Compare the fuel and the ice as places to send heat.',
      'Watch the charcoal’s temperature before it catches.',
      'Can a narrower reach leave the fuel alone?',
    ],
    Level.flue => const [
      'Follow the path the heat takes up the flue.',
      'What water remains after the last thaw?',
      'Which pool is deep enough for a full scoop?',
    ],
    Level.hotCoals => const [
      'Watch which surface warms first as Nib spends cold.',
      'How long does charcoal need to stay hot?',
      'Look for a way to warm ice without touching the coals.',
    ],
    Level.kilnMouth => const [
      'Compare the timing of the thaw and the first spark.',
      'Can a reach follow the path around the turn?',
      'What stays liquid beyond the kiln?',
    ],
    Level.cinderLake => const [
      'Check which way the first patch of ice steers Nib.',
      'Watch the floor beneath Nib as it thaws.',
      'Which pool could form a ledge at the turn?',
    ],
    Level.emberStair => const [
      'Follow the drops past the warm fuel.',
      'What can warm the pool under the stone?',
      'Watch whether water reaches the stone before it freezes.',
    ],
    Level.afterglow => const [
      'Trace the upper junction before following the current.',
      'Where does the path first turn downward?',
      'What could reverse Nib’s course near the lower opening?',
      'Look for a two-by-two turn that includes the top junction.',
    ],
    Level.lastCrossing => const [
      'Compare the heat needed by the ice and the two fuels.',
      'Which property lets Nib warm ice alone?',
      'What could supply heat directly to the knot?',
      'Work back from the exit. Where could Nib still scoop after crossing the coals?',
    ],
    Level.openCircuit => const [
      'Hold a contact and follow the circuit. Where does the line break?',
    ],
    Level.shortBranch => const [
      'Count the edges to each coil. An open shutter can still attract the next pulse.',
    ],
    Level.passingContact => const [
      'Watch how long the jumper stays connected compared with the pulse’s travel time.',
    ],
    Level.steelReturn => const [
      'Watch where the jumper stops if it gets a moment to slide.',
    ],
    Level.breakBeforeMake => const [
      'When the first shutter opens, check which route is still shortest.',
    ],
    Level.drawIn => const [
      'Compare the distance to the two stores with the time it takes the jumper to move.',
      'Can the jumper travel while the strip is paused?',
      'What happens to a pulse in Nib’s reserve while casting pauses?',
    ],
    Level.inSeries => const [
      'Check both ends of the circuit. A gap at either end breaks the path.',
    ],
    Level.priority => const [
      'Look for two routes of equal length. Which neighbour gets checked first?',
    ],
    Level.followThrough => const [
      'Watch the pulse after it launches. It keeps the route it started on.',
    ],
    Level.theRelay => const [
      'Trace the circuit again after the first shutter opens.',
    ],
    Level.firstContact => const [
      'Tap the reed before release. When does its first gust arrive?',
    ],
    Level.crosswind => const [
      'Compare the direction of the gust with the jumper’s travel.',
    ],
    Level.afterthought => const [
      'Watch how far the jumper moves in a single beat.',
    ],
    Level.shelter => const [
      'Which contact stays protected when the reed blows?',
    ],
    Level.falseTwin => const [
      'Inspect both loose pieces. What property do they differ on?',
      'How much motion can one impulse start?',
      'Which property would rule out the decoy even at close range?',
    ],
    Level.handoff => const [
      'The shoe takes a beat to change contacts. Watch the opening beat closely.',
    ],
    Level.inTheLee => const [
      'Look for a quiet stretch long enough for a pulse to cross.',
    ],
    Level.roundAgain => const [
      'Trace the path back to the first shutter after it opens.',
      'Can one reach find the store from either side?',
      'Which four cells could bring Nib through the same shutter twice?',
    ],
    Level.quietBeat => const [
      'Compare the quiet part of the reed cycle with the time the pulse needs.',
    ],
    Level.eyeOfTheStorm => const [
      'Compare the paths to both shutters before moving either contact.',
      'When does the lower route become the shorter one?',
      'Which contact keeps the upper branch connected long enough?',
    ],
    Level.buriedLine => const [
      'Trace the buried path by holding a contact. Look for the gap between pads.',
    ],
    Level.glassHook => const [
      'Inspect the loose pieces before deciding which one needs to slide.',
    ],
    Level.softStop => const [
      'Watch how far the moving piece coasts between casts.',
    ],
    Level.secondSkin => const [
      'Check the jumper’s pads. Which edges can actually complete the circuit?',
    ],
    Level.emptyShell => const [
      'Watch what moves before the first cast is needed.',
    ],
    Level.slowLane => const [
      'Count the beats between the first connection and the pulse reaching the coil.',
    ],
    Level.lowFlame => const [
      'Look for a connection that lasts only briefly. When must the pulse arrive?',
    ],
    Level.hotWire => const [
      'Compare the jumper’s travel with the moment the store can launch again.',
    ],
    Level.returnSpan => const [
      'When the first pulse arrives, trace the return path again.',
    ],
    Level.silverSeam => const [
      'Check which contact stays live when the jumper crosses the seam.',
    ],
    Level.seaFan => const [
      'Trace each branch from the store. Where does the first gap appear?',
    ],
    Level.twinPools => const [
      'Compare the waterline in both pools with the height of the contacts.',
    ],
    Level.reefCrest => const [
      'Watch which piece is closest when the water settles.',
    ],
    Level.saltLace => const [
      'Inspect the loose pieces after the salt starts dissolving.',
    ],
    Level.ebbLine => const [
      'Follow the waterline as it passes the contact. How long is the gap closed?',
    ],
    Level.slackWater => const [
      'Look for a moment when the circuit stays connected for several beats.',
    ],
    Level.backwash => const [
      'Watch how a scoop changes the water level near the return path.',
    ],
    Level.rainFork => const [
      'Compare the branches as the water rises. Which contact changes first?',
    ],
    Level.undertowReef => const [
      'Watch the current move the jumper before it settles.',
    ],
    Level.twoTides => const [
      'Check the contact height on both sides as the tide changes.',
    ],
    Level.oilSlick => const [
      'Compare the oil layer with the conducting water beneath it.',
    ],
    Level.highBell => const [
      'Check which connection can reach the higher coil.',
    ],
    Level.ballastBell => const [
      'Watch when the moving weight brings the contacts level.',
    ],
    Level.saltPin => const [
      'Inspect the solid salt before and after the water reaches it.',
    ],
    Level.twinVaults => const [
      'Compare the lit bars on the two stores. Which one has a path to the coil?',
    ],
    Level.turnstile => const [
      'Follow the chevrons from the charged side. Can the pulse travel both ways?',
    ],
    Level.ebbReturn => const [
      'Which route becomes available when the first pulse returns?',
    ],
    Level.cutLoose => const [
      'Watch what the water holds in place as the level changes.',
    ],
    Level.lastSpark => const [
      'Compare the brine level with the contact height.',
      'Can the jumper coast while a different glyph works?',
      'Where will the brine land if Nib releases it in motion?',
      'Check the load as Nib turns toward the right passage.',
    ],
    Level.theExchange => const [
      'Follow the arrows from each store to the joint. Which way can a pulse cross?',
      'When does the higher contact join the live path?',
      'Which store has the shorter route to the lower coil?',
      'Watch which store refills and which one can reach the lower joint.',
    ],
    Level.firstBreath => const [
      'Trace the column above the vent. What will catch the wind first?',
    ],
    Level.airPocket => const [
      'Compare the air in Nib’s meter with the air in the capped tank.',
    ],
    Level.crossDraft => const [
      'Look for two tanks on the same diagonal. Which one holds air?',
    ],
    Level.wetHusk => const [
      'Inspect the seed’s weight. How much of it is water?',
    ],
    Level.shortGust => const [
      'A jet lasts only a few seconds. Look for air already stored near the vent.',
    ],
    Level.seedExchange => const [
      'Compare the tank under Nib with the one under the seed.',
    ],
    Level.ballastReturn => const [
      'Water weighs down both a seed and the wisp carrying it.',
    ],
    Level.catchTheGust => const [
      'What needs to be light enough when the first gust reaches it?',
    ],
    Level.twinLift => const [
      'Trace each column upward. Which lift can use air already in a tank?',
    ],
    Level.splitSky => const [
      'Watch where the first solid object catches the jet at the fork.',
    ],
    Level.pipeMouth => const [
      'Look at the weight of the object blocking the pipe.',
    ],
    Level.borrowedBreath => const [
      'Can the air travel between tanks without entering Nib’s reserve?',
    ],
    Level.highRegister => const [
      'Look along the row of tanks beyond Nib’s immediate neighbours.',
    ],
    Level.echoChamber => const [
      'Which tank is closest when Nib needs a refill?',
    ],
    Level.counterflow => const [
      'Watch how carrying water changes Nib’s speed against the jet.',
    ],
    Level.rainOrgan => const [
      'Which vent can borrow air while Nib keeps a reserve?',
    ],
    Level.upperGallery => const [
      'Check which tank comes within reach during the ascent.',
    ],
    Level.thirdStop => const [
      'Trace the vents in order of height. Where could Nib refill on the way?',
    ],
    Level.offBeat => const [
      'Compare the moment the load changes with the moment the jet starts.',
    ],
    Level.fullChorus => const [
      'Which store can supply air while Nib passes the first obstruction?',
    ],
    Level.sandLift => const [
      'Watch what sits directly above the vent before the wind starts.',
    ],
    Level.stoneSkip => const [
      'Stone stays down in a jet. What can move it sideways?',
    ],
    Level.dustLine => const [
      'Inspect the loose material beside the first column of air.',
    ],
    Level.windStair => const ['Look for a refill between the two lifts.'],
    Level.stoneSieve => const [
      'Check which pieces stay put in the wind and which can be carried.',
    ],
    Level.dryBank => const [
      'Where can Nib empty its hands before the next scoop?',
    ],
    Level.reverseDrift => const [
      'Watch where loose grains fall when Nib changes direction.',
    ],
    Level.sandglass => const [
      'Think about how the next grain reaches the narrow opening.',
    ],
    Level.brakeDust => const [
      'Watch how a load changes the distance Nib travels after an impulse.',
    ],
    Level.duneDivide => const [
      'Which loose piece blocks the branch you want to reach?',
    ],
    Level.corkSpire => const [
      'Compare the height of the cork with the top of the jet.',
    ],
    Level.twoSpeeds => const [
      'Watch Nib’s speed before and after taking on weight.',
    ],
    Level.thePlummet => const [
      'What could help Nib descend even while a vent is blowing?',
    ],
    Level.tightWeave => const [
      'Look for a place to empty Nib’s hands between narrow gaps.',
    ],
    Level.crossStitch => const [
      'Trace where each load goes after Nib crosses the first jet.',
    ],
    Level.underPressure => const [
      'Which object catches the current before Nib reaches it?',
    ],
    Level.highShelf => const [
      'Look for something Nib can reach from beneath the shelf.',
    ],
    Level.needleEye => const [
      'Check how much weight Nib carries at the narrowest point.',
    ],
    Level.crosswindCut => const [
      'Which air supply can reach across the path without a detour?',
    ],
    Level.forkedSpire => const [
      'Compare the obstructions at the bases of the two shafts.',
    ],
    Level.rainScreen => const ['Look for a pair of tanks aligned across Nib.'],
    Level.theDownpour => const [
      'Check the weight of the piece above the vent as the water falls.',
    ],
    Level.windfall => const [
      'Where does the load land if Nib releases it on the rise?',
    ],
    Level.stoneOrchard => const [
      'Which obstruction is too heavy for the jet alone?',
    ],
    Level.overUnder => const [
      'Compare the load Nib needs on the way up with the one needed on the way down.',
    ],
    Level.rainshadow => const ['Which seed stays dry long enough to rise?'],
    Level.theLastLedge => const [
      'Watch how far the first impulse carries the block before another cast.',
    ],
    Level.threeBends => const [
      'Trace the bends and mark where recoil would change Nib’s direction.',
    ],
    Level.stormLadder => const [
      'Compare the tanks at the first lift. Which can power it without using Nib’s air?',
      'Look for a reach that can serve more than one landing.',
      'Check where the final scoop can fall safely.',
      'How could the launch tank fill while Nib’s hands stay busy?',
    ],
    Level.theLastGale => const [
      'Trace the two descents back to the last place they share.',
      'Can the same cast find a different tank on the next pass?',
      'Watch how the load affects the first downward turn.',
      'Where is the last chance to recover air before the drop?',
    ],
    Level.throughStone => const [
      'Follow the arrows through the rock. Which magnet is in their path?',
    ],
    Level.twoTeeth => const [
      'Which magnet sits over the winding closest to Nib?',
    ],
    Level.featherweight => const [
      'Compare the magnet’s weight with the strength of the field.',
    ],
    Level.redEnds => const ['Trace the copper ceiling back to its switch.'],
    Level.ironBallast => const [
      'Inspect the water inside the magnet before it rises.',
    ],
    Level.acrossTheSeam => const ['Look for stores lined up across the seam.'],
    Level.wedge => const [
      'Watch how long the winding needs power to clear the gap.',
    ],
    Level.overhead => const [
      'Compare the width of the two fields beneath the magnet.',
    ],
    Level.runout => const [
      'Watch where the lighter magnet stops after leaving the field.',
    ],
    Level.twinGalleries => const [
      'Trace the field under each gallery before choosing one.',
    ],
    Level.heartwood => const [
      'Look for a switch connected to the copper ceiling.',
    ],
    Level.rainSeed => const [
      'How much of the magnet’s weight comes from water?',
    ],
    Level.fullShell => const ['Which stores can exchange a pulse across Nib?'],
    Level.borrowedLift => const [
      'Compare the charge in the battery with the winding above the lift.',
    ],
    Level.waxwing => const [
      'Check which magnet is in reach of the wide winding.',
    ],
    Level.twoMouths => const [
      'Look for a chance to recover power after clearing the first opening.',
    ],
    Level.rootLoop => const [
      'Trace the loop back to the store Nib passes twice.',
    ],
    Level.splitBark => const [
      'Which magnet needs to rise before Nib reaches the fork?',
    ],
    Level.graft => const [
      'Watch how the load changes while the winding is active.',
    ],
    Level.crownFork => const [
      'Compare the fields on the two sides of the fork.',
    ],
    Level.fallingStar => const [
      'Check the ring’s colour. Does it respond on the rise or the fall?',
    ],
    Level.brokenRing => const [
      'A pickup needs motion. Check the magnet’s speed at the ring.',
    ],
    Level.backstroke => const [
      'Watch which ring the magnet passes on its way down.',
    ],
    Level.farBank => const [
      'Look for a battery within reach before crossing to the far side.',
    ],
    Level.softLanding => const [
      'Notice how much speed the magnet loses at the pickup.',
    ],
    Level.breakaway => const [
      'What can make the magnet light enough to cross the ring?',
    ],
    Level.oldFooting => const [
      'Check which battery becomes reachable on the longer path.',
    ],
    Level.narrowWindow => const [
      'Watch the moment the magnet lines up with the pickup.',
    ],
    Level.splitPulse => const [
      'Which winding still holds power after the first crossing?',
    ],
    Level.fault => const [
      'Compare the magnet’s weight on either side of the gap.',
    ],
    Level.copperTwin => const [
      'Compare how the granite and the wet magnet respond to the same impulse.',
    ],
    Level.blindShaft => const [
      'Trace the field through the wall from each winding.',
    ],
    Level.longSlide => const ['Look for a second store along the slide.'],
    Level.heavyRain => const [
      'Compare the weights of the two striped pieces before powering the winding.',
    ],
    Level.emptyHusk => const ['Which piece needs to shed water to rise?'],
    Level.switchYard => const [
      'Which magnet can send a signal to the distant winding?',
    ],
    Level.secondPass => const [
      'A pickup fires only once. Watch what changes on the return trip.',
    ],
    Level.falseFloor => const [
      'Check what holds the piece up when the winding loses power.',
    ],
    Level.longWayUp => const ['Where can Nib reach a fresh pulse partway up?'],
    Level.twoWaysHome => const [
      'Compare the two exits with the reach of the wide winding.',
    ],
    Level.acrossThePool => const [
      'Compare the granite with the striped piece. Which responds to a field?',
    ],
    Level.clearWater => const [
      'Watch the ring on the return trip. Which direction fires it?',
    ],
    Level.warmSpan => const [
      'Check the magnet’s weight just before the field takes hold.',
    ],
    Level.floodLine => const [
      'Inspect the striped pieces. Which one is carrying water?',
    ],
    Level.saltTongue => const [
      'Where could Nib collect the pulse released by the rising magnet?',
    ],
    Level.lastPin => const ['Watch where the magnet crosses the last pickup.'],
    Level.iceSeat => const [
      'Where can Nib release water without wetting the magnet again?',
    ],
    Level.underpass => const [
      'Trace the field through the floor above the passage.',
    ],
    Level.bellRope => const [
      'Match the pickup’s colour to the direction the magnet must travel.',
      'Can a single reach serve two stores as Nib moves?',
      'Check where the last load falls relative to the magnet.',
      'What can move a pulse while Nib keeps the water?',
    ],
    Level.lastAnchor => const [
      'Watch which magnet crosses a ring on the way up.',
      'Which actions can repeat as the path bends?',
      'Trace the left branch back to the first change of direction.',
      'Check the colour of the brake and Nib’s load as the magnet passes.',
    ],
  };
}
