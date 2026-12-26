# Grid Inventory RPG

Living design and development notes. Update this file when a gameplay rule is agreed, an existing decision changes, or an implementation milestone is completed. Keep confirmed design decisions distinct from proposed ideas and current implementation facts.

## Confirmed direction

- The player starts a run with items in their inventory and enters battle.
- Winning a battle grants a new item, after which the player can continue fighting.
- Build an ugly but working gameplay structure first. Polish comes after the core loop works and is worth playing.
- Debug buttons are intentionally available for testing state transitions.

## Current implementation

- `main.gd` coordinates `DEFAULT`, `COMBAT`, and `REWARD` states.
- The inventory is a 5 × 5 grid with item placement, rotation, collision checks, and pickup. Items outside the grid can be collected.
- The player attack stat is calculated from the sum of the values of unique items placed in the grid.
- Both attack timers run every two seconds. Enemies damage the player, and the UI displays player HP and attack damage.
- Enemy death triggers the reward state. The reward state spawns one random item and prepares the next random enemy.
- Four item definitions and three enemy definitions are available for testing.
- Scene startup spawns one random loose item. A placed starter loadout is still pending. At zero player HP, `CombatManager` stops both timers and reports defeat. Main enters `DEFEAT`, pauses the scene tree, and shows Restart. The button stays active while paused and unpauses the tree before reloading the scene.

## Proposed first playable loop

```mermaid
flowchart TD
    A[Start run with starter items] --> B[Arrange inventory]
    B --> C[Automatic battle]
    C -->|Win| D[Receive new item]
    D --> E[Arrange or discard items]
    E --> C
    C -->|Lose| F[Run over]
    F -->|Restart| A
```

The following are proposed prototype rules. They can change as the game is playtested.

- Start with a small, fixed set of items already placed in the inventory.
- Keep inventory editing available before and between battles. Freeze inventory changes during battle and resolve any held item before combat begins.
- Calculate player combat stats from placed items when entering combat.
- Use automatic attacks on both sides, visible HP, and an explicit victory or defeat outcome.
- Preserve player health between battles initially, so survival and inventory improvement matter across a run. Add recovery rules only as needed.
- Give one item upon victory. Let the player take or leave it, even when the grid is full. Clear declined rewards before the next encounter.
- Make each new encounter slightly harder. Start with a short sequence of predictable enemies to make testing repeatable.
- On defeat, stop combat and allow a fresh run with the starting inventory, health, and encounter progression reset.

## Next milestones, in order

1. **Complete the battle and run lifecycle.** Spawn a usable starter inventory, implement enemy damage and player health, resolve victory or defeat exactly once, and support restarting. Fix invalid state transitions and timer cleanup. A full run should be possible without forcing states through debug controls.
2. **Complete the inventory/reward lifecycle.** Validate grid edge placement and rotation, handle held items during transitions, prevent interaction during fights, allow replacement/discarding, and keep uncollected rewards from accumulating between fights.
3. **Make inventory choices meaningful.** Introduce a second combat stat (such as defense) alongside damage, compare item power with occupied cells, and tune several encounters so the player must decide what to keep. Confirm that better packing leads to better survival.
4. **Playtest and refine.** Run several fights, observe why the player wins or loses, and adjust enemy difficulty, item values, and health recovery. Introduce richer item effects and presentation only when the basic loop benefits from them.

## Structure to keep for now

| Script/system | Responsibility |
| --- | --- |
| `main.gd` | Run flow, state transitions, encounter progression, and rewards |
| `combat_manager.gd` | Combat timing, attack resolution, and reporting the outcome |
| `health_component.gd` | Enemy health changes, reset, and death detection |
| `inventory.gd` | Placement, removal, rotation coordination, and unique placed items |
| `item.gd` | Individual item data and interaction |
| `player_stats.gd` | Player HP and attack damage. `main.gd` currently calculates attack damage from the inventory. |
| Item and enemy data | Tunable content definitions |

Retain the current simple scene structure while these responsibilities remain manageable. Extract additional systems when the gameplay needs them.

## First prototype success criteria

- A new game starts with a functional loadout and can win its first encounter.
- The player can fight at least three consecutive encounters, receive a reward after each win, and choose what to keep.
- A full grid, an invalid drop, and a held item cannot break the run or lose a placed item unintentionally.
- Each battle ends exactly once and both combat timers stop when it ends.
- An enemy can defeat the player, and restarting restores the initial run state.
- The player can see current HP, damage, encounter number, and battle outcome using simple labels and bars.

## Open design questions

- How much control should the player have during combat beyond building the inventory?
- Should health carry over, recover partially, or reset after each fight?
- Should items provide only passive stats or eventually have their own attack timing and effects?
- Should rewards remain a single random item or become a choice of several items?
- Should a run have a final encounter or continue until defeat?
