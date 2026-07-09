# Code Organization And Completion Recommendations

## Top Priorities

### 1. Split Content From Code

Move dialogue, room descriptions, books, letters, NPC repeat lines, item descriptions, enemy definitions, shop inventories, and quest stage text into data files or custom Resources.

This should be the first major cleanup because `game.gd` is the biggest scaling risk. It currently contains most story content and branching behavior in one file.

### 2. Make `CTX` Runtime State Only

`scripts/ctx.gd` currently mixes runtime state with static definitions:

- Player state.
- Inventory.
- Tokens.
- Enemy models.
- Item models.
- Item behavior maps.

Recommended split:

- `GameState`: player, inventory, tokens, quest stages, flags.
- `ContentDB`: item and enemy definitions.
- `EffectRegistry`: item/skill effect ids mapped to functions.
- `ActorFactory`: creates battle-ready actors from definitions.

### 3. Replace Direct Switch Access With A State API

Keep the same flag names initially, but stop accessing them directly from every room. Use methods like:

```gdscript
GameState.has_flag("baton_letter_opened")
GameState.set_flag("baton_letter_opened", true)
```

Then add quest stages:

```gdscript
GameState.set_quest_stage("main.find_vesequella", "letter_delivered")
```

This will make save/load and debugging much easier.

### 4. Build A Real Save System

The pause menu already has a `SAVE` option, but it does not persist anything. Saving should include:

- Player name and stats.
- Inventory item ids and quantities.
- Tokens.
- Flags.
- Quest stages.
- Current world node or room id.

Use Godot's `FileAccess` with JSON first. The save payload should use stable ids, not raw object references or callables.

### 5. Decide The Room System Direction

There are two competing room approaches:

- Current active approach: room functions in `game.gd`.
- Prototype approach: `scripts/room.gd` reads room dictionaries and emits signals.

Pick one. The recommended direction is a data-driven `RoomRunner` that keeps custom event hooks for special moments. This preserves flexibility without letting every room become custom code.

## Specific Code Recommendations

### `game.gd`

Current role: main game controller, intro, all town rooms, NPC interactions, quest branching, dialogue storage.

Recommended role:

- Start or resume game.
- Route to `RoomRunner` or `WorldGraph`.
- Hold only custom story event handlers that cannot reasonably be data-driven.

Move out:

- One-liner arrays.
- Letter text.
- Library text.
- Intro blocks.
- Room descriptions.
- NPC menu definitions.
- Shop/town static content.

### `scripts/io.gd`

Current role: text display, menus, prompt, nav, inventory, pause menu, stats refresh.

Keep it as the UI facade, but tighten edge cases:

- `show_inventory()` should handle empty inventory.
- `show_grid_menu()` should consistently return `-1` on cancel.
- `show_esc_menu()` should not expose unimplemented save behavior unless it shows "not implemented".
- Hero stats should refresh after any HP/SP change, including enemy skills and non-combat item use.
- Avoid direct calls to `IO` from inside `IO`; use `self` where practical to reduce autoload coupling.

### `scripts/battle.gd`

Current role: procedural turn-based battle loop.

Recommended improvements:

- Return a typed result such as `{ "outcome": "victory" | "defeat" | "escaped" }`.
- Hide hero stats after battle if the next screen should not show them.
- Handle item cancel cleanly so selecting `ITEM` and backing out returns to the action menu.
- Prevent consuming or selecting invalid inventory indexes.
- Make enemy reward hooks explicit: tokens, items, quest flags, or encounter completion.

### `scripts/skill.gd`

Current role: all skill behavior.

Recommended improvements:

- Keep skill functions small and data-parameterized.
- Move repeated hit/SFX/VFX/stat-refresh behavior into helper functions.
- Make SP costs and damage formulas data-driven for spells.
- Remove debug `print(target)` from `fog`.
- Fix spelling in user-facing text such as "errupts" and "slimey".

### `scripts/ctx.gd`

Recommended improvements:

- Add `PROFESSOR_LETTER` to `item_map`; the enum exists and `professor_letter` exists, but the map currently omits it.
- Fix placeholder item descriptions, especially the torch.
- Decide whether inventory stores item dictionaries, item ids, or item instances. Use one approach consistently.
- Avoid comparing item dictionaries by identity for quest checks; compare stable ids.
- Add quantity support if shops will sell many consumables.

