# Project guidelines

This is a Godot grid inventory RPG. Read [PROJECT_DESIGN.md](PROJECT_DESIGN.md) for gameplay decisions and milestones and [ROADMAP.md](ROADMAP.md) for architecture priorities, progress, and verification steps.

## Development priorities

- Prioritize a complete, playable core loop before visual polish or additional gameplay systems.
- Keep the prototype simple and working. Prefer small changes to the existing scenes and scripts, and introduce abstractions when the game needs them.
- Preserve the debug controls while they help test gameplay and state transitions.
- Keep gameplay parameters easy to adjust while playtesting.

## Godot scene and script architecture

- **Call down, signal up.** An owning node calls methods on its children or explicitly supplied dependencies to request an action. Children emit signals when an event occurs or their state changes. The parent or controller connects those signals and coordinates the response. For example, `CombatManager` reports that a battle ended, and `main.gd` decides whether to enter the reward or defeat state.
- Keep scenes self-contained and reusable. A scene should own the nodes necessary to perform its responsibility. Avoid reaching outside its scene through `get_parent()`, chains of `../`, absolute node paths, or assumptions about the surrounding scene tree.
- Prefer composition. Build small scenes, nodes, and components with focused responsibilities, such as the existing `HealthComponent`. Use inheritance when the derived type genuinely shares the base type's behavior and contract.
- Use the nearest common owner to coordinate sibling systems. Pass typed references or configuration through `@export` properties or explicit initialization methods when one system needs another. Direct method calls through those references are appropriate when a result or immediate action is required.
- Use signals for meaningful notifications, with clear names and typed arguments where useful. Connect them at the owning scene or controller, keeping the connection easy to find. Manage connections to long-lived or replaced objects so repeated encounters and scene changes cannot accumulate callbacks.
- Structure the scene tree around ownership and lifetime. Freeing a parent should make sense for its children. Keep each subsystem responsible for the state and nodes it owns.
- Use autoloads selectively for services that must be available across scenes or live for the entire application. Keep run-specific state in the run's owning scene. Avoid using global variables or a global signal bus to bypass clear dependencies between systems.
- Treat these patterns as defaults and use judgment for tightly coupled components that form a single scene. Introduce new layers, managers, or abstractions when their responsibility and benefit are clear.

## Gameplay state and data

- Give each piece of mutable gameplay state a single authoritative owner. Other systems should query it, receive events from it, or hold an explicitly defined snapshot. Derive values such as attack damage from placed items instead of maintaining independent copies that can drift out of sync.
- Keep `main.gd` responsible for the run lifecycle and high-level state transitions. Keep combat timing and resolution in `CombatManager`, HP and death behavior in the relevant health owner, grid occupancy and placement in `Inventory`, individual item behavior in `Item`, and stat calculation in `PlayerStats` or the appropriate owning gameplay system. Preserve the current structure while these responsibilities remain manageable.
- Treat combat and run phases as explicit states. Centralize state entry and exit behavior, validate transitions, and ensure timers, input permissions, rewards, and temporary references are cleaned up when leaving a state.
- Resolve a battle outcome and grant its reward at most once. Ensure reset and restart operations restore all owned runtime state and can safely follow an interrupted or completed encounter.
- Keep inventory rules authoritative in `Inventory`. Validate the entire candidate placement against bounds and occupied cells before committing changes. A failed move or rotation should preserve a valid inventory and recoverable held item. Derive item lists from unique placed items rather than individual occupied cells.
- Treat UI as the presentation of gameplay state. UI controls communicate user actions to the appropriate owner, which validates and applies gameplay changes. The UI then reflects the result. A separate model or presenter can be introduced if the existing combined scene becomes difficult to maintain.
- Prefer custom `Resource` classes with exported properties for new reusable item, enemy, and ability definitions. Continue using the existing JSON item data where practical. Keep static content definitions separate from mutable per-instance state, since resources can be shared between instances.
- Keep numerical balance, inventory dimensions, combat timing, and other frequently tuned values in named constants, exported properties, or content definitions as appropriate. Use stable IDs for content identity where needed.

## GDScript and engine conventions

- Follow the project's Godot version and GDScript style. Use descriptive `snake_case` for functions, variables, and signals, `PascalCase` for classes and nodes, and `CONSTANT_CASE` for constants and enum members. Prefer meaningful verbs for methods and event names that describe what happened for signals.
- Use static types for public methods, signal payloads, important fields, and collections where supported and helpful. Keep functions focused and avoid unnecessary helpers, indirection, and duplicated gameplay rules.
- Use `@export` for editor-configurable values and dependencies. Use `@onready` for references to nodes in the scene after they are ready. Keep scene-local node references readable and avoid repeated node lookups in frequently executed code.
- Respect node lifetime and initialization order. Supply dependencies before they are needed, check references that may be freed or replaced, and stop timers or other pending work when the owning gameplay state ends. Use `queue_free()` for nodes being removed during normal gameplay.
- Use the built-in Godot APIs for input, timers, UI, and scene composition. Use named Input Map actions, `_gui_input()` for control-specific interaction, `_unhandled_input()` for gameplay input that should respect UI consumption, and `_physics_process(delta)` for physics-dependent movement.
- Prefer event-driven updates and timers for discrete gameplay events. Use `_process(delta)` for continuous frame-dependent behavior when needed, such as a dragged item following the cursor.
- Preserve scene wiring, resource references, and Godot UID files when editing or moving assets. Avoid editing generated `.godot/` cache files. Check the project's engine version and official documentation when using unfamiliar or version-sensitive APIs.

## Gameplay and implementation

- The player starts with items, fights enemies, receives an item after a victory, and can continue fighting.
- Follow the current agreed gameplay rules in `PROJECT_DESIGN.md`. Treat proposed mechanics and open questions as ideas until the user confirms them.
- Keep state transitions and combat outcomes explicit. Ensure inventory, health, timers, and rewards stay consistent across battles and restarts.
- Default to a short, focused code review. Trace the relevant gameplay flow, debug controls, and boundary cases in the scripts and scene wiring.
- Run Godot in the editor or headless only when the user requests runtime verification or the code leaves an important behavior uncertain. Keep the check focused on that behavior and report what was verified.

## Reference material

Use the official Godot documentation as the primary reference for engine behavior and conventions, choosing the version appropriate to this project.

- [Godot best practices](https://docs.godotengine.org/en/stable/tutorials/best_practices/index.html)
- [Scene organization](https://docs.godotengine.org/en/stable/tutorials/best_practices/scene_organization.html)
- [Autoloads versus regular nodes](https://docs.godotengine.org/en/stable/tutorials/best_practices/autoloads_versus_regular_nodes.html)
- [GDScript style guide](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html)

## Maintaining project knowledge

- Update `ROADMAP.md` after relevant changes. Record what was verified, what remains open, and the next priority.
- Update `PROJECT_DESIGN.md` when an agreed gameplay rule changes, a milestone is completed, or an implementation fact becomes outdated.
- Keep confirmed design decisions, proposed ideas, and implementation status distinct.
- Update this file when the user changes standing development guidelines or working preferences.
