extends Node2D

@export var inventory: Inventory
@export var combat_manager: CombatManager
@export var enemy: Enemy

@onready var player_stats_ui: PanelContainer = %PlayerStatsUI

enum GameState {DEFAULT, COMBAT}
var current_state: GameState = GameState.DEFAULT
var player_stats: Stats = Stats.new()

func _ready() -> void:
	enter_state(GameState.DEFAULT)
	combat_manager.combat_end.connect(_on_combat_end)
	inventory.change_to_inventory.connect(_on_change_to_inventory)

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
			inventory.get_item_list_in_inventory()
			combat_manager.enable(enemy, player_stats)
	print("enter " + GameState.keys()[current_state] + " state!")

func cal_player_stats(_item_list: Array) -> void:
	var attack_damage: float = 0.0
	for item in _item_list:
		attack_damage += item.item_value
	player_stats.attack_damage = attack_damage
	player_stats_ui.get_node("AttackDamage").text = str(player_stats.attack_damage)

func _on_button_start_combat_pressed() -> void:
	enter_state(GameState.COMBAT)

func _on_button_combat_end_pressed() -> void:
	enter_state(GameState.DEFAULT)

func _on_combat_end() -> void:
	enter_state(GameState.DEFAULT)

func _on_change_to_inventory() -> void:
	cal_player_stats(inventory.get_item_list_in_inventory())
