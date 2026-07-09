# Vesequella Design Document

## Design Pillars

### Text-First Exploration

The game is designed around prose, menus, and player choice instead of spatial character movement. The player reads a location, chooses an action, and advances through a network of rooms and overworld nodes. This gives the game a classic adventure/RPG feel while keeping production scope manageable.

### Small Choices With Persistent Consequences

The professor's letter is the clearest current example. The player can open the letter before delivering it, and Vimarkos reacts differently. This supports a design direction where small curiosity-driven choices affect trust, rewards, dialogue tone, and future quest availability.

### Towns as Narrative Hubs

Each settlement has a distinct role:

- Baton introduces academy life, magical study, the professor, and the player's initial mission.
- Polis introduces civic power, secrecy, Vesequella's disappearance, and morally charged trust choices.
- Yerkink introduces Mystic culture, the Paran, the Yerevand, and magic artifacts.

The current town pattern is strong: town square, shop, tavern, and special quest location. This pattern can scale to more towns if each hub gets one main story hook, one or two recurring NPCs, and one meaningful item interaction.

### Overworld as Risk and Discovery Space

The overworld is a graph, not a freeform map. Nodes provide directional movement, descriptive atmosphere, random encounters, and entry points into towns or dungeons. This design fits the text UI well and allows expansion without needing tilemaps or character controllers.

### Combat as Lightweight RPG Pressure

Combat provides danger during travel and a place for stats, items, and spells to matter. It currently uses simple HP/SP, attack/defense, dexterity hit checks, agility initiative, defend, escape, and enemy-specific moves. This is enough for early pacing, but enemies and rewards need stronger progression hooks before combat can carry the full game.

## Player Experience

The intended player experience is:

1. Read atmospheric descriptions.
2. Make simple but meaningful choices.
3. Track rumors, characters, and quest leads.
4. Travel between settlements.
5. Survive lightweight battles.
6. Use items to unlock quest progress.
7. Piece together what happened to Vesequella.

The game should avoid overwhelming the player with huge menus or hidden state. Since everything is text-driven, clarity of available actions matters more than large amounts of content.

## Current Setting and Factions

### Baton Academy

Baton is the player's starting point and the academic center of magic. It frames the player as a student or newly involved apprentice figure. Baton should remain the place associated with learning, books, professors, spell scrolls, and the original emotional stake of Vesequella's disappearance.

### Polis

Polis is a city of ambition and political weight. Vimarkos embodies authority and consequence. Himar introduces trickery and illusion. Pella functions as a social rumor source. Polis should continue to be the place where civic order, secrets, and opportunism collide.

### Yerkink

Yerkink is a desert Mystic village tied to the Paran and the Yerevand. Its bottle and rope imagery gives it a clear visual and magical identity. Aman provides urgency and cultural stakes. Aris provides artifact-driven progression through the spyglass.

## Core Quest Design

The current main quest can be formalized as:

- Act 1: Baton Academy sends the player to Polis.
- Act 2: Polis reveals Vesequella was connected to Stathis and hidden magical activity.
- Act 3: Yerkink introduces the Paran/Yerevand problem and artifact logic.
- Act 4: The player uses gathered artifacts and trust relationships to uncover where Vesequella went.
- Act 5: Final resolution connects academy magic, Polis secrecy, and Mystic/Yerevand magic.

The design should preserve a sense that Vesequella's disappearance is personal, political, and magical at the same time.

## Mechanics Design

### Dialogue

Dialogue should be the primary narrative tool. NPCs currently support introductions, repeat one-liners, and item interactions. This should evolve into structured dialogue states:

- First meeting.
- Main quest prompt.
- Repeat flavor.
- Progress-gated response.
- Item handoff response.
- Post-quest response.

### Inventory

Inventory should support both utility and quest progress. The current implementation already uses items as spell sources and quest keys. The next design step is to make item affordances obvious through descriptions and context-specific menu text.

### Shops

Shops should provide:

- Consumables for survival.
- Scrolls for tactical flexibility.
- Equipment or quest items when appropriate.
- Regional flavor through item selection.

To support game balance, shops need working currency checks, selling rules, and possibly buyback prevention for quest-critical items.

### Battles

Combat should stay short. The battle system works best as interruption and resource pressure, not as a long tactical simulator. Good combat goals for this project:

- Fights should resolve in a few turns.
- Enemy identity should be visible through one or two signature skills.
- Items and scrolls should matter without requiring grinding.
- Escape should be valid when the player is traveling for story progress.

### Progression

Current progression is mostly quest and item based. That fits the text RPG shape better than XP grinding. Recommended progression:

- Unlock new locations through story.
- Unlock new dialogue through flags.
- Unlock new abilities through scrolls or study.
- Reward trust and restraint with information, shortcuts, or discounts.

## UI Design

The current UI is intentionally sparse:

- Top text window.
- Centered vertical menus.
- Grid menu for inventory.
- Directional navigation buttons.
- Hero stats panel.
- Menu button.

This matches the game's text-first identity. The UI should stay simple, but it needs stronger consistency:

- Menu labels should use consistent terms: `ITEM` vs `ITEMS`, `LEAVE`, `CANCEL`, `TALK`.
- Inventory should handle empty state explicitly.
- The pause menu should either implement save or hide it until save exists.
- Hero stats should consistently refresh after HP/SP changes.

## Content Design Rules

Use these rules when adding content:

- Every town should have one central conflict.
- Every major NPC should have one gameplay purpose.
- Every quest item should be useful in at least one named context.
- Every overworld node should either connect places, create risk, or foreshadow a destination.
- Every random encounter region should have an identity, not just generic enemies.
- Dialogue should be stored as content, with code only deciding when and why it appears.

