# Asset report

Inspected on 27 Oct 2026. The original Shaman Impact project is not on this machine's disk. The copies below came from the owner's Google Drive folder "Shaman Impact". Nothing in that folder was modified.

## What was imported

| Source | Where it landed | Notes |
| --- | --- | --- |
| Spirit Arena v0.2.79 balance study, `SpiritRoster.kt` | `third_party/spirit-arena/SpiritRoster.kt` and `data/spirits.json` | All 24 playable spirits: names, elements, roles, passives, and three moves. Roster file SHA256 `67b28c79302071270c321f9a72fb82d0fa336840bec33605e09cc6dbcc3d37bb`. |
| Same study, `Models.kt` | `third_party/spirit-arena/Models.kt` | Ability and cost types used to read the roster. |
| Generated content | `data/content.json` | Shop economy, sigils, stations, research, regions. Not from Shaman Impact; it is new game data that references the roster. |

The 24 ids are: kitsune, white_stag, black_dog, thunderbird, selkie, basilisk, phoenix, owl, kappa, yuki_onna, oni, jorogumo, tengu, nekomata, rokurokubi, kamaitachi, nurikabe, karakasa, gashadokuro, akaname, ittan_momen, tsuchigumo, hoo, umibozu.

Elements in that roster are fire, water, earth, light, and shadow. Kamaitachi stays fire, with an extra hauling bonus for the wind-weasel identity. Ahuizotl is not one of the 24.

No new spirits were generated to replace these.

## What was not imported

| Source | Why |
| --- | --- |
| `Shaman-Impact-v0.9.9.75-Meshy-World-Source.zip` (45,909,702 bytes, Drive id `1TGG1VMeVoddm7w6CEheJfPkGuhvTxYMp`) | Larger than the Drive download limit available here (10 MB). Release notes describe 13 Meshy masters and 28 low/high variants. Those meshes are not in this repo. |
| Shaman Impact APKs v0.9.9.75 and v0.9.9.76 (about 70 MB each) | Same download limit. |
| v0.9.9.76 avatar overlay (4,094,248 bytes) | Not unpacked. It is an overlay on the 0.9.9.75 APK, not a standalone set of spirit GLBs, and it was left untouched. |
| Per-spirit GLB/FBX, textures, and animation clips | Not present as loose files in the files that could be downloaded. `res://assets/spirits/<id>.glb` is empty on purpose. |

`GameSession.spirit_model_status()` returns `procedural` for every spirit until a real `res://assets/spirits/<id>.glb` is added. The game then prefers that file. The current bodies are colored capsules (fox, stag, hound, and the rest share an element color, not a generated replacement creature).

Combat numbers and move text come from the roster. The original Spirit Arena spends energy and takes turns. This game uses those damages, shields, and effect ops on cooldowns so the player can aim, dodge, and switch spirits in real time. A few ops are shortened for that pace: `damage_if_unhurt` checks the first moments of the fight, `pierce_if_idle` still deals its damage, and `copy_fallen` adds a flat hit when an ally is down. Unknown ops are recorded instead of being ignored silently. The automated roster check compares every op in `spirits.json` to the implemented set.

## Meshy

No Meshy key is configured in this environment. No text-to-3D, image-to-3D, or retexture call was made. The dry-run plan is 20 unique props, each a preview plus a refine (40 tasks). Official examples report `consumed_credits` on the task (one sample used 20). This repo does not treat that sample as a guaranteed price. Run `python3 tools/meshy_pipeline.py` to see the list. Pass `--execute --max-credits N` only when you accept the spend. The game runs without those downloads.
