"""Check Hollow Cube progression in docs/04j-hollow-cube.md, without room physics."""

import re
from collections import defaultdict
from pathlib import Path


ATLAS = Path(__file__).resolve().parents[1] / "docs/04j-hollow-cube.md"
FORM_CUTS = dict(Flame="A", Frost="F", Gale="G", Spark="S", Lodestone="M")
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


def read_atlas(text):
    routes = {}
    stations = set()
    repairs = {}
    for line in text.splitlines():
        if not line.startswith("| "):
            continue
        cells = [cell.strip() for cell in line.strip("|").split("|")]
        if re.fullmatch(r"[1-5][A-E][1-5]", cells[0]):
            room, title, exits, _ = cells
            assert room not in routes, room
            routes[room] = {}
            if "**Change**" in title:
                stations.add(room)
            for edge in exits.split(", "):
                dest, _, gate = edge.partition(" ")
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
    for room, exits in routes.items():
        for dest, gate in exits.items():
            assert routes[dest][room] == gate, (room, dest)
    return routes, stations, repairs


def actions(state, routes, stations, repairs):
    room, form, flags = state
    assert form in flags
    for dest, gate in routes[room].items():
        if not gate or gate in flags or gate == FORM_CUTS[form]:
            yield "walk " + dest, (dest, form, flags)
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
    for state in states:
        for _, dest in actions(state, *atlas):
            previous[dest].append(state)
            if dest not in seen:
                seen.add(dest)
                states.append(dest)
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


def check_retreats(routes, stations):
    # All paths are paired. Use only unconditional edges on this floor.
    for station in stations:
        queue = [station]
        seen = {station}
        for room in queue:
            for dest, gate in routes[room].items():
                if not gate and dest[0] == station[0] and dest not in seen:
                    queue.append(dest)
                    seen.add(dest)
        floor = {room for room in routes if room[0] == station[0]}
        assert seen == floor, ("No neutral return to", station, floor - seen)
    print("Every room has an ungated route to its floor’s station.")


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

    for action in ("walk 3C2", "walk 3C3", "repair Condenser", "change Frost"):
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
    check_retreats(atlas[0], atlas[1])
    reachable = check_graph(atlas)
    check_walk(text, atlas)
    check_returns(text, atlas)
    check_studies(atlas, reachable, "hollow-cube-studies.md", FORM_CUTS)
    check_studies(
        atlas, reachable, "hollow-cube-machines.md",
        ["Lodestone"] * 5 + ["Gale", "Frost"],
    )
