#!/usr/bin/env python3
"""Development-time Meshy text-to-3D pipeline for Shaman Shop.

The game never calls Meshy. This tool generates a cached prop library.
It refuses to spend credits unless --execute and --max-credits are both set.
The API key is read from $MESHY_API_KEY or ~/.config/shaman-shop/meshy.key.
A key file inside the repository is rejected.
"""

from __future__ import annotations

import argparse
import json
import os
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "assets" / "meshy" / "manifest.json"
CACHE = ROOT / "assets" / "meshy" / "cache"
DOWNLOADS = ROOT / "assets" / "meshy" / "downloads"
API = "https://api.meshy.ai/openapi"
KEY_FILE = Path.home() / ".config" / "shaman-shop" / "meshy.key"

# One preview task and one refine task per prop. Official examples report
# consumed_credits on the task payload (a sample response used 20). The live
# value is whatever the API returns; this tool will not assume a price and
# will not start work without an explicit credit cap.
PROPS = [
    {"id": "tree_meadow", "prompt": "Stylized low-poly magical meadow tree, game asset, single object, no base plate"},
    {"id": "tree_forest", "prompt": "Stylized low-poly ancient forest tree with hanging moss, game asset, single object"},
    {"id": "rock_stone", "prompt": "Stylized low-poly mineable boulder, game asset, single object"},
    {"id": "ore_iron", "prompt": "Stylized low-poly iron ore outcrop with metal seams, game asset, single object"},
    {"id": "herb_meadow", "prompt": "Stylized low-poly magical herb cluster, game asset, single object"},
    {"id": "flower_meadow", "prompt": "Stylized low-poly glowing meadow flowers, game asset, single clump"},
    {"id": "mushroom", "prompt": "Stylized low-poly luminous mushroom cluster, game asset, single object"},
    {"id": "crystal_cluster", "prompt": "Stylized low-poly crystal cluster, pale blue, game asset, single object"},
    {"id": "ember_rock", "prompt": "Stylized low-poly volcanic rock with ember cracks, game asset, single object"},
    {"id": "storage_chest", "prompt": "Stylized low-poly magical wooden storage chest, game asset, single object"},
    {"id": "sawmill", "prompt": "Stylized low-poly fantasy sawmill machine, game asset, single object"},
    {"id": "workbench", "prompt": "Stylized low-poly woodworking bench with tools, game asset, single object"},
    {"id": "kiln", "prompt": "Stylized low-poly stone kiln, warm bricks, game asset, single object"},
    {"id": "forge", "prompt": "Stylized low-poly magical forge with anvil, game asset, single object"},
    {"id": "alchemy_table", "prompt": "Stylized low-poly alchemy table with bottles, game asset, single object"},
    {
        "id": "shelf",
        "prompt": "A tall oak shop bookcase with exactly three empty horizontal shelves, open front, rich wood grain, dark iron brackets, warm varnish, highly detailed PBR wood texture, no books, no objects, no ground, no podium, game asset, single object, no text",
        "preview": {"art_style": "realistic", "should_remesh": True, "target_polycount": 12000, "target_formats": ["glb"]},
        "refine": {"enable_pbr": True, "target_formats": ["glb"]},
    },
    {
        "id": "counter",
        "prompt": "A rustic shop counter, thick oak top with strong wood grain, dark stained paneled base, small brass corner trim, highly detailed PBR wood texture, nothing on top, no ground, game asset, single object, no text",
        "preview": {"art_style": "realistic", "should_remesh": True, "target_polycount": 12000, "target_formats": ["glb"]},
        "refine": {"enable_pbr": True, "target_formats": ["glb"]},
    },
    {"id": "impossible_door", "prompt": "Stylized low-poly ornate wooden door with a teal magical seam, game asset, single object"},
    {"id": "sigil_stone", "prompt": "Stylized low-poly circular stone sigil ring, glowing runes, game asset, single object"},
    {"id": "gateway", "prompt": "Stylized low-poly stone arch gateway, magical, game asset, single object"},
    {
        "id": "gold_coin",
        "prompt": "A single round gold coin, face forward, thick rim, embossed sun in the center, shiny yellow metal, game asset, isolated, no text, no base plate",
        "preview": {"art_style": "realistic", "should_remesh": True, "target_polycount": 8000, "target_formats": ["glb"]},
        "refine": {"enable_pbr": True, "target_formats": ["glb"]},
    },
    {
        "id": "short_shelf",
        "prompt": "A short oak bookcase with exactly two empty horizontal shelves, open front, honey wood grain, worn polished edges, dark iron shelf pins, highly detailed PBR wood texture, no objects, no books, no ground, no podium, game asset, single object, no text",
        "preview": {"art_style": "realistic", "should_remesh": True, "target_polycount": 12000, "target_formats": ["glb"]},
        "refine": {"enable_pbr": True, "target_formats": ["glb"]},
    },
    {
        "id": "wooden_charm",
        "prompt": "A single hand-carved oak sun charm, visible wood grain, gold inlay rays, small leather cord, highly detailed PBR wood and metal texture, isolated, no text, no base, no ground",
        "preview": {"art_style": "realistic", "should_remesh": True, "target_polycount": 8000, "target_formats": ["glb"]},
        "refine": {"enable_pbr": True, "target_formats": ["glb"]},
    },
    {
        "id": "healing_potion",
        "prompt": "A single round glass potion bottle filled with luminous red liquid, thick cork, clear glass with a bright highlight, highly detailed PBR glass texture, isolated, no label, no text, no base, no ground",
        "preview": {"art_style": "realistic", "should_remesh": True, "target_polycount": 8000, "target_formats": ["glb"]},
        "refine": {"enable_pbr": True, "target_formats": ["glb"]},
    },
    {
        "id": "iron_blade",
        "prompt": "A single short sword standing upright, hammered steel blade, bronze crossguard, leather-wrapped grip, highly detailed PBR metal texture, isolated, no text, no base, no ground, no scabbard",
        "preview": {"art_style": "realistic", "should_remesh": True, "target_polycount": 8000, "target_formats": ["glb"]},
        "refine": {"enable_pbr": True, "target_formats": ["glb"]},
    },
    {
        "id": "lantern",
        "prompt": "A single small crystal lantern, cut glass panes, aged brass frame, warm candle inside, highly detailed PBR glass and metal textures, isolated, no text, no base, no ground",
        "preview": {"art_style": "realistic", "should_remesh": True, "target_polycount": 8000, "target_formats": ["glb"]},
        "refine": {"enable_pbr": True, "target_formats": ["glb"]},
    },
    {
        "id": "spirit_staff",
        "prompt": "A single gnarled spirit staff, mossy bark, pale blue crystal orb bound in copper wire, highly detailed PBR wood and crystal textures, isolated, no text, no base, no ground",
        "preview": {"art_style": "realistic", "should_remesh": True, "target_polycount": 8000, "target_formats": ["glb"]},
        "refine": {"enable_pbr": True, "target_formats": ["glb"]},
    },
    {
        "id": "display",
        "prompt": "A square display plinth, pale marble top with grey veins, sandstone pedestal, empty flat top, highly detailed PBR stone texture, nothing standing on it, no ground, game asset, single object, no text",
        "preview": {"art_style": "realistic", "should_remesh": True, "target_polycount": 12000, "target_formats": ["glb"]},
        "refine": {"enable_pbr": True, "target_formats": ["glb"]},
    },
    {
        "id": "register",
        "prompt": "An ornate brass cash register on a small dark wood stand, engraved metal, warm patina, round keys, highly detailed PBR metal and wood textures, no numbers, no letters, no ground, game asset, single object, no text",
        "preview": {"art_style": "realistic", "should_remesh": True, "target_polycount": 12000, "target_formats": ["glb"]},
        "refine": {"enable_pbr": True, "target_formats": ["glb"]},
    },
    {
        "id": "storage",
        "prompt": "A heavy walnut storage chest, carved lid, iron bands and a latch, rich wood grain, highly detailed PBR wood and metal textures, closed, no ground, game asset, single object, no text",
        "preview": {"art_style": "realistic", "should_remesh": True, "target_polycount": 12000, "target_formats": ["glb"]},
        "refine": {"enable_pbr": True, "target_formats": ["glb"]},
    },
    {
        "id": "light",
        "prompt": "A tall iron lantern post with one hanging glass lantern and a warm flame inside, aged black metal, detailed PBR metal and glass textures, no ground, game asset, single object, no text",
        "preview": {"art_style": "realistic", "should_remesh": True, "target_polycount": 12000, "target_formats": ["glb"]},
        "refine": {"enable_pbr": True, "target_formats": ["glb"]},
    },
    {
        "id": "furniture",
        "prompt": "A wooden bench seat, oak slats with visible grain, dark iron legs, highly detailed PBR wood texture, no cushion, no ground, game asset, single object, no text",
        "preview": {"art_style": "realistic", "should_remesh": True, "target_polycount": 12000, "target_formats": ["glb"]},
        "refine": {"enable_pbr": True, "target_formats": ["glb"]},
    },
    {
        "id": "decor",
        "prompt": "A round glazed terracotta planter with a full green fern, wet clay texture and detailed leaves, highly detailed PBR textures, no ground, game asset, single object, no text",
        "preview": {"art_style": "realistic", "should_remesh": True, "target_polycount": 12000, "target_formats": ["glb"]},
        "refine": {"enable_pbr": True, "target_formats": ["glb"]},
    },
    {
        "id": "sign",
        "prompt": "A hanging wooden shop sign on an iron bracket, carved border, blank warm oak face with strong wood grain, highly detailed PBR wood texture, no letters, no symbols, no ground, game asset, single object, no text",
        "preview": {"art_style": "realistic", "should_remesh": True, "target_polycount": 12000, "target_formats": ["glb"]},
        "refine": {"enable_pbr": True, "target_formats": ["glb"]},
    },
]


