#!/usr/bin/env python3
"""Set how every 3D picture is packed for the phone.

A phone keeps a picture in memory at the size it is packed, so the big ones are
capped and all of them use the graphics chip's own compression. Run it after
adding pictures, then let Godot import again:

    python3 tools/slim_textures.py && godot --headless --path . --import
"""
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent / "assets"
# Held in the hand or stood on a shelf: never more than a hand wide on screen.
SMALL = {"gold_coin", "healing_potion", "iron_blade", "lantern", "spirit_staff", "wooden_charm"}
FLAT = {"portraits", "ui"}


def cap(path: pathlib.Path) -> int:
    if path.parent.name != "downloads":
        return 512 if path.stem.endswith("_n") else 1024
    name, _, part = path.stem.rpartition("_")
    if part == "0":
        return 512 if name in SMALL else 1024
    return 256 if name in SMALL else 512


def main() -> None:
    changed = 0
    for note in sorted(ROOT.rglob("*.import")):
        text = note.read_text(encoding="utf-8")
        if 'importer="texture"' not in text or note.parent.name in FLAT:
            continue
        path = note.with_suffix("")
        normal = path.stem.endswith("_n") or (path.parent.name == "downloads" and path.stem.endswith("_2"))
        rules = {
            "compress/mode": "2",
            "compress/normal_map": "1" if normal else "2",
            "mipmaps/generate": "true",
            "process/size_limit": str(cap(path)),
            "detect_3d/compress_to": "0",
        }
        new = text
        for key, value in rules.items():
            new = re.sub(rf"^{re.escape(key)}=.*$", f"{key}={value}", new, flags=re.M)
        if new != text:
            note.write_text(new, encoding="utf-8")
            changed += 1
    print(f"{changed} pictures set")


if __name__ == "__main__":
    main()
