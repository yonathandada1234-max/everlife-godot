# CLAUDE.md — Everlife Godot port

## Who you work with
- The user is a Hebrew speaker with NO programming experience. Reply in Hebrew, short and plain. In-game text stays English.
- Conserve usage: inspect only the files you need, make focused changes, do not rewrite working systems, do not create unnecessary files, do not do work beyond the request.
- Ask before expensive or unclear work. Otherwise just do it and give a 2-3 sentence summary.
- Explain anything the user must do by hand one small step at a time (Windows).

## Project
- Everlife is a top-down mystery RPG. It already exists as a single-file HTML5 canvas game; we are porting it to Godot 4.8 (Compatibility renderer, mobile-first, later Steam/Sony).
- Git repo root = this folder. The Godot project is in the `everlife/` subfolder (`everlife/project.godot`). Remote `origin` = github.com/yonathandada1234-max/everlife-godot (private).
- After finishing each stage or meaningful change: `git add`, `git commit` with a clear message, `git push`.

## The goal: a FAITHFUL port
Exception (approved by the user): the class specialization update (Druid, later Feidweaver) deliberately goes beyond the web game. Its numbers are in `data/*_tree.json`. So does the world expansion (journal, hat, special arrows, Chill stone, Frostmore merchant, rain and well, NPCs that fight back).
Everything that exists in the web game must exist in Godot with no differences: classes and paths (e.g. Feidweaver, Druid), abilities, characters, enemies and bosses, UI and menus, worlds and maps, items and inventory, enchanting, energy, audio (hit samples, voice, music), the intro cutscene, the animated home screen with logo.
- The source of truth is `reference_web/`:
  - `reference_web/src/*.js` — the game source (readable, split by system; `build.py` lists the final patches applied on top).
  - `reference_web/built/index.html` — the final built game (use when a patch changes behavior).
  - `reference_web/assets/` — audio, video, images.
- Before implementing any feature, READ its JS first and copy numbers exactly (HP, damage, speed, cooldowns, ranges, drop rates, text). Do not invent, "improve" or simplify. If the web game does something odd, keep it and mention it to the user.
- Port in this order, one stage at a time, each ending with something playable:
  1. Player movement, camera, small map, touch + keyboard controls
  2. Combat: attacks, one enemy, HP and damage, death
  3. First world with its enemies and story
  4. Home screen and intro cutscene
  5. Systems: abilities, classes, inventory, save/load, sound
  6. Remaining worlds and bosses
  7. Export for phone (web and/or Android)

## Co-op-ready architecture (online with a few friends comes later)
Build for it from the first line, even though only one player exists at first:
- The Player is a reusable scene that can be instanced N times. Never hard-code "the player" (no `get_node("/root/Main/Player")`). Put players in the group `players`.
- Enemies pick their target as the nearest node in group `players`.
- Gameplay goes through central action functions (input -> action request -> apply effect), not inside input handlers, so actions can later be sent over the network.
- Game state (HP, inventory, quests, world flags) lives in small data objects/resources, not scattered in scene nodes.
- When online is added: Godot high-level multiplayer (MultiplayerSpawner/MultiplayerSynchronizer, server authority). Keep this in mind when naming and structuring; do not build networking until the user asks.

## Mobile and performance
- Touch controls from the start. Keep textures small (the web version once froze in the Frostmore snow world because of a huge background canvas). Test the performance of heavy scenes.

## Performance rules (permanent, every change follows them)
- Budget: at least 50 FPS on the user's phone in the web build. A change that drops below it is not done.
- Draw only what is on screen: skip `_draw`/`queue_redraw` and per-frame work for anything outside the view (`ViewUtil.near_view`).
- Cache static drawing: anything that does not change every frame is painted once into a mesh/texture/sprite (see `MeshBrush`, `ForestBody`, `GroundChunk`), never re-drawn shape by shape each frame. Moving things repaint only when their look changes.
- Load and unload worlds: only the area the players are in (plus what is needed to enter the next one) is active; far areas stop processing and drawing.
- Cap active enemies and particles: limit how many enemies run AI at once, and how many particles/splats/leaves exist (fewer in mobile mode, `Mobile.fewer`).
- Reuse objects (pooling) for projectiles, particles, damage numbers and other things that are created often, instead of creating and freeing them.
- No per-frame allocations: no new arrays, dictionaries, StyleBoxes, `get_nodes_in_group` copies or string building inside `_process`/`_physics_process`/`_draw` when it can be cached.
- On the web, everything runs on one CPU thread and GDScript is slow there: per-frame script work, not the GPU, is what costs FPS. Prefer fewer, bigger draw calls (meshes, MultiMesh) and less script per frame.
- Mobile mode (`scripts/ui/mobile.gd`) is auto-detected on touch devices; test it on a PC with `-- --mobile`.
- After every new world or feature: measure FPS (web build as a phone, and the on-screen counter) and report the number to the user, before/after.

