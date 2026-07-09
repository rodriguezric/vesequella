# Restructure Proposal

## Goal

The current project is playable because most behavior is direct and explicit, but `game.gd` is doing too much. It owns intro scenes, town flow, room descriptions, NPC dialogue, quest branching, item handoffs, and location transitions. This makes content hard to edit, test, reuse, translate, and expand.

The goal of the restructure should be to keep the current text RPG workflow while moving content and rules into small data files and focused scripts.

## Current Architecture Summary

### Runtime Systems

- `game.gd`: main narrative controller and room implementation.
- `game.tscn`: overworld graph, world node descriptions, encounters, shops.
- `world_node.gd`: overworld movement and encounter entry.
- `scripts/io.gd`: text, menu, prompt, inventory grid, nav, stats UI, pause menu.
- `scripts/ctx.gd`: player, enemies, items, inventory, item use maps.
- `scripts/skill.gd`: combat skills and item skill behavior.
- `scripts/battle.gd`: turn-based battle loop.
- `scripts/switches.gd`: global progress flags.
- `shop.gd`: shop buying flow.
- `singletons/*`: audio and VFX helpers.

### Existing Data-Driven Direction

`scripts/room.gd` already sketches a data-driven room runner that accepts a dictionary with descriptions, menus, encounters, and result signals. That idea is not currently wired into the main game flow, but it is a useful starting point.

## Main Problems To Solve

### Content Is Hardcoded In Logic

Large arrays of dialogue and descriptions live directly in `game.gd`. This mixes writing, quest state, UI sequencing, and branching logic in one file.

### Global Dictionaries Are Doing Model Work

Items, enemies, and the player are dictionaries. This is fast to prototype, but it makes validation weak. Misspelled keys and missing fields fail late.

### Switches Are Flat Booleans

`scripts/switches.gd` works for early prototypes, but flat booleans become hard to reason about as quests grow. There is no central definition of quest stages, no metadata, and no way to inspect dependencies.

### Room Flow Is Recursive And Manual

Room functions call other room functions directly. This is easy to read at first, but it couples every room to its neighbors and makes transitions harder to track.

### Scene Data And Script Data Are Split Unevenly

Overworld and shop inventories are mostly in `game.tscn`, while interiors and dialogue are mostly in `game.gd`. The game would be easier to maintain if the same kind of content lived in the same kind of place.

## Proposed Modular Structure

Use Godot resources or JSON files for data. Prefer Godot `Resource` classes if the editor should be used to author content. Prefer JSON if text editing, diffs, or external tooling matter more.

Recommended structure:

```text
data/
  actors/
    enemies.json
    player_start.json
  dialogue/
    baton.json
    polis.json
    yerkink.json
  items/
    items.json
  quests/
    main_quest.json
    baton.json
    polis.json
    yerkink.json
  rooms/
    baton.json
    polis.json
    yerkink.json
    senlin.json
    toiyun.json
  shops/
    shops.json
  world/
    overworld.json

scripts/
  core/
    game_state.gd
    content_db.gd
    flags.gd
  content/
    dialogue_runner.gd
    room_runner.gd
    quest_runner.gd
  combat/
    battle.gd
    skill.gd
    actor.gd
  ui/
    io.gd
    box_menu.gd
    grid_menu.gd
  world/
    world_node.gd
    world_graph.gd
```

This does not need to happen all at once. The safest path is incremental.

## Data Format Proposal

### Dialogue

Move dialogue from `game.gd` into files keyed by stable ids.

Example:

```json
{
  "npc.baton.professor.quest_intro": [
    "\"Hello {player_name}, I'm glad you stopped by.\"",
    "I have a request, please take this letter to Vimarkos in Polis.",
    "You can reach Polis by traveling west when you leave the town.\""
  ],
  "npc.polis.vimarkos.letter_opened": [
    "You hand Vimarkos the professor's letter.",
    "Vimarkos takes the opened letter from your hands, his eyes narrowing as he reads the broken seal."
  ]
}
```

The code should call:

```gdscript
await Dialogue.say("npc.baton.professor.quest_intro", {"player_name": CTX.player.name})
```

### Rooms

Represent rooms as content definitions with actions.

Example:

```json
{
  "id": "baton.town",
  "description": "Cobblestone streets wind between charming stone buildings...",
  "music": "BATON",
  "menu": [
    {"label": "ACADEMY", "action": "enter_room", "target": "baton.professor_room"},
    {"label": "STORE", "action": "open_shop", "target": "baton"},
    {"label": "TAVERN", "action": "enter_room", "target": "baton.tavern"},
    {"label": "LIBRARY", "action": "enter_room", "target": "baton.library"},
    {"label": "LEAVE", "action": "enter_world", "target": "Baton"}
  ]
}
```

