# Asset report

Inspected on 28 Oct 2026. The original Shaman Impact project is not on this machine's disk. The copies below came from the owner's Google Drive folder "Shaman Impact". Nothing in that folder was modified.

## What was imported

| Source | Where it landed | Notes |
| --- | --- | --- |
| Spirit Arena v0.2.79 balance study, `SpiritRoster.kt` | `third_party/spirit-arena/SpiritRoster.kt` and `data/spirits.json` | All 24 playable spirits: names, elements, roles, passives, and three moves. Roster file SHA256 `67b28c79302071270c321f9a72fb82d0fa336840bec33605e09cc6dbcc3d37bb`. |
| Same study, `Models.kt` | `third_party/spirit-arena/Models.kt` | Ability and cost types used to read the roster. |
| Generated content | `data/content.json` | Shop economy, sigils, stations, research, regions. Not from Shaman Impact; it is new game data that references the roster. |
| Shaman Impact 0.9.9.76 avatar overlay, `art/optimized/black_dog_09976_high.glb` | `assets/spirits/black_dog.glb` | Genuine Meshy Black Dog. SHA256 `0df7157ffbe83e220edc0060daca642e5aedde9c7dd334cd5183f4e85e5401b7`. Skeleton, skin, and clips Idle, Walk, Gallop, Attack, Idle_HitReact1. |
| Same overlay, `art/optimized/ahuizotl_high.glb` | `assets/creatures/ahuizotl.glb` | Genuine Meshy Ahuizotl high mesh. SHA256 `d024bfb9024dc55ddb29d82822c241cd66119f30d4b20f1714bf553a7ed39bde`. Static story creature, shown in the meadow. |

The 24 ids are: kitsune, white_stag, black_dog, thunderbird, selkie, basilisk, phoenix, owl, kappa, yuki_onna, oni, jorogumo, tengu, nekomata, rokurokubi, kamaitachi, nurikabe, karakasa, gashadokuro, akaname, ittan_momen, tsuchigumo, hoo, umibozu.

Elements in that roster are fire, water, earth, light, and shadow. Kamaitachi stays fire, with an extra hauling bonus for the wind-weasel identity. Ahuizotl is not one of the 24.

No new spirits were generated to replace these.

## What was not imported

| Source | Why |
| --- | --- |
| `Shaman-Impact-v0.9.9.75-Meshy-World-Source.zip` (45,909,702 bytes, Drive id `1TGG1VMeVoddm7w6CEheJfPkGuhvTxYMp`) | Larger than the Drive download limit available here (10 MB). Release notes describe 13 Meshy masters and 28 low/high variants. Those meshes are not in this repo. |
| Shaman Impact APKs v0.9.9.75 and v0.9.9.76 (about 70 MB each) | Same download limit. |
The other 23 spirit bodies were copied out of Shaman Impact 0.9.9.77 (`assets/boot/spirit-low.json`). Each file is the genuine Meshy creature the game boots, named `assets/spirits/<id>.glb`. Black Dog stays the corrected high mesh from 0.9.9.76. The player uses the Shaman Impact shaman. Customers use the village characters. Meadow and region edges use the Shaman Impact trees. Crates and barrels from that build replace the flat delivery cubes and the shop props that had a matching piece.

`GameSession.spirit_model_status()` returns `glb` for all 24 spirits. A worker or fighter uses `res://assets/spirits/<id>.glb`. Ahuizotl stands in the meadow beside a resting Black Dog; the resting dog hides while a Black Dog worker is in the meadow.

Combat numbers and move text come from the roster. The original Spirit Arena spends energy and takes turns. This game uses those damages, shields, and effect ops on cooldowns so the player can aim, dodge, and switch spirits in real time. A few ops are shortened for that pace: `damage_if_unhurt` checks the first moments of the fight, `pierce_if_idle` still deals its damage, and `copy_fallen` adds a flat hit when an ally is down. Unknown ops are recorded instead of being ignored silently. The automated roster check compares every op in `spirits.json` to the implemented set.

## Meshy

The Meshy account was listed on 28 Oct 2026. Balance was 634 credits. The task list has 16 text-to-3d results, all workshop props (oil can, toolbox, toy vehicles, and similar). Image-to-3d, rigging, remesh, and animation lists were empty. The Ahuizotl task id recorded in the 0.9.9.76 manifest, `01a14fd7-8fc1-7690-a1fa-3a274eb2ad32`, returns "Task not found". No preview, refine, or retexture call was made, and no credits were spent.

The API key stays in `~/.config/shaman-shop/meshy.key` or `$MESHY_API_KEY`. It is not in this repo. `tools/meshy_pipeline.py` still only prints its prop plan unless you pass `--execute --max-credits N`. Do not use it to invent replacements for the Shaman Impact spirits.

## Textures that are not from Meshy yet

Checked on 31 Oct 2026. Every character, spirit, shop fitting and good is a Meshy model with Meshy textures, except the display plinth. Its Meshy model, `assets/meshy/downloads/display.glb`, is a flat slab, so the game builds the plinth from boxes. These are not from Meshy:

| What | Files | Meshy route | Status |
| --- | --- | --- | --- |
| Tiling surfaces (floors, walls, ground, roads, soil, bark, stone, the plinth's marble) | 17 in `assets/impact/textures`; `marble.png` is made by `tools/make_marble.py` | Text to Image, 3 credits each, edges blended so they tile | `wood` done; 16 waiting on credits (1 credit left on 31 Oct 2026) |
| Shop and street surfaces: old hardwood, cobble wall, old flagstone, mossy sidewalk, cobble road, old brick, old plaster, old timber, rug, cobweb | 10 in `assets/impact/textures`, each with a `_n.png` normal map, made by `tools/make_shop_textures.py` | Text to Image, 3 credits each | made locally on 31 Oct 2026 because Meshy had 1 credit left |
| Plant billboards in the meadow and on plants | 14 in `assets/impact/vegetation` | Text to Image with background removal, 3 credits each | waiting on credits |
| Low-poly tree models: birch, broadleaf, pine | `assets/impact/trees/tree-*.png` | Retexture, 10 credits each | waiting on credits |
| Crate, barrel and birch props | `assets/impact/props` | Retexture, 10 credits each | waiting on credits |

`python3 tools/meshy_pipeline.py --textures` lists what is left. `python3 tools/meshy_pipeline.py --textures --execute --max-credits 90` makes every remaining surface and plant sprite. Results land in `assets/meshy/textures` and `assets/meshy/sprites`, and the game uses a Meshy file there in place of the old one with the same name. `stone_wall.png` in vegetation is not used by the game, so it is not in the list.
