#!/usr/bin/env python3
"""Generate candidate spirit worlds, and move approved ones into the game.

A spirit world is 2 x 2 chunks, each CHUNK meters square. The approved
worlds are laid side by side like tiles behind the shop's otherworld door, and
walking off one world's edge walks into the next, so the spirit world seems
endless. The first approved world is home: the shop door, the chest, the
sanctuary with its summoning circle and the research desk stand in its middle,
so every world keeps that clearing free. Everything else is generated from a
seed: the ground colors, the harvestable trees, ore, stone, herbs and flowers,
and the greenery and big trees around them.

    python3 tools/spirit_worlds.py generate --count 12 --first-seed 1
        writes tools/spirit_worlds/candidates.json for the approval page

    python3 tools/spirit_worlds.py approve 3 7 11
        copies those seeds from the candidates into data/spirit_worlds.json,
        which is what the game loads

The same seed always gives the same world, so a seed is enough to talk about
one.
"""

from __future__ import annotations

import argparse
import json
import math
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CONTENT = ROOT / "data" / "content.json"
GAME_WORLDS = ROOT / "data" / "spirit_worlds.json"
CANDIDATES = ROOT / "tools" / "spirit_worlds" / "candidates.json"

CHUNK = 36.0
CHUNKS_X = 2
CHUNKS_Z = 2
HALF = CHUNK * CHUNKS_X / 2.0  # the world spans -HALF..HALF on both axes
# Harvest spots stay this far inside the edge, so none sits on a seam.
INNER = HALF - 2.0
# Kept for older readers of the file header; the edges no longer rise.
FLAT = 26.0
EDGE = 33.0

# Fixed pieces the game spawns near the middle, with the room each needs.
RESERVED = [
    ((0.0, 0.0), 6.5),     # the door back to the shop, and the plaza around it
    ((2.0, 4.0), 2.5),     # spirit world chest
    ((-10.0, -8.0), 5.5),  # sanctuary and its eight-stone circle
    ((-6.0, -8.0), 2.5),   # research desk
    ((0.0, 2.0), 1.5),     # lantern
]
ROAD = ((-5.0, 0.0), (5.0, 2.0))  # the short road from the door

BIOMES = {
    # name: (ground tint, weights for harvestable kinds, decor sprites)
    "grove": ((0.42, 0.62, 0.38), {"timber": 7, "willow": 2, "moss_log": 2, "mushroom": 1, "fern": 1}, ["fern", "grass", "roots", "ivy"]),
    "quarry": ((0.58, 0.55, 0.52), {"iron_vein": 5, "stone_outcrop": 4, "crystal_cluster": 2, "roots": 1}, ["grass", "roots", "bramble"]),
    "glade": ((0.50, 0.70, 0.42), {"herbs": 4, "flowerbed": 4, "grass": 2, "hedge": 2, "orchard": 2, "bramble": 1, "hanging_planter": 1, "ivy": 1}, ["flowerbed", "grass", "fern", "hedge"]),
    "marsh": ((0.36, 0.55, 0.50), {"marsh": 3, "roots": 2, "willow": 2, "mushroom": 2, "moss_log": 1, "timber": 2, "fern": 1}, ["marsh", "fern", "grass", "roots"]),
}
# Every world has at least this many of each kind, so every job, recipe and
# commission can still be filled. Wood and metal come first: the opening of
# the game is chopping and mining them to sell.
MINIMUM = {
    "timber": 8, "iron_vein": 5, "stone_outcrop": 3, "crystal_cluster": 2,
    "herbs": 3, "flowerbed": 3, "grass": 1, "ivy": 1, "fern": 1, "bramble": 1,
    "roots": 1, "willow": 1, "moss_log": 1, "marsh": 1, "mushroom": 1,
    "orchard": 1, "hedge": 1, "hanging_planter": 1,
}
NODES_PER_CHUNK = 14
DECOR_PER_CHUNK = 26
RIM_TREES_PER_CHUNK = 5
NODE_GAP = 2.6
NAMES_A = ["Mossy", "Hushed", "Ember", "Pale", "Whispering", "Silver", "Hollow", "Drifting", "Lantern", "Thorn", "Dusk", "Glass"]
NAMES_B = ["Hollow", "Reach", "Vale", "Fen", "Glade", "Steps", "Basin", "Meadow", "Rise", "Thicket", "Crossing", "Field"]


