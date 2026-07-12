extends Node2D

@export var inventory: Inventory
@export var combat_manager: CombatManager

enum GameState {DEFAULT, COMBAT}
var current_state: GameState = GameState.DEFAULT

func _ready() -> void:
	enter_state(GameState.DEFAULT)

func _process(delta: float) -> void:
	match current_state:
		GameState.DEFAULT:
			pass
		GameState.COMBAT:
			pass

func enter_state(target_state: GameState) -> void:
	current_state = target_state
	match target_state:
		GameState.DEFAULT:
			inventory.enable()
			combat_manager.disable()
		GameState.COMBAT:
			inventory.disable()
			combat_manager.enable()
	print("enter " + GameState.keys()[current_state] + " state!")

func _on_button_start_combat_pressed() -> void:
	enter_state(GameState.COMBAT)

func _on_button_combat_end_pressed() -> void:
	enter_state(GameState.DEFAULT)
