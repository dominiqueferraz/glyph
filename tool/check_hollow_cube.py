"""Check Hollow Cube progression in docs/04j-hollow-cube.md, without room physics."""

import re
from collections import Counter, defaultdict
from itertools import product
from pathlib import Path


ATLAS = Path(__file__).resolve().parents[1] / "docs/04j-hollow-cube.md"
FORM_CUTS = dict(Flame="A", Frost="F", Gale="G", Spark="S", Lodestone="M")
SHUTTERS = dict(C="Frost", R="Gale", P="Spark", K="Lodestone", V="pilot", D="arch")
# Room, required form, permanent effect, prerequisite effects.
OBJECTIVES = {
    "4E4": ("Spark", "pilot", set()),
    "2A5": ("Frost", "W", {"pilot"}),
    "1E5": ("Lodestone", "H", {"W"}),
    "2C1": ("Frost", "wave", set()),
    "4A1": ("Gale", "peaks", set()),
    "5E5": ("Flame", "arch", {"H"}),
    "5A1": ("Lodestone", "L", {"H"}),
}
FINISH = {effect for _, effect, _ in OBJECTIVES.values()}
START = ("3C1", "Flame", frozenset({"Flame", "B"}))


def floor_plan(routes, floor):
    lines = []
    for y in "12345":
        row = []
        links = []
        for x in "ABCDE":
            room = f"{floor}{x}{y}"
            exits = routes[room]
            vertical = "".join(
                exits.get(f"{int(floor)+step}{x}{y}", "·") or "o"
                for step in (-1, 1)
            )
            row.append(room + vertical)
            if x != "E":
                gate = exits[f"{floor}{chr(ord(x)+1)}{y}"]
                row.append("─" + (gate or "─") + "─")
            if y != "5":
                links.append(exits[f"{floor}{x}{int(y)+1}"] or "│")
        lines.append("".join(row))
        if links:
            lines.append(" " + "       ".join(links))
    return "\n".join(lines)


def read_atlas(text):
    routes = {}
    stations = set()
    repairs = {}
    retreat = {}
    for line in text.splitlines():
        if not line.startswith("| "):
            continue
        cells = [cell.strip() for cell in line.strip("|").split("|")]
        if re.fullmatch(r"[1-5][A-E][1-5]", cells[0]):
            room, title, exits, step, encounter = cells
            assert title and encounter, room
            retreat[room] = step
            assert room not in routes, room
            routes[room] = {}
            if "**Change**" in title:
                stations.add(room)
            for edge in exits.split(", "):
                dest, _, gate = edge.partition(" ")
                assert dest not in routes[room], (room, dest)
                routes[room][dest] = gate.strip("()")
        elif len(cells) == 5 and cells[3] in FORM_CUTS:
            chamber, room, form, reward, _ = cells
            assert form in FORM_CUTS and form != reward, line
            repairs[room] = (form, reward, chamber)

    assert len(routes) == 125 and len(repairs) == 4
    chain = ["Flame", "Frost", "Gale", "Spark", "Lodestone"]
    assert {(form, reward) for form, reward, _ in repairs.values()} == set(
        zip(chain, chain[1:])
    ), "Each newly restored form must activate the next chamber"
    assert stations == {f"{i}C3" for i in range(1, 6)}
    assert routes["3C1"].pop("Outside") == "final"
    cube = {"".join(p) for p in product("12345", "ABCDE", "12345")}
    assert routes.keys() == cube
    for room, exits in routes.items():
        neighbours = {
            other for other in cube
            if sum(abs(ord(a) - ord(b)) for a, b in zip(room, other)) == 1
        }
        assert exits.keys() == neighbours, (room, exits.keys() ^ neighbours)
        for dest, gate in exits.items():
            assert routes[dest][room] == gate, (room, dest)
    for floor in "12345":
        plan = text.split("## Floor " + floor)[1].split("```text\n")[1].split("\n```")[0]
        assert plan == floor_plan(routes, floor), floor
    details = set()
    for line in text.splitlines():
        if re.match(r"^\| [A-E][1-5] \|", line):
            column, *floors = line.strip("|").split("|")
            assert len(floors) == 5 and all(item.strip() for item in floors), line
            for floor, item in enumerate(floors, 1):
                room = str(floor) + column.strip()
                assert room not in details, room
                details.add(room)
    assert details == cube, cube ^ details
    check_retreats(routes, stations, retreat)
    return routes, stations, repairs


def actions(state, routes, stations, repairs):
    room, form, flags = state
    assert form in flags
    for dest, gate in routes[room].items():
        if not gate or SHUTTERS.get(gate, gate) in flags or gate == FORM_CUTS[form]:
            if room == "3C2" and dest in {"3C3", "3D2"} and "shoot" not in flags:
                continue
            yield "walk " + dest, (dest, form, flags)
    if room == "3C2" and "shoot" not in flags:
        yield "root shoot", (room, form, flags | {"shoot"})
    if room in stations:
        for other in (FORM_CUTS.keys() & flags) - {form}:
            yield "change " + other, (room, other, flags)
    if room == "3C3":
        yield "divert", (room, form, flags ^ {"B", "T"})
    if room in repairs:
        required, reward, name = repairs[room]
        if form == required and reward not in flags:
            yield "repair " + name, (room, form, flags | {reward})
    if room in OBJECTIVES:
        required, effect, needs = OBJECTIVES[room]
        if form == required and needs <= flags and effect not in flags:
            yield "solve", (room, form, flags | {effect})


