extends Node
class_name CombatManager

signal combat_ended(outcome: OUTCOME)

@onready var player_attack_timer: Timer = $PlayerAttackTimer
@onready var enemy_attack_timer: Timer = $EnemyAttackTimer

var current_enemy: Enemy = null
var player_stats: PlayerStats = null

enum OUTCOME {WIN, LOSE}

func _ready() -> void:
	_combat_stop()

func combat_start(_enemy: Enemy, _player_stats: PlayerStats) -> void:
	player_attack_timer.start()
	enemy_attack_timer.start()
	current_enemy = _enemy
	if not current_enemy.health_component.died.is_connected(_on_enemy_died):
		current_enemy.health_component.died.connect(_on_enemy_died)
	player_stats = _player_stats

func _combat_stop() -> void:
	player_attack_timer.stop()
	enemy_attack_timer.stop()
	current_enemy = null
	player_stats = null

func _on_enemy_died() -> void:
	_finish_combat(OUTCOME.WIN)

func _on_player_attack_timer_timeout() -> void:
	if current_enemy == null:
		return
	if "health_component" in current_enemy:
		current_enemy.health_component.damage(player_stats["attack_damage"])

func _on_enemy_attack_timer_timeout() -> void:
	if current_enemy == null:
		print('enemy attack timer timeout but current_enemy = null')
		return
	print("enemy attacked with " + str(current_enemy.current_data.attack_damage))
	player_stats.take_damage(current_enemy.current_data.attack_damage)
	if player_stats.current_health <= 0:
		_finish_combat(OUTCOME.LOSE)

func debug_instant_kill() -> void:
	if current_enemy == null:
		return
	current_enemy.health_component.damage(current_enemy.health_component.max_health)

func _finish_combat(outcome: OUTCOME) -> void:
	if current_enemy == null:
		return
	_combat_stop()
	combat_ended.emit(outcome)
