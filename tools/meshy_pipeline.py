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
        "id": "shop_door",
        "prompt": "A single heavy shop door leaf standing upright, dark stained oak, thick vertical planks with deep wood grain, raised panels, black iron strap hinges along the left edge, round iron ring handle on the right, iron studs, closed, highly detailed PBR dark wood and iron, no door frame, no wall, no ground, no text, game asset, single object",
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


# Flat textures made with Meshy Text to Image. Surfaces tile, so the edges are blended after download.
# Sprites are plant billboards, so they come back with the background removed.
TEXTURE_DIR = ROOT / "assets" / "meshy" / "textures"
SPRITE_DIR = ROOT / "assets" / "meshy" / "sprites"
TEXTURE_MODEL = "nano-banana"
TEXTURE_STYLE = "seamless tileable game texture, flat top-down orthographic view, even soft lighting, no shadows, no objects, no text, no border, fills the whole frame"
SPRITE_STYLE = "stylized hand-painted game sprite, single plant clump seen from the side, whole plant visible, centered, plain white background, no ground, no pot, no text"
TEXTURES = [
    {"id": "wood", "kind": "surface", "prompt": "Warm honey-brown oak floorboards running in one direction, visible grain and knots, slightly worn varnish"},
    {"id": "grass", "kind": "surface", "prompt": "Lush meadow grass ground, short green blades with small clover patches"},
    {"id": "roadPlank", "kind": "surface", "prompt": "Weathered grey-brown wooden deck planks with dark gaps and iron nail heads"},
    {"id": "roadStone", "kind": "surface", "prompt": "Rounded cobblestone road, grey and tan stones with mossy mortar"},
    {"id": "roadDirt", "kind": "surface", "prompt": "Packed brown dirt path with small pebbles and dry cracks"},
    {"id": "soil", "kind": "surface", "prompt": "Dark tilled garden soil, rich brown earth with crumbly clods"},
    {"id": "bark", "kind": "surface", "prompt": "Rough brown tree bark with deep vertical ridges"},
    {"id": "moss", "kind": "surface", "prompt": "Thick soft green moss carpet with tiny sprouts"},
    {"id": "forest", "kind": "surface", "prompt": "Forest floor of fallen brown leaves, pine needles and dark earth"},
    {"id": "meadow", "kind": "surface", "prompt": "Meadow ground with green grass and tiny white and yellow wildflowers"},
    {"id": "grayStone", "kind": "surface", "prompt": "Cut grey stone blocks, chiselled surface, thin mortar lines"},
    {"id": "paleStone", "kind": "surface", "prompt": "Pale cream limestone with faint veins and soft speckles"},
    {"id": "marble", "kind": "surface", "prompt": "Polished white marble slab with soft grey veins"},
    {"id": "volcanic", "kind": "surface", "prompt": "Black volcanic rock with glowing orange lava cracks"},
    {"id": "ash", "kind": "surface", "prompt": "Grey ash-covered ground with charcoal flecks and faint embers"},
    {"id": "wet", "kind": "surface", "prompt": "Wet dark slate with shallow puddles and a blue-grey sheen"},
    {"id": "shadowFloor", "kind": "surface", "prompt": "Ancient dark violet stone floor tiles with faint glowing spirit runes"},
    {"id": "grass_tuft", "file": "grass", "kind": "sprite", "prompt": "Tall wild grass tuft, green blades with seed heads"},
    {"id": "fern", "kind": "sprite", "prompt": "Green fern with curling fronds"},
    {"id": "flowerbed", "kind": "sprite", "prompt": "Clump of colourful wildflowers, pink, yellow and white blooms on green stems"},
    {"id": "ivy", "kind": "sprite", "prompt": "Climbing ivy bush with heart-shaped green leaves"},
    {"id": "hedge", "kind": "sprite", "prompt": "Round leafy green hedge shrub"},
    {"id": "roots", "kind": "sprite", "prompt": "Tangle of gnarled brown tree roots with a few leaves"},
    {"id": "bramble", "kind": "sprite", "prompt": "Bramble bush with thorny canes and dark purple berries"},
    {"id": "marsh", "kind": "sprite", "prompt": "Marsh reeds and cattails"},
    {"id": "herbs", "kind": "sprite", "prompt": "Bushy clump of green healing herbs with small white flowers"},
    {"id": "mushroom", "kind": "sprite", "prompt": "Cluster of pale glowing forest mushrooms with blue-white caps"},
    {"id": "orchard", "kind": "sprite", "prompt": "Small fruit bush with red apples among green leaves"},
    {"id": "willow", "kind": "sprite", "prompt": "Young weeping willow sapling with drooping green leaves"},
    {"id": "moss_log", "kind": "sprite", "prompt": "Short fallen log covered in green moss and tiny mushrooms"},
    {"id": "hanging_planter", "kind": "sprite", "prompt": "Trailing flowering vine with pink blossoms hanging down"},
]
TEXTURE_CREDITS = 3


def texture_path(entry: dict) -> Path:
    folder = TEXTURE_DIR if entry["kind"] == "surface" else SPRITE_DIR
    return folder / f"{entry.get('file', entry['id'])}.png"


