"""Build seeded Hollow Cube variants while preserving the authored walks."""
import argparse
import json
import random
import re
from pathlib import Path

import check_hollow_cube as cube


def variants(text, seed, swaps, budget):
    original, stations, repairs = cube.read_atlas(text)
    retreat = dict(re.findall(r"^\| ([1-5][A-E][1-5]) \| [^|]+\| [^|]+\| (\w+) \|", text, re.M))
    # Keep the opening, vertical progression, unique cuts and engraved
    # escape routes fixed. Relocate shutters onto optional passages.
    edges = [(a, b) for a, row in original.items() for b in row
             if a < b and a[0] == b[0]
             and not {a, b} & {"3C1", "3C2", "3D1", "3C3", "3D2"}
             and retreat[a] != b and retreat[b] != a]
    free = [(a, b) for a, b in edges if not original[a][b]]
    # Keep each shutter in its own region so it can still block early visits.
    pairs = [((a, b), (c, d)) for a, b in edges for c, d in free
             if a[0] == c[0] and original[a][b] in {"C", "R", "P"}]
    if not 1 <= swaps <= len(free):
        raise ValueError("Invalid number of shutters")
    rng = random.Random(seed)
    for _ in range(budget):
        routes = {room: row.copy() for room, row in original.items()}
        changes = []
        available = pairs.copy()
        for _ in range(swaps):
            if not available:
                raise ValueError("Too many shutters for this layout")
            (a, b), (c, d) = rng.choice(available)
            available = [(old, new) for old, new in available
                         if old != (a, b) and new != (c, d)]
            gate = original[a][b]
            routes[a][b] = routes[b][a] = ""
            routes[c][d] = routes[d][c] = gate
            changes.append(dict(gate=gate, old=[a, b], new=[c, d]))
        cube.check_retreats(routes, stations, retreat)
        yield (routes, stations, repairs), changes


def pair_rooms(report, changes, reachable):
    """Suggest optional Flame puzzles on newly open passages only."""
    if report["form"] != "flame" or not report["both"]:
        raise ValueError("Pairing needs a two-way Flame report")
    flame = {room for room, form, _ in reachable if form == "Flame"}
    passages = [change["old"] for change in changes if set(change["old"]) <= flame]
    rooms = report["rooms"]
    if not passages or len(rooms) < len(passages):
        raise ValueError("Need a two-way room for each eligible passage")
    return [dict(passage=pair, candidate=room)
            for pair, room in zip(passages, rooms)]


def construct(seed, swaps, budget, report=None):
    if not __debug__:
        raise RuntimeError("The progression checker requires Python assertions")
    text = cube.ATLAS.read_text(encoding="utf-8")
    for atlas, changes in variants(text, seed, swaps, budget):
        try:
            reachable = cube.check_graph(atlas)
            cube.check_walk(text, atlas)
            cube.check_returns(text, atlas)
            cube.check_recovery_examples(text, atlas, reachable)
            cube.check_studies(atlas, reachable, "hollow-cube-studies.md", cube.FORM_CUTS)
            cube.check_studies(atlas, reachable, "hollow-cube-machines.md",
                               ["Lodestone"] * 5 + ["Gale", "Frost"])
            cube.check_previous_room(atlas, reachable)
        except (AssertionError, KeyError) as error:
            print("Rejected variant", error)
            continue
        suggestions = pair_rooms(report, changes, reachable) if report else []
        return dict(seed=seed, changes=changes, passages=atlas[0],
                    optional_flame_trips=suggestions,
                    floors=[cube.floor_plan(atlas[0], f) for f in "12345"],
                    states=len(reachable))
    raise ValueError("No verified maze within the search budget")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--seed", type=int, default=17)
    parser.add_argument("--swaps", type=int, default=2)
    parser.add_argument("--budget", type=int, default=10)
    parser.add_argument("--output", type=Path)
    parser.add_argument("--rooms", type=Path, help="Two-way room constructor JSON")
    args = parser.parse_args()
    report = json.loads(args.rooms.read_text(encoding="utf-8")) if args.rooms else None
    result = construct(args.seed, args.swaps, args.budget, report)
    print(result["changes"])
    for trip in result["optional_flame_trips"]:
        room = trip["candidate"]
        if "outbound" in room:
            print(trip["passage"], room["outbound"][0]["strip"],
                  "and back", room["return"][0]["strip"])
        else:
            print(trip["passage"], room["grid"])
    if args.output:
        args.output.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
