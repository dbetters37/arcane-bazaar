# Shaman Shop

A desktop shop simulator about a shaman, twenty-four spirits from Shaman Impact, and a meadow that does not fit behind the shop door. Spirits harvest, haul, craft, restock, and mind the counter. The player builds both rooms, sets prices and hours, researches new work, and takes one spirit into real-time expeditions.

This is a separate Godot 4 project. It does not modify the original Shaman Impact game.

## Run

Godot 4.7 is the editor this project was opened with. From the repo root:

```bash
godot --path . --resolution 1280x720
```

Or `tools/run_game.sh` if Godot is at `/tmp/godot/Godot_v4.7.2-stable_linux.x86_64`.

### Play

1. New game, and choose the first spirit. You start with 1000 gold. That spirit stands behind the counter, using their Shaman Impact model, and checks customers out. The other twenty-three stay locked until the shop levels up. A spirit you hire later appears at the sanctuary.
2. The Door button opens the nearest door. The front door swings. The glowing door, set into the back wall of the shop, and the matching door in the meadow take you through. Press E when you are standing at one.
3. Press B, pick Wood sigil, Sawmill, and Woodworking bench, and place them in the meadow. V switches between third-person and isometric. G toggles grid snap. R rotates the ghost. Click to place.
4. The spirit harvests, the sawmill turns wood into planks, the bench turns planks into wooden charms, and restock carries charms to the shelf.
5. Tab opens the ledger: stock, spirit jobs, product designs, research, contracts, and prices.
6. M opens the region map. Winning a guardian fight unlocks the next region. Losing returns you to the sanctuary checkpoint and leaves the shop alone.

The shop starts dark. Walk to the light switch beside the front door and press E (or click the switch). That opens the day at 8:00 AM. The clock in the upper right runs until 9:00 PM, then the light goes out and customers leave. Press the switch again to close early, or the next morning to start another day. Customers do not come in while the light is off. While the shop is open, customers appear on the south rim of the white shop floor and walk up to the front door, even when the shelves are still empty. They come in through the front door, several at a time. Shelves and the goods sitting on them take up space, so a customer walks around them instead of through the merchandise. Each one walks to a stocked shelf, picks up one or more of that item, and may walk to another shelf for a different item. The shelf shows what is actually there: each item they take off it disappears from the board. When a board sells out, it still remembers the last item, and that name stays written on the empty board. The next box of the same item lands back there. A different item uses a board that has never held anything. Level, on the right, raises the shop by one level. At level 2 you can hire a second spirit, and that spirit restocks. They carry a box around the shop and fill only displays that already have an item assigned. A shelf with nothing assigned is left alone. When the box cannot fill anything else, they set it down before they pick up a different item. Tap a display while you hold a box and a number pops up on each shelf. The number you tap stocks that shelf. Tap a display with empty hands and the numbers pop up again, with Return beside any shelf that has items. Return boxes those items into your hands. The walk cycle speeds up so the stride matches how fast they move, and they stand idle when they stop. They then wait at the register until you or a spirit is there. Checking out takes a few seconds. When they pay, a gold coin spins above their head, and then they walk back out the front door. The meadow keeps working either way.

Order opens the supplier with three tabs. Restock buys a full box of twelve, at half of fair price for every item in the box. The carton arrives reading 12/12. Display buys every piece that can hold those goods: the tall shelf, the short shelf, and the display plinth. Furniture buys counters, storage, lights, and the other shop fittings. Every one of those goods and fittings is a textured Meshy model. Either purchase drops in from above the front of the shop and lands in a stack just inside the door, with a picture of the contents lying on the lid. Each box takes its own space, so a bigger order falls into a taller pile and the next pile starts beside it once a stack reaches the ceiling. Nothing from the order is thrown away. The side of a restock carton reads how many items are in it over the twelve it holds, and that count drops while goods leave the box. Buying another box drops a new full carton onto the pile. With empty hands, tap one box to pick it up. You can carry only that one box. Taking one out lets the boxes above it drop down. The camera button just left of the day and clock at the top right (a camera inside a turning arrow) switches between the over-the-shoulder and overhead views. Edit, at the end of the top row, pauses the shop. Hold a shelf, a short shelf, or a display and drag it to another spot inside the store. A square outline shows around it only while you are dragging, and it will not land on another shelf, a wall, or a door. Anything that shelf is carrying moves with it. Tap a shelf and Rotate turns it 90 degrees to the right. Edit again asks whether to keep those changes. A restock box stocks a shelf when you tap the shelf: the tall shelf has three boards, and each board holds one kind of item, twelve of them. The goods arc out of the box and land on the board, ten percent slower than before. A furniture box places one copy where you tap the floor. The Door button still opens doors while you are carrying a box.

A villager who finds a charm on the shelf walks to the register and pays. The sale shows on the right, and the gold counter goes up.

