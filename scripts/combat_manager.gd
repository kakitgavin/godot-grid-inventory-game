extends Node
class_name CombatManager

@onready var player_attack_timer: Timer = $PlayerAttackTimer
@onready var enemy_attack_timer: Timer = $EnemyAttackTimer

var current_enemy: Enemy = null
var is_enabled: bool = false
var player_stats: Stats = null

signal combat_end

func _ready() -> void:
	pass

func enable(_enemy: Enemy, _player_stats: Stats) -> void:
	is_enabled = true
	player_attack_timer.start()
	enemy_attack_timer.start()
	current_enemy = _enemy
	if not current_enemy.health_component.died.is_connected(_on_enemy_died):
		current_enemy.health_component.died.connect(_on_enemy_died)
	player_stats = _player_stats

func disable() -> void:
	is_enabled = false
	player_attack_timer.stop()
	enemy_attack_timer.stop()

func _on_enemy_died() -> void:
	combat_end.emit()

func _on_player_attack_timer_timeout() -> void:
	if current_enemy == null:
		return
	if "health_component" in current_enemy:
		current_enemy.health_component.damage(player_stats["attack_damage"])

func _on_enemy_attack_timer_timeout() -> void:
	print("enemy attacked")
