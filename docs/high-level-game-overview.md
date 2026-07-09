# Vesequella: High-Level Game Overview

## Current Game Shape

Vesequella is currently a text-first, menu-driven fantasy RPG built in Godot. The player starts at Baton Academy, receives a letter from the professor, and is pushed into a larger search for Vesequella, a missing academy student. The playable loop combines narrated locations, town menus, inventory interactions, overworld navigation, shops, and turn-based combat.

The game is structured around a single active game scene, `game.tscn`, driven mainly by `game.gd`. Supporting autoload-style systems provide UI, state, combat, skills, audio, and visual effects.

## Story So Far

The opening places the player in a lecture hall at Baton Academy. The professor introduces the world of magical study, asks for the player's name, and later asks the player to deliver a sealed letter to Vimarkos, mayor of Polis.

The central quest currently implemented is:

1. Start at Baton Academy.
2. Receive the professor's letter.
3. Travel through the overworld from Baton toward Polis.
4. Deliver the letter to Vimarkos.
5. Learn that Vesequella was last seen with a bard named Stathis.
6. Discover wider leads involving Polis, Yerkink, Himar, Aris, a mystic spyglass, and a magic rope tied to the Paran and the Yerevand.

The current narrative has three developed settlements:

- Baton: academy town, professor room, shop, tavern, and library.
- Polis: ambitious city with city hall, shop, tavern, Vimarkos, Himar, and Pella.
- Yerkink: desert Mystic village with bottle shrine, shop, tavern, Aman, and Aris.

The overworld also includes named points for Senlin and Toiyun, but their `enter_function` targets are not implemented in `game.gd` yet.

## Core Mechanics Implemented

### Text and Menu Interaction

Most gameplay is presented through `IO.scroll_text`, `IO.append_text`, `IO.menu`, `IO.show_grid_menu`, and `IO.show_inventory`. Text is displayed progressively, and menus suspend game flow until the player chooses an option.

Player input includes:

- Advancing text.
- Selecting menu options.
- Entering the player's name.
- Choosing inventory items.
- Navigating the overworld with north, south, east, west, and enter buttons.
- Opening the pause menu from the overworld.

### Room and Town Navigation

Town interiors are implemented as async room functions in `game.gd`. Each room function usually follows this pattern:

1. Show descriptive text.
2. Present a menu.
3. Branch based on the selected option.
4. Call another room function or return to an overworld node.

Examples include `baton_town_room`, `baton_tavern_room`, `polis_city_hall_room`, and `yerkink_bottle_room`.

### Overworld Navigation

The overworld is represented by `WorldNode` instances in `game.tscn`. Each node has:

- A description.
- Optional north, south, east, and west links.
- Optional random encounters.
- An encounter rate.
- An optional `enter_function` name on the `Game` node.

When a `WorldNode` runs, it may start a battle, plays overworld music, enables valid direction buttons, displays the node description, and waits for navigation input.

### Inventory and Items

Inventory is stored globally in `CTX.inventory` as dictionaries. Items have ids, names, descriptions, and consumable flags. Current item examples include:

- Potion.
- Torch.
- Spyglass.
- Boots.
- Rope.
- Bolt, Heal, Fog, and Bright scrolls.
- Professor's Letter.

Some items map to use functions through `CTX.item_skill_map` and combat use functions through `CTX.item_combat_skill_map`.

### Shops

Shops use the `Shop` node script. A shop exports parallel arrays of item ids and prices. Current shops are configured directly in `game.tscn`:

- Baton shop sells potion, bolt scroll, and heal scroll.
- Polis shop sells torch, potion, and boots.
- Yerkink shop sells fog scroll and bright scroll.

Purchasing currently adds the item to inventory. Token/currency validation is marked as a TODO.

### Combat

Combat is turn-based and handled by `scripts/battle.gd`. A battle:

1. Creates an enemy from `CTX`.
2. Stops location music.
3. Plays battle start sound and boss music.
4. Shows hero stats.
5. Repeats turns until the enemy or player is defeated, or escape succeeds.

Player options are:

- Attack.
- Item.
- Defend.
- Run.

Turn order is determined by agility unless the player defends. Skills are callables in `scripts/skill.gd`.

### Stats and Skills

Actors are currently dictionary-backed. The player and enemies use fields such as:

- `name`
- `hp`
- `sp`
- `atk`
- `def`
- `dex`
- `agi`
- `skills`

Implemented skill behavior includes attacks, defend, escape, rat-specific actions, slime explosion buildup, Bolt, Fog, Heal, Potion, and fallback fizzles.

### Progress Flags

Story progress is tracked in `scripts/switches.gd` with global booleans. These flags control introductions, quest states, whether the professor's letter was opened, Himar's disappearance, whether Yerkink's rope is restored, and related NPC state.

### Audio and Visual Feedback

Audio is handled by `singletons/music.gd` and `singletons/sfx.gd`. Visual effects are handled by `singletons/vfx.gd`.

Current feedback includes:

- Music changes for Baton, Polis, Yerkink, overworld, and battles.
- Sound effects for hits, misses, pickup, UI select, and battle start.
- Screen fades and flashes.
- Shake effects for the message window and hero stats.

## Current Development State

The project has a working skeleton for a text RPG with real content in Baton, Polis, and Yerkink. The strongest implemented systems are text/menu interaction, simple overworld navigation, basic combat, item use, shops, and global story switches.

The game is not yet complete. Major unfinished or placeholder areas include:

- Senlin and Toiyun overworld entries reference missing room functions.
- Save behavior exists in menu shape only.
- Shop buying does not check currency.
- Several item/NPC interactions still show debug text.
- Some quest flags are set up but not fully completed or rewarded.
- Some data exists as hardcoded dictionaries and large inline arrays rather than reusable content files.
- `models/stats.gd` exists but is not integrated into actor data yet.