Keyboard: WASD move, Space jump, right mouse look, E interact, Q dodge, 1–3 spirit moves, F switch spirit, X delete, Ctrl+Z undo, Ctrl+Y redo. The shaman runs at full tilt, and that run cycle keeps pace with the movement. A slower step uses the walk, and standing still is idle. On a phone the stick sits at the bottom left, and a press up to 20 percent higher than the pad is wide still starts it. The action buttons sit at the bottom right, a tap picks up a box, and dragging the view orbits the camera.

### Gathering in the otherworld

Every vegetation sprite from the Shaman Impact village greenery atlas grows in the meadow behind the glowing door: herb patches, wildflower beds, sweetgrass, ivy, ferns, brambles, gnarled roots, mossy logs, cattails, mushroom stumps, blossom hedges, hanging planters, weeping willows and orchard trees, plus Shaman Impact timber trees for wood. Each patch holds a few harvests, shrinks and fades as it is picked, and grows back. Walk close and its name and what is left float above it.

Every product you sell lists the ingredients it takes. A Healing Potion takes a Meadow Herb and a Wildflower. A Wooden Charm takes Meadow Wood, Ivy Vine and Sweetgrass. A Crystal Lantern takes Willow Bark, Glow Moss and Cattail Reed. An Iron Blade takes Gnarled Root, Brambleberry and Fern Frond. A Spirit Staff takes a Whisper Mushroom, an Orchard Apple, a Hedge Blossom and a Trailing Leaf.

Gather, in the top row, opens a card for each spirit. Pick the product it gathers for and how many of each ingredient to keep in the chest, then Send through the door. The spirit walks through the door, picks the ingredient the chest is shortest on, fills its paws, carries the load back to the shop chest, and repeats until the chest holds the amount you set. Its card shows where it is, what it is doing, what it carries, and the chest count for each ingredient. Picking another product retargets it on the spot. Call back brings it home, drops what it carries in the chest, and returns it to its old job. The chest now holds 96 items, and gathered ingredients show in its panel marked ingredient.

## Android

The phone build is a debug-signed arm64 APK, package `com.shamanshop.meadow`, version 1.2.70 (code 73). It targets Android 10 and newer, landscape, and does not request network permission. Code 73 installs over the 1.2.69 build. The 1.2.36 and 1.2.37 builds could not load the game screen because the HUD script failed to compile; 1.2.38 and later fix that.

