# Grid Inventory RPG architecture roadmap

Keep the existing scenes, exported references, signals, and enum-based run flow. Finish health handling, then make inventory changes safe across battle transitions. See [PROJECT_DESIGN.md](PROJECT_DESIGN.md) for gameplay decisions and [AGENTS.md](AGENTS.md) for coding conventions.

## Progress from the architecture review

The current scripts show these improvements. Runtime verification is still pending.

- [x] Replace the standalone `Stats` node with a reference-counted [PlayerStats](scripts/player_stats.gd) object.
- [x] Match the enemy `health_changed` declaration to its two emitted values. Reset notifications remain open.
- [x] Apply enemy damage and display player HP. Defeat pauses the game until Restart.
- [x] Separate the [enemy catalog](resources/enemy_catalog.tres) from individual enemy definitions.

## 1. Finish each battle once

- [ ] Clamp player and enemy HP. Report health changes on reset and emit death only when HP first reaches zero. Use consistent damage types or explicit rounding.
- [x] In [CombatManager](scripts/combat_manager.gd), route victory and defeat through `_finish_combat()`. Stop both timers and clear the active enemy before emitting the typed outcome.
- [x] Clear the player stats reference when combat ends. Keep the single death signal connection while reusing the same enemy and health component.
- [x] In [Main](scripts/main.gd), guard transitions between DEFAULT, COMBAT, and REWARD. Spawn the starter once at scene startup and route Instant Kill through enemy death.
- [x] Add a defeat state and player-triggered restart.

**Verify** by repeating Start Combat, forcing combat to end, and testing lethal hits when both timers expire together. Expect one outcome, stopped timers, one reward per victory, and no reward on defeat.

## 2. Make inventory interaction safe

- [ ] Let [Inventory](scripts/inventory.gd) control pickup, rotation, placement, and cancellation. Gate both grid and outside clicks. Resolve any held item before combat and block editing during battle.
- [ ] Use local `GridContainer` coordinates. Check each axis before converting to an index, reject invalid clicks before reading the array, and validate every occupied cell before committing a move.
- [ ] Have [Item](scripts/item.gd) cancel its placement tween on pickup. Keep the placed-item query free of node renaming and count each item once.
- [ ] Pass spawn positions from Main. Check the default spawn path because Inventory looks up `%RewardSpawnMarker` while the marker belongs to [main.tscn](scenes/main.tscn).

**Verify** by rotating items at all four edges, dropping onto occupied cells, picking up during a snap, and starting combat while holding an item. Check that a full grid and rejected drops preserve the player's items.

## 3. Complete the playable run

- [ ] Move attack calculation into PlayerStats. Refresh it from unique placed items and keep label updates separate. Check the value at combat entry.
- [ ] Start with a usable loadout. Track encounter progression and handle unclaimed rewards so loose items do not accumulate.
- [ ] Show the encounter and outcome. Restart with fresh HP, inventory, and progression.

**Verify** by playing three consecutive encounters, taking and declining rewards, then losing and restarting without forcing states through debug controls.

## 4. Playtest and refine

- [ ] Test whether packing choices affect survival. Use playtest results to guide balance changes and any additional combat stats.
- [ ] Revisit custom `ItemData` resources when Inspector editing would help. Keep the existing JSON workflow until then.

## Updating this roadmap

After each relevant change, mark implemented tasks, record the checks actually run and any gaps, and move the next priority to the top of the open work. Keep proposed mechanics in the design notes until confirmed.

**Latest check** — Godot 4.8 headless. A seeded run won three battles using the regular attack timers and Next Battle. Each win stopped both timers and granted one item. On a shared lethal tick, the player attack resolved first and granted one reward. Defeat reloaded DEFAULT with 10 HP and one loose starter. Headless mouse coordinates stayed at zero, so placement used `attempt_to_place_item()` directly.

**Current code review** — The transition guard blocks repeated starts and duplicate reward entry. Instant Kill uses the victory path. Defeat stops both timers, pauses the tree, and shows Restart. Restart processes while paused and unpauses before reloading. These changes were checked in the scripts and scene wiring. Loose items can still be picked up during battle.

**Next priority** — Clamp HP in [PlayerStats](scripts/player_stats.gd) and [HealthComponent](scripts/health_component.gd). Check that a hit for 7 against 3 HP leaves 0 HP, a second hit on the defeated enemy emits no further death signal, and a reset reports full HP. Then block loose-item pickup during combat in `Inventory._on_item_clicked_outside()`.
