extends RefCounted
class_name PlayerStats

var attack_damage: float = 0
var max_health: float = 10
var current_health: float = max_health

signal health_change(current: float, maximum: float)

func take_damage(amount: float) -> void:
	current_health -= amount
	health_change.emit(current_health, max_health)