def repo_contains(path: Path) -> bool:
    try:
        path.resolve().relative_to(ROOT.resolve())
        return True
    except ValueError:
        return False


def load_key() -> str:
    env = os.environ.get("MESHY_API_KEY", "").strip()
    if env:
        return env
    if KEY_FILE.exists():
        if repo_contains(KEY_FILE):
            raise SystemExit("Refusing a Meshy key stored inside the repository.")
        return KEY_FILE.read_text(encoding="utf-8").strip()
    return ""


def load_manifest() -> dict:
    if MANIFEST.exists():
        return json.loads(MANIFEST.read_text(encoding="utf-8"))
    return {"assets": {}}


def save_manifest(data: dict) -> None:
    MANIFEST.parent.mkdir(parents=True, exist_ok=True)
    MANIFEST.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")


def plan(manifest: dict) -> list[dict]:
    rows = []
    for prop in PROPS:
        cached = manifest.get("assets", {}).get(prop["id"], {})
        if cached.get("glb"):
            rows.append({**prop, "action": "cached", "tasks": 0})
        else:
            rows.append({**prop, "action": "preview+refine", "tasks": 2})
    return rows


def print_plan(rows: list[dict]) -> int:
    pending = [row for row in rows if row["tasks"]]
    print(f"Props in library: {len(rows)}")
    print(f"Already cached: {len(rows) - len(pending)}")
    print(f"Would submit: {len(pending)} props, {sum(row['tasks'] for row in pending)} tasks (preview then refine, GLB).")
    print("The API reports consumed_credits on each finished task. A documented example used 20 credits for one task.")
    print("No request will be sent unless you pass --execute and --max-credits.")
    for row in pending:
        print(f"  pending {row['id']}: {row['prompt']}")
    return len(pending)


