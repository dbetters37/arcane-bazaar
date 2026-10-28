# Status

Updated after the headless suite on this machine: 411 simulation checks, 0 failures, plus the Meshy dry-run tests and a headless world smoke test (`SMOKE_OK`). A desktop window was opened with Godot 4.7.2 (OpenGL compatibility, llvmpipe). Audio fell back to a dummy driver because this machine has no sound card. Windows and Android exports were not built. No Android SDK or export templates were run, so those targets are untested.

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

- Spirit and prop meshes are procedural. Real Shaman Impact GLBs and Meshy props are not in the project. See `docs/ASSET_REPORT.md`.
- Regions other than the meadow are enterable after a guardian falls, with their own ground color, fog, and fight. They are not separate hand-built landscapes.
- The player walks on a flat collision floor. Hills are visual. Stairs link the navigation grid (covered by a unit test) and do not move the player body between floors yet.
- One area is visible at a time. Distant production is simulated, not rendered. There is no mesh LOD chain beyond that.
- Combat implements every roster effect op. A few are simplified for real time, as the asset report describes. Fights are a single arena, not a wilderness you wander inside the production meadow. Production clearings stay safe because combat is a separate expedition.
- The ledger is one window with pages rather than a dozen floating menus. It calls the same simulation the tests use. It does not invent stock.

## Not done

- Meshy generation. No key, and no credits were spent.
- Import of the 45 MB Meshy world zip and the Shaman Impact APKs. They exceed the download limit that was available.
- Windows and Android export runs.
- A shipped mobile layout. Touch buttons call the same actions as the keyboard, and the UI stretches, but a phone build was not made.