def check_graph(atlas):
    # Explore skipping repairs, changing back, and either spout setting.
    states = [START]
    seen = {START}
    previous = defaultdict(list)
    crossed = set()
    routes = atlas[0]
    for state in states:
        room, form, flags = state
        if "shoot" not in flags:
            assert room in {"3C1", "3C2", "3D1"} and form == "Flame"
        assert room[0] != "1" or "W" in flags
        assert room[0] != "5" or "H" in flags
        for action, dest in actions(state, *atlas):
            if action.startswith("walk "):
                crossed.add((room, dest[0]))
            previous[dest].append(state)
            if dest not in seen:
                seen.add(dest)
                states.append(dest)
    assert crossed == {(a, b) for a in routes for b in routes[a]}
    print(f"{len(crossed)//2} passages crossed both ways.")
    # The Lens latch raises the wick. Check which form actually seats it.
    raised = {
        (room, form)
        for (_, _, flags), sources in previous.items() if "L" in flags
        for room, form, before in sources if "L" not in before
    }
    assert raised == {("5A1", "Lodestone")}, ("Unexpected wick activation", raised)
    goals = [s for s in states if s[:2] == START[:2] and FINISH <= s[2]]
    assert goals, "No route to the final Flame sequence"
    assert {room for room, _, _ in seen} == atlas[0].keys()
    # Walk backwards over real directed edges. Repairs cannot be undone.
    safe = set(goals)
    for state in goals:
        for source in previous[state]:
            if source not in safe:
                safe.add(source)
                goals.append(source)
    assert seen == safe, ("Stranded state", next(iter(seen - safe)))
    print(f"All {len(seen)} reachable states can finish at the North Door.")
    return seen


def previous_room(state, origin):
    # A failed strip has no persistent fields. Recovery never runs a gate
    # check or reads the flags that were current on the way in.
    room, form, flags = state
    assert origin is not None
    return (origin, form, flags), room


def check_previous_room(atlas, safe):
    # Explore entrance history separately from the ordinary finish proof.
    # Both lanes of the moth passage have the same campaign endpoints.
    visits = [(START, None)]
    seen = set(visits)
    cases = set()
    for visit in visits:
        state, origin = visit
        room, form, flags = state
        next_visits = []
        if origin is not None:
            assert origin in atlas[0][room]
            back = previous_room(state, origin)
            assert back == ((origin, form, flags), room)
            assert back[0] in safe and previous_room(*back) == visit
            next_visits.append(back)
            if (origin, room, form) == ("2D1", "2C1", "Flame"):
                cases.add("flooded arrival")
            if origin == "3C1" and room == "3C2" and "shoot" in flags:
                cases.add("rooted shutter")
        for action, dest in actions(state, *atlas):
            if action.startswith("walk "):
                next_visits.append((dest, room))
            else:
                next_visits.append((dest, origin))
                if origin is not None:
                    cases.add(action.split()[0])
        for target in next_visits:
            if target not in seen:
                seen.add(target)
                visits.append(target)
    assert {"flooded arrival", "rooted shutter", "repair", "solve", "change", "divert"} <= cases
    print(f"Previous room verified for {len(seen)-1} arrival states.")


def check_retreats(routes, stations, retreat):
    # Follow the actual engraved directions, including from locked approaches.
    longest = Counter()
    for start in routes:
        room = start
        steps = 0
        while room not in stations:
            dest = retreat[room]
            assert dest[0] == room[0] and routes[room][dest] == "", (room, dest)
            steps += 1
            assert steps <= 5, start
            room = dest
        assert retreat[room] == "Here"
        longest[room] = max(longest[room], steps)
    print("Longest neutral returns:", sorted(longest.items()))
    gates = Counter(g for a in routes for b, g in routes[a].items() if a < b)
    assert gates[""] == 148 and gates["B"] == gates["A"] == 1
    print("125 landing details verified. 150 passages initially blocked.")


def check_recovery_examples(text, atlas, reachable):
    section = text.split("## Traversal and recovery")[1].split("## One complete route")[0]
    walks = re.findall(r"[1-5][A-E][1-5](?: → [1-5][A-E][1-5])+", section)
    assert len(walks) == 4
    archive, wave, condenser, hoist = [walk.split(" → ") for walk in walks]
    assert wave[-1] == condenser[0] == "2C3"
    examples = [
        (archive, "Gale", "Spark", "pilot", ["change Spark"]),
        (wave + condenser[1:], "Flame", "Flame", "Frost",
         ["repair Condenser", "change Frost"]),
        (hoist, "Frost", "Lodestone", "H", ["change Lodestone"]),
        (hoist, "Frost", "Spark", "Lodestone", ["change Spark"]),
    ]
    for path, form, earned, missing, changes in examples:
        states = [s for s in reachable if s[:2] == (path[0], form)
                  and earned in s[2] and missing not in s[2]]
        assert states, (path, form, missing)
        for state in states:
            for room in path[1:]:
                state = dict(actions(state, *atlas))["walk " + room]
            for action in changes:
                state = dict(actions(state, *atlas))[action]
            if missing != "Lodestone":
                for room in reversed(path[:-1]):
                    state = dict(actions(state, *atlas))["walk " + room]
                assert "solve" in dict(actions(state, *atlas))
    print("Recovery examples verified with restored and missing forms.")