## Modular code rules (permanent)
- Never put the game in one giant script. Keep it modular: separate scenes and scripts for player, enemies, weapons, classes, abilities, maps/worlds and quests. Build only the systems that exist in the original game.
- Shared numbers and definitions (enemy stats, class stats, ability data, quests) go in data files/resources (JSON or `.tres`), not hardcoded in logic.
- One responsibility per script. Keep scripts short and readable.
- If an existing script has grown too big or mixes several jobs, tell the user and propose a split. Do not rewrite working parts without asking.

## PROJECT_MAP (where things live; read only what the task needs)
Godot project: `everlife/`. Scripts find each other by `class_name`, so a script can move without edits; only scenes and `project.godot` hold paths.
- `data/*.json` — every number: enemies, classes, abilities, items, shop, recipes, worlds, audio. Change numbers here, not in code.
- `scenes/` — small scenes (player, skeleton, archer, bandit, arrow, home screen, intro). `main.tscn` — the game scene.
- `scripts/core/` — shared drawing/performance: `DrawBatch` (all `_draw` goes through it), `MeshBrush`, `GroundChunk`, `ViewUtil`, `Sleeper` (far things stop running), `Smooth`, `WorldView`.
- `scripts/player/` — the hero: `player.gd` (actions), `player_art.gd` (drawing), `player_input.gd`, `player_state.gd` (data), `interact.gd`.
- `scripts/enemies/` — `enemy_base.gd` (shared HP/AI/hit) + one file per enemy and its `*_art.gd`; `frost/` yeti, `reaper/` ghosts.
- `scripts/bosses/` — Bone King, Dark Wizard, Giant, Yeti Warlord, Reaper (Athronos). Big bosses are a chain: `*_base.gd` (state, helpers) → `*_attacks.gd` (moves) → the boss file (fight loop, hits, death).
- `scripts/npcs/` — talking and passive characters (Tom, Bambi, Mermaid, Granny, Mitzi, Stranger, Panda, Horned tribe, Lost soul). `scripts/wildlife/` — animals.
- `scripts/worlds/<area>/` — one folder per area: `forest` (world = `forest_world_base` → `forest_world_builder` (staged build) → `forest_world` (rules); river, lake, bridge, stones, wind), `camp`, `house` (incl. chest/enchant screens), `tomb`, `cave`, `frost`, `reaper`, `map` (edges of lands).
- `scripts/items/` — inventory, item data, drops, Feid stones, plants; `shop/`. `scripts/abilities/` — ability caster + `druid/`, `feid/`, `charms/`. `scripts/combat/` — attacks, projectiles, burning, afflictions. `scripts/fx/` — hit effects, damage numbers, screen shake.
- `scripts/ui/` — `hud.gd`, `dialog_box.gd`, `touch_joystick.gd`, `mobile.gd`, bag (`bag/`), class screens (`crystal/`), menus + loading screen (`menu/`), world map screen (`map/`).
- `scripts/systems/` — `save/` (SaveManager, SaveStore), `audio/` (Snd sound effects, music player, web music fetch), `story/` (clock, day/night, quest flags), `progression/` (levels, attributes, classes; `AbilityTree` = specialization trees from `data/druid_tree.json` + `feid_tree.json`; per-player numbers in `DruidStats` / `FeidStats`; respec = `ClassRules.respec`, `TreeMigration` = old saves).
- `reference_web/` — the original game (source of truth). Android: see memory `android-build`; web publish: memory `web-build`.
- World expansion (journal, hat, chill stone, special arrows, night merchant, rain + well, townspeople): `Journal`, `Ammo`, `merchant.gd` + `MerchantData`, `Weather` + `RainFx` + `Well`, `NpcGuard`; numbers in `data/journal|ammo|stones|merchant|weather|npcs.json`.
- To find a feature: grep its `class_name`; each file starts with a `##` line saying what it is and which web function it ports.
