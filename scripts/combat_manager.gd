extends Node
class_name CombatManager

@export var player_attack_timer: Timer
@export var enemy: Enemy

var is_enabled: bool = false

func _ready() -> void:
	if "health_component" in enemy:
		enemy.health_component.died.connect(_on_enemy_died)

func enable() -> void:
	is_enabled = true
	player_attack_timer.start()

func disable() -> void:
	is_enabled = false
	player_attack_timer.stop()

func _on_player_attack_timer_timeout() -> void:
	enemy.health_component.damage(2)
	print('player attacked')

func _on_enemy_died() -> void:
	print('enemy died')
