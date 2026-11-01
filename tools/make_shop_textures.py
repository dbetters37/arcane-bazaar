"""Writes the shop's tileable surface textures into assets/impact/textures.

Meshy is out of credits, so these are painted procedurally. Each surface gets a colour
map and, for the stone ones, a normal map (<name>_n.png) baked from its height.
A Meshy texture with the same name in assets/meshy/textures still wins at runtime.

    python3 tools/make_shop_textures.py            # all of them
    python3 tools/make_shop_textures.py road wall  # just these
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "impact" / "textures"
SIZE = 1024


def noise(rng, size=SIZE, falloff=1.6, ax=1.0, ay=1.0):
    # Filtered white noise in frequency space wraps at the edges, so it tiles.
    white = rng.standard_normal((size, size))
    fy = np.fft.fftfreq(size)[:, None] * ay
    fx = np.fft.fftfreq(size)[None, :] * ax
    radius = np.sqrt(fx * fx + fy * fy)
    radius[0, 0] = 1.0
    shaped = np.fft.ifft2(np.fft.fft2(white) / radius ** falloff).real
    shaped -= shaped.min()
    return shaped / shaped.max()


def voronoi(points, size=SIZE):
    # Nearest and second-nearest distance to wrapped seed points, plus the owning seed.
    tiles = []
    owners = []
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            tiles.append(points + np.array([dx * size, dy * size]))
            owners.append(np.arange(len(points)))
    tree = cKDTree(np.concatenate(tiles))
    owner = np.concatenate(owners)
    yy, xx = np.mgrid[0:size, 0:size]
    pix = np.stack([xx.ravel(), yy.ravel()], axis=1).astype(np.float64)
    dist, idx = tree.query(pix, k=2, workers=-1)
    d1 = dist[:, 0].reshape(size, size)
    d2 = dist[:, 1].reshape(size, size)
    cell = owner[idx[:, 0]].reshape(size, size)
    return d1, d2, cell


def course_points(rng, rows, per_row, jitter=0.3, size=SIZE):
    # Stones laid in rough courses, each row shifted half a stone like masonry.
    pts = []
    rh = size / rows
    for r in range(rows):
        cw = size / per_row
        shift = (cw * 0.5) if r % 2 else 0.0
        for c in range(per_row):
            x = c * cw + shift + rng.uniform(-jitter, jitter) * cw
            y = r * rh + rh * 0.5 + rng.uniform(-jitter, jitter) * rh * 0.6
            pts.append((x % size, y % size))
    return np.array(pts)


def normal_map(height, strength):
    gx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * strength
    gy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * strength
    n = np.stack([-gx, -gy, np.ones_like(height)], axis=-1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    return ((n * 0.5 + 0.5) * 255).astype(np.uint8)


def save(name, rgb, height=None, strength=6.0):
    OUT.mkdir(parents=True, exist_ok=True)
    Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8)).save(OUT / f"{name}.png")
    print("wrote", OUT / f"{name}.png")
    if height is not None:
        Image.fromarray(normal_map(height, strength)).save(OUT / f"{name}_n.png")
        print("wrote", OUT / f"{name}_n.png")


def per_cell(rng, cell, n, lo, hi):
    vals = rng.uniform(lo, hi, size=n)
    return vals[cell]


def stones(rng, points, base_cols, mortar_col, mortar_w, bulge=1.0):
    d1, d2, cell = voronoi(points)
    n = len(points)
    edge = d2 - d1
    cols = np.array(base_cols, dtype=np.float64)
    pick = rng.integers(0, len(cols), size=n)
    tone = per_cell(rng, cell, n, 0.78, 1.12)[..., None]
    rgb = cols[pick][cell] * tone
    mortar = np.clip(1.0 - edge / mortar_w, 0.0, 1.0)
    height = np.clip(edge / (mortar_w * 4.0), 0.0, 1.0) ** 0.6 * bulge
    return rgb, mortar, height, d1, cell


def hardwood(rng):
    # Old dark planks, long boards in staggered rows, swamp water stains and wear.
    rows = 8
    rh = SIZE // rows
    yy, xx = np.mgrid[0:SIZE, 0:SIZE]
    row = yy // rh
    grain = noise(rng, falloff=1.3, ax=10.0, ay=1.0)
    fine = noise(rng, falloff=0.9, ax=6.0, ay=1.0)
    rgb = np.zeros((SIZE, SIZE, 3))
    plank_id = np.zeros((SIZE, SIZE), dtype=np.int64)
    seams = np.zeros((SIZE, SIZE))
    pid = 0
    for r in range(rows):
        x = rng.integers(0, SIZE)
        cuts = [x]
        while True:
            x += int(rng.integers(260, 520))
            if x >= cuts[0] + SIZE - 200:
                break
            cuts.append(x)
        for i, start in enumerate(cuts):
            end = cuts[i + 1] if i + 1 < len(cuts) else cuts[0] + SIZE
            span = (xx - start) % SIZE < (end - start)
            mask = (row == r) & span
            plank_id[mask] = pid
            pid += 1
            seam = (np.abs(((xx - start) % SIZE)) < 3) & (row == r)
            seams[seam] = 1.0
    seams[(yy % rh) < 3] = 1.0
    tone = rng.uniform(0.7, 1.15, size=pid)[plank_id][..., None]
    warm = rng.uniform(0.0, 1.0, size=pid)[plank_id][..., None]
    dark_wood = np.array([58.0, 38.0, 25.0])
    red_wood = np.array([74.0, 44.0, 28.0])
    rgb = (dark_wood * (1 - warm) + red_wood * warm) * tone
    rgb *= (0.72 + grain[..., None] * 0.5)
    rgb += (fine[..., None] - 0.5) * 14.0
    # Swamp water stains: green-black blotches that follow the boards.
    stain = noise(rng, falloff=2.2)
    stain = np.clip((stain - 0.58) / 0.2, 0.0, 1.0)[..., None]
    swamp = np.array([34.0, 40.0, 26.0])
    rgb = rgb * (1 - stain * 0.65) + swamp * stain * 0.65
    # Worn paths: lighter, greyer patches where feet scuffed the finish off.
    wear = np.clip((noise(rng, falloff=2.4) - 0.62) / 0.25, 0.0, 1.0)[..., None]
    rgb = rgb * (1 - wear * 0.35) + np.array([96.0, 80.0, 64.0]) * wear * 0.35
    rgb *= (1.0 - seams[..., None] * 0.7)
    # Nail heads near the plank ends.
    for _ in range(90):
        cx, cy = rng.integers(0, SIZE), rng.integers(0, SIZE)
        cy = (cy // rh) * rh + rh // 2 + rng.choice([-rh // 4, rh // 4])
        mask = ((xx - cx) ** 2 + (yy - cy) ** 2) < 16
        rgb[mask] = np.array([30.0, 28.0, 26.0])
    height = 1.0 - seams * 0.8 + grain * 0.15
    save("hardwood_old", rgb, height, 4.0)


def cobble_wall(rng):
    pts = course_points(rng, 7, 6, 0.28)
    cols = [(118, 112, 102), (104, 100, 94), (128, 118, 104), (96, 92, 88), (112, 104, 92)]
    rgb, mortar, height, d1, cell = stones(rng, pts, cols, None, 15.0)
    grit = noise(rng, falloff=0.8)
    blot = noise(rng, falloff=1.9)
    rgb *= (0.85 + grit[..., None] * 0.3)
    rgb *= (0.62 + height[..., None] * 0.45)
    rgb *= (0.88 + blot[..., None] * 0.24)
    mortar_col = np.array([108.0, 100.0, 88.0]) * (0.85 + grit[..., None] * 0.3)
    m = mortar[..., None]
    rgb = rgb * (1 - m) + mortar_col * m
    # Dust settles as a pale film; moss creeps in damp joints.
    dust = np.clip((noise(rng, falloff=1.7) - 0.45) / 0.4, 0.0, 1.0)[..., None]
    rgb = rgb * (1 - dust * 0.28) + np.array([170.0, 160.0, 142.0]) * dust * 0.28
    moss = np.clip((noise(rng, falloff=2.0) - 0.7) / 0.2, 0.0, 1.0) * mortar
    rgb = rgb * (1 - moss[..., None] * 0.6) + np.array([62.0, 78.0, 44.0]) * moss[..., None] * 0.6
    height = height * (0.85 + grit * 0.15)
    save("cobble_wall", rgb, height, 9.0)


def flagstone(rng):
    pts = rng.uniform(0, SIZE, size=(26, 2))
    cols = [(112, 108, 100), (98, 96, 92), (120, 112, 100), (104, 100, 90)]
    rgb, mortar, height, d1, cell = stones(rng, pts, cols, None, 7.0, 0.6)
    grit = noise(rng, falloff=0.9)
    rgb *= (0.8 + height[..., None] * 0.3)
    rgb *= (0.82 + grit[..., None] * 0.34)
    m = mortar[..., None]
    rgb = rgb * (1 - m) + np.array([52.0, 48.0, 42.0]) * m
    cracks = noise(rng, falloff=1.4)
    crack = np.clip(1.0 - np.abs(cracks - 0.5) / 0.008, 0.0, 1.0) * (noise(rng, falloff=2.0) > 0.68)
    rgb *= (1.0 - crack[..., None] * 0.5)
    soot = np.clip((noise(rng, falloff=2.2) - 0.55) / 0.3, 0.0, 1.0)[..., None]
    rgb *= (1.0 - soot * 0.3)
    save("flagstone_old", rgb, height - crack * 0.3, 7.0)


def sidewalk(rng):
    # Square slabs, staggered, with moss filling the joints and spreading over some slabs.
    yy, xx = np.mgrid[0:SIZE, 0:SIZE]
    n = 4
    s = SIZE // n
    row = yy // s
    shifted = (xx + (row % 2) * (s // 2)) % SIZE
    col = shifted // s
    slab = row * n + col
    ex = np.minimum(shifted % s, s - 1 - shifted % s)
    ey = np.minimum(yy % s, s - 1 - yy % s)
    edge = np.minimum(ex, ey).astype(np.float64)
    tone = rng.uniform(0.82, 1.1, size=n * n)[slab][..., None]
    base = np.array([122.0, 120.0, 114.0]) * tone
    grit = noise(rng, falloff=0.85)
    base *= (0.82 + grit[..., None] * 0.36)
    joint = np.clip(1.0 - edge / 6.0, 0.0, 1.0)
    moss_col = np.array([66.0, 86.0, 46.0]) * (0.8 + grit[..., None] * 0.4)
    spread = np.clip((noise(rng, falloff=2.1) - 0.6) / 0.22, 0.0, 1.0)
    moss = np.clip(joint + spread * np.clip(1.0 - edge / 60.0, 0.0, 1.0), 0.0, 1.0)[..., None]
    rgb = base * (1 - moss) + moss_col * moss
    wet = np.clip((noise(rng, falloff=2.3) - 0.5) / 0.3, 0.0, 1.0)[..., None]
    rgb *= (1.0 - wet * 0.25)
    height = np.clip(edge / 14.0, 0.0, 1.0) * 0.8 + grit * 0.1
    save("sidewalk_moss", rgb, height, 6.0)


def cobble_road(rng):
    pts = course_points(rng, 16, 14, 0.32)
    cols = [(86, 88, 92), (74, 76, 80), (96, 94, 92), (68, 70, 76), (82, 80, 78)]
    rgb, mortar, height, d1, cell = stones(rng, pts, cols, None, 8.0)
    grit = noise(rng, falloff=0.85)
    rgb *= (0.8 + grit[..., None] * 0.32)
    # Rounded tops catch a little light, the gaps hold dark water.
    rgb *= (0.8 + height[..., None] * 0.3)
    m = mortar[..., None]
    rgb = rgb * (1 - m) + np.array([28.0, 30.0, 32.0]) * m
    moss = np.clip((noise(rng, falloff=2.0) - 0.68) / 0.2, 0.0, 1.0) * mortar
    rgb = rgb * (1 - moss[..., None] * 0.5) + np.array([50.0, 66.0, 40.0]) * moss[..., None] * 0.5
    save("cobble_road", rgb, height, 10.0)


def brick(rng):
    yy, xx = np.mgrid[0:SIZE, 0:SIZE]
    rows = 16
    rh = SIZE // rows
    bw = rh * 2
    row = yy // rh
    shifted = (xx + (row % 2) * (bw // 2)) % SIZE
    bid = row * (SIZE // bw) + shifted // bw
    ex = np.minimum(shifted % bw, bw - 1 - shifted % bw)
    ey = np.minimum(yy % rh, rh - 1 - yy % rh)
    edge = np.minimum(ex, ey).astype(np.float64)
    nb = rows * (SIZE // bw)
    cols = np.array([(120, 62, 46), (104, 56, 44), (132, 76, 56), (92, 52, 42), (112, 70, 58)], dtype=np.float64)
    rgb = cols[rng.integers(0, len(cols), size=nb)][bid] * rng.uniform(0.8, 1.1, size=nb)[bid][..., None]
    grit = noise(rng, falloff=0.85)
    rgb *= (0.82 + grit[..., None] * 0.34)
    joint = np.clip(1.0 - edge / 4.0, 0.0, 1.0)[..., None]
    rgb = rgb * (1 - joint) + np.array([120.0, 114.0, 102.0]) * joint
    soot = np.clip((noise(rng, falloff=2.0) - 0.45) / 0.4, 0.0, 1.0)[..., None]
    rgb *= (1.0 - soot * 0.4)
    height = np.clip(edge / 8.0, 0.0, 1.0)
    save("brick_old", rgb, height, 6.0)


def plaster(rng):
    cloud = noise(rng, falloff=2.0)
    grit = noise(rng, falloff=0.9)
    base = np.array([176.0, 164.0, 140.0])
    rgb = base * (0.8 + cloud[..., None] * 0.3) * (0.9 + grit[..., None] * 0.15)
    # Rain streaks run down from the top.
    streak = noise(rng, falloff=1.2, ax=1.0, ay=14.0)
    streak = np.clip((streak - 0.55) / 0.3, 0.0, 1.0)[..., None]
    rgb *= (1.0 - streak * 0.18)
    flake = np.clip((noise(rng, falloff=1.6) - 0.74) / 0.1, 0.0, 1.0)[..., None]
    rgb = rgb * (1 - flake) + np.array([118.0, 66.0, 50.0]) * flake
    save("plaster_old", rgb, cloud * 0.2 + flake[..., 0] * -0.6 + 0.6, 4.0)


def timber(rng):
    grain = noise(rng, falloff=1.3, ax=1.0, ay=10.0)
    fine = noise(rng, falloff=0.9, ax=1.0, ay=5.0)
    base = np.array([62.0, 44.0, 30.0])
    rgb = base * (0.65 + grain[..., None] * 0.55)
    rgb += (fine[..., None] - 0.5) * 16.0
    knots = np.clip((noise(rng, falloff=2.6) - 0.82) / 0.08, 0.0, 1.0)[..., None]
    rgb *= (1.0 - knots * 0.5)
    dust = np.clip((noise(rng, falloff=1.8) - 0.6) / 0.3, 0.0, 1.0)[..., None]
    rgb = rgb * (1 - dust * 0.25) + np.array([130.0, 118.0, 100.0]) * dust * 0.25
    save("timber_old", rgb, grain * 0.5 + fine * 0.2, 5.0)


def rug(rng):
    # A worn wool rug: madder red field, indigo border, a pale lozenge in the middle.
    w, h = 1024, 640
    yy, xx = np.mgrid[0:h, 0:w]
    u = (xx + 0.5) / w * 2 - 1
    v = (yy + 0.5) / h * 2 - 1
    field = np.array([120.0, 34.0, 30.0])
    border = np.array([38.0, 44.0, 78.0])
    cream = np.array([196.0, 172.0, 128.0])
    rgb = np.zeros((h, w, 3)) + field
    edge = np.maximum(np.abs(u), np.abs(v) * 1.0)
    inner = (np.abs(u) < 0.86) & (np.abs(v) < 0.78)
    rgb[~inner] = border
    stripe = ((np.abs(u) > 0.88) & (np.abs(u) < 0.9)) | ((np.abs(v) > 0.81) & (np.abs(v) < 0.84))
    rgb[stripe] = cream
    diamond = np.abs(u) * 1.6 + np.abs(v)
    rgb[(diamond < 0.62) & (diamond > 0.52)] = cream
    rgb[diamond < 0.34] = border
    rgb[(diamond < 0.2)] = cream
    zig = (np.abs(((u * 18) % 2) - 1) - np.abs(v) * 0 - 0.5)
    rgb[(np.abs(np.abs(v) - 0.7) < 0.03) & (np.abs(u) < 0.8) & (zig > 0)] = cream * 0.8
    small = noise(rng, size=1024, falloff=0.9)[:h, :w]
    wear = np.clip((noise(rng, size=1024, falloff=2.0)[:h, :w] - 0.55) / 0.3, 0, 1)
    rgb *= (0.8 + small[..., None] * 0.35)
    rgb = rgb * (1 - wear[..., None] * 0.45) + np.array([120.0, 100.0, 80.0]) * wear[..., None] * 0.45
    fringe = np.abs(u) > 0.97
    rgb[fringe] = cream * (0.7 + small[fringe][..., None] * 0.4)
    save("rug_old", rgb)


def cobweb(rng):
    # Silk threads radiating from the top-left corner, strung with sagging rings.
    size = 512
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float64)
    r = np.sqrt(xx * xx + yy * yy)
    a = np.arctan2(yy, xx)
    alpha = np.zeros((size, size))
    for k in range(9):
        ang = (k + 0.5) / 9 * (np.pi / 2) + rng.uniform(-0.05, 0.05)
        d = np.abs(np.sin(a - ang)) * r
        alpha = np.maximum(alpha, np.clip(1.0 - d / 1.4, 0, 1) * (r < 500))
    for ring in range(1, 11):
        rad = ring * 44 + 8 * np.sin(a * 9 * 2)
        d = np.abs(r - rad)
        alpha = np.maximum(alpha, np.clip(1.0 - d / 1.2, 0, 1) * 0.8 * (r < 500))
    alpha *= np.clip(1.0 - r / 520, 0, 1) ** 0.5
    rgba = np.zeros((size, size, 4))
    rgba[..., :3] = 225
    rgba[..., 3] = alpha * 200
    OUT.mkdir(parents=True, exist_ok=True)
    Image.fromarray(rgba.astype(np.uint8), "RGBA").save(OUT / "cobweb.png")
    print("wrote", OUT / "cobweb.png")


MAKERS = {
    "rug": rug,
    "cobweb": cobweb,
    "floor": hardwood,
    "wall": cobble_wall,
    "kitchen": flagstone,
    "sidewalk": sidewalk,
    "road": cobble_road,
    "brick": brick,
    "plaster": plaster,
    "timber": timber,
}


def main() -> None:
    wanted = sys.argv[1:] or list(MAKERS.keys())
    for i, key in enumerate(MAKERS.keys()):
        if key in wanted:
            MAKERS[key](np.random.default_rng(100 + i))


if __name__ == "__main__":
    main()
