# Status

Updated 28 Oct 2026, 9:52 PM Eastern. Download: [ShamanShop-1.2.22.apk](https://gofile.io/d/RMeUBTOc) (332,823,474 bytes, SHA-256 `72b05091c97f5a9d81124416152127e45d7cdc6da5863b3842ae3a361a724c5b`). Package `com.shamanshop.meadow`, version 1.2.22 (code 25). The gold line shows `v1.2.22` when this build is the one running. The side of a carton reads how many items are in it over the twelve it holds, and that number drops while you stock. You carry one box at a time. Tapping a shelf while you hold a restock box plays the goods out of the box onto that shelf. The tall shelf has three boards, and each board holds one kind of item, twelve of them. The starting spirit stands behind the counter, and a checkout takes a few seconds before the gold coin spins over the customer. Audio on this machine fell back to a dummy driver because there is no sound card. A Windows export was not built.

## Working together

- New game, one chosen spirit, shop interior, glowing meadow door, and a larger meadow. Crossing the door or using the map changes which area is drawn. The simulation keeps running either way. A headless smoke test crosses the door and switches both cameras.
- Third-person and isometric cameras, with a shared pull-in so a blocking piece shortens the boom. Wheel zoom. Building works in both views (isometric pans while build mode is on).
- Grid building: place, rotate, snap, select, delete, undo, redo, copy, paste. The meadow door can move and cannot be deleted. Moving storage keeps its inventory.
- Wood sigil, sawmill, and bench. Spirits path, harvest, carry, and deposit. Basic stations pull ingredients and run with no one attending. Restock walks charms through the door onto the shelf. A customer can buy one, and gold plus shop experience increase. Experience comes from the item, not the sale price.
- Prices have a floor at half of fair and customers refuse anything above triple. Hours can close the shop without stopping the meadow. Contracts pay once. The planner names missing stations and recipe loops and does not spend gold.
- Product templates, research queue, station caps, districts, and the shop chute (a researched perk that moves one merchandise item to the shop every few seconds).
- All 24 spirits are selectable data: jobs, element bonuses, three moves, passives. A second spirit is a shop-level grant and cannot be taken twice. One spirit can be taken on an expedition; the sawmill keeps running. Victory opens the next region. Defeat returns to the checkpoint, keeps gold and stock, and does not delete the spirit.
- Save and load are versioned, written through a temp file, and keep a `.bak`. A craft that was in progress finishes once after load.
- Ledger audit: no negative stacks, and on-hand matches additions minus removals. Transfers do not count as new items.

## Partial

- All 24 spirits, the player shaman, customers, meadow trees, crates, and barrels use the Shaman Impact meshes from 0.9.9.77 (Black Dog stays the corrected 0.9.9.76 high mesh). See `docs/ASSET_REPORT.md`.
- Phone play uses a stick, hold-to-repeat action buttons, and a drag-to-look gesture. The APK is landscape and immersive. It was not installed on a physical handset in this session.
- The front-door light switch opens the day at 8:00 AM and closes it at 9:00 PM. Customers stay out while the light is off. The clock sits in the upper right. Order buys fixtures and shelf stock onto a stacked box inside the door. Empty hands can click a box to carry it. A stock box unloads onto a shelf; a fixture box places one copy. The Door button opens the front door, any placed door, and both sides of the meadow door. A headless pass clicks those buttons, stocks a shelf from a box, and sees a customer pay. A scripted play of the production loop, ordering a wood sigil, sawmill, and bench, reached day 10 with 5,275 gold of profit. The current phone build is [ShamanShop-1.2.22.apk](https://gofile.io/d/RMeUBTOc), version 1.2.22. The side of each carton reads the items inside over the twelve it can hold, and that count falls as goods leave the box. An order past twelve arrives as another box. You carry one box. Tapping a shelf stocks it with an animation of the goods leaving the box and landing on a board; the tall shelf has three boards of one item type each, twelve per board. The starting spirit stands behind the counter and checks customers out; paying takes a few seconds and then a gold coin spins above the customer. The analog stick pad is 10 percent larger. Deliveries are kraft cardboard cartons. Restock and Shelves cards show the price only. The starting spirit uses a Shaman Impact model. Order has Restock, Shelves, and Furniture. Shelves lists the tall shelf, the short shelf, and the display plinth. Those pieces, the other order fittings, and the restock goods are textured Meshy models. Stock unloaded onto a shelf shows up on the boards. Each delivery box still shows a picture of its contents on the lid.
- Regions other than the meadow are enterable after a guardian falls, with their own ground color, fog, and fight. They are not separate hand-built landscapes.
- The player walks on a flat collision floor. Hills are visual. Stairs link the navigation grid (covered by a unit test) and do not move the player body between floors yet.
- One area is visible at a time. Distant production is simulated, not rendered. There is no mesh LOD chain beyond that.
- Combat implements every roster effect op. A few are simplified for real time, as the asset report describes. Fights are a single arena, not a wilderness you wander inside the production meadow. Production clearings stay safe because combat is a separate expedition.
- The ledger is one window with pages rather than a dozen floating menus. It calls the same simulation the tests use. It does not invent stock.

## Not done

- Village and Pond building masters from the 45 MB world archive are not placed as the shop structure. Walls, floors, and doors are still built pieces. The Meshy account was not charged. The key stays outside the repo.
- A Windows export.
- A release-signed Play Store build. This APK is the debug keystore, for sideload.
