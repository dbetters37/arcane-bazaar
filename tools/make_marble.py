"""Writes assets/impact/textures/marble.png, a tileable white marble with grey veins.

This is the stand-in until `python3 tools/meshy_pipeline.py --textures --execute --only marble`
makes a Meshy one in assets/meshy/textures, which the game then prefers.
"""

from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "impact" / "textures" / "marble.png"
SIZE = 1024


def periodic_noise(rng: np.random.Generator, size: int, falloff: float) -> np.ndarray:
    # Filtered white noise in frequency space wraps at the edges, so the texture tiles.
    white = rng.standard_normal((size, size))
    fy = np.fft.fftfreq(size)[:, None]
    fx = np.fft.fftfreq(size)[None, :]
    radius = np.sqrt(fx * fx + fy * fy)
    radius[0, 0] = 1.0
    shaped = np.fft.ifft2(np.fft.fft2(white) / radius ** falloff).real
    shaped -= shaped.min()
    return shaped / shaped.max()


def main() -> None:
    rng = np.random.default_rng(7)
    turb = periodic_noise(rng, SIZE, 1.6)
    fine = periodic_noise(rng, SIZE, 1.1)
    cloud = periodic_noise(rng, SIZE, 2.0)
    y, x = np.mgrid[0:SIZE, 0:SIZE] / SIZE * 2.0 * np.pi
    # Integer wave counts keep the veins continuous across the wrap.
    main_vein = np.abs(np.sin(2.0 * x + 1.0 * y + turb * 9.0))
    thin_vein = np.abs(np.sin(5.0 * x - 3.0 * y + fine * 7.0))
    dark = np.clip(1.0 - main_vein / 0.12, 0.0, 1.0) ** 1.4 * 0.7
    dark += np.clip(1.0 - thin_vein / 0.05, 0.0, 1.0) * 0.3
    base = np.array([236.0, 233.0, 227.0])
    warm = np.array([222.0, 214.0, 202.0])
    vein = np.array([120.0, 122.0, 128.0])
    shade = (cloud - 0.5)[..., None]
    rgb = base + (warm - base) * np.clip(shade * 1.4 + 0.3, 0.0, 1.0)
    rgb = rgb * (1.0 - dark[..., None]) + vein * dark[..., None]
    rgb += (fine[..., None] - 0.5) * 10.0
    OUT.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8)).save(OUT)
    print(f"wrote {OUT}")


if __name__ == "__main__":
    main()