def _request(method: str, url: str, key: str, payload: dict | None = None) -> dict:
    data = None if payload is None else json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(url, data=data, method=method)
    req.add_header("Authorization", f"Bearer {key}")
    req.add_header("Content-Type", "application/json")
    with urllib.request.urlopen(req, timeout=60) as resp:
        body = resp.read().decode("utf-8")
        return json.loads(body) if body else {}


def _poll(task_id: str, key: str) -> dict:
    deadline = time.time() + 600
    while time.time() < deadline:
        task = _request("GET", f"{API}/v2/text-to-3d/{task_id}", key)
        status = str(task.get("status", ""))
        if status in {"SUCCEEDED", "FAILED", "CANCELED"}:
            return task
        time.sleep(4)
    raise TimeoutError(task_id)


def _download(url: str, dest: Path) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    urllib.request.urlretrieve(url, dest)


def execute(max_credits: int, key: str, only: str = "", force: bool = False) -> int:
    if max_credits <= 0:
        raise SystemExit("--max-credits must be a positive integer.")
    if not key:
        raise SystemExit("No Meshy key. Set MESHY_API_KEY or ~/.config/shaman-shop/meshy.key")
    if repo_contains(KEY_FILE):
        raise SystemExit("Refusing a Meshy key stored inside the repository.")
    manifest = load_manifest()
    spent = 0
    wanted_list = [part.strip() for part in only.split(",") if part.strip()]
    wanted = set(wanted_list)
    by_id = {prop["id"]: prop for prop in PROPS}
    props = [by_id[item] for item in wanted_list if item in by_id] if wanted_list else list(PROPS)
    for prop in props:
        entry = manifest.setdefault("assets", {}).setdefault(prop["id"], {})
        if entry.get("glb") and not force:
            print(f"cached {prop['id']}")
            continue
        if spent >= max_credits:
            print(f"Stopped at the credit cap ({max_credits}) before {prop['id']}.")
            break
        preview_body = {
            "mode": "preview",
            "prompt": prop["prompt"],
            "art_style": "sculpture",
            "should_remesh": True,
        }
        preview_body.update(prop.get("preview", {}))
        preview = _request("POST", f"{API}/v2/text-to-3d", key, preview_body)
        preview_id = str(preview.get("result", ""))
        preview_task = _poll(preview_id, key)
        preview_cost = int(preview_task.get("consumed_credits", 0) or 0)
        spent += preview_cost
        print(f"preview {prop['id']} reported {preview_cost} credits")
        if preview_task.get("status") != "SUCCEEDED":
            print(f"preview failed for {prop['id']}: {preview_task.get('task_error')}")
            save_manifest(manifest)
            continue
        if spent >= max_credits:
            entry["preview_task"] = preview_id
            save_manifest(manifest)
            print(f"Cap reached after the preview of {prop['id']}. Refine was not started.")
            break
        refine_body = {
            "mode": "refine",
            "preview_task_id": preview_id,
            "enable_pbr": True,
            "target_formats": ["glb"],
        }
        refine_body.update(prop.get("refine", {}))
        refine = _request("POST", f"{API}/v2/text-to-3d", key, refine_body)
        refine_id = str(refine.get("result", ""))
        refine_task = _poll(refine_id, key)
        refine_cost = int(refine_task.get("consumed_credits", 0) or 0)
        spent += refine_cost
        print(f"refine {prop['id']} reported {refine_cost} credits")
        if refine_task.get("status") != "SUCCEEDED":
            entry["preview_task"] = preview_id
            entry["refine_task"] = refine_id
            save_manifest(manifest)
            print(f"refine failed for {prop['id']}")
            continue
        model = refine_task.get("model_urls", {}) or {}
        glb_url = str(model.get("glb", ""))
        dest = DOWNLOADS / f"{prop['id']}.glb"
        if glb_url:
            _download(glb_url, dest)
        entry.update({
            "preview_task": preview_id,
            "refine_task": refine_id,
            "glb": str(dest.relative_to(ROOT)) if glb_url else "",
            "prompt": prop["prompt"],
        })
        save_manifest(manifest)
        print(f"imported {prop['id']} (running credit total reported by API: {spent})")
    print(f"Reported credits consumed this run: {spent}")
    return spent


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Cache Meshy props for Shaman Shop")
    parser.add_argument("--execute", action="store_true", help="Actually call the API")
    parser.add_argument("--max-credits", type=int, default=0, help="Stop at this many reported credits")
    parser.add_argument("--only", default="", help="Comma-separated prop ids to generate, in that order")
    parser.add_argument("--force", action="store_true", help="Regenerate even when a GLB is already cached")
    args = parser.parse_args(argv)
    rows = plan(load_manifest())
    if args.only:
        wanted = {part.strip() for part in args.only.split(",") if part.strip()}
        rows = [row for row in rows if row["id"] in wanted]
    print_plan(rows)
    if not args.execute:
        print("Dry run. No network calls were made.")
        return 0
    try:
        execute(args.max_credits, load_key(), args.only, args.force)
    except urllib.error.URLError as exc:
        print(f"Meshy request failed: {exc}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