Room code should interpret data. Room content should not call GDScript functions directly unless there is a deliberate custom hook.

### NPCs

NPC definitions should specify name reveal flags, intro dialogue, repeat dialogue, and interactions.

```json
{
  "id": "npc.polis.himar",
  "hidden_name": "MYSTIC",
  "revealed_name": "HIMAR",
  "introduced_flag": "polis_himar_introduction",
  "vanished_flag": "polis_himar_vanish",
  "intro": "npc.polis.himar.intro",
  "repeat": "npc.polis.himar.repeat",
  "interactions": [
    {
      "type": "choice",
      "prompt": "npc.polis.himar.game_prompt",
      "options": ["YES", "NO"],
      "on_yes": "event.polis.himar_cup_game"
    }
  ]
}
```

### Items

Items should be defined in data and registered by id. Their behavior should reference capability ids rather than storing callables directly in the item data.

```json
{
  "potion": {
    "name": "Potion",
    "description": "A medicinal potion.",
    "consumable": true,
    "world_effect": "heal_player",
    "combat_effect": "heal_user"
  },
  "professor_letter": {
    "name": "Professor's Letter",
    "description": "A letter from the professor to Vimarkos, mayor of Polis.",
    "consumable": false,
    "world_effect": "read_professor_letter"
  }
}
```

`Skill` or a new `EffectRegistry` can map effect ids to GDScript callables.

### Quests

Replace groups of booleans with explicit quest stages where possible.

```json
{
  "id": "main.find_vesequella",
  "stages": [
    "not_started",
    "letter_received",
    "letter_delivered",
    "stathis_lead_found",
    "paran_lead_found",
    "complete"
  ]
}
```

Booleans still make sense for facts like `baton_letter_opened`, but main quest progress should be a state machine.

## Step-By-Step Migration Plan

### Phase 1: Add A Content Database

Create `ContentDB` as an autoload or child service that loads JSON/resource files and exposes:

- `get_dialogue(id)`
- `get_room(id)`
- `get_item(id)`
- `get_enemy(id)`
- `get_shop(id)`

No gameplay behavior needs to change at first.

### Phase 2: Move Dialogue Constants

Start with safe one-liners:

- Lumarius one-liners.
- Caligarius one-liners.
- Vimarkos trust/distrust one-liners.
- Pella one-liners.
- Aris and Aman one-liners.

These are low-risk because they are already simple arrays.

### Phase 3: Move Letter And Library Text

Move long static text blocks next:

- Professor letter contents.
- Potion book chapters.
- Intro lecture blocks.

This reduces the size of `game.gd` immediately.

### Phase 4: Add A Dialogue Runner

Create helper methods:

- `Dialogue.say(id, vars={})`
- `Dialogue.random(id)`
- `Dialogue.choice(prompt_id, options)`

Then replace direct inline `IO.proc_text_list` calls with dialogue ids.

### Phase 5: Extract Room Runner

Revive the idea in `scripts/room.gd`, but adapt it to the active game:

- Room definitions live in `data/rooms`.
- `RoomRunner.enter(room_id)` displays description and menu.
- Menu actions dispatch to a small action registry.
- Custom quest moments can still call named event handlers.

### Phase 6: Convert Towns One At A Time

Convert in this order:

1. Baton shop and library.
2. Baton tavern.
3. Polis tavern.
4. Yerkink tavern.
5. Quest-critical rooms like professor room, city hall, and bottle room.

This keeps the riskiest quest logic until the runner is proven.

### Phase 7: Convert Items And Enemies

Move item/enemy definitions out of `CTX`. Keep `CTX` as runtime state, not the source of truth.

`CTX` should hold:

- Current player state.
- Inventory item ids or item instances.
- Tokens.
- Current quest state.

`ContentDB` should hold:

- Item definitions.
- Enemy definitions.
- Base player stats.

### Phase 8: Replace Flat Switches With Game State

Keep existing switch names during migration, but store them behind an API:

```gdscript
GameState.has_flag("polis_himar_vanish")
GameState.set_flag("polis_himar_vanish", true)
GameState.get_quest_stage("main.find_vesequella")
GameState.set_quest_stage("main.find_vesequella", "letter_delivered")
```

After that, old direct references to `SWITCHES.some_flag` can be replaced gradually.

## What Should Stay Simple

Do not over-engineer the project into an engine before the game is complete. The following can stay straightforward:

- `IO` can remain the central text/menu facade.
- `BATTLE` can remain procedural until enemies and skills grow much larger.
- `WorldNode` can continue to work from exported scene links if editor-authored map layout is preferred.
- Custom event handlers are acceptable for one-off story moments.

The main architectural win is moving authored content out of code and putting state transitions behind clear APIs.