Download: [ShamanShop-1.2.70.apk](https://gofile.io/d/WxMZszHa)

On the phone, open that page, tap **ShamanShop-1.2.70.apk**, then **Download**. The file name has to be the one with 1.2.70 in it. Allow the browser to install unknown apps when Android asks, and open that new file. The package is signed with a debug key, so the system will warn that it is not from the Play Store. The gold line at the top left of the game starts with `v1.2.70`. If it still says an older version, the old install is the one running. A new game starts with 1000 gold. Clicking or tapping a shelf number with a box in hand stocks that shelf; `tests/click_stock.gd` (run with a window) clicks it for real. Shelves fill their whole spot: the tall shelf is two bookcase bays, 2 m wide and 0.5 m deep, and the short shelf is 1 m by 0.5 m. Their backs and sides snap to meter lines, so shelves stand flush side by side, and a turned shelf stands back to back with another; customers shop both faces. The drag outline and the collision are exactly the shelf. The Ledger, Map and Pause panels use the same dark panel as Order; the Ledger scrolls, names every item, labels its opening hours, picks shelf stock from a list, and prices the goods the shop can sell. Name tags stay one readable size at any distance, speech bubbles sit under open menus, and the message log and pop-up notes have a dark backdrop. The shop floor and walls use a Meshy oak plank texture; `docs/ASSET_REPORT.md` lists the textures that are not from Meshy yet and the one command that makes them. The shaman and every villager are sized by where their head sits, so they stand eye to eye, give or take three centimeters. Stock fills a shelf from the top board down, so it sits at eye level, and every item on a board is drawn standing on the wood. When a customer picks one up it leaves the shelf, and after checkout the shelf shows exactly what is left. Tap a display and a number pops up on each shelf. With a box in hand, that number stocks the shelf. With empty hands, Return beside a numbered shelf boxes those items into your hands. The shop is L-shaped: a kitchen opens off the right of the back room, beside the chest. Tap its stove, or Kitchen in the top row, to pick a recipe and assign a cook. The cook takes a Meadow Herb and a Wildflower per potion from the chest, cooks a Healing Potion at the stove, and puts it back in the chest for the restocker. Every good is made from two ingredients. Five goods use two ingredients from the same gathering skill: Healing Potion (Gathering), Orchard Basket (Climbing), Wooden Charm (Chopping), Marsh Salve (Digging) and Crystal Lantern (Mining). Ten more pair two different skills, one for each pair, such as the Iron Blade: a Meadow Wood hilt (Chopping) and an Iron Ore blade (Mining). Stone outcrops, iron veins and crystal clusters in the otherworld supply the mined ingredients. The stove can make all sixteen. Every card in Order shows a picture of the item as it looks in the game. A new shop can only order Healing Potions and Blossom Wreaths; every later level unlocks one more good, up to the Spirit Staff at level 21. Seeds unlock at level 5 with Meadow Herb and Sweetgrass, then one more seed every 3 levels (Wheat 8, Wildflower 11, Pumpkin 14, Brambleberry 17, Whisper Mushroom 20), and no level unlocks both. The level-up message names what unlocked, and the Goods and Seeds tabs say what comes next. The stove and the gather list only offer unlocked goods. Order has a Farming tab with small, medium and large crop plots (2, 4 and 8 plants), a compost bin, a fence, a scarecrow, the bench seat and the lantern post. Carry a farming box through the otherworld door and set it down in the meadow. Order also has a Seeds tab: packets of 10 seeds for Wheat, Pumpkin, Meadow Herb, Wildflower, Sweetgrass, Brambleberry and Whisper Mushroom go straight into the seed tin. Tap a plot to pick a crop and plant it; each plot square takes one seed from the tin, and a farmer with an empty tin says which seeds ran out. Crops take 1 to 3 days depending on the seed, and they only grow on a day someone tends them. Planting counts as that day's tending. A crop left untended for a day wilts, and a second untended day in a row kills it and the seeds are lost. Tend and harvest by hand from the plot panel, or make a spirit the Farmer from the plot or the job list: farmers tend every growing plot each day, plant, fertilize and carry the harvest to the chest, and train Farming. Tap the compost bin to add plants and food from the shop chests, or put a box of food goods in. Overnight every two of them rot into one fertilizer. A fertilized plot gives 25 percent more at Farming 1, rising to double at Farming 99. The cook can bake Pumpkin Bread from a Wheat and a Pumpkin. A shelf can no longer be built over another shelf's shopping spot, and a customer who gets stuck gives up and leaves instead of blocking the door. Spirits, in the top row, opens a profile for each spirit: Gathering, Climbing, Chopping, Digging, Mining, Cooking, Farming, Dancing, Health, Strength and Magic, each from level 1 to 99. Doing the work earns experience, and each level makes that work faster. Health, Strength and Magic train in battle: each level adds 1 percent to the spirit's battle hit points, basic attack damage and ability damage. A customer who finds nothing to buy stops for a moment with a speech bubble, "Aww, I came here for Healing Potion" (or whatever they wanted), then walks out. That costs a point of reputation, but bare shelves never push it below where a new shop starts. When the last of an item sells, a message says the shelves are out of it, and the day report lists how many customers left with nothing and what sold out. Press and hold a spirit in the world for half a second to open its profile. The profile shows the spirit's job as a button; tap it to pick another job or No job.

The file is 338,125,040 bytes. SHA-256 `dab882e1c2543453aa80ffbaf64a22d8212c86baa1cf160ebf0ac6a03c47b57a`. Gofile's MD5 of the stored file is `c29028bc22d0141c6a2b9537e6a9380f`, which matches this export.

`export_presets.cfg` is the Godot 4.7.2 Android preset. The APK itself is not in git. Rebuilding needs the Android SDK, NDK, a JDK, the 4.7.2 export templates, and `android/.build_version` set to `4.7.2.stable`, then:

```bash
godot --headless --path . --export-debug "Android" export/ShamanShop-1.2.70.apk
```

## Tests

```bash
tools/run_tests.sh
```

That runs the Meshy dry-run checks, the simulation suite, and a headless world smoke test. Run the smoke test after any HUD or world change: the simulation suite never loads those scripts, so it cannot catch a HUD compile error.

`tests/playtest_days.gd` plays ten shop days through the same calls the screen uses and prints one line per day, with sales, empty-handed customers, stockouts, stuck spirits, and where the boxes ended up:

```bash
godot --headless --path . -s res://tests/playtest_days.gd
``` The simulation suite covers the shop loop: sigil, harvest, craft, shelf, sale, a second spirit, full storage, blocked routes, save/load during a craft, contracts, research planning, cameras, and a meadow fight plus a defeat retreat.

## Meshy

All 24 spirits, the shaman, the villagers, the trees, the crates, and the barrels are the Shaman Impact meshes. Black Dog is the corrected high mesh from 0.9.9.76. The other spirits are the genuine Meshy bodies from 0.9.9.77. `tools/meshy_pipeline.py` is a development-time downloader for props. It does not run when the game starts. With no flags it only prints the pending list. A real run needs `MESHY_API_KEY` or `~/.config/shaman-shop/meshy.key` (never a key inside this repo), plus `--execute --max-credits N`. The current Meshy account does not still hold the Shaman Impact spirit tasks.

See `docs/ASSET_REPORT.md` for what was and was not imported from Shaman Impact.

## Data

`data/spirits.json` and `data/content.json` are generated by `tools/build_data.py` from the Spirit Arena roster in `third_party/spirit-arena/`. Do not hand-edit them. Regenerate with:

```bash
python3 tools/build_data.py
```
