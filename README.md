# Arcane Bazaar (Shaman Shop)

A phone game about a shaman who opens a shop with nothing in it. Behind the shop's glowing door is a spirit world that never ends. You gather wood, iron and herbs there, sell them, make better things to sell, and take in spirits who help you run the place. On the phone the app is called **Shaman Shop**.

Made with Godot 4.7. This is its own game and does not change Shaman Impact, where the spirits come from.

## How to play

1. Pick your first spirit. You start with no gold.
2. Walk through the glowing door. Stand next to a tree and press **Use** until your box is full.
3. Press **Leave**, stand next to a shelf, press **Use**, and tap a green number.
4. Walk to the light switch by the front door and press **Turn light on**. Customers come in, take things off the shelf and pay your spirit at the counter.
5. Buy boxes of goods in **Order**, or make things yourself in **Craft** and **Kitchen**.
6. Every sale helps the shop level up, and each level brings a new spirit. Send spirits out in **Gather**, or give them jobs in **Spirits**.
7. Open **Map** to fight the five guardians. Beating all five is the end of the story. The shop stays open for as long as you like.

A card at the top left always says what to do next, and an arrow points at it. You can hide it in the menu.

The game saves by itself: every 45 seconds, soon after anything important, and when you leave the app. **Menu** also has a **Save** button, and you can go back to that save later.

### The buttons

| Button | What it does |
| --- | --- |
| Order | Buy boxes of goods, shelves, furniture, plots and seeds |
| Gather | Send a spirit to bring things home |
| Kitchen, Craft | Make things to sell, or put a spirit to work there |
| Spirits | What each spirit is good at, and its job |
| Ledger | Everything you own, what shelves are filled with, research and prices |
| Board | Jobs people ask for, and trouble in the shop |
| Map | Go to the spirit world, or fight a guardian |
| Edit | Move shelves around |

On a computer: WASD to walk, right mouse to look, E for Use, Space to jump, Q to dodge, 1 to 3 for a spirit's moves, F for the next spirit, Tab for the ledger, M for the map, Escape for the menu.

## Run it from the code

```bash
godot --headless --path . --import   # once, after a fresh download
godot --path . --resolution 1760x720
```

## Tests

```bash
tools/run_tests.sh
```

- `tests/run_tests.gd` checks the rules of the shop without a screen.
- `tests/smoke_view.gd` opens the real game screen, presses the buttons and reads what they say. Run it after any change to the screen: the first one never loads those files.
- `tests/spirit_world_view.gd` walks across the spirit world.
- `tests/playtest_days.gd` plays ten shop days and prints one line for each.

## Where things are

- `scripts/sim/session.gd`: every rule of the game. It knows nothing about the screen.
- `scripts/presentation/world.gd`: the 3D world, walking, and what **Use** does.
- `scripts/presentation/hud.gd`: every button, panel and message.
- `scripts/presentation/main.gd`: the title screen.
- `scripts/autoload/game.gd`: saving, settings and buttons held down.
- `data/`: goods, recipes, plants, research, jobs and spirits, as plain text files.

`data/spirits.json` is written by `python3 tools/build_data.py` from `third_party/spirit-arena/`. That tool only rewrites `data/content.json` when you add `--content`, because goods and research are edited by hand there now.

### Spirit world

Each world is 2 by 2 pieces of 36 m, laid side by side like tiles, so walking off one edge leads into the next. `python3 tools/spirit_worlds.py generate --count 12` makes new ones to look at, and `approve 1 2 3` puts the ones you like into the game.

### Pictures and models

- The spirits, the shaman, the customers, the trees and the shop furniture are models that were already in the game. `docs/ASSET_REPORT.md` says where each came from.
- Goods without a model of their own, and the rocks, are built in `scripts/presentation/goods_shapes.gd`.
- `tools/portraits.gd` takes the spirits' portraits from their models.
- `tools/slim_textures.py` keeps pictures small enough for a phone. Run it after adding any.
- `tools/blender/` adds movements to the spirits and customers in Blender (`pip install bpy`).

## Phone app

Package `com.shamanshop.meadow`, version 1.4.0 (code 110). It is for 64-bit Android phones held sideways, and it never goes online.

Download: [ShamanShop-1.4.0.apk](https://github.com/dbetters37/arcane-bazaar/raw/apk-builds/ShamanShop-1.4.0.apk)

```bash
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH=... GODOT_ANDROID_KEYSTORE_RELEASE_USER=... GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=...
godot --headless --path . --export-release Android export/ShamanShop.apk
```

This uses Godot's ready-made Android template, so it needs no Android Studio project. The signing key is **not** in this repository and must never be. A phone only installs a new version over an old one when both were signed with the same key. Version 1.4.0 uses a new key, so versions before it have to be uninstalled first, and that erases their save.
