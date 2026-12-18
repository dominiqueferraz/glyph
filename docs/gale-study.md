# Gale · Three Seed Vault trials

[Campaign](04g-campaign.md#gale--151200) · [Material proposals](04l-property-plan.md#gale--151160--the-seed-vault) · [Simulation](../tool/gale_study.dart)

These early experiments predate the playable [Seed Vault](04t-seed-vault.md). The campaign uses finite compressed air. The study keeps the original experimental rules. Run `bin/flutter test --no-pub tool/gale_study.dart -r expanded`. The study uses the game’s navigation, casting, gravity, collision with walls, water pickup, payload limit and escape checks. It adds a straight upward force and two responses to rain in the test harness. All times below use 120 ticks per second.

## Catch a seed

Nib travels left across the top of a shaft. Leave with the seed. A stone of mass 1 and a seed of mass 0.5 start side by side. A two-second current lifts the seed into the crossing. The stone stays down. Pick up ← catches the seed at tick 216. Pick up ↖ catches it at 264, after the vent stops. The second catch finishes sooner (869 versus 898 ticks) because Nib carries the load for less of the trip. Pick up → misses. A single tick of the same force leaves both objects on the floor.

## Catch the waxed twin

Place the waxed seed on the left and a porous one on the right. Repeating Pick up Nearby takes the nearer porous seed at tick 216 in dry air. With rain, it takes the waxed seed at tick 336. The porous seed absorbs 0.25 mass, becomes too heavy to carry and stays down. The other sheds its drop.

There is a second solution in dry air. Wait 3, Wait 3, Pick up ↖ catches the waxed seed at tick 336. Aim straight up instead and Nib takes the porous one at exactly the same tick. The two catches look alike if the player cannot distinguish the coatings. Make that difference visible before assigning a goal.

Both catch trials check the carried object separately from the engine’s escape condition. Nib can leave empty-handed. Rain and vent duration are inputs to the experiment.

## Return with ballast

Nib starts below a water pocket on the left. The exit is down and right. The jet lifts Nib away from it. Every winning strip crosses the starting height again inside the shaft with water still aboard.

| Strip | Pickup ticks | Mass at exit | Escape |
|---|---|---:|---:|
| Pick up Nearby | 288, 312 | 0.5 | 11.53 s |
| Pick up ← | 384, 408 | 0.5 | 12.58 s |
| Pick up ←, Wait 3, Wait 3, Wait 3 | 456 | 0.25 | 12.61 s |

An empty strip, Pick up → and Pick up ← followed immediately by Drop all stall. The single scoop is enough because 2.25 units of steering thrust plus its weight of 1 exceed the vent force of 2.8 at rest. Empty, Nib cannot counter the jet. This is the strongest first trial for a room where the escape itself proves the lesson.

## Scope

The vent applies force divided by total moving mass at every tick, with a unit core mass for Nib. Loose pieces have equal exposed areas. Rain drops have negligible windage. Absorption combines vertical momenta and keeps the seed outline unchanged. Runoff is an approximation. There is no general airflow solver, player-controlled pressure, drying, shelter or pipe network. The return test runs the vent until an outcome or 20 seconds. These assumptions need review before introducing a Gale form.

## Proposed glyphs for a later trial

Use **compressed air** as the finite supply. Pressure is what a gauge shows. Flow is what moves the seed. An open outlet spends air over time. A closed outlet can hold a reserve without blowing.

| Glyph | Where the air goes | Decision |
|---|---|---|
| Give | From Nib into a reservoir with spare capacity | Start a jet or keep it blowing longer. |
| Take | From a pressurized reservoir into Nib | Weaken the jet and save air for later. |
| Transfer | From a pressurized source directly into another reservoir | Change which passage has lift, even if Nib is full. |

Keep the existing reach and property selection. A blocked destination must leave the source intact. The first comparison could use two vents under the same crossing. Transfer from the near vent to the far one lets Nib descend while lifting the seed ahead. Take alone lets Nib descend but leaves the seed on the floor. This comparison has not been simulated.