def plant_kinds() -> set[str]:
    return set(json.loads(CONTENT.read_text())["plants"].keys())


def chunk_of(x: float, z: float) -> tuple[int, int]:
    cx = min(CHUNKS_X - 1, max(0, int((x + HALF) // CHUNK)))
    cz = min(CHUNKS_Z - 1, max(0, int((z + HALF) // CHUNK)))
    return cx, cz


def reserved(x: float, z: float, pad: float = 0.0) -> bool:
    for (rx, rz), r in RESERVED:
        if math.hypot(x - rx, z - rz) < r + pad:
            return True
    (x0, z0), (x1, z1) = ROAD
    return x0 - pad <= x <= x1 + pad and z0 - pad <= z <= z1 + pad


def hills(rng: random.Random) -> list[dict]:
    # A few sine waves. The game evaluates the same sum, so the ground meets
    # across chunk edges.
    waves = []
    for _ in range(3):
        waves.append({
            "amp": round(rng.uniform(0.35, 1.1), 3),
            "fx": round(rng.uniform(0.05, 0.16), 4),
            "fz": round(rng.uniform(0.05, 0.16), 4),
            "phase": round(rng.uniform(0.0, math.tau), 3),
        })
    return waves


def height(world: dict, x: float, z: float) -> float:
    h = 0.0
    for w in world["hills"]:
        h += w["amp"] * math.sin(x * w["fx"] + w["phase"]) * math.cos(z * w["fz"] - w["phase"] * 0.5)
    edge = max(abs(x), abs(z))
    t = min(1.0, max(0.0, (edge - FLAT) / (EDGE - FLAT)))
    rise = t * t * (3.0 - 2.0 * t)
    return rise * (2.2 + h * 0.6)


def place(rng: random.Random, taken: list, cx: int, cz: int, gap: float, inner: float) -> tuple[float, float] | None:
    x0 = -HALF + cx * CHUNK
    z0 = -HALF + cz * CHUNK
    for _ in range(80):
        x = rng.uniform(x0 + 1.0, x0 + CHUNK - 1.0)
        z = rng.uniform(z0 + 1.0, z0 + CHUNK - 1.0)
        if max(abs(x), abs(z)) > inner or reserved(x, z, 0.5):
            continue
        if any(math.hypot(x - tx, z - tz) < gap for tx, tz in taken):
            continue
        return round(x, 2), round(z, 2)
    return None


def generate(seed: int) -> dict:
    rng = random.Random(seed)
    kinds = plant_kinds()
    biome_names = list(BIOMES.keys())
    chunks = []
    for cz in range(CHUNKS_Z):
        for cx in range(CHUNKS_X):
            name = rng.choice(biome_names)
            tint = BIOMES[name][0]
            jitter = [round(min(1.0, max(0.0, c + rng.uniform(-0.06, 0.06))), 3) for c in tint]
            chunks.append({"cx": cx, "cz": cz, "biome": name, "tint": jitter})
    world = {
        "id": "sw%03d" % seed,
        "seed": seed,
        "name": "%s %s" % (rng.choice(NAMES_A), rng.choice(NAMES_B)),
        "hills": hills(rng),
        "chunks": chunks,
        "nodes": [],
        "decor": [],
    }
    taken: list[tuple[float, float]] = []
    counts: dict[str, int] = {}

    def add(kind: str, cx: int, cz: int) -> bool:
        spot = place(rng, taken, cx, cz, NODE_GAP if kind != "timber" else 3.4, INNER)
        if spot is None:
            return False
        taken.append(spot)
        world["nodes"].append({"kind": kind, "x": spot[0], "z": spot[1], "v": counts.get(kind, 0)})
        counts[kind] = counts.get(kind, 0) + 1
        return True

    # Each chunk fills from its biome's mix.
    for chunk in chunks:
        weights = {k: v for k, v in BIOMES[chunk["biome"]][1].items() if k in kinds}
        bag = [k for k, w in weights.items() for _ in range(w)]
        for _ in range(NODES_PER_CHUNK):
            add(rng.choice(bag), chunk["cx"], chunk["cz"])
    # Then top up anything below its minimum, preferring chunks whose biome
    # suits it, so an iron vein lands in a quarry when there is one.
    for kind, need in MINIMUM.items():
        if kind not in kinds:
            continue
        homes = [c for c in chunks if kind in BIOMES[c["biome"]][1]] or chunks
        tries = 0
        while counts.get(kind, 0) < need and tries < 40:
            c = rng.choice(homes if tries < 20 else chunks)
            add(kind, c["cx"], c["cz"])
            tries += 1
    # Greenery the shaman walks through, and big trees around the rim.
    for chunk in chunks:
        sprites = BIOMES[chunk["biome"]][2]
        for _ in range(DECOR_PER_CHUNK):
            spot = place(rng, taken, chunk["cx"], chunk["cz"], 1.2, HALF - 0.5)
            if spot is None:
                continue
            taken.append(spot)
            world["decor"].append({"art": rng.choice(sprites), "x": spot[0], "z": spot[1], "h": round(rng.uniform(0.6, 1.3), 2)})
        x0 = -HALF + chunk["cx"] * CHUNK
        z0 = -HALF + chunk["cz"] * CHUNK
        for _ in range(RIM_TREES_PER_CHUNK):
            for _try in range(30):
                x = rng.uniform(x0, x0 + CHUNK)
                z = rng.uniform(z0, z0 + CHUNK)
                if math.hypot(x, z) > 14.0 and not any(math.hypot(x - tx, z - tz) < 3.0 for tx, tz in taken):
                    world["decor"].append({"tree": rng.randrange(6), "x": round(x, 2), "z": round(z, 2), "h": round(rng.uniform(5.5, 8.5), 2)})
                    break
    world["counts"] = dict(sorted(counts.items()))
    return world


def check(world: dict) -> list[str]:
    problems = []
    kinds = plant_kinds()
    for kind, need in MINIMUM.items():
        if kind in kinds and world["counts"].get(kind, 0) < need:
            problems.append("only %d %s (needs %d)" % (world["counts"].get(kind, 0), kind, need))
    for node in world["nodes"]:
        if reserved(node["x"], node["z"]):
            problems.append("%s on a reserved spot" % node["kind"])
        if max(abs(node["x"]), abs(node["z"])) > INNER:
            problems.append("%s on the edge" % node["kind"])
    return problems


def header() -> dict:
    return {
        "chunk_size": CHUNK,
        "chunks_x": CHUNKS_X,
        "chunks_z": CHUNKS_Z,
        "half": HALF,
        "flat": FLAT,
        "edge": EDGE,
        "reserved": [{"x": p[0][0], "z": p[0][1], "r": p[1]} for p in RESERVED],
    }


def cmd_generate(count: int, first: int) -> int:
    worlds = []
    for seed in range(first, first + count):
        world = generate(seed)
        problems = check(world)
        if problems:
            print("seed %d skipped: %s" % (seed, "; ".join(problems)))
            continue
        worlds.append(world)
    CANDIDATES.parent.mkdir(parents=True, exist_ok=True)
    out = header()
    out["worlds"] = worlds
    CANDIDATES.write_text(json.dumps(out, indent=1) + "\n")
    print("wrote %d candidate worlds to %s" % (len(worlds), CANDIDATES.relative_to(ROOT)))
    return 0


def cmd_approve(seeds: list[int]) -> int:
    pool = {w["seed"]: w for w in json.loads(CANDIDATES.read_text())["worlds"]}
    current = json.loads(GAME_WORLDS.read_text()) if GAME_WORLDS.exists() else dict(header(), worlds=[])
    have = {w["seed"] for w in current["worlds"]}
    for seed in seeds:
        if seed not in pool:
            raise SystemExit("seed %d is not among the candidates" % seed)
        if seed not in have:
            current["worlds"].append(pool[seed])
    current.update(header())
    GAME_WORLDS.write_text(json.dumps(current, indent=1) + "\n")
    print("data/spirit_worlds.json now has %d worlds: %s" % (len(current["worlds"]), ", ".join(str(w["seed"]) for w in current["worlds"])))
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    sub = parser.add_subparsers(dest="cmd", required=True)
    g = sub.add_parser("generate")
    g.add_argument("--count", type=int, default=12)
    g.add_argument("--first-seed", type=int, default=1)
    a = sub.add_parser("approve")
    a.add_argument("seeds", type=int, nargs="+")
    args = parser.parse_args()
    if args.cmd == "generate":
        return cmd_generate(args.count, args.first_seed)
    return cmd_approve(args.seeds)


if __name__ == "__main__":
    raise SystemExit(main())
