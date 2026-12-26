extends Node2D

@export var inventory: Inventory
@export var combat_manager: CombatManager
@export var enemy: Enemy

@onready var player_health_label: Label = %PlayerStatsUI/VBoxContainer/PlayerHealth
@onready var player_attack_label: Label = %PlayerStatsUI/VBoxContainer/AttackDamage
@onready var reward_spawn_marker: Marker2D = %RewardSpawnMarker
@onready var reward_spawn_marker2: Marker2D = %RewardSpawnMarker2
@onready var reward_spawn_marker3: Marker2D = %RewardSpawnMarker3
@onready var restart_button: Button = %ButtonRestart

enum GameState {DEFAULT, COMBAT, REWARD, DEFEAT}
var current_state: GameState = GameState.DEFAULT
var player_stats: PlayerStats = PlayerStats.new()

func _ready() -> void:
	_apply_state(GameState.DEFAULT)
	combat_manager.combat_ended.connect(_on_combat_end)
	inventory.change_to_inventory.connect(_on_change_to_inventory)
	player_stats.health_change.connect(_update_player_health)
	_update_player_health(player_stats.current_health, player_stats.max_health)
	_on_change_to_inventory()
	inventory.spawn_item()    #spawn one item at the beginning of the run


func _process(_delta: float) -> void:
	match current_state:
		GameState.DEFAULT:
			pass
		GameState.COMBAT:
			pass
		GameState.REWARD:
			pass
		GameState.DEFEAT:
			pass

func enter_state(target_state: GameState) -> void:
	if not _can_transistion_state_to(target_state):
		return
	_apply_state(target_state)



func _can_transistion_state_to(target_state: GameState) -> bool:
	match current_state:
		GameState.DEFAULT, GameState.REWARD:
			return target_state == GameState.COMBAT
		GameState.COMBAT:
			return target_state == GameState.REWARD or target_state == GameState.DEFEAT
		GameState.DEFEAT:
			return target_state == GameState.DEFAULT
	return false

func _apply_state(target_state: GameState) -> void:
	current_state = target_state
	restart_button.visible = current_state == GameState.DEFEAT
	match target_state:
		GameState.DEFAULT:
			inventory.enable()
			enemy.set_visible(false)

		GameState.COMBAT:
			inventory.disable()
			inventory.get_item_list_in_inventory()
			combat_manager.combat_start(enemy, player_stats)
			enemy.set_visible(true)

		GameState.REWARD:
			inventory.enable()
			enemy.set_visible(false)
			enemy.respawn()
			inventory.spawn_item(randi_range(1, 4), reward_spawn_marker.global_position)

		GameState.DEFEAT:
			get_tree().paused = true
	print("enter " + GameState.keys()[current_state] + " state!")

func cal_player_stats(_item_list: Array) -> void:
	var attack_damage: float = 0.0
	for item in _item_list:
		attack_damage += item.item_value
	player_stats.attack_damage = attack_damage
	player_attack_label.text = "Attack Damage: " + str(player_stats.attack_damage)


func _on_button_start_combat_pressed() -> void:
	if current_state != GameState.DEFAULT:
		return
	enter_state(GameState.COMBAT)

func _on_button_instant_kill_pressed() -> void:
	combat_manager.debug_instant_kill()

func _on_button_next_battle_pressed() -> void:
	if current_state != GameState.REWARD:
		return
	enter_state(GameState.COMBAT)

func _on_combat_end(outcome: CombatManager.OUTCOME) -> void:
	if outcome == combat_manager.OUTCOME.WIN:
		enter_state(GameState.REWARD)
	else:
		enter_state(GameState.DEFEAT)

func _on_change_to_inventory() -> void:
	cal_player_stats(inventory.get_item_list_in_inventory())

func _update_player_health(current: float, maximum: float) -> void:
	player_health_label.text = "HP %s / %s" % [current, maximum]

func _on_button_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