def texture_plan(manifest: dict) -> list[dict]:
    rows = []
    done = manifest.get("textures", {})
    for entry in TEXTURES:
        cached = done.get(entry["id"], {}).get("png") and texture_path(entry).exists()
        rows.append({**entry, "action": "cached" if cached else "text-to-image", "tasks": 0 if cached else 1})
    return rows


def texture_prompt(entry: dict) -> str:
    style = TEXTURE_STYLE if entry["kind"] == "surface" else SPRITE_STYLE
    return f"{entry['prompt']}, {style}"


def make_seamless(path: Path, size: int = 1024) -> None:
    """Resize to a square and cross-fade the wrap seams so the image tiles."""
    import numpy as np
    from PIL import Image

    img = Image.open(path).convert("RGB").resize((size, size), Image.LANCZOS)
    a = np.asarray(img).astype(np.float32)
    rolled = np.roll(a, (size // 2, size // 2), axis=(0, 1))
    ramp = np.minimum(np.arange(size), np.arange(size)[::-1]).astype(np.float32)
    band = size * 0.22
    edge = np.clip(1.0 - ramp / band, 0.0, 1.0)
    weight = np.maximum(edge[:, None], edge[None, :])[..., None]
    out = a * (1.0 - weight) + rolled * weight
    Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(path)


def fit_sprite(path: Path, size: int = 512) -> None:
    """Trim transparent margins and stand the plant on the bottom edge of a square."""
    from PIL import Image

    img = Image.open(path).convert("RGBA")
    box = img.getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox()
    if box:
        img = img.crop(box)
    scale = size / max(img.width, img.height)
    img = img.resize((max(1, int(img.width * scale)), max(1, int(img.height * scale))), Image.LANCZOS)
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.paste(img, ((size - img.width) // 2, size - img.height), img)
    canvas.save(path)


def _poll_image(task_id: str, key: str) -> dict:
    deadline = time.time() + 600
    while time.time() < deadline:
        task = _request("GET", f"{API}/v1/text-to-image/{task_id}", key)
        if str(task.get("status", "")) in {"SUCCEEDED", "FAILED", "CANCELED"}:
            return task
        time.sleep(3)
    raise TimeoutError(task_id)


def execute_textures(max_credits: int, key: str, only: str = "", force: bool = False) -> int:
    if max_credits <= 0:
        raise SystemExit("--max-credits must be a positive integer.")
    if not key:
        raise SystemExit("No Meshy key. Set MESHY_API_KEY or ~/.config/shaman-shop/meshy.key")
    manifest = load_manifest()
    wanted = [part.strip() for part in only.split(",") if part.strip()]
    by_id = {entry["id"]: entry for entry in TEXTURES}
    entries = [by_id[item] for item in wanted if item in by_id] if wanted else list(TEXTURES)
    spent = 0
    for entry in entries:
        done = manifest.setdefault("textures", {}).setdefault(entry["id"], {})
        dest = texture_path(entry)
        if done.get("png") and dest.exists() and not force:
            print(f"cached {entry['id']}")
            continue
        if spent + TEXTURE_CREDITS > max_credits:
            print(f"Stopped at the credit cap ({max_credits}) before {entry['id']}.")
            break
        body = {"ai_model": TEXTURE_MODEL, "prompt": texture_prompt(entry), "aspect_ratio": "1:1"}
        if entry["kind"] == "sprite":
            body["remove_background"] = True
        task_id = str(_request("POST", f"{API}/v1/text-to-image", key, body).get("result", ""))
        task = _poll_image(task_id, key)
        spent += int(task.get("consumed_credits", 0) or 0)
        urls = task.get("image_urls") or []
        if task.get("status") != "SUCCEEDED" or not urls:
            print(f"text-to-image failed for {entry['id']}: {task.get('task_error')}")
            continue
        _download(str(urls[0]), dest)
        if entry["kind"] == "surface":
            make_seamless(dest)
        else:
            fit_sprite(dest)
        done.update({"task": task_id, "png": str(dest.relative_to(ROOT)), "prompt": body["prompt"], "model": TEXTURE_MODEL})
        save_manifest(manifest)
        print(f"imported {entry['id']} -> {dest.relative_to(ROOT)} (reported credits so far: {spent})")
    print(f"Reported credits consumed this run: {spent}")
    return spent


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
    parser.add_argument("--textures", action="store_true", help="Work on the flat textures and plant sprites instead of props")
    args = parser.parse_args(argv)
    if args.textures:
        rows = texture_plan(load_manifest())
        if args.only:
            wanted = {part.strip() for part in args.only.split(",") if part.strip()}
            rows = [row for row in rows if row["id"] in wanted]
        pending = [row for row in rows if row["tasks"]]
        print(f"Textures in library: {len(rows)}. Already made with Meshy: {len(rows) - len(pending)}.")
        print(f"Would submit {len(pending)} Text to Image tasks at {TEXTURE_CREDITS} credits each ({len(pending) * TEXTURE_CREDITS} credits).")
        for row in pending:
            print(f"  pending {row['id']} ({row['kind']}): {row['prompt']}")
        if not args.execute:
            print("Dry run. No network calls were made.")
            return 0
        try:
            execute_textures(args.max_credits, load_key(), args.only, args.force)
        except urllib.error.URLError as exc:
            print(f"Meshy request failed: {exc}", file=sys.stderr)
            return 2
        return 0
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