def check_walk(text, atlas):
    state = START
    visited = [state[0]]
    changes = 0

    def take(action):
        choices = dict(actions(state, *atlas))
        assert action in choices, (state, action, choices.keys())
        return choices[action]

    section = text.split("## One complete route\n")[1].split("\n## ")[0]
    for line in section.splitlines():
        if not line.startswith("| ") or " · " not in line:
            continue
        label, path = line.strip("| ").split(" | ")
        form, task = label.split(" · ")
        rooms = path.split(" → ")
        assert (rooms[0], form) == state[:2], line
        for dest in rooms[1:]:
            if state[0] == "3C2" and "shoot" not in state[2]:
                state = take("root shoot")
            state = take("walk " + dest)
            visited.append(dest)
        if task.startswith("Repair "):
            state = take("repair " + task.split()[1])
        if task.split()[-1] in FORM_CUTS:
            state = take("change " + task.split()[-1])
            changes += 1
        elif state[0] in OBJECTIVES and not task.startswith("Inspect "):
            state = take("solve")
    assert state[:2] == START[:2] and FINISH <= state[2]
    assert (len(visited) - 1, len(set(visited)), changes) == (124, 75, 8)
    print("Example walk verified. 124 crossings, 75 rooms, 8 form changes.")


def check_returns(text, atlas):
    section = text.split("### Return walks\n")[1].split("\n## ")[0]
    state = START

    def take(action):
        choices = dict(actions(state, *atlas))
        assert action in choices, (state, action)
        return choices[action]

    for action in ("walk 3C2", "root shoot", "walk 3C3", "repair Condenser", "change Frost"):
        state = take(action)
    rows = re.findall(r"^\| (\w+) \| ([BT]) \| (.+) \|$", section, re.M)
    assert [(form, feed) for form, feed, _ in rows] == [
        ("Frost", "B"), ("Frost", "T"), ("Flame", "T"), ("Frost", "T")
    ]
    for index, (form, feed, path) in enumerate(rows):
        if index == 1:
            state = take("divert")
        if form != state[1]:
            state = take("change " + form)
        assert feed in state[2]
        rooms = path.split(" → ")
        assert rooms[0] == state[0] == rooms[-1] == "3C3"
        if index < 2:
            approach = rooms.index("2B3")
            assert rooms[approach - 1] == "2A3"
            assert rooms[approach + 1] == ("2B2" if feed == "B" else "2A3")
        else:
            assert "3E3 → 3E4 → 2E4 → 3E4 → 3E3" in path
            assert path == rows[2][2]
        for dest in rooms[1:]:
            state = take("walk " + dest)
            if dest == "2B3":
                exits = dict(actions(state, *atlas))
                assert ("walk 2B2" in exits) == (feed == "B")
                assert "walk 2A3" in exits
    print("Four return walks verified across both feeds and both shelf approaches.")


def check_studies(atlas, reachable, filename, expected_forms):
    text = ATLAS.with_name(filename).read_text(encoding="utf-8")
    rooms = set(re.findall(r"\b[1-5][A-E][1-5]\b", text))
    assert rooms <= atlas[0].keys(), rooms - atlas[0].keys()
    walks = re.findall(r"^\| (\w+) \| ([^|]+) \|", text, re.M)
    walks = [(form, path.split(" → ")) for form, path in walks if "→" in path]
    assert sorted(form for form, _ in walks) == sorted(expected_forms), filename
    for form, path in walks:
        assert path[0] == path[-1] and len(set(path)) >= 3
        states = {s for s in reachable if s[:2] == (path[0], form)}
        for room in path[1:]:
            states = {
                dest for state in states for action, dest in actions(state, *atlas)
                if action == "walk " + room
            }
            assert states, (form, path, room)
    print(f"{filename}: {len(walks)} optional walks verified.")


if __name__ == "__main__":
    text = ATLAS.read_text(encoding="utf-8")
    atlas = read_atlas(text)
    reachable = check_graph(atlas)
    check_previous_room(atlas, reachable)
    check_recovery_examples(text, atlas, reachable)
    check_walk(text, atlas)
    check_returns(text, atlas)
    check_studies(atlas, reachable, "hollow-cube-studies.md", FORM_CUTS)
    check_studies(
        atlas, reachable, "hollow-cube-machines.md",
        ["Lodestone"] * 5 + ["Gale", "Frost"],
    )