### `world_node.gd`

Current role: overworld movement and random encounters.

Recommended improvements:

- `await` directional `run()` calls for consistency.
- Validate `enter_function` names before calling them.
- Store current world node id in game state for saving.
- Consider moving encounter tables to data files.
- Add region-specific encounter sets instead of repeating the same array across many nodes.

### `shop.gd`

Recommended improvements:

- Check whether the player has enough tokens before purchase.
- Subtract tokens on purchase.
- Handle cancel from `show_grid_menu`.
- Support sell prices or remove the `SELL` option until implemented.
- Store shop inventory as data with stable item ids.

### `scripts/switches.gd`

Recommended improvements:

- Replace direct booleans with flags in a dictionary.
- Add quest stages for main quest progression.
- Add debugging helpers to list active flags.
- Save and load all flags through `GameState`.

### `models/stats.gd`

This script defines a `Stats` class but is not integrated. Either:

- Use it as the actor stats model for player and enemies, or
- Remove it until the model layer is introduced.

Do not leave unused model scripts around once the architecture is clearer.

### Addon Code

`addons/godot-vim/godot-vim.gd` is editor tooling and should stay isolated from game architecture. Do not include it in gameplay refactors.

## Game Completion Recommendations

### Finish The Critical Path First

Before adding more locations, define and implement the complete main quest path:

1. Baton: receive letter.
2. Polis: deliver letter and learn about Stathis.
3. Find or hear what happened to Stathis.
4. Yerkink: obtain spyglass and resolve rope/Paran lead.
5. Use spyglass/rope/scrolls to unlock the next location.
6. Find Vesequella.
7. Resolve the final conflict.
8. Return or epilogue.

This prevents the project from growing horizontally without an ending.

### Implement Missing Destination Rooms

`game.tscn` references:

- `senlin_entrance_room`
- `toiyun_enter_room`

These functions are missing. Either implement them or remove/disable the `enter_function` references until the content exists.

### Make Quest Items Reliable

Quest items should not be sellable, consumable by accident, or duplicated unintentionally. The professor letter, spyglass, and rope should use stable ids and explicit quest behavior.

### Make Combat Reward The Player

Random battles currently provide risk but no clear reward. Add at least one of:

- Token rewards.
- Consumable drops.
- Bestiary/library unlocks.
- Quest-specific drops.
- Reduced encounter rate after clearing a region objective.

### Complete Economy Basics

Tokens exist but shops do not enforce prices. Minimum viable economy:

- Purchases require enough tokens.
- Purchases subtract tokens.
- Sell either works or is removed.
- The player can earn tokens from battles, quests, or found items.

### Add Test Coverage Around Pure Logic

Start with tests for logic that does not need full UI interaction:

- Damage calculation.
- Hit checks with controlled RNG or deterministic helpers.
- Item lookup and use rules.
- Shop purchase affordability.
- Quest stage transitions.
- Save/load serialization.

The current `unit_tests.gd` only exercises a UI text scrolling behavior. Keep it, but add focused tests for the systems that are easiest to regress during restructuring.

## Suggested Milestone Plan

### Milestone 1: Stabilize The Prototype

- Fix missing `PROFESSOR_LETTER` item map entry.
- Replace placeholder/debug text.
- Implement shop token checks.
- Handle empty/canceled inventory menus.
- Add missing Senlin/Toiyun stubs or disable entry.

### Milestone 2: Content Extraction

- Add `ContentDB`.
- Move one-liners and long text blocks out of `game.gd`.
- Add `Dialogue.say` and `Dialogue.random`.
- Keep game behavior unchanged.

### Milestone 3: Room Runner

- Convert Baton to data-driven rooms.
- Convert Polis.
- Convert Yerkink.
- Keep custom event handlers for professor letter, Himar, Aris, and Yerkink bottle interactions.

### Milestone 4: Saveable Game State

- Replace `SWITCHES` direct access with `GameState`.
- Add quest stages.
- Save/load player, inventory, flags, quest stage, and current location.

### Milestone 5: Complete The Main Quest

- Implement Stathis lead.
- Implement Senlin and Toiyun content.
- Create final Vesequella resolution.
- Add ending and return-to-title flow.

